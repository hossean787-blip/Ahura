import 'dart:convert';
import 'assessment_session_store.dart';

class AhuraChatMessage {
  const AhuraChatMessage({required this.id, required this.text, required this.isUser, required this.createdAt});
  final String id;
  final String text;
  final bool isUser;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id, 'text': text, 'isUser': isUser,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  factory AhuraChatMessage.fromJson(Map<String, dynamic> json) {
    final id = json['id'], text = json['text'], isUser = json['isUser'], createdAt = json['createdAt'];
    if (id is! String || id.length > 80 || text is! String || text.isEmpty ||
        text.length > 4000 || isUser is! bool || createdAt is! String) {
      throw const FormatException('Invalid chat message.');
    }
    return AhuraChatMessage(id: id, text: text, isUser: isUser, createdAt: DateTime.parse(createdAt));
  }
}

class AhuraChatRepository {
  AhuraChatRepository({required SecureKeyValueStore storage}) : _storage = storage;
  static const storageKey = 'ahura.chat.v1.history';
  final SecureKeyValueStore _storage;

  Future<List<AhuraChatMessage>> load() async {
    final encoded = await _storage.read(storageKey);
    if (encoded == null) return const [];
    final decoded = jsonDecode(encoded);
    if (decoded is! List || decoded.length > 500) throw const FormatException('Invalid chat history.');
    return decoded.map((entry) {
      if (entry is! Map<String, dynamic>) throw const FormatException('Invalid chat message.');
      return AhuraChatMessage.fromJson(entry);
    }).toList(growable: false);
  }

  Future<void> save(List<AhuraChatMessage> messages) async {
    if (messages.length > 500 || messages.any((m) => m.text.length > 4000)) {
      throw ArgumentError('Chat history exceeds its allowed size.');
    }
    await _storage.write(storageKey, jsonEncode(messages.map((m) => m.toJson()).toList()));
  }

  Future<void> clear() => _storage.delete(storageKey);
}

class AhuraChatResponder {
  const AhuraChatResponder();
  static const welcome = 'سلام، خوش اومدی. 🌱\nاینجا می‌تونی بدون عجله درباره چیزی که ذهنت رو درگیر کرده حرف بزنی.';

  String replyTo(String rawText) {
    final text = rawText.toLowerCase().replaceAll('ي', 'ی').replaceAll('ك', 'ک');
    if (_matches(text, ['خودکشی','خودمو بکشم','خودم رو بکشم','به زندگیم پایان','نمیخوام زنده','نمی‌خوام زنده','کاش نبودم','خودزنی','آسیب به خودم','قصد دارم بمیرم','میخوام بمیرم'])) {
      return 'ممنونم که این موضوع سخت رو با من در میون گذاشتی. لازم نیست الان با این فکرها تنها بمونی. اگر احتمال می‌دی همین حالا به خودت آسیب بزنی، از وسایل خطرناک فاصله بگیر، پیش یک فرد قابل اعتماد برو و از خدمات اورژانسی محل زندگی‌ات کمک فوری بگیر. اگر می‌تونی همین الان به یک نفر مطمئن خبر بده که تنها نمونی. آیا همین الان در خطر فوری هستی یا برنامه‌ای برای آسیب‌زدن به خودت داری؟';
    }
    if (_matches(text, ['اضطراب','استرس','نگران','دلشوره','فکر و خیال','ترس'])) {
      return 'می‌فهمم؛ وقتی نگرانی مدام همراه آدمه، حتی کارهای ساده هم سنگین می‌شن. بیایم از یک بخش کوچک شروع کنیم. این اضطراب بیشتر در چه موقعیت‌هایی سراغت میاد؟';
    }
    if (_matches(text, ['غمگین','افسرده','بی‌حوصله','بی حوصله','گریه','ناامید','دلم گرفته'])) {
      return 'به نظر میاد این روزها فشار عاطفی زیادی رو تجربه می‌کنی. لازم نیست برای احساست دلیل محکمی داشته باشی تا جدی گرفته بشه. از چه زمانی این حال رو بیشتر حس می‌کنی؟ اتفاق مشخصی قبل از شروعش افتاده؟';
    }
    if (_matches(text, ['رابطه','همسر','دوست دختر','دوست پسر','خانواده','دعوا','جدایی'])) {
      return 'رابطه‌ها گاهی هم منبع آرامشن و هم محل تجربه فشار. برای اینکه زود قضاوت نکنیم، بهتره اول موقعیت رو بشناسیم. کدوم بخش بیشتر آزارت می‌ده: اتفاقی که افتاده، نحوه برخورد طرف مقابل یا احساسی که بعدش در تو می‌مونه؟';
    }
    if (_matches(text, ['تنها','تنهایی','کسی رو ندارم','درکم نمی‌کنن','درکم نمیکنن'])) {
      return 'تنهایی فقط تنها بودن در یک مکان نیست؛ گاهی آدم بین دیگران هم احساس می‌کنه دیده یا فهمیده نمی‌شه. این روزها بیشتر دلت می‌خواد کسی به حرف‌هات گوش بده یا کمک کنه راهی برای تغییر شرایط پیدا کنی؟';
    }
    if (_matches(text, ['خواب','بی‌خوابی','بی خوابی','شب بیدار','کابوس'])) {
      return 'به‌هم‌ریختن خواب می‌تونه روی انرژی و تمرکز اثر بذاره. مشکل اصلیت بیشتر به‌خواب‌رفتن، بیدارشدن وسط شب یا زود بیدارشدنه؟';
    }
    if (_matches(text, ['عصبانی','خشم','کلافه','از کوره','پرخاش'])) {
      return 'خشم گاهی پیامی درباره یک نیاز، مرز یا فشار برآورده‌نشده داره. قرار نیست بابت حس‌کردنش خودت رو سرزنش کنی؛ مهم اینه باهاش چه کار می‌کنی. معمولاً چه چیزی خشمت رو روشن می‌کنه؟';
    }
    if (_matches(text, ['خودشناسی','خودم رو بشناسم','شخصیت','نقاط قوت','هدف'])) {
      return 'خودشناسی از مشاهده الگوهای تکرارشونده شروع می‌شه، نه از چسباندن یک برچسب به خودمون. دوست داری اول کدوم بخش رو بهتر بشناسی: احساسات، رابطه‌ها، تصمیم‌گیری یا تصویری که از خودت داری؟';
    }
    if (_matches(text, ['سلام','درود','خوبی'])) return 'سلام، خوش اومدی 🌱 دوست داری امروز درباره چه چیزی حرف بزنیم؟';
    return 'دارم سعی می‌کنم دقیق‌تر متوجه تجربه‌ات بشم. می‌تونی کمی بیشتر توضیح بدی که این اتفاق چه اثری روی احساسات یا زندگی روزمره‌ات گذاشته؟';
  }

  bool _matches(String text, List<String> terms) => terms.any(text.contains);
}
