import os
from dataclasses import dataclass

@dataclass(frozen=True)
class Settings:
    env: str = os.getenv('AHURA_ENV', 'development')
    session_secret: str = os.getenv('AHURA_SESSION_SECRET', 'CHANGE-ME-BEFORE-DEPLOYMENT-USE-32-PLUS-RANDOM-BYTES')
    model_api_base_url: str = os.getenv('MODEL_API_BASE_URL', 'https://api.openai.com/v1').rstrip('/')
    model_api_key: str = os.getenv('MODEL_API_KEY', '')
    model_name: str = os.getenv('MODEL_NAME', '')
    model_timeout_seconds: float = float(os.getenv('MODEL_TIMEOUT_SECONDS', '35'))
    max_history_messages: int = int(os.getenv('MAX_HISTORY_MESSAGES', '20'))
    rate_limit_per_minute: int = int(os.getenv('RATE_LIMIT_PER_MINUTE', '20'))

settings = Settings()
if settings.env == 'production' and (len(settings.session_secret) < 32 or settings.session_secret.startswith('CHANGE-ME')):
    raise RuntimeError('AHURA_SESSION_SECRET must be a strong, unique secret in production.')
