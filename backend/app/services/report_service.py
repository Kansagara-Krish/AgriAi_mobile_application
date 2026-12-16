import io
import os
from datetime import datetime, timezone
from pathlib import Path
from typing import Dict, Any, Optional
from xml.sax.saxutils import escape
from reportlab.lib.pagesizes import letter
from reportlab.lib import colors
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, Image as RLImage
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from PIL import Image as PILImage, ImageOps

from app.core.config import settings

class ReportService:
    """
    Generates professional PDF diagnostic reports for farmers and agronomists.
    """

    def __init__(self):
        self.styles = getSampleStyleSheet()
        self._setup_custom_styles()

    def _setup_custom_styles(self):
        self.title_style = ParagraphStyle(
            'DocTitle',
            parent=self.styles['Heading1'],
            fontSize=22,
            leading=26,
            textColor=colors.HexColor('#1B5E20'),
            spaceAfter=6
        )
        self.subtitle_style = ParagraphStyle(
            'DocSubtitle',
            parent=self.styles['Normal'],
            fontSize=11,
            leading=14,
            textColor=colors.HexColor('#4A7C59'),
            spaceAfter=15
        )
        self.section_heading = ParagraphStyle(
            'SectionHeading',
            parent=self.styles['Heading2'],
            fontSize=14,
            leading=18,
            textColor=colors.HexColor('#2E7D32'),
            spaceBefore=12,
            spaceAfter=6
        )
        self.body_style = ParagraphStyle(
            'Body',
            parent=self.styles['Normal'],
            fontSize=10,
            leading=14,
            textColor=colors.HexColor('#212121')
        )
        self.alert_style = ParagraphStyle(
            'Alert',
            parent=self.styles['Normal'],
            fontSize=10,
            leading=14,
            textColor=colors.HexColor('#C62828')
        )

    def generate_pdf_report(self, diagnosis_data: Dict[str, Any], output_filename: Optional[str] = None) -> Path:
        sample_id = diagnosis_data.get("sample_id", "SAMPLE")
        if not output_filename:
            output_filename = f"report_{sample_id}.pdf"

        report_path = settings.REPORTS_DIR / output_filename
        doc = SimpleDocTemplate(
            str(report_path),
            pagesize=letter,
            rightMargin=36,
            leftMargin=36,
            topMargin=36,
            bottomMargin=36
        )

        elements = []

        # 1. Header
        elements.append(Paragraph("AgriAI Agricultural Diagnostic Report", self.title_style))
        elements.append(Paragraph("Multimodal Leaf Disease & Soil Health Decision-Support System", self.subtitle_style))
        elements.append(Spacer(1, 10))

        # 2. Metadata Table
        meta_data = [
            [Paragraph("<b>Sample ID:</b>", self.body_style), Paragraph(escape(str(sample_id)), self.body_style),
             Paragraph("<b>Date / Time:</b>", self.body_style), Paragraph(escape(str(diagnosis_data.get("timestamp", "N/A"))), self.body_style)],
            [Paragraph("<b>Target Crop:</b>", self.body_style), Paragraph(escape(str(diagnosis_data.get("crop", "N/A"))), self.body_style),
             Paragraph("<b>Diagnosis Type:</b>", self.body_style), Paragraph(escape(str(diagnosis_data.get("diagnosis_type", "Integrated"))), self.body_style)],
            [Paragraph("<b>Risk Level:</b>", self.body_style), Paragraph(f"<b>{escape(str(diagnosis_data.get('overall_risk_level', 'N/A')))}</b>", self.body_style),
             Paragraph("<b>Paired Sample:</b>", self.body_style), Paragraph("Yes" if diagnosis_data.get("is_paired_sample") else "No / Untracked", self.body_style)]
        ]
        meta_table = Table(meta_data, colWidths=[100, 170, 100, 170])
        meta_table.setStyle(TableStyle([
            ('BACKGROUND', (0, 0), (-1, -1), colors.HexColor('#F1F8E9')),
            ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor('#C8E6C9')),
            ('PADDING', (0, 0), (-1, -1), 6),
            ('VALIGN', (0, 0), (-1, -1), 'MIDDLE')
        ]))
        elements.append(meta_table)
        elements.append(Spacer(1, 12))

        farmer_details = diagnosis_data.get("farmer_details") or {}
        if farmer_details:
            farmer_rows = []
            detail_labels = (
                ("full_name", "Farmer"),
                ("village_city", "Village / City"),
                ("district", "District"),
                ("state", "State"),
                ("country", "Country"),
                ("farm_name", "Farm"),
                ("crops_cultivated", "Crops"),
                ("farm_size", "Farm size (acres)"),
            )
            for key, label in detail_labels:
                value = farmer_details.get(key)
                if value is not None and str(value).strip():
                    farmer_rows.append([
                        Paragraph(f"<b>{escape(label)}</b>", self.body_style),
                        Paragraph(escape(str(value)), self.body_style),
                    ])
            if farmer_rows:
                elements.append(Paragraph("Farmer & Farm Details", self.section_heading))
                farmer_table = Table(farmer_rows, colWidths=[150, 390])
                farmer_table.setStyle(TableStyle([
                    ('BACKGROUND', (0, 0), (0, -1), colors.HexColor('#F1F8E9')),
                    ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor('#C8E6C9')),
                    ('PADDING', (0, 0), (-1, -1), 6),
                    ('VALIGN', (0, 0), (-1, -1), 'MIDDLE')
                ]))
                elements.append(farmer_table)
                elements.append(Spacer(1, 12))

        # 3. Leaf Disease Section
        leaf_disease = diagnosis_data.get("leaf_disease")
        if leaf_disease:
            elements.append(Paragraph("Leaf Disease Vision Diagnosis", self.section_heading))
            conf = diagnosis_data.get("leaf_confidence", 0.0) or 0.0
            leaf_text = f"<b>Identified Condition:</b> {escape(str(leaf_disease))} (Confidence: {float(conf):.1f}%)"
            elements.append(Paragraph(leaf_text, self.body_style))

            top3 = diagnosis_data.get("top_3_predictions") or []
            if top3:
                elements.append(Spacer(1, 4))
                top3_rows = [[
                    Paragraph("<b>Rank</b>", self.body_style),
                    Paragraph("<b>Predicted Class</b>", self.body_style),
                    Paragraph("<b>Confidence</b>", self.body_style),
                ]]
                for idx, item in enumerate(top3[:3], start=1):
                    cls_name = item.get("crop_class") or item.get("class") or "Unknown"
                    cls_conf = float(item.get("confidence", 0.0) or 0.0)
                    top3_rows.append([
                        Paragraph(str(idx), self.body_style),
                        Paragraph(escape(str(cls_name)), self.body_style),
                        Paragraph(f"{cls_conf:.1f}%", self.body_style),
                    ])
                top3_table = Table(top3_rows, colWidths=[50, 360, 130])
                top3_table.setStyle(TableStyle([
                    ('BACKGROUND', (0, 0), (-1, 0), colors.HexColor('#E8F5E9')),
                    ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor('#C8E6C9')),
                    ('PADDING', (0, 0), (-1, -1), 4),
                ]))
                elements.append(top3_table)

            captured_rl = self._load_upload_rl_image(diagnosis_data.get("image_filename"))
            gradcam_rl = self._load_upload_rl_image(diagnosis_data.get("gradcam_filename"))
            if captured_rl is not None or gradcam_rl is not None:
                elements.append(Spacer(1, 8))
                header_cells = []
                image_cells = []
                col_widths = []
                if captured_rl is not None:
                    header_cells.append(Paragraph("<b>Captured Leaf Image (Original)</b>", self.body_style))
                    image_cells.append(captured_rl)
                    col_widths.append(270)
                if gradcam_rl is not None:
                    header_cells.append(Paragraph("<b>Grad-CAM Explainable AI Heatmap</b>", self.body_style))
                    image_cells.append(gradcam_rl)
                    col_widths.append(270)
                img_table = Table([header_cells, image_cells], colWidths=col_widths)
                img_table.setStyle(TableStyle([
                    ('BACKGROUND', (0, 0), (-1, 0), colors.HexColor('#F1F8E9')),
                    ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor('#C8E6C9')),
                    ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
                    ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
                    ('PADDING', (0, 0), (-1, -1), 6),
                ]))
                elements.append(img_table)

            elements.append(Spacer(1, 10))

        # 4. Soil Health Section
        soil_status = diagnosis_data.get("soil_status")
        if soil_status:
            elements.append(Paragraph("Soil Health Analysis (XGBoost & SHAP)", self.section_heading))
            soil_conf = diagnosis_data.get("soil_confidence", 0.0)
            p_health = diagnosis_data.get("soil_p_healthy", 0.0)
            if soil_status == "Inconclusive":
                elements.append(Paragraph(
                    "<b>Status:</b> Inconclusive | Entered readings include values outside the model's training range. Confirm with a soil laboratory.",
                    self.body_style,
                ))
            else:
                elements.append(Paragraph(f"<b>Status:</b> {soil_status} | <b>Healthy Probability:</b> {p_health:.2f} | <b>Confidence:</b> {soil_conf:.1f}%", self.body_style))

            shap_features = diagnosis_data.get("soil_shap_features", [])
            if shap_features:
                elements.append(Spacer(1, 4))
                elements.append(Paragraph("<b>Influential SHAP Soil Features:</b>", self.body_style))
                shap_rows = [["Feature", "Measured Value", "SHAP Impact", "Trend"]]
                for sf in shap_features[:5]:
                    shap_rows.append([
                        str(sf.get("feature")),
                        str(sf.get("measured_value")),
                        str(sf.get("shap_value")),
                        str(sf.get("direction"))
                    ])
                shap_table = Table(shap_rows, colWidths=[150, 110, 110, 170])
                shap_table.setStyle(TableStyle([
                    ('BACKGROUND', (0, 0), (-1, 0), colors.HexColor('#E8F5E9')),
                    ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor('#C8E6C9')),
                    ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
                    ('PADDING', (0, 0), (-1, -1), 4),
                    ('FONTSIZE', (0, 0), (-1, -1), 8)
                ]))
                elements.append(shap_table)

            elements.append(Spacer(1, 10))

        # 5. Agronomic Prescriptions & Advisories
        fert_prescriptions = diagnosis_data.get("fertilizer_prescriptions", [])
        prot_advisories = diagnosis_data.get("plant_protection_advisory", [])
        if fert_prescriptions or prot_advisories:
            elements.append(Paragraph("Prescribed Agronomic Interventions", self.section_heading))
        if fert_prescriptions:
            elements.append(Paragraph("<b>Fertilizer & Soil Amendments:</b>", self.body_style))
            fert_rows = [["Type", "Recommended Chemical", "Dosage", "Farmer Advisory"]]
            for fp in fert_prescriptions:
                fert_rows.append([
                    Paragraph(str(fp.get("prescription_type")), self.body_style),
                    Paragraph(str(fp.get("recommended_chemical")), self.body_style),
                    Paragraph(str(fp.get("dosage")), self.body_style),
                    Paragraph(str(fp.get("advisory")), self.body_style)
                ])
            fert_table = Table(fert_rows, colWidths=[110, 130, 120, 180])
            fert_table.setStyle(TableStyle([
                ('BACKGROUND', (0, 0), (-1, 0), colors.HexColor('#E0F2F1')),
                ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor('#B2DFDB')),
                ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
                ('PADDING', (0, 0), (-1, -1), 4),
                ('VALIGN', (0, 0), (-1, -1), 'TOP')
            ]))
            elements.append(fert_table)
            elements.append(Spacer(1, 8))

        if prot_advisories:
            elements.append(Paragraph("<b>Plant Protection & Fungicide / Pest Control:</b>", self.body_style))
            prot_rows = [["Condition", "Chemical / Bio-Control", "Dosage", "Advisory"]]
            for pa in prot_advisories:
                prot_rows.append([
                    Paragraph(str(pa.get("target_condition")), self.body_style),
                    Paragraph(str(pa.get("recommended_protection")), self.body_style),
                    Paragraph(str(pa.get("dosage")), self.body_style),
                    Paragraph(str(pa.get("farmer_advisory")), self.body_style)
                ])
            prot_table = Table(prot_rows, colWidths=[110, 130, 120, 180])
            prot_table.setStyle(TableStyle([
                ('BACKGROUND', (0, 0), (-1, 0), colors.HexColor('#FFF3E0')),
                ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor('#FFE0B2')),
                ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
                ('PADDING', (0, 0), (-1, -1), 4),
                ('VALIGN', (0, 0), (-1, -1), 'TOP')
            ]))
            elements.append(prot_table)
            elements.append(Spacer(1, 8))

        # 6. Summary & Warnings
        summary = diagnosis_data.get("agronomic_summary")
        if summary:
            elements.append(Paragraph("<b>Agronomic Synthesis:</b>", self.body_style))
            elements.append(Paragraph(escape(str(summary)), self.body_style))
            elements.append(Spacer(1, 6))

        warnings = diagnosis_data.get("warnings", [])
        if warnings:
            elements.append(Paragraph("<b>Safety Warnings & Alerts:</b>", self.body_style))
            for w in warnings:
                elements.append(Paragraph(escape(str(w)), self.alert_style))

        doc.build(elements)
        return report_path

    def _load_upload_rl_image(
        self,
        filename: Optional[str],
        max_width: float = 210.0,
        max_height: float = 190.0,
    ) -> Optional[RLImage]:
        """Safely loads an image from UPLOADS_DIR, preserving EXIF orientation and aspect ratio."""
        if not filename or Path(filename).name != filename:
            return None
        uploads_root = settings.UPLOADS_DIR.resolve()
        candidate = (uploads_root / filename).resolve()
        try:
            candidate.relative_to(uploads_root)
        except ValueError:
            return None
        if not candidate.is_file():
            return None
        try:
            with PILImage.open(candidate) as img:
                img = ImageOps.exif_transpose(img)
                if img.mode not in ("RGB", "RGBA"):
                    img = img.convert("RGB")
                elif img.mode == "RGBA":
                    bg = PILImage.new("RGB", img.size, (255, 255, 255))
                    bg.paste(img, mask=img.split()[3])
                    img = bg
                orig_w, orig_h = img.size
                if orig_w <= 0 or orig_h <= 0:
                    return None
                scale = min(max_width / orig_w, max_height / orig_h)
                draw_w = max(1.0, orig_w * scale)
                draw_h = max(1.0, orig_h * scale)
                buf = io.BytesIO()
                img.save(buf, format="JPEG", quality=90)
                buf.seek(0)
                return RLImage(buf, width=draw_w, height=draw_h)
        except Exception:
            return None

    def generate_welcome_pdf_bytes(self, farmer_details: Dict[str, Any]) -> tuple[str, bytes]:
        """Generate a welcome & registration confirmation PDF in memory."""
        user_id = farmer_details.get("id", "farmer")
        filename = f"AgriAI_Welcome_{user_id}.pdf"
        buffer = io.BytesIO()
        doc = SimpleDocTemplate(
            buffer,
            pagesize=letter,
            rightMargin=36,
            leftMargin=36,
            topMargin=36,
            bottomMargin=36,
        )

        elements = []
        elements.append(Paragraph("AgriAI - Farmer Registration Confirmation", self.title_style))
        elements.append(
            Paragraph(
                "Welcome to AgriAI! Your account is active and ready to sign in.",
                self.subtitle_style,
            )
        )
        elements.append(Spacer(1, 8))

        registered_at = farmer_details.get("created_at")
        if isinstance(registered_at, datetime):
            registered_str = registered_at.strftime("%Y-%m-%d %H:%M UTC")
        elif registered_at:
            registered_str = str(registered_at)
        else:
            registered_str = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")

        language_map = {"en": "English", "gu": "Gujarati", "hi": "Hindi"}
        lang_code = str(farmer_details.get("preferred_language", "en"))
        lang_label = language_map.get(lang_code, lang_code)

        profile_rows = [
            [
                Paragraph("<b>Account Status</b>", self.body_style),
                Paragraph("Registered & Ready for Login", self.body_style),
            ],
            [
                Paragraph("<b>Farmer ID</b>", self.body_style),
                Paragraph(escape(str(user_id)), self.body_style),
            ],
            [
                Paragraph("<b>Full Name</b>", self.body_style),
                Paragraph(escape(str(farmer_details.get("full_name", "Farmer"))), self.body_style),
            ],
            [
                Paragraph("<b>Email Address</b>", self.body_style),
                Paragraph(escape(str(farmer_details.get("email", ""))), self.body_style),
            ],
            [
                Paragraph("<b>Mobile Number</b>", self.body_style),
                Paragraph(escape(str(farmer_details.get("mobile_number", ""))), self.body_style),
            ],
            [
                Paragraph("<b>Location</b>", self.body_style),
                Paragraph(
                    escape(
                        ", ".join(
                            part
                            for part in [
                                farmer_details.get("village_city"),
                                farmer_details.get("district"),
                                farmer_details.get("state"),
                                farmer_details.get("country"),
                            ]
                            if part and str(part).strip()
                        )
                        or "N/A"
                    ),
                    self.body_style,
                ),
            ],
            [
                Paragraph("<b>Preferred Language</b>", self.body_style),
                Paragraph(escape(lang_label), self.body_style),
            ],
            [
                Paragraph("<b>Registered On</b>", self.body_style),
                Paragraph(escape(registered_str), self.body_style),
            ],
        ]

        profile_table = Table(profile_rows, colWidths=[160, 380])
        profile_table.setStyle(
            TableStyle(
                [
                    ("BACKGROUND", (0, 0), (0, -1), colors.HexColor("#F1F8E9")),
                    ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#C8E6C9")),
                    ("PADDING", (0, 0), (-1, -1), 6),
                    ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
                ]
            )
        )
        elements.append(Paragraph("Registered Farmer Profile", self.section_heading))
        elements.append(profile_table)
        elements.append(Spacer(1, 14))

        elements.append(Paragraph("Getting Started with AgriAI", self.section_heading))
        guide_items = [
            "1. Sign in to the AgriAI app using your registered email and password.",
            "2. Leaf Disease Detection: Capture or upload a crop leaf photo for instant AI diagnosis and Grad-CAM heatmaps.",
            "3. Soil Health Analysis: Enter soil NPK, pH, EC, and moisture readings for XGBoost + SHAP insights.",
            "4. Fertilizer & Protection Advisory: Receive crop-specific dosage plans and download or email PDF reports.",
            "5. Multilingual Assistant: Ask agronomy questions in English, Gujarati, or Hindi.",
        ]
        for item in guide_items:
            elements.append(Paragraph(escape(item), self.body_style))
            elements.append(Spacer(1, 4))

        doc.build(elements)
        return filename, buffer.getvalue()
