
import 'package:material_ui/material_ui.dart';

import 'profile.dart';
import 'sound_analysis.dart';
import 'sound_history.dart';
import 'ai_assistant.dart';
import 'announcement.dart';
import 'analytics.dart';

class DashboardPage extends StatefulWidget {
  final String email;

  const DashboardPage({
    super.key,
    required this.email,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIndex = 0;

  late final List<Widget> pages = [
    _HomeTab(
      email: widget.email,
      onNavigate: _navigate,
    ),
    SoundAnalysisPage(email: widget.email),
    SoundHistoryPage(email: widget.email),
    AnalyticsPage(email: widget.email),
    ProfilePage(email: widget.email),
  ];

  void _navigate(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: _navigate,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE9EEFF),
        elevation: 8,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.graphic_eq_outlined),
            selectedIcon: Icon(Icons.graphic_eq_rounded),
            label: 'Analysis',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final String email;
  final Function(int) onNavigate;

  const _HomeTab({
    required this.email,
    required this.onNavigate,
  });

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFE9EEFF),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.graphic_eq_rounded,
                color: Color(0xFF4263EB),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'SoundSense',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: Color(0xFF17213A),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'My profile',
            onPressed: () => onNavigate(4),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          const Text(
            'YOUR SOUND WORKSPACE',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFF8993A8),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Hello, welcome back.',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Color(0xFF101B35),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            email,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF7C879D),
            ),
          ),
          const SizedBox(height: 22),

          // Main banner
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF172A55),
                  Color(0xFF4263EB),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Discover what\nyou are hearing.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.multitrack_audio_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Upload an audio clip and let SoundSense analyse it.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => onNavigate(1),
                    icon: const Icon(Icons.upload_file_rounded, size: 18),
                    label: const Text('Analyse a sound'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2949B7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 27),

          const Text(
            'Explore features',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Color(0xFF101B35),
            ),
          ),
          const SizedBox(height: 14),

          _FeatureCard(
            title: 'AI Voice Assistant',
            subtitle: 'Convert speech and text',
            icon: Icons.record_voice_over_rounded,
            bg: const Color(0xFFFFF1E5),
            color: const Color(0xFFE58A35),
            onTap: () => _openPage(
              context,
              AIAssistantPage(email: email),
            ),
          ),

          _FeatureCard(
            title: 'Announcements',
            subtitle: 'Transcribe and summarise audio',
            icon: Icons.campaign_rounded,
            bg: const Color(0xFFF1EAFE),
            color: const Color(0xFF8658C8),
            onTap: () => _openPage(
              context,
              AnnouncementPage(email: email),
            ),
          ),

          _FeatureCard(
            title: 'Sound Analysis',
            subtitle: 'Identify sounds from audio files',
            icon: Icons.graphic_eq_rounded,
            bg: const Color(0xFFE9EEFF),
            color: const Color(0xFF4263EB),
            onTap: () => onNavigate(1),
          ),

          _FeatureCard(
            title: 'Sound History',
            subtitle: 'Review your previous analyses',
            icon: Icons.history_rounded,
            bg: const Color(0xFFE4F7F3),
            color: const Color(0xFF159B83),
            onTap: () => onNavigate(2),
          ),

          _FeatureCard(
            title: 'Analytics & Reports',
            subtitle: 'Explore activity and reports',
            icon: Icons.insights_rounded,
            bg: const Color(0xFFEAF3FF),
            color: const Color(0xFF3478C8),
            onTap: () => onNavigate(3),
          ),

          const SizedBox(height: 18),

          const Center(
            child: Text(
              'SoundSense · AI-powered sound intelligence',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFFA0A9B8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color bg;
  final Color color;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bg,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFE9EDF5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF17213A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF8791A5),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: Color(0xFF9AA4B7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
