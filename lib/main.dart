// Flutter's current stable SDK deprecates the Material library import during its transition.
// Keep the app on the stable Material API until the replacement package is production-ready.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AhuraApp());
}

class AhuraApp extends StatelessWidget {
  const AhuraApp({super.key});

  static const Color navy = Color(0xFF173B52);
  static const Color teal = Color(0xFF39AFA5);
  static const Color canvas = Color(0xFFF4F8FA);

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.light,
      primary: navy,
      secondary: teal,
      surface: Colors.white,
    );
    return MaterialApp(
      title: 'اهورا',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: canvas,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: navy,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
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
  int index = 0;

  static const pages = <Widget>[
    HomePage(),
    ChatPage(),
    AssessmentsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDDF3F0),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'گفتگو'),
          NavigationDestination(icon: Icon(Icons.psychology_alt_outlined), selectedIcon: Icon(Icons.psychology_alt), label: 'آزمون‌ها'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'پرونده من'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE0F3F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.spa_rounded, color: AhuraApp.teal, size: 28),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('اهورا', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AhuraApp.navy)),
                Text('شناخت، آگاهی، رشد', style: TextStyle(fontSize: 12, color: Color(0xFF71838D))),
              ],
            ),
            const Spacer(),
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, color: AhuraApp.navy)),
          ],
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF1C5268), Color(0xFF237F83)],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('اینجا می‌توانی\nخودت را بهتر بشناسی', style: TextStyle(color: Colors.white, fontSize: 23, height: 1.5, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Text('قدم‌به‌قدم، بدون قضاوت و با تکیه بر دانش روان‌شناسی.', style: TextStyle(color: Color(0xFFE2F2F1), height: 1.8)),
              SizedBox(height: 16),
              Row(children: [
                Icon(Icons.favorite_rounded, color: Color(0xFFFFD6C9), size: 18),
                SizedBox(width: 7),
                Text('فضایی امن برای گفت‌وگو و رشد', style: TextStyle(color: Colors.white, fontSize: 12)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text('از کجا شروع کنیم؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AhuraApp.navy)),
        const SizedBox(height: 12),
        const _FeatureTile(icon: Icons.chat_rounded, color: Color(0xFFE2F3F1), title: 'گفت‌وگو با اهورا', subtitle: 'درباره چیزی که ذهنت را مشغول کرده صحبت کن'),
        const SizedBox(height: 10),
        const _FeatureTile(icon: Icons.assignment_outlined, color: Color(0xFFFFF0E7), title: 'آزمون‌های روان‌شناختی', subtitle: 'با ابزارهای ارزیابی معتبر، شناخت دقیق‌تری پیدا کن'),
        const SizedBox(height: 10),
        const _FeatureTile(icon: Icons.insights_rounded, color: Color(0xFFECEBFA), title: 'مسیر رشد فردی', subtitle: 'تمرین‌ها و پیشنهادهایی متناسب با نیازهایت'),
        const SizedBox(height: 20),
        const Text('یادآوری مهم', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AhuraApp.navy)),
        const SizedBox(height: 6),
        const Text('اهورا ابزار همراهی و آگاهی‌بخشی است و جایگزین تشخیص یا درمان توسط متخصص سلامت روان نیست.', style: TextStyle(color: Color(0xFF71838D), height: 1.8, fontSize: 12)),
      ],
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.color, required this.title, required this.subtitle});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: AhuraApp.navy)),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AhuraApp.navy)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF71838D), height: 1.6)),
          ])),
          const Icon(Icons.chevron_left_rounded, color: Color(0xFF9AABB3)),
        ]),
      ),
    );
  }
}

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});
  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
    icon: Icons.forum_outlined,
    title: 'گفت‌وگو با اهورا',
    description: 'فضای گفت‌وگوی خصوصی و تحلیل هوشمند در این بخش پیاده‌سازی خواهد شد. برای فعال‌سازی آن، اتصال امن به سرویس هوش مصنوعی و زیرساخت حفاظت از داده‌های حساس لازم است.',
  );
}

class AssessmentsPage extends StatelessWidget {
  const AssessmentsPage({super.key});
  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
    icon: Icons.fact_check_outlined,
    title: 'آزمون‌های روان‌شناختی',
    description: 'آزمون‌ها پس از انتخاب ابزارهای معتبر، بررسی حقوق استفاده و طراحی شیوه نمره‌گذاری علمی به این بخش اضافه می‌شوند.',
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
    icon: Icons.person_outline_rounded,
    title: 'پرونده روان‌شناختی من',
    description: 'پرونده شخصی، سوابق گفت‌وگو و کنترل‌های حریم خصوصی پس از آماده‌سازی ثبت‌نام امن و ذخیره‌سازی رمزنگاری‌شده فعال می‌شوند.',
  );
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.icon, required this.title, required this.description});
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 82, height: 82, decoration: BoxDecoration(color: const Color(0xFFDDF3F0), borderRadius: BorderRadius.circular(26)), child: Icon(icon, size: 38, color: AhuraApp.navy)),
          const SizedBox(height: 20),
          Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: AhuraApp.navy)),
          const SizedBox(height: 12),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF71838D), height: 1.9)),
        ]),
      ),
    );
  }
}
