# سرور گفت‌وگوی اهورا

این سرویس FastAPI با قرارداد Flutter در `POST /v1/chat` سازگار است. کلید مدل فقط در محیط سرور نگهداری می‌شود.

## اجرای محلی

```bash
cd server
python -m venv .venv
pip install -r requirements.txt
cp .env.example .env
# AHURA_SESSION_SECRET را با مقدار تصادفی حداقل ۳۲ بایتی و
# MODEL_API_KEY و MODEL_NAME را در محیط اجرا تنظیم کن.
uvicorn app.main:app --reload
```

`GET /health` وضعیت سرویس را می‌دهد. اپ ابتدا از `POST /v1/session` نشست امضاشده ۲۴ ساعته می‌گیرد و سپس آن را در Android Keystore از طریق secure storage نگه می‌دارد. کلید provider و secret امضای نشست هرگز داخل APK نیستند.

## اتصال اپ

اپ باید با `--dart-define=AHURA_API_BASE_URL=https://YOUR_HOST` ساخته شود. مقدار باید origin دامنه باشد؛ مسیرهای API توسط کلاینت اضافه می‌شوند.

## پیش‌نیاز عرضه

- استقرار روی HTTPS با محدودیت درخواست در reverse proxy/WAF و پایش مصرف.
- تنظیم secret قوی برای نشست‌ها و کلید مدل معتبر.
- rate limiting درون‌برنامه‌ای فعلی فقط حداقلی و حافظه‌ای است؛ برای محیط چندنمونه‌ای باید Redis یا gateway استفاده شود.
- توکن ناشناس به‌تنهایی اثبات هویت کاربر نیست؛ پیش از عرضه عمومی، attestation (مانند Play Integrity) و کنترل سوءاستفاده لازم است.
- مسیر بحران فعلی فقط یک غربالگر واژه‌محور حداقلی است و برای عرضه بالینی کافی نیست؛ باید با متخصص و سناریوهای red-team ارزیابی شود.
- تا پیش از استقرار سرور و تنظیم کلید مدل، گفت‌وگوی زنده پاسخ تولید نمی‌کند.
