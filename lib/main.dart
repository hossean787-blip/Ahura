// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'assessments_page.dart' as assessment;
import 'assessment_resources_page.dart' as assessment_resources;
import 'assessment_session_store.dart';
import 'profile_service.dart';
import 'profile_page.dart' as profile;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AhuraApp());
}

abstract final class AhuraColors {
  static const ink = Color(0xFF173B4B);
  static const deep = Color(0xFF174E59);
  static const teal = Color(0xFF55B7A9);
  static const mint = Color(0xFFE5F4F0);
  static const paper = Color(0xFFF7F9F8);
  static const muted = Color(0xFF82949A);
  static const line = Color(0xFFE8EEEC);
  static const peach = Color(0xFFFFE9DE);
  static const lilac = Color(0xFFEDEBFA);
}

class AhuraApp extends StatelessWidget {
  const AhuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AhuraColors.teal,
      brightness: Brightness.light,
      primary: AhuraColors.deep,
      secondary: AhuraColors.teal,
      surface: Colors.white,
    );
    return MaterialApp(
      title: 'اهورا',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: AhuraColors.paper,
        fontFamily: 'sans-serif',
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AhuraColors.ink, height: 1.45),
          headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AhuraColors.ink, height: 1.4),
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AhuraColors.ink),
          titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AhuraColors.ink),
          bodyLarge: TextStyle(fontSize: 14, color: AhuraColors.ink, height: 1.8),
          bodyMedium: TextStyle(fontSize: 12, color: AhuraColors.muted, height: 1.8),
          labelLarge: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AhuraColors.paper,
          foregroundColor: AhuraColors.ink,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int index = 0;

  static const pages = <Widget>[
    HomePage(),
    ChatPage(),
    assessment.AssessmentsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _AhuraGlobalDrawer(
        onPrivacyTap: () {
          final repository = ProfileRepository(storage: FlutterSecureKeyValueStore());
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => profile.ProfilePrivacyPage(repository: repository),
            ),
          );
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'منوی اصلی',
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  icon: const Icon(Icons.menu_rounded, color: AhuraColors.ink, size: 27),
                ),
              ),
            ),
            Expanded(child: IndexedStack(index: index, children: pages)),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: AhuraColors.ink.withOpacity(.055), blurRadius: 22, offset: const Offset(0, -5))],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: NavigationBar(
          height: 72,
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: AhuraColors.mint,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'خانه'),
            NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded), label: 'گفتگو'),
            NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome_rounded), label: 'آزمون‌ها'),
            NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'پرونده من'),
          ],
        ),
      ),
    );
  }
}

class _AhuraGlobalDrawer extends StatelessWidget {
  const _AhuraGlobalDrawer({required this.onPrivacyTap});

  final VoidCallback onPrivacyTap;

  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: Colors.white,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [AhuraColors.deep, Color(0xFF287C79)],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.spa_rounded, color: Colors.white, size: 31),
                SizedBox(height: 12),
                Text('فضای شخصی اهورا', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                SizedBox(height: 4),
                Text('دسترسی یکپارچه به تنظیمات و حریم خصوصی', style: TextStyle(color: Color(0xFFDCEEEA), fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.shield_outlined, color: AhuraColors.deep),
            title: const Text('حریم خصوصی و مدیریت اطلاعات', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AhuraColors.ink)),
            subtitle: const Text('مدیریت و پاک‌سازی اطلاعات پرونده', style: TextStyle(fontSize: 10, color: AhuraColors.muted)),
            onTap: () {
              Navigator.of(context).pop();
              onPrivacyTap();
            },
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_rounded, color: AhuraColors.deep),
            title: const Text(
              'منابع علمی و وضعیت مجوزها',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AhuraColors.ink),
            ),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const assessment_resources.AssessmentResourcesPage(),
                ),
              );
            },
          ),
          const Divider(color: AhuraColors.line, indent: 16, endIndent: 16),
        ],
      ),
    ),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int? mood;

  final moods = const [
    ('خیلی خوبم', '😊', Color(0xFFE4F4ED)),
    ('خوبم', '🙂', Color(0xFFEAF3F8)),
    ('معمولی', '😐', Color(0xFFF4F0E7)),
    ('گرفته‌ام', '😔', Color(0xFFFCECE5)),
    ('سخت می‌گذره', '🥺', Color(0xFFF0EAF8)),
  ];

  Future<void> _selectMood(int index) async {
    setState(() => mood = index);
    const savedMoodLabels = ['خیلی خوب', 'خوب', 'معمولی', 'گرفته', 'سخت'];
    try {
      await ProfileRepository(storage: FlutterSecureKeyValueStore())
          .addMood(mood: savedMoodLabels[index]);
    } catch (_) {
      if (mounted) _notice(context, 'ثبت حال امروز در پرونده انجام نشد.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 26),
      children: [
        Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AhuraColors.deep, AhuraColors.teal]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(padding: const EdgeInsets.all(4), child: Image.asset('ahura_sticker_thin_outline_transparent.png', fit: BoxFit.contain)),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('اهورا', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AhuraColors.ink, letterSpacing: -.4)),
                  Text('فضایی برای حالِ بهتر تو', style: TextStyle(fontSize: 10, color: AhuraColors.muted)),
                ],
              ),
            ),
            _RoundIconButton(icon: Icons.notifications_none_rounded, onTap: () => _notice(context, 'اعلان‌ها به‌زودی در دسترس خواهند بود.')),
            const SizedBox(width: 8),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: AhuraColors.peach, borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.face_3_rounded, color: Color(0xFFB9785C), size: 24),
            ),
          ],
        ),
        const SizedBox(height: 27),
        const Text('سلام، خوش اومدی 🌱', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AhuraColors.ink)),
        const SizedBox(height: 4),
        const Text('اینجا لازم نیست نقش بازی کنی؛ خودت باش.', style: TextStyle(fontSize: 12, color: AhuraColors.muted)),
        const SizedBox(height: 19),
        _HeroCard(onTap: () => _notice(context, 'اتصال گفت‌وگوی هوشمند در مرحله توسعه است.')),
        const SizedBox(height: 25),
        const Row(
          children: [
            Expanded(child: Text('امروز چه حالی داری؟', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AhuraColors.ink))),
            Text('فقط برای خودته', style: TextStyle(fontSize: 10, color: AhuraColors.muted)),
          ],
        ),
        const SizedBox(height: 13),
        SizedBox(
          height: 91,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: moods.length,
            separatorBuilder: (_, __) => const SizedBox(width: 9),
            itemBuilder: (context, i) {
              final item = moods[i];
              final selected = mood == i;
              return GestureDetector(
                onTap: () => _selectMood(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 76,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                  decoration: BoxDecoration(
                    color: selected ? AhuraColors.mint : Colors.white,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: selected ? AhuraColors.teal : AhuraColors.line, width: selected ? 1.5 : 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item.$2, style: const TextStyle(fontSize: 25)),
                      const SizedBox(height: 6),
                      Text(item.$1, maxLines: 1, style: TextStyle(fontSize: 9, fontWeight: selected ? FontWeight.w800 : FontWeight.w500, color: AhuraColors.ink)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (mood != null) ...[
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(color: AhuraColors.mint, borderRadius: BorderRadius.circular(13)),
            child: const Text('ممنون که حالت رو با اهورا به اشتراک گذاشتی 💚', style: TextStyle(fontSize: 11, color: AhuraColors.deep)),
          ),
        ],
        const SizedBox(height: 25),
        const _SectionHeading(title: 'از کجا شروع کنیم؟', subtitle: 'هر قدم کوچیک، ارزشمنده'),
        const SizedBox(height: 13),
        _ActionCard(
          icon: Icons.forum_rounded,
          iconColor: AhuraColors.deep,
          iconBg: AhuraColors.mint,
          title: 'حرف بزن، شنیده شو',
          subtitle: 'هر چیزی که توی ذهنته، از همین‌جا شروع کن',
          tag: 'گفت‌وگوی هوشمند',
          onTap: () => _notice(context, 'گفت‌وگوی هوشمند در حال آماده‌سازی است.'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _MiniActionCard(
                icon: Icons.psychology_alt_rounded,
                color: AhuraColors.lilac,
                title: 'خودشناسی',
                subtitle: 'آزمون‌های علمی',
                onTap: () => _notice(context, 'بخش آزمون‌ها در حال آماده‌سازی است.'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniActionCard(
                icon: Icons.spa_rounded,
                color: AhuraColors.peach,
                title: 'حالِ بهتر',
                subtitle: 'تمرین‌های روزانه',
                onTap: () => _notice(context, 'تمرین‌های روزانه به‌زودی اضافه می‌شوند.'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFF0F4F3), borderRadius: BorderRadius.circular(20)),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, color: AhuraColors.deep, size: 19),
              SizedBox(width: 10),
              Expanded(child: Text('حریم خصوصی تو مهمه. گفت‌وگوها و اطلاعات روان‌شناختی باید با حفاظت جدی و کنترل کامل در اختیار خودت باشند.', style: TextStyle(fontSize: 10, color: AhuraColors.muted, height: 1.8))),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(27),
        child: Ink(
          height: 212,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF174D59), Color(0xFF277F7B), Color(0xFF56AFA0)],
            ),
            borderRadius: BorderRadius.circular(27),
            boxShadow: [BoxShadow(color: AhuraColors.deep.withOpacity(.18), blurRadius: 22, offset: const Offset(0, 10))],
          ),
          child: Stack(
            children: [
              Positioned(left: -30, top: -50, child: _GlowCircle(size: 170, color: Colors.white.withOpacity(.07))),
              Positioned(left: 58, bottom: -78, child: _GlowCircle(size: 180, color: Colors.white.withOpacity(.06))),
              Positioned(left: 18, top: 19, child: Icon(Icons.auto_awesome, size: 18, color: Colors.white.withOpacity(.55))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(30)),
                      child: const Text('یک مکث برای خودت', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                    const Spacer(),
                    const Text('گاهی فقط کافیه\nاز خودت شروع کنی.', style: TextStyle(fontSize: 23, height: 1.55, fontWeight: FontWeight.w900, color: Colors.white)),
                    const SizedBox(height: 5),
                    const Text('اینجا می‌تونی بدون ترس از قضاوت، حرف بزنی.', style: TextStyle(fontSize: 10, color: Color(0xFFE1F2ED))),
                    const SizedBox(height: 13),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('شروع گفت‌وگو', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AhuraColors.deep)),
                          SizedBox(width: 7),
                          Icon(Icons.arrow_back_rounded, size: 15, color: AhuraColors.deep),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AhuraColors.ink))),
      Text(subtitle, style: const TextStyle(fontSize: 10, color: AhuraColors.muted)),
    ],
  );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.iconColor, required this.iconBg, required this.title, required this.subtitle, required this.tag, required this.onTap});
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(21),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(children: [
          Container(width: 49, height: 49, decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: iconColor, size: 24)),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AhuraColors.ink)),
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: AhuraColors.muted)),
            const SizedBox(height: 6),
            Text(tag, style: const TextStyle(fontSize: 9, color: AhuraColors.teal, fontWeight: FontWeight.w700)),
          ])),
          const Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: AhuraColors.muted),
        ]),
      ),
    ),
  );
}

class _MiniActionCard extends StatelessWidget {
  const _MiniActionCard({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 39, height: 39, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)), child: Icon(icon, size: 21, color: AhuraColors.ink)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AhuraColors.ink)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(fontSize: 9, color: AhuraColors.muted)),
        ]),
      ),
    ),
  );
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AhuraColors.line)),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: SizedBox(width: 42, height: 42, child: Icon(icon, color: AhuraColors.ink, size: 21))),
  );
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();
  final suggestions = const ['این روزها مضطربم', 'می‌خوام خودم رو بهتر بشناسم', 'در رابطه‌ام چالش دارم'];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 17, 20, 14),
        child: Row(children: [
          Container(width: 43, height: 43, decoration: BoxDecoration(gradient: const LinearGradient(colors: [AhuraColors.deep, AhuraColors.teal]), borderRadius: BorderRadius.circular(15)), child: Padding(padding: const EdgeInsets.all(3), child: Image.asset('ahura_sticker_thin_outline_transparent.png', fit: BoxFit.contain))),
          const SizedBox(width: 11),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('گفت‌وگو با اهورا', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AhuraColors.ink)),
            Text('همراهی بدون قضاوت', style: TextStyle(fontSize: 10, color: AhuraColors.muted)),
          ])),
          const Icon(Icons.more_horiz_rounded, color: AhuraColors.muted),
        ]),
      ),
      const Divider(height: 1, color: AhuraColors.line),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          children: [
            Center(
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: AhuraColors.mint, borderRadius: BorderRadius.circular(20)), child: const Text('فضای امن گفت‌وگو', style: TextStyle(fontSize: 10, color: AhuraColors.deep, fontWeight: FontWeight.w700))),
            ),
            const SizedBox(height: 28),
            Center(child: Container(width: 82, height: 82, decoration: BoxDecoration(gradient: const LinearGradient(colors: [AhuraColors.deep, AhuraColors.teal]), borderRadius: BorderRadius.circular(29)), child: const Icon(Icons.spa_rounded, size: 42, color: Colors.white))),
            const SizedBox(height: 20),
            const Center(child: Text('من اینجام تا بشنوم', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AhuraColors.ink))),
            const SizedBox(height: 8),
            const Text('می‌تونی از هر چیزی شروع کنی؛ از اتفاقی که امروز افتاده تا فکری که مدت‌هاست همراهته.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, height: 1.9, color: AhuraColors.muted)),
            const SizedBox(height: 27),
            const Text('اگر شروع کردن سخته، یکی از این‌ها رو انتخاب کن:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AhuraColors.ink)),
            const SizedBox(height: 12),
            ...suggestions.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: InkWell(
                onTap: () => setState(() => controller.text = s),
                borderRadius: BorderRadius.circular(15),
                child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13), decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AhuraColors.line), borderRadius: BorderRadius.circular(15)), child: Row(children: [Expanded(child: Text(s, style: const TextStyle(fontSize: 11, color: AhuraColors.ink))), const Icon(Icons.arrow_back_rounded, size: 15, color: AhuraColors.teal)])),
              ),
            )),
            const SizedBox(height: 10),
            const Text('اهورا جایگزین روان‌شناس یا خدمات اورژانسی نیست.', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: AhuraColors.muted)),
          ],
        ),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AhuraColors.line))),
        child: Row(children: [
          Expanded(child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: 'هر چیزی دوست داری بنویس...',
              hintStyle: const TextStyle(fontSize: 11, color: AhuraColors.muted),
              filled: true,
              fillColor: AhuraColors.paper,
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          )),
          const SizedBox(width: 9),
          Material(
            color: AhuraColors.deep,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(onTap: () => _notice(context, 'برای ارسال پیام، اتصال امن سرویس گفت‌وگوی اهورا باید تکمیل شود.'), borderRadius: BorderRadius.circular(16), child: const SizedBox(width: 47, height: 47, child: Icon(Icons.arrow_upward_rounded, color: Colors.white))),
          ),
        ]),
      ),
    ],
  );
}

class AssessmentsPage extends StatelessWidget {
  const AssessmentsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
    children: [
      const Text('خودشناسی، قدم‌به‌قدم', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AhuraColors.ink)),
      const SizedBox(height: 5),
      const Text('آزمون‌هایی برای شناخت بهتر احساسات و الگوهای رفتاری', style: TextStyle(fontSize: 11, color: AhuraColors.muted)),
      const SizedBox(height: 22),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE6F4F0), Color(0xFFF1F6F4)]), borderRadius: BorderRadius.circular(22)), child: const Row(children: [
        Icon(Icons.lightbulb_outline_rounded, color: AhuraColors.deep, size: 27),
        SizedBox(width: 12),
        Expanded(child: Text('هیچ آزمونی تمامِ تو نیست؛ نتیجه‌ها فقط سرنخی برای شناخت بیشترند.', style: TextStyle(fontSize: 11, height: 1.8, color: AhuraColors.deep, fontWeight: FontWeight.w600))),
      ])),
      const SizedBox(height: 24),
      const Text('دسته‌بندی‌ها', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AhuraColors.ink)),
      const SizedBox(height: 13),
      _AssessmentTile(icon: Icons.mood_rounded, color: AhuraColors.peach, title: 'خلق و احساسات', subtitle: 'شناخت حال روحی و تغییرات خلق', onTap: () => _notice(context, 'آزمون‌های معتبر این دسته پس از بررسی علمی اضافه می‌شوند.')),
      _AssessmentTile(icon: Icons.psychology_alt_rounded, color: AhuraColors.lilac, title: 'شخصیت و خودشناسی', subtitle: 'شناخت ویژگی‌ها و الگوهای فردی', onTap: () => _notice(context, 'آزمون‌های معتبر این دسته پس از بررسی علمی اضافه می‌شوند.')),
      _AssessmentTile(icon: Icons.favorite_border_rounded, color: AhuraColors.mint, title: 'روابط و خانواده', subtitle: 'شناخت الگوهای ارتباطی و عاطفی', onTap: () => _notice(context, 'آزمون‌های معتبر این دسته پس از بررسی علمی اضافه می‌شوند.')),
      _AssessmentTile(icon: Icons.spa_outlined, color: const Color(0xFFEAF0F8), title: 'اضطراب و استرس', subtitle: 'ارزیابی اولیه فشار روانی و نگرانی', onTap: () => _notice(context, 'آزمون‌های معتبر این دسته پس از بررسی علمی اضافه می‌شوند.')),
    ],
  );
}

class _AssessmentTile extends StatelessWidget {
  const _AssessmentTile({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(color: Colors.white, borderRadius: BorderRadius.circular(19), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(19), child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
      Container(width: 47, height: 47, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: AhuraColors.ink)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AhuraColors.ink)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(fontSize: 10, color: AhuraColors.muted))])),
      const Icon(Icons.arrow_back_ios_new_rounded, size: 13, color: AhuraColors.muted),
    ])))),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => const profile.ProfileDashboardPage();
}

void _notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 11, height: 1.6)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AhuraColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.fromLTRB(15, 0, 15, 12),
      duration: const Duration(seconds: 3),
    ));
}
