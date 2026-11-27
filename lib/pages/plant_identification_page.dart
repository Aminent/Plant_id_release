import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../FullscreenImagePage.dart';
import '../models/plant_suggestion.dart';
import '../models/disease_result.dart';
import '../services/plant_identification_service.dart';
import '../services/disease_identification_service.dart';
import '../services/location_service.dart';
import '../widgets/plant_results_section.dart';
import '../widgets/disease_results_section.dart';
import '../dialogs/permission_dialogs.dart';
import '../dialogs/image_preview_dialog.dart';
import '../firebase_helper.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../ui/olive_mode_page.dart';

class PlantIdentificationPage extends StatefulWidget {
  @override
  _PlantIdentificationPageState createState() =>
      _PlantIdentificationPageState();
}

class _PlantIdentificationPageState extends State<PlantIdentificationPage>
    with TickerProviderStateMixin {
  File? _image;
  bool _isLoading = false;
  bool _isLoadingRecent = true;
  List<PlantSuggestion> _plantSuggestions = [];
  List<DiseaseResult> _diseaseSymptoms = [];
  List<PlantSearch> _recentSearches = [];
  Position? _currentPosition;
  bool _hasCheckedPermissions = false;

  // 2 – Shimmer animation
  late AnimationController _shimmerCtrl;

  // 7 – Results animation
  late AnimationController _resultsCtrl;
  late Animation<double> _resultsFade;
  late Animation<Offset> _resultsSlide;
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();

    _resultsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _resultsFade = CurvedAnimation(parent: _resultsCtrl, curve: Curves.easeOut);
    _resultsSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _resultsCtrl, curve: Curves.easeOut));

    _loadLocation();
    _loadRecent();
    Future.delayed(const Duration(milliseconds: 800), _checkReminder);
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    _resultsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLocation() async {
    if (!_hasCheckedPermissions) {
      await LocationService.initializeLocationPermissions();
      _hasCheckedPermissions = true;
    }
    try {
      final pos = await LocationService.getCurrentLocation();
      if (pos != null && mounted) setState(() => _currentPosition = pos);
    } catch (_) {}
  }

  Future<void> _loadRecent() async {
    if (mounted) setState(() => _isLoadingRecent = true);
    try {
      final items = await FirebaseHelper.getAllSearches();
      if (mounted) setState(() { _recentSearches = items; _isLoadingRecent = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoadingRecent = false);
    }
  }

  Future<void> _pickFromSource(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) await showCameraPermissionDialog(context);
        return;
      }
    }
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: source, imageQuality: 80, maxWidth: 1920, maxHeight: 1080);
    if (picked == null || !mounted) return;
    final file = File(picked.path);
    await showImagePreviewDialog(
        context, file, () => setState(() { _image = file; _showResults = false; }), () => _pickFromSource(source));
  }

  Future<void> _identifyPlant() async {
    if (_image == null) { _snack('Sélectionnez d\'abord une image'); return; }
    _resultsCtrl.reset();
    setState(() { _isLoading = true; _showResults = false; _plantSuggestions = []; _diseaseSymptoms = []; });
    try {
      final r = await PlantIdentificationService.identifyPlant(_image!, _currentPosition);
      setState(() { _plantSuggestions = r; });
      await _loadRecent();
      if (r.isNotEmpty && mounted) {
        setState(() => _showResults = true);
        _resultsCtrl.forward();
      }
      _snack(r.isNotEmpty ? 'Plante identifiée et enregistrée' : 'Aucune plante identifiée');
    } catch (e) { _snack('Erreur : $e'); }
    finally { if (mounted) setState(() => _isLoading = false); }
  }

  Future<void> _identifyDisease() async {
    if (_image == null) { _snack('Sélectionnez d\'abord une image'); return; }
    _resultsCtrl.reset();
    setState(() { _isLoading = true; _showResults = false; _plantSuggestions = []; _diseaseSymptoms = []; });
    try {
      final r = await DiseaseIdentificationService.identifyDisease(_image!);
      setState(() { _diseaseSymptoms = r; });
      await _loadRecent();
      if (r.isNotEmpty && mounted) {
        setState(() => _showResults = true);
        _resultsCtrl.forward();
        // 7 – Proposer un rappel si maladie détectée
        final plantName = _recentSearches.isNotEmpty ? _recentSearches.first.plantName : 'cette plante';
        await Future.delayed(const Duration(milliseconds: 500));
        await _showReminderDialog(plantName);
      }
      _snack(r.isNotEmpty ? 'Analyse terminée' : 'Plante saine enregistrée');
    } catch (e) { _snack('Erreur : $e'); }
    finally { if (mounted) setState(() => _isLoading = false); }
  }

  void _reset() => setState(() {
        _image = null; _plantSuggestions = []; _diseaseSymptoms = [];
        _isLoading = false; _showResults = false; _resultsCtrl.reset();
      });

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  // 7 – Proposer un rappel après détection de maladie
  Future<void> _showReminderDialog(String plantName) async {
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: AppColors.greenBg, shape: BoxShape.circle),
              child: const Icon(Icons.notifications_active_rounded, color: AppColors.greenDark, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text('Rappel de suivi', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700))),
          ],
        ),
        content: Text(
          'Voulez-vous un rappel dans 7 jours pour vérifier l\'évolution de $plantName ?',
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Non merci')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenDark, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Oui, rappel'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      final reminderDate = DateTime.now().add(const Duration(days: 7)).toIso8601String();
      await prefs.setString('reminder_plant', plantName);
      await prefs.setString('reminder_date', reminderDate);
      if (mounted) _snack('Rappel enregistré pour dans 7 jours ✓');
    }
  }

  // 7 – Vérifier si un rappel est dû
  Future<void> _checkReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString('reminder_date');
    final plant = prefs.getString('reminder_plant');
    if (dateStr == null || plant == null) return;
    try {
      final dueDate = DateTime.parse(dateStr);
      if (DateTime.now().isAfter(dueDate) && mounted) {
        await prefs.remove('reminder_date');
        await prefs.remove('reminder_plant');
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(children: [
              const Text('🔔', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text('Rappel de suivi', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
            ]),
            content: Text('7 jours se sont écoulés — avez-vous reanalysé $plant ?',
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey)),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenDark, foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(context),
                child: const Text('Réanalyser maintenant'),
              ),
            ],
          ),
        );
      }
    } catch (_) {}
  }

  void _showHistoryDialog(PlantSearch item, String heroTag) =>
      showDialog(context: context, builder: (_) => _HistoryDialog(item: item, heroTag: heroTag));

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : AppColors.background,
      body: Column(
        children: [
          // Barre de chargement fine
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _isLoading ? 1.0 : 0.0,
            child: LinearProgressIndicator(
                minHeight: 3, backgroundColor: const Color(0xFFE8F5E3), color: AppColors.green),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(isDark: isDark),
                  const SizedBox(height: 14),

                  // Hero card
                  _image == null
                      ? _CameraCard(onPickSource: _pickFromSource)
                      : _FilledCard(
                          image: _image!,
                          isLoading: _isLoading,
                          onFullscreen: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => FullscreenImagePage(imageFile: _image!))),
                          onReset: _reset,
                          onIdentify: _identifyPlant,
                          onDisease: _identifyDisease,
                        ),

                  const SizedBox(height: 20),
                  _RecentTitle(),
                  const SizedBox(height: 10),

                  // 2 – Skeleton / cards récentes
                  _isLoadingRecent
                      ? _SkeletonCards(animation: _shimmerCtrl)
                      : _recentSearches.isEmpty
                          ? _EmptyRecentState()   // 1 – État vide simplifié
                          : _RecentCards(
                              items: _recentSearches,
                              onTap: _showHistoryDialog,
                            ),

                  const SizedBox(height: 18),
                  _OliveModeCard(),
                  const SizedBox(height: 16),

                  // Boutons d'action uniquement si pas d'image
                  if (_image == null) _ActionButtons(onIdentify: _identifyPlant, onDisease: _identifyDisease),

                  // 7 – Résultats animés
                  if (_showResults && _plantSuggestions.isNotEmpty)
                    _AnimatedResults(
                      fade: _resultsFade,
                      slide: _resultsSlide,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          _SectionLabel('Identification'),
                          PlantResultsSection(suggestions: _plantSuggestions),
                        ],
                      ),
                    ),

                  if (_showResults && _diseaseSymptoms.isNotEmpty)
                    _AnimatedResults(
                      fade: _resultsFade,
                      slide: _resultsSlide,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          _SectionLabel('Analyse des maladies'),
                          DiseaseResultsSection(diseases: _diseaseSymptoms, image: _image),
                        ],
                      ),
                    ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1 – Date relative
// ─────────────────────────────────────────────────────────────────────────────
String _relativeDate(String dateTime) {
  try {
    final date = DateTime.parse(dateTime.replaceAll(' ', 'T'));
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
    return dateTime.length >= 10 ? dateTime.substring(0, 10) : dateTime;
  } catch (_) {
    return dateTime.length >= 10 ? dateTime.substring(0, 10) : dateTime;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 7 – Wrapper animation résultats
// ─────────────────────────────────────────────────────────────────────────────
class _AnimatedResults extends StatelessWidget {
  final Animation<double> fade;
  final Animation<Offset> slide;
  final Widget child;
  const _AnimatedResults({required this.fade, required this.slide, required this.child});

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(position: slide, child: child),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final bool isDark;
  const _Header({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE7EDE5)),
          ),
          child: const Center(child: Icon(Icons.eco_rounded, size: 18, color: AppColors.greenDark)),
        ),
        const SizedBox(width: 10),
        Text('EnayaCare',
            style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text)),
        const Spacer(),
        _TapScale(
          onTap: () => themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark,
          child: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: AppColors.text, size: 21),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero card — état vide
// ─────────────────────────────────────────────────────────────────────────────
class _CameraCard extends StatelessWidget {
  final void Function(ImageSource) onPickSource;
  const _CameraCard({required this.onPickSource});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 295,
      decoration: BoxDecoration(
        color: const Color(0xFFF5FAF2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8E8D4), width: 1),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(left: -12, bottom: -10,
              child: SizedBox(width: 130, height: 140, child: CustomPaint(painter: _LeafPainter()))),
          Positioned(right: 18, top: 80, child: _DotsGrid()),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PlantCameraIcon(),
                const SizedBox(height: 16),
                Text('Photographier une plante',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.greenDark)),
                const SizedBox(height: 3),
                Text('Facile • Rapide • Précis • 100%',
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.grey)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _CameraButton(onTap: () => onPickSource(ImageSource.camera)),
                    const SizedBox(width: 12),
                    _GalleryButton(onTap: () => onPickSource(ImageSource.gallery)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3+4 – Hero card — image sélectionnée (boutons + overlay)
// ─────────────────────────────────────────────────────────────────────────────
class _FilledCard extends StatelessWidget {
  final File image;
  final bool isLoading;
  final VoidCallback onFullscreen;
  final VoidCallback onReset;
  final VoidCallback onIdentify;
  final VoidCallback onDisease;

  const _FilledCard({
    required this.image,
    required this.isLoading,
    required this.onFullscreen,
    required this.onReset,
    required this.onIdentify,
    required this.onDisease,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          // Image plein format
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Hero(
              tag: 'hero_image',
              child: Image.file(image, fit: BoxFit.cover),
            ),
          ),

          // Bouton reset haut-droite
          Positioned(
            top: 10, right: 10,
            child: _TapScale(
              onTap: onReset,
              child: _Badge(icon: Icons.refresh, label: 'Changer'),
            ),
          ),

          // Bouton fullscreen haut-gauche
          Positioned(
            top: 10, left: 10,
            child: _TapScale(
              onTap: onFullscreen,
              child: _Badge(icon: Icons.fullscreen, label: 'Agrandir'),
            ),
          ),

          // 3 – Badge "Prêt à analyser" + boutons en bas
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
              child: isLoading
                  ? const SizedBox.shrink()
                  : Row(
                      children: [
                        // 3 – Détecter maladie en premier (action principale)
                        Expanded(
                          child: _TapScale(
                            onTap: onDisease,
                            child: Container(
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.greenDark,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.query_stats_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text('Détecter',
                                      style: GoogleFonts.poppins(
                                          color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TapScale(
                            onTap: onIdentify,
                            child: Container(
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withOpacity(0.5)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.eco_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text('Identifier',
                                      style: GoogleFonts.poppins(
                                          color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          // 4 – Overlay d'analyse
          if (isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.45),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 42,
                      height: 42,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Analyse en cours...',
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('Veuillez patienter',
                        style: GoogleFonts.poppins(
                            color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Badge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 13),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feuilles SVG-like
// ─────────────────────────────────────────────────────────────────────────────
class _LeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width; final h = size.height;

    final paintBig = Paint()..color = const Color(0xFFA8D49E)..style = PaintingStyle.fill;
    final bigLeaf = Path()
      ..moveTo(w * 0.38, h * 0.98)
      ..cubicTo(w * 0.02, h * 0.72, w * 0.30, h * 0.10, w * 0.82, h * 0.02)
      ..cubicTo(w * 0.98, h * 0.28, w * 0.70, h * 0.78, w * 0.38, h * 0.98)..close();
    canvas.drawPath(bigLeaf, paintBig);

    final ribPaint = Paint()..color = const Color(0xFF88C07E)..strokeWidth = 1.2..style = PaintingStyle.stroke;
    canvas.drawPath(Path()..moveTo(w*.38,h*.98)..cubicTo(w*.55,h*.60,w*.68,h*.28,w*.82,h*.02), ribPaint);

    final paintSmall = Paint()..color = const Color(0xFFC4E3BB)..style = PaintingStyle.fill;
    final smallLeaf = Path()
      ..moveTo(w * 0.12, h * 0.70)
      ..cubicTo(-w * 0.05, h * 0.45, w * 0.15, h * 0.05, w * 0.52, h * 0.00)
      ..cubicTo(w * 0.62, h * 0.22, w * 0.38, h * 0.55, w * 0.12, h * 0.70)..close();
    canvas.drawPath(smallLeaf, paintSmall);

    final smallRib = Paint()..color = const Color(0xFFA2CFA0)..strokeWidth = 1.0..style = PaintingStyle.stroke;
    canvas.drawPath(Path()..moveTo(w*.12,h*.70)..cubicTo(w*.28,h*.42,w*.40,h*.18,w*.52,h*.00), smallRib);
  }
  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

class _DotsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(5, (r) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (c) => Container(
            margin: const EdgeInsets.only(right: 6),
            width: 2.5, height: 2.5,
            decoration: const BoxDecoration(color: Color(0xFFCCE3C8), shape: BoxShape.circle),
          )),
        ),
      )),
    );
  }
}

class _PlantCameraIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle, color: Colors.white,
            border: Border.all(color: Colors.white, width: 5),
            boxShadow: [BoxShadow(color: AppColors.green.withOpacity(0.14), blurRadius: 16, spreadRadius: 4)],
          ),
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: [Color(0xFF5BBD6E), Color(0xFF3FAE55)]),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 26),
                ),
                Positioned(
                  top: -5,
                  child: Container(
                    width: 18, height: 18,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Center(child: Icon(Icons.eco_rounded, size: 11, color: AppColors.greenDark)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Boutons Caméra / Galerie
// ─────────────────────────────────────────────────────────────────────────────
class _CameraButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CameraButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return _TapScale(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF38A957), Color(0xFF63B94A)]),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: AppColors.green.withOpacity(0.22), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 15),
            const SizedBox(width: 7),
            Text('Caméra', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _GalleryButton extends StatelessWidget {
  final VoidCallback onTap;
  const _GalleryButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return _TapScale(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xFFE3E8E0)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.photo_library_rounded, color: AppColors.greenDark, size: 15),
            const SizedBox(width: 7),
            Text('Galerie', style: GoogleFonts.poppins(color: AppColors.greenDark, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section récentes — titre
// ─────────────────────────────────────────────────────────────────────────────
class _RecentTitle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('🌿', style: TextStyle(fontSize: 14)),
        const SizedBox(width: 7),
        Text('Diagnoses récentes',
            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1 – État vide simplifié (1 seul message)
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyRecentState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8ECE6)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 26, color: AppColors.green.withOpacity(0.35)),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aucune analyse pour le moment',
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.text)),
              Text('Photographiez une plante pour commencer',
                  style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2 – Skeleton shimmer
// ─────────────────────────────────────────────────────────────────────────────
class _SkeletonCards extends StatelessWidget {
  final Animation<double> animation;
  const _SkeletonCards({required this.animation});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 158,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, __) => AnimatedBuilder(
          animation: animation,
          builder: (_, __) {
            final shimmerX = -1.0 + 3.0 * animation.value;
            return Container(
              width: 148,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment(shimmerX - 1, 0),
                  end: Alignment(shimmerX + 1, 0),
                  colors: const [Color(0xFFEEEEEE), Color(0xFFF8F8F8), Color(0xFFEEEEEE)],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cards récentes avec Hero
// ─────────────────────────────────────────────────────────────────────────────
class _RecentCards extends StatelessWidget {
  final List<PlantSearch> items;
  final void Function(PlantSearch, String) onTap;
  const _RecentCards({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 158,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final heroTag = 'recent_${items[i].dateTime}_$i';
          return _TapScale(
            onTap: () => onTap(items[i], heroTag),
            child: _FilledRecentCard(item: items[i], heroTag: heroTag),
          );
        },
      ),
    );
  }
}

class _FilledRecentCard extends StatelessWidget {
  final PlantSearch item;
  final String heroTag;
  const _FilledRecentCard({required this.item, required this.heroTag});

  bool get _isNetwork => item.imageUrl.startsWith('http://') || item.imageUrl.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECE6)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.025), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Expanded(
            child: Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: _isNetwork
                    ? Image.network(item.imageUrl, fit: BoxFit.cover, width: 148,
                        errorBuilder: (_, __, ___) => const _ImgFallback())
                    : Image.file(File(item.imageUrl), fit: BoxFit.cover, width: 148,
                        errorBuilder: (_, __, ___) => const _ImgFallback()),
              ),
            ),
          ),
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFFCFCFC),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.plantName,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text)),
                // 1 – Date relative
                Text(_relativeDate(item.dateTime),
                    style: GoogleFonts.poppins(fontSize: 9, color: AppColors.grey)),
                Row(
                  children: [
                    Icon(item.isHealthy ? Icons.check_circle : Icons.warning_rounded,
                        size: 10, color: item.isHealthy ? AppColors.greenDark : AppColors.disease),
                    const SizedBox(width: 3),
                    Text(item.isHealthy ? 'Saine' : 'Malade',
                        style: GoogleFonts.poppins(fontSize: 10,
                            color: item.isHealthy ? AppColors.greenDark : AppColors.disease)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImgFallback extends StatelessWidget {
  const _ImgFallback();
  @override
  Widget build(BuildContext context) =>
      Container(color: AppColors.greenBg, child: const Icon(Icons.broken_image, color: Colors.white54));
}

// ─────────────────────────────────────────────────────────────────────────────
// Mode Olivier card
// ─────────────────────────────────────────────────────────────────────────────
class _OliveModeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _TapScale(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OliveModePage())),
      child: Container(
        height: 64,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF56AE48), Color(0xFF78BF45)]),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), shape: BoxShape.circle),
              child: const Center(child: Text('🪄', style: TextStyle(fontSize: 19))),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mode Curve',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                  Text('Base locale de 50+ maladies de l\'olivier',
                      style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.88), fontSize: 10.5)),
                ],
              ),
            ),
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.20), shape: BoxShape.circle),
              child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Boutons d'action (quand pas d'image sélectionnée)
// ─────────────────────────────────────────────────────────────────────────────
class _ActionButtons extends StatelessWidget {
  final VoidCallback onIdentify;
  final VoidCallback onDisease;
  const _ActionButtons({required this.onIdentify, required this.onDisease});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _ActionBtn(icon: Icons.query_stats_rounded, text: 'Détecter maladie', filled: true, onTap: onDisease)),
        const SizedBox(width: 15),
        Expanded(child: _ActionBtn(icon: Icons.eco_rounded, text: 'Identifier', filled: false, onTap: onIdentify)),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool filled;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.text, required this.filled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _TapScale(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: filled ? AppColors.greenDark : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.greenDark, width: filled ? 0 : 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: filled ? Colors.white : AppColors.greenDark),
            const SizedBox(width: 7),
            Flexible(
              child: Text(text,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                      color: filled ? Colors.white : AppColors.greenDark,
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 6 – TapScale : micro-animation au tap
// ─────────────────────────────────────────────────────────────────────────────
class _TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _TapScale({required this.child, this.onTap});

  @override
  State<_TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<_TapScale> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.94),
      onTapUp: (_) { setState(() => _scale = 1.0); widget.onTap?.call(); },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Label résultats
// ─────────────────────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 3, height: 18,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(color: AppColors.greenDark, borderRadius: BorderRadius.circular(999)),
          ),
          Text(text, style: AppTextStyles.sectionTitle),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dialog historique (6 – Hero widget sur l'image)
// ─────────────────────────────────────────────────────────────────────────────
class _HistoryDialog extends StatelessWidget {
  final PlantSearch item;
  final String heroTag;
  const _HistoryDialog({required this.item, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    final isNetwork = item.imageUrl.startsWith('http://') || item.imageUrl.startsWith('https://');
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Hero(
                  tag: heroTag,
                  child: isNetwork
                      ? Image.network(item.imageUrl, fit: BoxFit.cover)
                      : Image.file(File(item.imageUrl), fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                              color: AppColors.greenBg,
                              child: const Icon(Icons.eco, size: 48, color: AppColors.green))),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.plantName,
                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.greenDark)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 13, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Text(item.dateTime.length > 16 ? item.dateTime.substring(0, 16) : item.dateTime,
                            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: item.isHealthy ? AppColors.greenBg : AppColors.disease.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(item.isHealthy ? Icons.check_circle : Icons.warning_rounded,
                                  size: 13, color: item.isHealthy ? AppColors.greenDark : AppColors.disease),
                              const SizedBox(width: 4),
                              Text(item.isHealthy ? 'Saine' : 'Malade',
                                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500,
                                      color: item.isHealthy ? AppColors.greenDark : AppColors.disease)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!item.isHealthy && item.symptoms?.isNotEmpty == true) ...[
                      const SizedBox(height: 16), const Divider(), const SizedBox(height: 12),
                      Text('Symptômes', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF6A1B9A))),
                      const SizedBox(height: 6),
                      Text(item.symptoms!, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey)),
                    ],
                    if (!item.isHealthy && item.solutions?.isNotEmpty == true) ...[
                      const SizedBox(height: 12),
                      Text('Traitements', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.greenDark)),
                      const SizedBox(height: 6),
                      Text(item.solutions!, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey)),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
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
