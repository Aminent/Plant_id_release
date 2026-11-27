import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'MainNavigationPage.dart';

const _kOnboardingKey = 'onboarding_done';

/// Vérifie si l'onboarding a déjà été vu.
Future<bool> hasSeenOnboarding() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_kOnboardingKey) ?? false;
}

/// Marque l'onboarding comme vu.
Future<void> markOnboardingDone() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kOnboardingKey, true);
}

// ── Données des slides ───────────────────────────────────────────────────────

class _Slide {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String description;
  final List<String> tips;

  const _Slide({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.description,
    required this.tips,
  });
}

const _slides = [
  _Slide(
    icon: Icons.wb_sunny_outlined,
    iconColor: Color(0xFFF9A825),
    bgColor: Color(0xFFFFFDE7),
    title: 'Choisissez un bon éclairage',
    description:
        'Une bonne luminosité est essentielle pour une identification précise.',
    tips: [
      'Photographiez en plein jour, à l\'extérieur',
      'Évitez les ombres sur la feuille',
      'Ne photographiez pas en contre-jour',
    ],
  ),
  _Slide(
    icon: Icons.center_focus_strong_outlined,
    iconColor: Color(0xFF1E88E5),
    bgColor: Color(0xFFE3F2FD),
    title: 'Cadrez bien la plante',
    description:
        'La zone malade doit être bien visible et au centre de l\'image.',
    tips: [
      'Remplissez 70-80% du cadre avec la feuille',
      'Mettez la zone touchée au centre',
      'Prenez plusieurs angles si possible',
    ],
  ),
  _Slide(
    icon: Icons.blur_off_outlined,
    iconColor: Color(0xFF43A047),
    bgColor: Color(0xFFE8F5E9),
    title: 'Restez net et stable',
    description:
        'Une image floue réduit fortement la précision de l\'analyse.',
    tips: [
      'Approchez-vous à 15-20 cm de la feuille',
      'Attendez la mise au point avant de prendre',
      'Appuyez doucement sur le bouton capture',
    ],
  ),
  _Slide(
    icon: Icons.auto_awesome_rounded,
    iconColor: Color(0xFF56AE48),
    bgColor: Color(0xFFEDF7E8),
    title: 'Mode Curve — IA locale',
    description:
        'Une base de 50+ maladies intégrée directement dans l\'app, sans connexion internet.',
    tips: [
      'Spécialisé sur l\'olivier et les cultures méditerranéennes',
      'Fonctionne hors-ligne, résultats instantanés',
      'Accès depuis l\'écran principal via la bannière verte',
    ],
  ),
];

// ── Widget principal ─────────────────────────────────────────────────────────

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await markOnboardingDone();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => MainNavigationPage(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: slide.bgColor,
      body: SafeArea(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          color: slide.bgColor,
          child: Column(
            children: [
              // ── Bouton passer ────────────────────────────────────────────
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    'Passer',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              // ── PageView ─────────────────────────────────────────────────
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (_, index) =>
                      _SlidePage(slide: _slides[index]),
                ),
              ),

              // ── Indicateurs ──────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _currentPage ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _currentPage
                          ? slide.iconColor
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Bouton suivant / commencer ────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: slide.iconColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      isLast ? 'Commencer' : 'Suivant',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Page d'une slide ─────────────────────────────────────────────────────────

class _SlidePage extends StatefulWidget {
  final _Slide slide;
  const _SlidePage({required this.slide});

  @override
  State<_SlidePage> createState() => _SlidePageState();
}

class _SlidePageState extends State<_SlidePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fadeScale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _fadeScale = CurvedAnimation(parent: _anim, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.slide;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icône animée
          ScaleTransition(
            scale: _fadeScale,
            child: FadeTransition(
              opacity: _anim,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: s.iconColor.withOpacity(0.25),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(s.icon, size: 64, color: s.iconColor),
              ),
            ),
          ),

          const SizedBox(height: 36),

          // Titre
          FadeTransition(
            opacity: _anim,
            child: Text(
              s.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade900,
                height: 1.2,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Description
          FadeTransition(
            opacity: _anim,
            child: Text(
              s.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ),

          const SizedBox(height: 28),

          // Tips
          FadeTransition(
            opacity: _anim,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: s.tips
                    .map(
                      (tip) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle,
                                size: 16, color: s.iconColor),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tip,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade800,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
