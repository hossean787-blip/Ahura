# اهورا | AHURA

اپلیکیشن فارسی روان‌شناسی با تمرکز بر خودشناسی، ارزیابی علمی و همراهی هوشمند.

## وضعیت فعلی

این مخزن شامل اسکلت اولیه Flutter و رابط پایه فارسی راست‌چین است. چت هوشمند، آزمون‌های معتبر، ثبت‌نام، پرونده روان‌شناختی و سرویس‌های سمت سرور هنوز پیاده‌سازی نشده‌اند؛ صفحات مربوطه فعلاً وضعیت آماده‌سازی را نمایش می‌دهند.

## اجرای محلی

- Flutter stable
- Android SDK
- Java 17

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## ساخت Release امضاشده

در GitHub، چهار Repository Actions Secret زیر باید تنظیم شده باشند:

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

سپس از مسیر **Actions → Android Release → Run workflow** ساخت را اجرا کنید. فایل APK به‌عنوان Artifact با نام `ahura-android-release` ارائه می‌شود.

**هشدار:** فایل Keystore و رمزهای آن را در مخزن commit نکنید. گم‌شدن کلید امضا می‌تواند انتشار به‌روزرسانی سازگار برای همین برنامه را ناممکن کند.

## شناسه اندروید

`ir.ahura.app`

مخزن عمومی است؛ هیچ داده کاربری، کلید خصوصی یا رمز عبوری نباید در سورس قرار بگیرد.
