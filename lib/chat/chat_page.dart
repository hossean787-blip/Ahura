import 'package:flutter/material.dart';

import '../assessment_session_store.dart';
import 'chat_service.dart';

class _ChatColors {
  static const ink = Color(0xFF173B4B);
  static const deep = Color(0xFF174E59);
  static const teal = Color(0xFF55B7A9);
  static const paper = Color(0xFFF7F9F8);
  static const muted = Color(0xFF82949A);
  static const line = Color(0xFFE8EEEC);
  static const peach = Color(0xFFFFE9DE);
}

class AhuraChatPage extends StatefulWidget {
  const AhuraChatPage({super.key});

  @override
  State<AhuraChatPage> createState() => _AhuraChatPageState();
}

class _AhuraChatPageState extends State<AhuraChatPage> {
  static const _apiBaseUrl = String.fromEnvironment('AHURA_API_BASE_URL');
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _secureStore = FlutterSecureKeyValueStore();
  late final ChatHistoryRepository _history = ChatHistoryRepository(storage: _secureStore);
  late final AhuraApiChatClient _client = AhuraApiChatClient(baseUrl: _apiBaseUrl, storage: _secureStore);
  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  bool get _configured => _apiBaseUrl.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final messages = await _history.load();
      if (mounted) setState(() => _messages = messages);
    } catch (_) {
      if (mounted) setState(() => _error = 'بازیابی تاریخچه گفت‌وگو انجام نشد.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send([String? suggested]) async {
    final text = (suggested ?? _input.text).trim();
    if (text.isEmpty || _sending) return;
    if (!_configured) {
      setState(() => _error = 'اتصال هوش مصنوعی هنوز فعال نشده است؛ زیرساخت اتصال آماده شده و API باید پیکربندی شود.');
      return;
    }
    if (text.length > 6000) {
      setState(() => _error = 'پیامت طولانی است؛ لطفاً آن را کوتاه‌تر کن.');
      return;
    }

    final previous = List<ChatMessage>.from(_messages);
    final userMessage = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      role: ChatRole.user,
      text: text,
      createdAt: DateTime.now(),
    );
    setState(() {
      _messages = [..._messages, userMessage];
      _sending = true;
      _error = null;
      _input.clear();
    });
    try {
      await _history.save(_messages);
      final answer = await _client.reply(history: previous, userMessage: text);
      final assistantMessage = ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString() + '_a',
        role: ChatRole.assistant,
        text: answer,
        createdAt: DateTime.now(),
      );
      final updated = [..._messages, assistantMessage];
      await _history.save(updated);
      if (mounted) setState(() => _messages = updated);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'ارسال پیام انجام نشد. اتصال اینترنت و وضعیت سرویس را بررسی کن؛ پیام تو در تاریخچه محلی باقی مانده است.');
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _jumpToBottom();
      }
    }
    _jumpToBottom();
  }

  Future<void> _clearHistory() async {
    if (_messages.isEmpty) return;
    await _history.clear();
    if (mounted) setState(() {
      _messages = [];
      _error = null;
    });
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(19, 15, 19, 13),
        child: Row(children: [
          Container(
            width: 43, height: 43,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_ChatColors.deep, _ChatColors.teal]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.spa_rounded, color: Colors.white, size: 25),
          ),
          const SizedBox(width: 11),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('گفت‌وگو با اهورا', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _ChatColors.ink)),
            Text('همراهی آگاهانه، قدم‌به‌قدم', style: TextStyle(fontSize: 10, color: _ChatColors.muted)),
          ])),
          IconButton(
            tooltip: 'پاک‌کردن تاریخچه',
            onPressed: _messages.isEmpty || _sending ? null : _clearHistory,
            icon: const Icon(Icons.delete_outline_rounded, color: _ChatColors.muted),
          ),
        ]),
      ),
      const Divider(height: 1, color: _ChatColors.line),
      Expanded(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                children: [
                  if (_messages.isEmpty) ...[
                    const SizedBox(height: 20),
                    Center(child: Container(
                      width: 78, height: 78,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [_ChatColors.deep, _ChatColors.teal]),
                        borderRadius: BorderRadius.circular(27),
                      ),
                      child: const Icon(Icons.psychology_alt_rounded, color: Colors.white, size: 39),
                    )),
                    const SizedBox(height: 18),
                    const Center(child: Text('از همین‌جا شروع کن', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: _ChatColors.ink))),
                    const SizedBox(height: 8),
                    const Text('هر چیزی که ذهنت را مشغول کرده، می‌توانی با چند جمله شروع کنی. لازم نیست از ابتدا همه‌چیز را توضیح بدهی.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, height: 1.9, color: _ChatColors.muted)),
                    const SizedBox(height: 22),
                    ...['این روزها مضطربم', 'می‌خواهم احساساتم را بهتر بفهمم', 'در یک رابطه دچار چالش شده‌ام'].map((value) =>
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: InkWell(
                          onTap: _sending ? null : () => _send(value),
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _ChatColors.line), borderRadius: BorderRadius.circular(15)),
                            child: Row(children: [
                              Expanded(child: Text(value, style: const TextStyle(fontSize: 11, color: _ChatColors.ink))),
                              const Icon(Icons.arrow_back_rounded, size: 15, color: _ChatColors.teal),
                            ]),
                          ),
                        ),
                      )),
                  ],
                  ..._messages.map((message) => _MessageBubble(message: message)),
                  if (_sending)
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2)),
                          SizedBox(width: 9),
                          Text('اهورا در حال فکر کردنه...', style: TextStyle(fontSize: 10, color: _ChatColors.muted)),
                        ]),
                      ),
                    ),
                ],
              ),
      ),
      if (_error != null)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(13, 5, 13, 0),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(color: _ChatColors.peach, borderRadius: BorderRadius.circular(13)),
          child: Text(_error!, style: const TextStyle(fontSize: 10, height: 1.7, color: _ChatColors.ink)),
        ),
      Container(
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 11),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: _ChatColors.line))),
        child: Row(children: [
          Expanded(child: TextField(
            controller: _input,
            enabled: !_sending,
            minLines: 1,
            maxLines: 4,
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              hintText: 'هر چیزی دوست داری بنویس...',
              hintStyle: const TextStyle(fontSize: 11, color: _ChatColors.muted),
              filled: true, fillColor: _ChatColors.paper,
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
            onSubmitted: (_) => _send(),
          )),
          const SizedBox(width: 9),
          Material(
            color: _sending ? _ChatColors.muted : _ChatColors.deep,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: _sending ? null : () => _send(),
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(width: 47, height: 47, child: Icon(_sending ? Icons.hourglass_top_rounded : Icons.arrow_upward_rounded, color: Colors.white)),
            ),
          ),
        ]),
      ),
      const Padding(
        padding: EdgeInsets.only(bottom: 5),
        child: Text('اهورا ابزار همراهی و خودشناسی است، نه جایگزین روان‌شناس یا خدمات اورژانسی.', textAlign: TextAlign.center, style: TextStyle(fontSize: 8, color: _ChatColors.muted)),
      ),
    ]);
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    return Align(
      alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 310),
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isUser ? _ChatColors.deep : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft: Radius.circular(isUser ? 5 : 17),
            bottomRight: Radius.circular(isUser ? 17 : 5),
          ),
          border: isUser ? null : Border.all(color: _ChatColors.line),
        ),
        child: Text(message.text, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 12, height: 1.85, color: isUser ? Colors.white : _ChatColors.ink)),
      ),
    );
  }
}
