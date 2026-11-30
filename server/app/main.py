from collections import defaultdict, deque
from time import time
from typing import Literal
import secrets

from fastapi import FastAPI, Header, HTTPException, Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field, field_validator
import httpx

from .config import settings
from .provider import generate_reply, ProviderNotConfigured
from .safety import detect_crisis, CRISIS_REPLY

app = FastAPI(title='Ahura Chat API', version='1.0.0')
_requests: dict[str, deque[float]] = defaultdict(deque)

class HistoryItem(BaseModel):
    role: Literal['user', 'assistant']
    content: str = Field(min_length=1, max_length=6000)

class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=6000)
    history: list[HistoryItem] = Field(default_factory=list, max_length=40)
    locale: Literal['fa-IR'] = 'fa-IR'
    app: Literal['ahura-android'] = 'ahura-android'

    @field_validator('message')
    @classmethod
    def non_blank(cls, value: str) -> str:
        if not value.strip():
            raise ValueError('message must not be blank')
        return value.strip()

@app.middleware('http')
async def limit_body_size(request: Request, call_next):
    if request.url.path == '/v1/chat' and request.method == 'POST':
        length = request.headers.get('content-length')
        if length and int(length) > 160_000:
            return JSONResponse(status_code=413, content={'detail': 'درخواست بیش از اندازه بزرگ است.'})
    return await call_next(request)

@app.get('/health')
async def health():
    return {'status': 'ok', 'service': 'ahura-chat', 'model_configured': bool(settings.model_api_key and settings.model_name)}

@app.post('/v1/chat')
async def chat(payload: ChatRequest, request: Request, x_ahura_api_key: str | None = Header(default=None)):
    if not settings.api_key or not x_ahura_api_key or not secrets.compare_digest(settings.api_key, x_ahura_api_key):
        raise HTTPException(status_code=401, detail='دسترسی معتبر نیست.')
    client_ip = request.client.host if request.client else 'unknown'
    now = time()
    bucket = _requests[client_ip]
    while bucket and now - bucket[0] > 60:
        bucket.popleft()
    if len(bucket) >= settings.rate_limit_per_minute:
        raise HTTPException(status_code=429, detail='تعداد درخواست‌ها بیش از حد مجاز است؛ کمی بعد دوباره تلاش کن.')
    bucket.append(now)

    if detect_crisis(payload.message):
        return {'reply': CRISIS_REPLY}
    history = [item.model_dump() for item in payload.history]
    try:
        reply = await generate_reply(payload.message, history)
    except ProviderNotConfigured:
        raise HTTPException(status_code=503, detail='سرویس مدل هوش مصنوعی هنوز در سرور پیکربندی نشده است.')
    except httpx.TimeoutException:
        raise HTTPException(status_code=504, detail='پاسخ مدل دیرتر از حد مجاز رسید؛ دوباره تلاش کن.')
    except httpx.HTTPStatusError:
        raise HTTPException(status_code=502, detail='ارائه‌دهنده مدل پاسخ ناموفق داد.')
    except (httpx.HTTPError, ValueError):
        raise HTTPException(status_code=502, detail='ارتباط با سرویس مدل برقرار نشد.')
    return {'reply': reply}
