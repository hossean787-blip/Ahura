from collections import defaultdict, deque
from time import time
from typing import Literal

from fastapi import FastAPI, Header, HTTPException, Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field, field_validator
from itsdangerous import URLSafeTimedSerializer, BadSignature, SignatureExpired
import httpx

from .config import settings
from .provider import generate_reply, ProviderNotConfigured
from .safety import detect_crisis, CRISIS_REPLY

app = FastAPI(title='Ahura Chat API', version='1.0.0')
_requests: dict[str, deque[float]] = defaultdict(deque)
_sessions = URLSafeTimedSerializer(settings.session_secret, salt='ahura-chat-session-v1')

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

def _consume_rate_limit(key: str, limit: int) -> bool:
    now = time()
    bucket = _requests[key]
    while bucket and now - bucket[0] > 60:
        bucket.popleft()
    if len(bucket) >= limit:
        return False
    bucket.append(now)
    return True

@app.middleware('http')
async def limit_body_size(request: Request, call_next):
    if request.url.path in ('/v1/chat', '/v1/session') and request.method == 'POST':
        length = request.headers.get('content-length')
        if length and int(length) > 160_000:
            return JSONResponse(status_code=413, content={'detail': 'درخواست بیش از اندازه بزرگ است.'})
    return await call_next(request)

@app.get('/health')
async def health():
    return {'status': 'ok', 'service': 'ahura-chat', 'model_configured': bool(settings.model_api_key and settings.model_name)}

@app.post('/v1/session')
async def create_session(request: Request):
    client_ip = request.client.host if request.client else 'unknown'
    if not _consume_rate_limit('session:' + client_ip, 8):
        raise HTTPException(status_code=429, detail='درخواست ایجاد نشست بیش از حد مجاز است.')
    token = _sessions.dumps({'app': 'ahura-android', 'issued': int(time())})
    return {'token': token, 'expires_in': 86400}

@app.post('/v1/chat')
async def chat(payload: ChatRequest, request: Request, authorization: str | None = Header(default=None)):
    if not authorization or not authorization.startswith('Bearer '):
        raise HTTPException(status_code=401, detail='نشست معتبر نیست.')
    try:
        session = _sessions.loads(authorization[7:], max_age=86400)
        if session.get('app') != 'ahura-android':
            raise BadSignature('wrong app')
    except (BadSignature, SignatureExpired, AttributeError):
        raise HTTPException(status_code=401, detail='نشست منقضی یا نامعتبر است.')
    client_ip = request.client.host if request.client else 'unknown'
    if not _consume_rate_limit('chat:' + client_ip, settings.rate_limit_per_minute):
        raise HTTPException(status_code=429, detail='تعداد درخواست‌ها بیش از حد مجاز است؛ کمی بعد دوباره تلاش کن.')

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
