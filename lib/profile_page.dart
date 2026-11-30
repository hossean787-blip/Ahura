import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:path_provider/path_provider.dart';

import 'assessment_catalog.dart';
import 'assessment_exploratory_bank.dart';
import 'assessment_session_store.dart';
import 'profile_pdf_exporter.dart';
import 'profile_service.dart';

const _ink = Color(0xFF173B4B);
const _deep = Color(0xFF174E59);
const _teal = Color(0xFF55B7A9);
const _mint = Color(0xFFE5F4F0);
const _paper = Color(0xFFF7F9F8);
const _muted = Color(0xFF82949A);
const _line = Color(0xFFE8EEEC);

class ProfileDashboardPage extends StatefulWidget {
  const ProfileDashboardPage({super.key});
  @override
  State<ProfileDashboardPage> createState() => _ProfileDashboardPageState();
}
class _ProfileDashboardPageState extends State<ProfileDashboardPage> {
  static const int minimumCompletedAssessmentsForReport = 1;
  late final ProfileRepository _repository;
  late final AssessmentSessionStore _assessmentStore;
  late Future<_DashboardData> _future;
  bool _exporting = false;
  @override
  void initState() {
    super.initState();
    final storage = FlutterSecureKeyValueStore();
    _repository = ProfileRepository(storage: storage);
    _assessmentStore = AssessmentSessionStore(storage: storage);
    _future = _load();
  }
  Future<_DashboardData> _load() async {
    final results = await Future.wait<Object?>([_repository.load(), _assessmentStore.loadAll(), _repository.loadAvatarPath()]);
    return _DashboardData(profile: results[0] as AhuraProfile, sessions: results[1] as List<AssessmentSession>, avatarPath: results[2] as String?);
  }
  void _refresh() => setState(() => _future = _load());
  Future<void> _openEditor(ProfileSectionDefinition section, AhuraProfile profile) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => ProfileSectionEditorPage(section: section, profile: profile, repository: _repository)));
    if (saved == true && mounted) _refresh();
  }
  Future<void> _openMoodJournal() async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ProfileMoodJournalPage(repository: _repository)));
    if (mounted) _refresh();
  }
  Future<void> _chooseAvatar() async {
    final source = await showModalBottomSheet<ImageSource>(context: context, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('انتخاب از گالری'), onTap: () => Navigator.pop(context, ImageSource.gallery)),
      ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('گرفتن عکس'), onTap: () => Navigator.pop(context, ImageSource.camera)),
    ])));
    if (source == null) return;
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 88, maxWidth: 1200, maxHeight: 1200);
      if (picked == null) return;
      final directory = await getApplicationDocumentsDirectory();
      final target = File(directory.path + '/ahura-profile-avatar.jpg');
      await File(picked.path).copy(target.path);
      await _repository.saveAvatarPath(target.path);
      if (mounted) _refresh();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('انتخاب یا ذخیره تصویر انجام نشد. دوباره تلاش کن.')));
    }
  }
  Future<void> _export(_DashboardData data) async {
    if (_exporting) return;
    final hasAvatar = data.avatarPath != null && File(data.avatarPath!).existsSync();
    if (!data.profile.isReadyForPdf(hasAvatar: hasAvatar)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('برای دریافت PDF، همه بخش‌های پرونده و تصویر پروفایل را تکمیل کن.')));
      return;
    }
    setState(() => _exporting = true);
    try {
      final sessions = await _assessmentStore.loadAll();
      final completed = sessions.where((item) => item.isCompleted).toList(growable: false);
      await ProfilePdfExporter.share(profile: data.profile, sessions: completed.length >= minimumCompletedAssessmentsForReport ? completed : const <AssessmentSession>[]);
    } catch (error) {
      if (mounted) {
        final missingFont = error.toString().contains('NotoKufiArabic');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(missingFont ? 'فونت فارسی گزارش در نسخه فعلی آماده نیست.' : 'ساخت یا اشتراک‌گذاری PDF انجام نشد. دوباره تلاش کن.')));
      }
    } finally { if (mounted) setState(() => _exporting = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    appBar: AppBar(backgroundColor: _paper, elevation: 0, scrolledUnderElevation: 0, automaticallyImplyLeading: true, title: const SizedBox.shrink(), actions: [IconButton(tooltip: 'به‌روزرسانی پرونده', onPressed: _refresh, icon: const Icon(Icons.refresh_rounded, color: _ink)), const SizedBox(width: 8)]),
    drawer: Drawer(backgroundColor: Colors.white, child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(padding: const EdgeInsets.fromLTRB(22, 24, 22, 22), decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [_deep, Color(0xFF287C79)])), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.spa_rounded, color: Colors.white, size: 31), SizedBox(height: 12),
        Text('فضای شخصی اهورا', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
        SizedBox(height: 4), Text('مدیریت پرونده و تنظیمات شخصی', style: TextStyle(color: Color(0xFFDCEEEA), fontSize: 10)),
      ])),
      const SizedBox(height: 12),
      ListTile(leading: const Icon(Icons.shield_outlined, color: _deep), title: const Text('حریم خصوصی و مدیریت اطلاعات', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _ink)), subtitle: const Text('مدیریت و پاک‌سازی اطلاعات پرونده', style: TextStyle(fontSize: 10, color: _muted)), onTap: () {
        Navigator.pop(context);
        Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ProfilePrivacyPage(repository: _repository))).then((_) { if (mounted) _refresh(); });
      }),
      const Divider(color: _line, indent: 16, endIndent: 16),
    ]))),
    body: FutureBuilder<_DashboardData>(future: _future, builder: (context, snapshot) {
      if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_rounded, color: _muted, size: 34), const SizedBox(height: 10),
        const Text('بارگذاری پرونده انجام نشد.', style: TextStyle(color: _ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10), FilledButton(onPressed: _refresh, child: const Text('تلاش دوباره')),
      ])));
      if (!snapshot.hasData) return const Center(child: Text('در حال آماده‌سازی پرونده...', style: TextStyle(fontSize: 10, color: _muted)));
      final data = snapshot.data!;
      final profile = data.profile;
      final hasAvatar = data.avatarPath != null && File(data.avatarPath!).existsSync();
      final personalReady = profile.isPersonalComplete(hasAvatar: hasAvatar);
      final cards = <_ProfileCardData>[
        _ProfileCardData('اطلاعات شخصی', profile.value('fullName').isEmpty ? 'مشخصات و اطلاعات پایه' : profile.value('fullName'), Icons.person_rounded, const Color(0xFFE5F0FA), const Color(0xFF315D85), () => _openEditor(profileSections[0], profile), false),
        _ProfileCardData('خانواده و زندگی', 'روابط و شرایط زندگی', Icons.diversity_3_rounded, const Color(0xFFEDEBFA), const Color(0xFF665A9B), () => _openEditor(profileSections[1], profile), !personalReady),
        _ProfileCardData('شناخت فردی', 'علایق، توانمندی‌ها و دغدغه‌ها', Icons.psychology_alt_rounded, const Color(0xFFFFE9DE), const Color(0xFFB9785C), () => _openEditor(profileSections[2], profile), !personalReady),
        _ProfileCardData('آزمون‌ها و ارزیابی', '${data.sessions.where((item) => item.isCompleted).length} ارزیابی تکمیل‌شده', Icons.fact_check_rounded, const Color(0xFFE1F2EF), _deep, () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ProfileAssessmentHistoryPage(store: _assessmentStore))), !personalReady),
        _ProfileCardData('حال و احوال', profile.moodEntries.isEmpty ? 'ثبت احساسات روزانه' : '${profile.moodEntries.length} ثبت روزانه', Icons.favorite_rounded, const Color(0xFFFCE9EF), const Color(0xFFB75D78), _openMoodJournal, !personalReady),
        _ProfileCardData('اهداف و مسیر رشد', 'برنامه‌ها و تغییرهای دلخواه', Icons.trending_up_rounded, const Color(0xFFE8F0E7), const Color(0xFF527A55), () => _openEditor(profileSections[3], profile), !personalReady),
      ];
      return ListView(padding: const EdgeInsets.fromLTRB(17, 2, 17, 24), children: [
        _ProfileHero(profile: profile, avatarPath: data.avatarPath, onEdit: () => _openEditor(profileSections[0], profile), onAvatar: _chooseAvatar),
        const SizedBox(height: 18),
        Row(children: [const Expanded(child: Text('بخش‌های پرونده', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _ink))), Text('${profile.filledFieldCount} فیلد تکمیل‌شده', style: const TextStyle(fontSize: 9, color: _muted))]),
        const SizedBox(height: 11),
        if (!personalReady) Container(margin: const EdgeInsets.only(bottom: 11), padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFFFFF4E8), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF1D9B8))), child: const Row(children: [
          Icon(Icons.lock_outline_rounded, color: Color(0xFFAA6B2D), size: 19), SizedBox(width: 9),
          Expanded(child: Text('برای باز کردن سایر بخش‌ها، ابتدا اطلاعات شخصی و تصویر پروفایل را تکمیل کن.', style: TextStyle(fontSize: 10, height: 1.7, color: Color(0xFF815322)))),
        ])),
        GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: cards.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisExtent: 132, crossAxisSpacing: 10, mainAxisSpacing: 10), itemBuilder: (context, index) => _ProfileSectionCard(data: cards[index])),
        const SizedBox(height: 14),
        _PdfExportCard(loading: _exporting, enabled: profile.isReadyForPdf(hasAvatar: hasAvatar), onTap: () => _export(data)),
      ]);
    }),
  );
}
class _DashboardData {
  const _DashboardData({required this.profile, required this.sessions, required this.avatarPath});
  final AhuraProfile profile;
  final List<AssessmentSession> sessions;
  final String? avatarPath;
}

class _ProfileCardData {
  const _ProfileCardData(this.title, this.subtitle, this.icon, this.color, this.iconColor, this.onTap, this.locked);
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;
  final bool locked;
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.profile, required this.avatarPath, required this.onEdit, required this.onAvatar});
  final AhuraProfile profile;
  final String? avatarPath;
  final VoidCallback onEdit;
  final VoidCallback onAvatar;
  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarPath != null && File(avatarPath!).existsSync();
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF182F49), Color(0xFF245B68), Color(0xFF318C83)]),
      borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: _deep.withOpacity(.18), blurRadius: 24, offset: const Offset(0, 10))],
    ), child: Row(children: [
      GestureDetector(onTap: onAvatar, child: Stack(alignment: Alignment.bottomRight, children: [
        Container(width: 74, height: 74, padding: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(.7), width: 1.5)),
          child: ClipOval(child: hasAvatar ? Image.file(File(avatarPath!), fit: BoxFit.cover) : Container(color: Colors.white.withOpacity(.14), child: const Icon(Icons.person_rounded, color: Colors.white, size: 39)))),
        Container(width: 25, height: 25, decoration: BoxDecoration(color: const Color(0xFFD7B77A), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.camera_alt_rounded, size: 12, color: Color(0xFF263D59))),
      ])),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('پرونده شخصی', style: TextStyle(fontSize: 9, color: Color(0xFFC8E1DE), fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        Text(profile.value('fullName').isEmpty ? 'نام و نام خانوادگی' : profile.value('fullName'), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w900, color: Colors.white)),
        const SizedBox(height: 5),
        Text(hasAvatar ? 'ویرایش مشخصات شخصی' : 'افزودن عکس برای فعال‌سازی پرونده', style: const TextStyle(fontSize: 9, color: Color(0xFFDCEEEA))),
        const SizedBox(height: 6),
        InkWell(onTap: onEdit, child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.edit_rounded, size: 12, color: Color(0xFFE7D2A8)), SizedBox(width: 4), Text('ویرایش مشخصات', style: TextStyle(fontSize: 9, color: Color(0xFFE7D2A8), fontWeight: FontWeight.w800))])),
      ])),
      const SizedBox(width: 8),
      SizedBox(width: 66, height: 66, child: Stack(alignment: Alignment.center, children: [
        CustomPaint(painter: _CompletionRingPainter(progress: profile.completionPercentWithAvatar(hasAvatar: hasAvatar) / 100)),
        Column(mainAxisSize: MainAxisSize.min, children: [Text('${profile.completionPercentWithAvatar(hasAvatar: hasAvatar)}٪', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white)), const Text('تکمیل', style: TextStyle(fontSize: 8, color: Color(0xFFDCEEEA)))]),
      ])),
    ]));
  }
}

// A static painter keeps the offstage profile tab animation-free for tests and navigation.
class _CompletionRingPainter extends CustomPainter {
  const _CompletionRingPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 6) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final track = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    final value = progress.clamp(0.0, 1.0).toDouble();
    final arc = Paint()
      ..color = const Color(0xFFE6C98E)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, track);
    if (value > 0) canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, arc);
  }

  @override
  bool shouldRepaint(covariant _CompletionRingPainter oldDelegate) => oldDelegate.progress != progress;
}

class _ProfileSectionCard extends StatelessWidget {
  const _ProfileSectionCard({required this.data});
  final _ProfileCardData data;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(21),
    child: InkWell(
      onTap: data.locked ? () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ابتدا اطلاعات شخصی و عکس پروفایل را تکمیل کن.'))) : data.onTap,
      borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(21), border: Border.all(color: _line.withOpacity(.9)), boxShadow: [BoxShadow(color: _ink.withOpacity(.025), blurRadius: 12, offset: const Offset(0, 5))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: data.color, borderRadius: BorderRadius.circular(14)), child: Icon(data.icon, color: data.iconColor, size: 22)),
            const Spacer(),
            Icon(data.locked ? Icons.lock_rounded : Icons.arrow_outward_rounded, size: 15, color: data.locked ? const Color(0xFFB38A52) : _muted.withOpacity(.75)),
          ]),
          const Spacer(),
          Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: _ink)),
          const SizedBox(height: 4),
          Text(data.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, height: 1.5, color: _muted)),
        ]),
      ),
    ),
  );
}

class _PdfExportCard extends StatelessWidget {
  const _PdfExportCard({required this.loading, required this.enabled, required this.onTap});
  final bool loading;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: loading || !enabled ? null : onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: enabled ? const [Color(0xFF263D59), Color(0xFF3944BC)] : const [Color(0xFF87929C), Color(0xFF687580)]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: const Color(0xFF3944BC).withOpacity(.16), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.15), borderRadius: BorderRadius.circular(16)),
            child: loading ? const Padding(padding: EdgeInsets.all(13), child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 25),
          ),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(enabled ? 'ساخت پرونده جامع PDF' : 'تکمیل پرونده برای دریافت PDF', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white)),
            SizedBox(height: 4),
            Text(enabled ? 'خلاصه اطلاعات و نتایج ارزیابی‌های مجاز' : 'پس از تکمیل همه بخش‌ها فعال می‌شود', style: TextStyle(fontSize: 9, color: Color(0xFFE3E7FF))),
          ])),
          const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 19),
        ]),
      ),
    ),
  );
}

class ProfileSectionEditorPage extends StatefulWidget {
  const ProfileSectionEditorPage({super.key, required this.section, required this.profile, required this.repository});
  final ProfileSectionDefinition section;
  final AhuraProfile profile;
  final ProfileRepository repository;
  @override
  State<ProfileSectionEditorPage> createState() => _ProfileSectionEditorPageState();
}

class _ProfileSectionEditorPageState extends State<ProfileSectionEditorPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, String> _values = {};
  bool _saving = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    appBar: AppBar(title: Text(widget.section.title)),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: [
          Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(18)), child: Text(widget.section.description, style: const TextStyle(fontSize: 11, height: 1.8, color: _deep))),
          const SizedBox(height: 17),
          for (final field in widget.section.fields) ...[
            Text(field.label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 7),
            TextFormField(
              initialValue: widget.profile.value(field.key),
              minLines: field.multiline ? 3 : 1,
              maxLines: field.multiline ? 5 : 1,
              maxLength: 3000,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: field.hint,
                hintStyle: const TextStyle(fontSize: 10, color: _muted),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _line)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _line)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _teal, width: 1.4)),
              ),
              validator: (value) {
                if (widget.section.id == 'personal' && field.key != 'gender' && (value == null || value.trim().isEmpty)) return 'تکمیل این مورد ضروری است.';
                return null;
              },
              onSaved: (value) => _values[field.key] = value ?? '',
            ),
            const SizedBox(height: 13),
          ],
          if (widget.section.id == 'personal') ...[
            const Text('تصویر پروفایل', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: _chooseEditorAvatar, icon: const Icon(Icons.add_a_photo_outlined), label: const Text('انتخاب یا تغییر عکس پروفایل')),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 5),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save_rounded, size: 18),
            label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره اطلاعات'),
            style: FilledButton.styleFrom(backgroundColor: _deep, minimumSize: const Size.fromHeight(49), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          ),
        ],
      ),
    ),
  );

  Future<void> _chooseEditorAvatar() async {
    final source = await showModalBottomSheet<ImageSource>(context: context, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('گالری'), onTap: () => Navigator.pop(context, ImageSource.gallery)),
      ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('دوربین'), onTap: () => Navigator.pop(context, ImageSource.camera)),
    ])));
    if (source == null) return;
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 88, maxWidth: 1200, maxHeight: 1200);
    if (picked == null) return;
    final directory = await getApplicationDocumentsDirectory();
    final target = File(directory.path + '/ahura-profile-avatar.jpg');
    await File(picked.path).copy(target.path);
    await widget.repository.saveAvatarPath(target.path);
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;
    _formKey.currentState?.save();
    setState(() => _saving = true);
    try {
      await widget.repository.saveFields(_values);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ذخیره اطلاعات انجام نشد. دوباره تلاش کن.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class ProfileMoodJournalPage extends StatefulWidget {
  const ProfileMoodJournalPage({super.key, required this.repository});
  final ProfileRepository repository;
  @override
  State<ProfileMoodJournalPage> createState() => _ProfileMoodJournalPageState();
}

class _ProfileMoodJournalPageState extends State<ProfileMoodJournalPage> {
  late Future<AhuraProfile> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.load();
  }

  Future<void> _addEntry() async {
    const moods = ['خیلی خوب', 'خوب', 'معمولی', 'گرفته', 'سخت'];
    var selected = moods[2];
    final noteController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('ثبت حال امروز'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              value: selected,
              decoration: const InputDecoration(labelText: 'حالت چطور است؟'),
              items: moods.map((mood) => DropdownMenuItem(value: mood, child: Text(mood))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => selected = value); },
            ),
            const SizedBox(height: 10),
            TextField(controller: noteController, maxLength: 1000, maxLines: 3, decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)', hintText: 'اگر دوست داری کمی بیشتر توضیح بده...')),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('انصراف')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('ثبت')),
          ],
        ),
      ),
    );
    if (result == true) {
      try {
        await widget.repository.addMood(mood: selected, note: noteController.text);
        if (mounted) setState(() => _future = widget.repository.load());
      } catch (_) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ثبت حال امروز انجام نشد.')));
      }
    }
    noteController.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    appBar: AppBar(title: const Text('حال و احوال من')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _addEntry,
      backgroundColor: _deep,
      icon: const Icon(Icons.add_rounded, color: Colors.white),
      label: const Text('ثبت حال امروز', style: TextStyle(color: Colors.white)),
    ),
    body: FutureBuilder<AhuraProfile>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('بارگذاری ثبت‌ها انجام نشد.'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: _teal));
        final entries = snapshot.data!.moodEntries;
        if (entries.isEmpty) return const Center(child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.favorite_border_rounded, size: 44, color: _teal),
            SizedBox(height: 12),
            Text('هنوز چیزی ثبت نکرده‌ای', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: _ink)),
            SizedBox(height: 6),
            Text('می‌توانی هر زمان خواستی حال و احساس خودت را ثبت کنی.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: _muted, height: 1.8)),
          ]),
        ));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(17, 15, 17, 90),
          itemCount: entries.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 9),
          itemBuilder: (context, index) {
            if (index == 0) return _MoodTrendCard(entries: entries);
            final entry = entries[index - 1];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: _line)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 39, height: 39, decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(13)), child: Icon(_moodIcon(entry.mood), color: _deep)),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(entry.mood, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _ink)),
                  const SizedBox(height: 3),
                  Text(_dateLabel(entry.createdAt), style: const TextStyle(fontSize: 9, color: _muted)),
                  if (entry.note.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(entry.note, style: const TextStyle(fontSize: 10, height: 1.7, color: _ink)),
                  ],
                ])),
              ]),
            );
          },
        );
      },
    ),
  );

  IconData _moodIcon(String mood) {
    switch (mood) {
      case 'خیلی خوب': return Icons.sentiment_very_satisfied_rounded;
      case 'خوب': return Icons.sentiment_satisfied_rounded;
      case 'گرفته': return Icons.sentiment_dissatisfied_rounded;
      case 'سخت': return Icons.sentiment_very_dissatisfied_rounded;
      default: return Icons.sentiment_neutral_rounded;
    }
  }
}

class _MoodTrendCard extends StatelessWidget {
  const _MoodTrendCard({required this.entries});
  final List<ProfileMoodEntry> entries;

  int _score(String mood) {
    switch (mood) {
      case 'خیلی خوب': return 5;
      case 'خوب': return 4;
      case 'معمولی': return 3;
      case 'گرفته': return 2;
      case 'سخت': return 1;
      default: return 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordered = entries.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final recent = ordered.length > 14
        ? ordered.sublist(ordered.length - 14)
        : ordered;
    final spots = <FlSpot>[
      for (var index = 0; index < recent.length; index++)
        FlSpot(index.toDouble(), _score(recent[index].mood).toDouble()),
    ];
    final firstAverage = recent.take((recent.length / 2).ceil())
        .fold<double>(0, (sum, entry) => sum + _score(entry.mood)) /
        (recent.length / 2).ceil();
    final lastCount = recent.length - (recent.length / 2).ceil();
    final lastAverage = lastCount == 0 ? firstAverage :
        recent.skip((recent.length / 2).ceil())
            .fold<double>(0, (sum, entry) => sum + _score(entry.mood)) / lastCount;
    final trend = recent.length < 2
        ? 'برای مقایسه روند، به ثبت‌های بیشتری نیاز است.'
        : lastAverage > firstAverage
            ? 'در ثبت‌های اخیر، حال ثبت‌شده کمی بهتر بوده است.'
        : lastAverage < firstAverage
            ? 'در ثبت‌های اخیر، حال ثبت‌شده کمی دشوارتر بوده است.'
            : 'در این بازه، تغییر مشخصی در ثبت‌ها دیده نمی‌شود.';
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.insights_rounded, color: _deep, size: 19),
            SizedBox(width: 8),
            Expanded(child: Text('روند حال روزانه', style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w900, color: _ink,
            ))),
            Text('${recent.length} ثبت اخیر', style: const TextStyle(fontSize: 9, color: _muted)),
          ]),
          const SizedBox(height: 7),
          Text(trend, style: const TextStyle(
            fontSize: 10, height: 1.7, color: _muted,
          )),
          const SizedBox(height: 12),
          SizedBox(
            height: 142,
            child: LineChart(
              LineChartData(
                minY: 1,
                maxY: 5,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: _line, strokeWidth: 1,
                  ),
                ),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: _teal,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: _teal.withOpacity(.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('سخت', style: TextStyle(fontSize: 9, color: _muted)),
              Text('معمولی', style: TextStyle(fontSize: 9, color: _muted)),
              Text('خیلی خوب', style: TextStyle(fontSize: 9, color: _muted)),
            ],
          ),
          const SizedBox(height: 7),
          const Text(
            'این نمودار فقط الگوی ثبت‌های شخصی تو را نشان می‌دهد و ابزار تشخیص یا سنجش بالینی نیست.',
            style: TextStyle(fontSize: 9, height: 1.7, color: _muted),
          ),
        ],
      ),
    );
  }
}

class ProfileAssessmentHistoryPage extends StatefulWidget {
  const ProfileAssessmentHistoryPage({super.key, required this.store});
  final AssessmentSessionStore store;
  @override
  State<ProfileAssessmentHistoryPage> createState() => _ProfileAssessmentHistoryPageState();
}

class _ProfileAssessmentHistoryPageState extends State<ProfileAssessmentHistoryPage> {
  late Future<List<AssessmentSession>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.store.loadAll();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    appBar: AppBar(title: const Text('آزمون‌ها و ارزیابی‌ها')),
    body: FutureBuilder<List<AssessmentSession>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('بارگذاری سوابق انجام نشد.'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: _teal));
        final sessions = snapshot.data!;
        if (sessions.isEmpty) return const Center(child: Text('هنوز سابقه ارزیابی در پرونده ثبت نشده است.', style: TextStyle(color: _muted, fontSize: 11)));
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: sessions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 9),
          itemBuilder: (context, index) {
            final session = sessions[index];
            final score = _score(session);
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: _line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.assignment_turned_in_outlined, color: _deep, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_assessmentTitle(session.assessmentId), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _ink))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: session.isCompleted ? _mint : const Color(0xFFFFF1DF), borderRadius: BorderRadius.circular(20)),
                    child: Text(session.isCompleted ? 'تکمیل‌شده' : 'ناتمام', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: session.isCompleted ? _deep : const Color(0xFF956A2D))),
                  ),
                ]),
                const SizedBox(height: 8),
                Text('آخرین تغییر: ${_dateLabel(session.updatedAt)}', style: const TextStyle(fontSize: 9, color: _muted)),
                if (score != null) ...[
                  const SizedBox(height: 5),
                  Text('نمره ثبت‌شده: $score', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _deep)),
                ],
                const SizedBox(height: 5),
                Text('تعداد پاسخ‌های ثبت‌شده: ${session.answers.where((answer) => answer != null).length} از ${session.answers.length}', style: const TextStyle(fontSize: 9, color: _muted)),
              ]),
            );
          },
        );
      },
    ),
  );

  String? _score(AssessmentSession session) {
    if (!session.isCompleted || session.answers.any((answer) => answer == null)) return null;
    final answers = session.answers.cast<int>();
    for (final bank in ahuraExploratoryAssessments) {
      if (bank.id == session.assessmentId) return '${bank.scoreForResponses(answers)} از ${bank.maximumScore} (توصیفی)';
    }
    final expectedLength = session.assessmentId == 'gad7'
        ? 7
        : session.assessmentId == 'phq9'
            ? 9
            : 0;
    if (expectedLength > 0 &&
        answers.length == expectedLength &&
        answers.every((value) => value >= 0 && value <= 3)) {
      return '${answers.fold<int>(0, (sum, value) => sum + value)} از ${expectedLength * 3}';
    }
    return null;
  }

  String _assessmentTitle(String id) {
    if (id == 'gad7') return 'ارزیابی اضطراب (GAD-7)';
    if (id == 'phq9') return 'ارزیابی خلق (PHQ-9)';
    for (final bank in ahuraExploratoryAssessments) {
      if (bank.id == id) return bank.title;
    }
    for (final category in completeAssessmentCatalog) {
      for (final item in category.assessments) {
        if (item.id == id) return item.title;
      }
    }
    return 'ارزیابی ثبت‌شده';
  }
}

class ProfilePrivacyPage extends StatelessWidget {
  const ProfilePrivacyPage({super.key, required this.repository});
  final ProfileRepository repository;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    appBar: AppBar(title: const Text('حریم خصوصی و مدیریت اطلاعات')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(18)),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.lock_rounded, color: _deep),
          SizedBox(width: 10),
          Expanded(child: Text('در نسخه فعلی، همگام‌سازی ابری یا دسترسی روان‌شناس فعال نیست. کنترل و حذف اطلاعات پرونده از همین بخش در اختیار توست.', style: TextStyle(fontSize: 10, height: 1.8, color: _deep))),
        ]),
      ),
      const SizedBox(height: 17),
      const Text('کنترل اطلاعات در اختیار توست.', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: _ink)),
      const SizedBox(height: 7),
      const Text('حذف پرونده شخصی، اطلاعات خوداظهاری و ثبت‌های روزانه را پاک می‌کند؛ سوابق آزمون‌ها جداگانه در بخش آزمون‌ها قابل مدیریت هستند.', style: TextStyle(fontSize: 10, height: 1.8, color: _muted)),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () => _confirmDelete(context),
        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
        label: const Text('حذف اطلاعات پرونده شخصی', style: TextStyle(color: Colors.redAccent)),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), side: const BorderSide(color: Color(0xFFFFD7D7)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
    ]),
  );

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف پرونده شخصی؟'),
        content: const Text('تمام اطلاعات شخصی، خانوادگی، اهداف و ثبت‌های حال روزانه از این دستگاه حذف می‌شوند. سوابق آزمون‌ها حذف نمی‌شوند. این کار قابل بازگشت نیست.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('انصراف')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.redAccent), onPressed: () => Navigator.pop(dialogContext, true), child: const Text('حذف پرونده')),
        ],
      ),
    );
    if (confirmed != true) return;
    await repository.deleteProfile();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اطلاعات پرونده شخصی حذف شد.')));
      Navigator.of(context).pop();
    }
  }
}

String _dateLabel(DateTime date) =>
    '${date.toLocal().year}/${date.toLocal().month.toString().padLeft(2, '0')}/${date.toLocal().day.toString().padLeft(2, '0')}';
