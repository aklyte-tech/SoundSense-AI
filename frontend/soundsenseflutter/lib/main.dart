
import 'package:material_ui/material_ui.dart';
import 'app_theme.dart';
import 'register.dart';
import 'login.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SoundSenseApp());
}

class SoundSenseApp extends StatelessWidget {
  const SoundSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoundSense',
      debugShowCheckedModeBanner: false,
      theme: SoundSenseTheme.light,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 52,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // App Logo and Name
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9EEFF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.graphic_eq_rounded,
                            color: Color(0xFF4263EB),
                            size: 29,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'SoundSense',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF101B35),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 42),

                    // Hero Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF172A55),
                            Color(0xFF4263EB),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              'AI-POWERED SOUND INTELLIGENCE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          const Text(
                            'Understand the\nsounds around you.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 31,
                              height: 1.12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            'Analyse audio, explore sound history and turn voice into useful information.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .82),
                              fontSize: 14,
                              height: 1.55,
                            ),
                          ),

                          const SizedBox(height: 26),

                          const Wrap(
                            spacing: 9,
                            runSpacing: 9,
                            children: [
                              _HeroTag(
                                icon: Icons.graphic_eq,
                                label: 'Sound AI',
                              ),
                              _HeroTag(
                                icon: Icons.mic_none,
                                label: 'Voice tools',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Get Started Section
                    const Text(
                      'Get started',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF101B35),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Sign in to continue or create your SoundSense account.',
                      style: TextStyle(
                        color: Color(0xFF778198),
                        height: 1.45,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.login_rounded),
                        label: const Text('Log in to SoundSense'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Register Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RegisterPage(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.person_add_alt_1_rounded,
                        ),
                        label: const Text('Create an account'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4263EB),
                          minimumSize: const Size.fromHeight(52),
                          side: const BorderSide(
                            color: Color(0xFFD9E1FA),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Footer
                    const Center(
                      child: Text(
                        'Listen smarter. Understand more.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF9AA3B5),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroTag({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 15,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}