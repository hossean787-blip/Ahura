// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'assessment_session_store.dart';
import 'chat_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _repo = AhuraChatRepository(storage: FlutterSecureKeyValueStore());
  final _responder = const AhuraChatResponder();
  final List<AhuraChatMessage> _messages = [];
  bool _loading = true, _sending = false;
  String? _error;

  static const _suggestions = ['این روزها مضطربم','می‌خوام خودم رو بهتر بشناسم','در رابطه‌ام چالش دارم','احساس تنهایی می‌کنم'];

  @override
  void initState() { super.initState(); _restore(); }

  @override
  void dispose() { _controller.dispose(); _scroll.dispose(); super.dispose(); }

  Future<void> _restore() async {
    try {
      final saved = await _repo.load();
      if (!mounted) return;
      setState(() { _messages..clear()..addAll(saved); _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'بازیابی سابقه گفتگو انجام نشد.'; });
    }
  }

  Future<void> _send([String? suggestion]) async {
    if (_sending || _loading) return;
    final text = (suggestion ?? _controller.text).trim();
    if (text.isEmpty) return;
    if (text.length > 4000) { _notice('پیام طولانی است؛ لطفاً کوتاه‌تر بنویس.'); return; }
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final user = AhuraChatMessage(id: 'u' + now.microsecondsSinceEpoch.toString(), text: text, isUser: true, createdAt: now);
    final answer = AhuraChatMessage(id: 'a' + now.microsecondsSinceEpoch.toString(), text: _responder.replyTo(text), isUser: false, createdAt: now.add(const Duration(microseconds: 1)));
    setState(() { _sending = true; _messages..add(user)..add(answer); _controller.clear(); _error = null; });
    _jump();
    try {
      final retained = _messages.length > 500 ? _messages.sublist(_messages.length - 500) : List<AhuraChatMessage>.of(_messages);
      await _repo.save(retained);
      if (mounted) setState(() { _messages..clear()..addAll(retained); });
    } catch (_) {
      if (mounted) setState(() => _error = 'پیام‌ها نمایش داده شدند، اما ذخیره امن آن‌ها انجام نشد.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
    _jump();
  }

  void _jump() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic);
    });
  }

  void _notice(String value) {
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(value, textDirection: TextDirection.rtl), behavior: SnackBarBehavior.floating));
  }

  Future<void> _clear() async {
    if (_messages.isEmpty) return;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('شروع گفتگوی تازه'),
      content: const Text('سابقه فعلی از این دستگاه پاک می‌شود. ادامه می‌دهی؟'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('پاک‌کردن و شروع تازه')),
      ],
    ));
    if (ok != true) return;
    try {
      await _repo.clear();
      if (mounted) setState(() { _messages.clear(); _error = null; });
    } catch (_) { _notice('پاک‌کردن سابقه گفتگو انجام نشد.'); }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    _header(),
    Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) : _messages.isEmpty ? _welcome() : _conversation()),
    if (_error != null) Container(width: double.infinity, padding: const EdgeInsets.all(9), color: const Color(0xFFFFF1E9), child: Text(_error!, style: const TextStyle(fontSize: 10, color: Color(0xFF985B43)))),
    _composer(),
  ]);

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(19, 13, 16, 13),
    child: Row(children: [
      Container(width: 45, height: 45, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF174E59),Color(0xFF55B7A9)]), borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x24174E59), blurRadius: 13, offset: Offset(0,5))]), child: const Icon(Icons.spa_rounded, color: Colors.white, size: 25)),
      const SizedBox(width: 11),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('گفت‌وگو با اهورا', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF173B4B))),
        SizedBox(height: 3),
        Row(children: [Icon(Icons.circle, size: 6, color: Color(0xFF55A68C)), SizedBox(width: 5), Text('همراه گفت‌وگوی درون‌برنامه‌ای', style: TextStyle(fontSize: 9, color: Color(0xFF82949A)))]),
      ])),
      IconButton(tooltip: 'گفتگوی تازه', onPressed: _loading || _sending ? null : _clear, icon: const Icon(Icons.add_comment_outlined, color: Color(0xFF174E59))),
    ]),
  );

  Widget _welcome() => ListView(padding: const EdgeInsets.fromLTRB(20,12,20,24), children: [
    Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF123D4B),Color(0xFF247A78),Color(0xFF62B6A5)]), borderRadius: BorderRadius.circular(26), boxShadow: const [BoxShadow(color: Color(0x24123D4B), blurRadius: 20, offset: Offset(0,9))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 5), decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(20)), child: const Text('یک فضای آرام برای گفتن', style: TextStyle(fontSize: 9,color: Colors.white,fontWeight: FontWeight.w700))),
        const SizedBox(height: 25),
        const Text('لازم نیست همه‌چیز رو\nهمین حالا حل کنی.', style: TextStyle(fontSize: 22,height: 1.6,fontWeight: FontWeight.w900,color: Colors.white)),
        const SizedBox(height: 8),
        const Text('گاهی اولین قدم، فقط گفتن چیزیه که درونت می‌گذره.', style: TextStyle(fontSize: 10,height: 1.8,color: Color(0xFFE2F3EF))),
        const SizedBox(height: 17),
        const Row(children: [Icon(Icons.lock_outline_rounded,color: Colors.white70,size: 15),SizedBox(width: 6),Text('سابقه گفتگو به‌صورت محلی ذخیره می‌شود',style: TextStyle(fontSize: 9,color: Colors.white70))]),
      ]),
    ),
    const SizedBox(height: 22),
    const Text('از کجا شروع کنیم؟', style: TextStyle(fontSize: 15,fontWeight: FontWeight.w900,color: Color(0xFF173B4B))),
    const SizedBox(height: 5),
    const Text('یک موضوع رو انتخاب کن یا با کلمات خودت بنویس.', style: TextStyle(fontSize: 10,color: Color(0xFF82949A))),
    const SizedBox(height: 13),
    ..._suggestions.map((item) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Material(
      color: Colors.white, borderRadius: BorderRadius.circular(16),
      child: InkWell(onTap: _sending ? null : () => _send(item), borderRadius: BorderRadius.circular(16), child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14,vertical: 14),
        child: Row(children: [const Icon(Icons.chat_bubble_outline_rounded,color: Color(0xFF55A99D),size: 18),const SizedBox(width: 10),Expanded(child: Text(item,style: const TextStyle(fontSize: 11,fontWeight: FontWeight.w700,color: Color(0xFF173B4B)))),const Icon(Icons.arrow_back_rounded,color: Color(0xFF82949A),size: 16)]),
      )),
    ))),
    const SizedBox(height: 10),
    const Text('اهورا ابزار همراهی و خودشناسی است؛ تشخیص پزشکی یا جایگزین درمان تخصصی نیست.',textAlign: TextAlign.center,style: TextStyle(fontSize: 9,height: 1.8,color: Color(0xFF82949A))),
  ]);

  Widget _conversation() => ListView.builder(
    controller: _scroll, padding: const EdgeInsets.fromLTRB(16,18,16,22), itemCount: _messages.length,
    itemBuilder: (context,index) {
      final m = _messages[index];
      final hour = m.createdAt.hour.toString().padLeft(2,'0');
      final minute = m.createdAt.minute.toString().padLeft(2,'0');
      return Align(alignment: m.isUser ? Alignment.centerLeft : Alignment.centerRight, child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .84),
        margin: const EdgeInsets.only(bottom: 11), padding: const EdgeInsets.symmetric(horizontal: 14,vertical: 12),
        decoration: BoxDecoration(
          color: m.isUser ? const Color(0xFF174E59) : Colors.white,
          borderRadius: BorderRadius.only(topLeft: const Radius.circular(19),topRight: const Radius.circular(19),bottomLeft: Radius.circular(m.isUser ? 19 : 5),bottomRight: Radius.circular(m.isUser ? 5 : 19)),
          border: m.isUser ? null : Border.all(color: const Color(0xFFE8EEEC)),
          boxShadow: const [BoxShadow(color: Color(0x07173B4B),blurRadius: 10,offset: Offset(0,3))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m.text,style: TextStyle(fontSize: 12,height: 1.85,color: m.isUser ? Colors.white : const Color(0xFF173B4B))),
          const SizedBox(height: 5),
          Text(hour + ':' + minute,style: TextStyle(fontSize: 8,color: m.isUser ? Colors.white60 : const Color(0xFF9AA9A9))),
        ]),
      ));
    },
  );

  Widget _composer() => Container(
    padding: const EdgeInsets.fromLTRB(13,10,13,12),
    decoration: const BoxDecoration(color: Colors.white,border: Border(top: BorderSide(color: Color(0xFFE8EEEC))),boxShadow: [BoxShadow(color: Color(0x07173B4B),blurRadius: 14,offset: Offset(0,-4))]),
    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: TextField(
        controller: _controller,minLines: 1,maxLines: 4,maxLength: 4000,enabled: !_loading && !_sending,
        textDirection: TextDirection.rtl,textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(counterText: '',hintText: 'هر چیزی دوست داری بنویس...',hintStyle: const TextStyle(fontSize: 11,color: Color(0xFF9AA9A9)),filled: true,fillColor: const Color(0xFFF7F9F8),contentPadding: const EdgeInsets.symmetric(horizontal: 15,vertical: 13),border: OutlineInputBorder(borderRadius: BorderRadius.circular(19),borderSide: BorderSide.none)),
        onSubmitted: (_) => _send(),
      )),
      const SizedBox(width: 9),
      Material(color: const Color(0xFF174E59),borderRadius: BorderRadius.circular(16),child: InkWell(onTap: _loading || _sending ? null : _send,borderRadius: BorderRadius.circular(16),child: SizedBox(width: 47,height: 47,child: _sending ? const Padding(padding: EdgeInsets.all(14),child: CircularProgressIndicator(strokeWidth: 2,color: Colors.white)) : const Icon(Icons.arrow_upward_rounded,color: Colors.white,size: 21)))),
    ]),
  );
}
