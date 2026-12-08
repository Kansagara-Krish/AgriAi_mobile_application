import mimetypes
import smtplib
import ssl
from email.message import EmailMessage
from email.utils import formataddr

from app.core.config import settings


class EmailServiceError(RuntimeError):
    pass


class EmailServiceNotConfigured(EmailServiceError):
    pass


class EmailDeliveryError(EmailServiceError):
    pass


class EmailService:
    @property
    def is_configured(self) -> bool:
        return (
            bool(settings.SMTP_HOST.strip())
            and bool(settings.SMTP_SENDER.strip())
            and 1 <= settings.SMTP_PORT <= 65535
            and bool(settings.SMTP_USERNAME.strip()) == bool(settings.SMTP_PASSWORD.strip())
            and not (settings.SMTP_STARTTLS and settings.SMTP_USE_SSL)
        )

    def send_welcome_email(
        self,
        recipient: str,
        farmer_name: str,
        pdf_filename: str | None = None,
        pdf_bytes: bytes | None = None,
    ) -> None:
        attachment = (
            (pdf_filename, pdf_bytes)
            if pdf_filename and pdf_bytes
            else None
        )
        attachment_note = (
            "\nYour farmer registration confirmation PDF is attached to this email.\n"
            if attachment is not None
            else "\n"
        )
        self._send(
            recipient,
            "Welcome to AgriAI - Registration Successful",
            (
                f"Hello {farmer_name},\n\n"
                "Your AgriAI farmer account has been registered successfully! "
                "You can now log in to view your profile, run leaf & soil diagnostics, "
                "and access your diagnostic reports.\n"
                f"{attachment_note}\n"
                "Regards,\nAgriAI"
            ),
            attachment=attachment,
        )

    def send_password_reset_code(
        self,
        recipient: str,
        farmer_name: str,
        code: str,
    ) -> None:
        self._send(
            recipient,
            "Your AgriAI password reset code",
            (
                f"Hello {farmer_name},\n\n"
                f"Your password reset code is: {code}\n\n"
                f"This code expires in {settings.EMAIL_RESET_CODE_TTL_MINUTES} "
                "minutes and can only be used once. If you did not request this, "
                "you can ignore this email.\n\nRegards,\nAgriAI"
            ),
        )

    def send_report_pdf(
        self,
        recipient: str,
        farmer_name: str,
        sample_id: str,
        crop: str,
        pdf_filename: str,
        pdf_bytes: bytes,
        image_filename: str | None = None,
        image_bytes: bytes | None = None,
    ) -> None:
        attachments: list[tuple[str, bytes, str, str]] = [
            (pdf_filename, pdf_bytes, "application", "pdf"),
        ]
        image_note = ""
        if image_filename and image_bytes:
            guessed, _ = mimetypes.guess_type(image_filename)
            if guessed and "/" in guessed:
                maintype, subtype = guessed.split("/", 1)
            else:
                maintype, subtype = "image", "jpeg"
            attachments.append((image_filename, image_bytes, maintype, subtype))
            image_note = " along with the captured leaf image"

        self._send(
            recipient,
            f"Your AgriAI diagnostic report - {sample_id}",
            (
                f"Hello {farmer_name},\n\n"
                f"Your diagnostic report for {crop} (sample {sample_id}) "
                f"is attached as a PDF{image_note}.\n\nRegards,\nAgriAI"
            ),
            attachments=attachments,
        )

    def _send(
        self,
        recipient: str,
        subject: str,
        body: str,
        attachment: tuple[str, bytes] | None = None,
        attachments: list[tuple[str, bytes, str, str]] | None = None,
    ) -> None:
        if not self.is_configured:
            raise EmailServiceNotConfigured("SMTP email delivery is not configured.")

        recipient = recipient.strip()
        smtp_host = settings.SMTP_HOST.strip()
        smtp_sender = settings.SMTP_SENDER.strip()

        message = EmailMessage()
        message["From"] = formataddr(
            (settings.SMTP_SENDER_NAME, smtp_sender)
        )
        message["To"] = recipient
        message["Subject"] = subject
        message.set_content(body)

        all_attachments: list[tuple[str, bytes, str, str]] = []
        if attachment is not None:
            filename, content = attachment
            all_attachments.append((filename, content, "application", "pdf"))
        if attachments:
            all_attachments.extend(attachments)

        total_bytes = sum(len(item[1]) for item in all_attachments)
        if total_bytes > settings.EMAIL_MAX_ATTACHMENT_BYTES:
            raise EmailDeliveryError("The email attachment exceeds the maximum allowed size.")

        for filename, content, maintype, subtype in all_attachments:
            message.add_attachment(
                content,
                maintype=maintype,
                subtype=subtype,
                filename=filename,
            )

        try:
            if settings.SMTP_USE_SSL:
                with smtplib.SMTP_SSL(
                    smtp_host,
                    settings.SMTP_PORT,
                    timeout=settings.SMTP_TIMEOUT_SECONDS,
                    context=ssl.create_default_context(),
                ) as server:
                    self._deliver(server, message, recipient)
            else:
                with smtplib.SMTP(
                    smtp_host,
                    settings.SMTP_PORT,
                    timeout=settings.SMTP_TIMEOUT_SECONDS,
                ) as server:
                    if settings.SMTP_STARTTLS:
                        server.starttls(context=ssl.create_default_context())
                    self._deliver(server, message, recipient)
        except (OSError, smtplib.SMTPException) as error:
            raise EmailDeliveryError("The email provider could not deliver the message.") from error

    def _deliver(
        self,
        server: smtplib.SMTP,
        message: EmailMessage,
        recipient: str,
    ) -> None:
        smtp_username = settings.SMTP_USERNAME.strip()
        if smtp_username:
            server.login(smtp_username, settings.SMTP_PASSWORD)
        refused = server.send_message(message)
        if recipient in refused:
            raise EmailDeliveryError("The recipient address was refused by the email provider.")
