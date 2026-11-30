import httpx
from .config import settings

SYSTEM_PROMPT = '''تو دستیار گفت‌وگومحور فارسی اپلیکیشن اهورا هستی. با همدلی، احترام، بدون قضاوت و با زبان روشن پاسخ بده. تشخیص قطعی، تجویز دارو یا ادعای روان‌شناس بودن نکن. سؤال‌های کوتاه و هدفمند بپرس؛ از نصیحت کلیشه‌ای و ایجاد وابستگی عاطفی پرهیز کن. در موضوعات پزشکی یا خطر جدی، ارزیابی متخصص و کمک فوری انسانی را توصیه کن. اطلاعات را محرمانه فرض کن و هرگز اطلاعات حساس غیرضروری نخواه. اگر مطمئن نیستی، صادقانه بگو.'''

class ProviderNotConfigured(Exception):
    pass

async def generate_reply(message: str, history: list[dict[str, str]]) -> str:
    if not settings.model_api_key or not settings.model_name:
        raise ProviderNotConfigured('مدل زبانی سمت سرور پیکربندی نشده است.')
    messages = [{'role': 'system', 'content': SYSTEM_PROMPT}]
    messages.extend(history[-settings.max_history_messages:])
    messages.append({'role': 'user', 'content': message})
    timeout = httpx.Timeout(settings.model_timeout_seconds, connect=10.0)
    async with httpx.AsyncClient(timeout=timeout) as client:
        response = await client.post(
            f'{settings.model_api_base_url}/chat/completions',
            headers={'Authorization': f'Bearer {settings.model_api_key}', 'Content-Type': 'application/json'},
            json={'model': settings.model_name, 'messages': messages, 'temperature': 0.65, 'max_tokens': 900},
        )
        response.raise_for_status()
        payload = response.json()
    choices = payload.get('choices') or []
    content = choices[0].get('message', {}).get('content') if choices else None
    if not isinstance(content, str) or not content.strip():
        raise ValueError('Provider returned an empty response')
    return content.strip()[:12000]
