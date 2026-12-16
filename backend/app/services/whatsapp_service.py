import json
import logging
import re
import urllib.error
import urllib.parse
import urllib.request
import uuid

from app.core.config import settings

logger = logging.getLogger("agriai.whatsapp")


class WhatsAppServiceError(RuntimeError):
    pass


class WhatsAppServiceNotConfigured(WhatsAppServiceError):
    pass


class WhatsAppDeliveryError(WhatsAppServiceError):
    pass


class WhatsAppService:
    @property
    def is_configured(self) -> bool:
        return all((
            settings.META_WHATSAPP_ACCESS_TOKEN.strip(),
            settings.META_WHATSAPP_PHONE_NUMBER_ID.strip(),
            settings.META_WHATSAPP_API_VERSION.strip(),
            settings.META_WHATSAPP_REGISTRATION_TEMPLATE.strip(),
            settings.META_WHATSAPP_REPORT_TEMPLATE.strip(),
        ))

    @staticmethod
    def _clean_number(number: str) -> str:
        normalized = re.sub(r"[\s()-]", "", number)
        if normalized.startswith("whatsapp:"):
            normalized = normalized.removeprefix("whatsapp:")
        if not re.fullmatch(r"\+?[0-9]{10,15}", normalized):
            raise WhatsAppDeliveryError("A valid WhatsApp number is required.")
        if len(normalized) == 10:
            normalized = "91" + normalized
        return normalized.lstrip("+")

    @staticmethod
    def _language(preferred_language: str) -> str:
        return {"en": "en_US", "gu": "gu", "hi": "hi"}.get(preferred_language, "en_US")

    def send_registration_confirmation(self, recipient: str, farmer_name: str, preferred_language: str = "en") -> None:
        self._send_template(
            recipient=recipient,
            template_name=settings.META_WHATSAPP_REGISTRATION_TEMPLATE,
            language=self._language(preferred_language),
            components=[{
                "type": "body",
                "parameters": [{"type": "text", "text": farmer_name.strip() or "Farmer"}],
            }],
        )

    def send_report_pdf(
        self,
        recipient: str,
        farmer_name: str,
        sample_id: str,
        pdf_filename: str,
        pdf_bytes: bytes,
        preferred_language: str = "en",
    ) -> None:
        if len(pdf_bytes) <= 0 or len(pdf_bytes) > 16 * 1024 * 1024:
            raise WhatsAppDeliveryError("The report PDF is outside WhatsApp's supported size limit.")
        media_id = self._upload_pdf(pdf_filename, pdf_bytes)
        self._send_template(
            recipient=recipient,
            template_name=settings.META_WHATSAPP_REPORT_TEMPLATE,
            language=self._language(preferred_language),
            components=[
                {
                    "type": "header",
                    "parameters": [{
                        "type": "document",
                        "document": {"id": media_id, "filename": pdf_filename},
                    }],
                },
                {
                    "type": "body",
                    "parameters": [
                        {"type": "text", "text": farmer_name.strip() or "Farmer"},
                        {"type": "text", "text": sample_id},
                    ],
                },
            ],
        )

    def _api_url(self, path: str) -> str:
        version = settings.META_WHATSAPP_API_VERSION.strip().strip("/")
        return f"https://graph.facebook.com/{version}/{path.lstrip('/')}"

    def _headers(self, content_type: str | None = None) -> dict[str, str]:
        headers = {"Authorization": f"Bearer {settings.META_WHATSAPP_ACCESS_TOKEN.strip()}"}
        if content_type:
            headers["Content-Type"] = content_type
        return headers

    def _request_json(self, url: str, payload: dict) -> dict:
        request = urllib.request.Request(
            url,
            data=json.dumps(payload, ensure_ascii=False).encode("utf-8"),
            headers=self._headers("application/json"),
            method="POST",
        )
        try:
            with urllib.request.urlopen(request, timeout=25) as response:
                result = json.loads(response.read().decode("utf-8"))
                if not isinstance(result, dict):
                    raise WhatsAppDeliveryError("Meta returned an invalid WhatsApp response.")
                return result
        except urllib.error.HTTPError as error:
            logger.warning("Meta WhatsApp API rejected a message request (HTTP %s).", error.code)
            raise WhatsAppDeliveryError("Meta could not accept the WhatsApp message.") from error
        except (urllib.error.URLError, TimeoutError, OSError, json.JSONDecodeError) as error:
            raise WhatsAppDeliveryError("Meta WhatsApp API could not be reached.") from error

    def _send_template(self, recipient: str, template_name: str, language: str, components: list[dict]) -> None:
        if not self.is_configured:
            raise WhatsAppServiceNotConfigured("Meta WhatsApp Cloud API is not configured.")
        payload = {
            "messaging_product": "whatsapp",
            "to": self._clean_number(recipient),
            "type": "template",
            "template": {
                "name": template_name.strip(),
                "language": {"code": language},
                "components": components,
            },
        }
        self._request_json(self._api_url(f"{settings.META_WHATSAPP_PHONE_NUMBER_ID.strip()}/messages"), payload)

    def _upload_pdf(self, filename: str, content: bytes) -> str:
        if not self.is_configured:
            raise WhatsAppServiceNotConfigured("Meta WhatsApp Cloud API is not configured.")
        boundary = f"----AgriAI{uuid.uuid4().hex}"
        chunks = [
            f"--{boundary}\r\nContent-Disposition: form-data; name=\"messaging_product\"\r\n\r\nwhatsapp\r\n".encode(),
            f"--{boundary}\r\nContent-Disposition: form-data; name=\"type\"\r\n\r\napplication/pdf\r\n".encode(),
            f"--{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"{filename}\"\r\nContent-Type: application/pdf\r\n\r\n".encode(),
            content,
            f"\r\n--{boundary}--\r\n".encode(),
        ]
        request = urllib.request.Request(
            self._api_url(f"{settings.META_WHATSAPP_PHONE_NUMBER_ID.strip()}/media"),
            data=b"".join(chunks),
            headers=self._headers(f"multipart/form-data; boundary={boundary}"),
            method="POST",
        )
        try:
            with urllib.request.urlopen(request, timeout=40) as response:
                result = json.loads(response.read().decode("utf-8"))
        except urllib.error.HTTPError as error:
            logger.warning("Meta WhatsApp API rejected PDF upload (HTTP %s).", error.code)
            raise WhatsAppDeliveryError("Meta could not accept the report PDF.") from error
        except (urllib.error.URLError, TimeoutError, OSError, json.JSONDecodeError) as error:
            raise WhatsAppDeliveryError("Meta WhatsApp API could not upload the report PDF.") from error
        media_id = result.get("id") if isinstance(result, dict) else None
        if not media_id:
            raise WhatsAppDeliveryError("Meta did not return a media ID for the report PDF.")
        return str(media_id)
