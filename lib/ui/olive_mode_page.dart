import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/disease_result.dart';
import '../models/olive_disease.dart';
import '../models/plant_suggestion.dart';
import '../services/disease_identification_service.dart';
import '../services/olive_filter_service.dart';
import '../services/plant_identification_service.dart';
import '../dialogs/permission_dialogs.dart';
import '../dialogs/image_preview_dialog.dart';
import '../widgets/loading_animation.dart';
import '../FullscreenImagePage.dart';

const _kOliveGreen = Color(0xFF5C7A29);
const _kOliveLight = Color(0xFF8FAF4A);
const _kOliveBg = Color(0xFFF4F8EC);

class OliveModePage extends StatefulWidget {
  const OliveModePage({Key? key}) : super(key: key);

  @override
  State<OliveModePage> createState() => _OliveModePageState();
}

class _OliveModePageState extends State<OliveModePage>
    with SingleTickerProviderStateMixin {
  File? _image;
  bool _isLoading = false;
  List<PlantSuggestion> _plantSuggestions = [];
  List<DiseaseResult> _diseaseResults = [];
  bool? _isOliveDetected;
  late AnimationController _loadingController;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _loadingController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Photographier l\'olivier'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TipCard(
              icon: Icons.wb_sunny_outlined,
              text: 'Fotografiez par temps couvert pour éviter les reflets',
            ),
            _TipCard(
              icon: Icons.center_focus_strong,
              text: 'Cadrez une seule feuille, un fruit ou une branche atteinte',
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: _kOliveGreen),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: _kOliveGreen),
              title: const Text('Choisir depuis la galerie'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) await showCameraPermissionDialog(context);
        return;
      }
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1920,
      maxHeight: 1080,
    );
    if (picked == null) return;
    final file = File(picked.path);
    if (!mounted) return;
    await showImagePreviewDialog(
      context,
      file,
      () => setState(() => _image = file),
      () => _pickImage(),
    );
  }

  Future<void> _identifyPlant() async {
    if (_image == null) {
      _snack('Veuillez d\'abord sélectionner une image');
      return;
    }
    setState(() {
      _isLoading = true;
      _plantSuggestions = [];
      _diseaseResults = [];
      _isOliveDetected = null;
    });
    try {
      final results = await PlantIdentificationService.identifyPlant(_image!, null);
      final isOlive = results.isNotEmpty && OliveFilterService.isOlive(results.first);
      setState(() {
        _plantSuggestions = results;
        _isOliveDetected = isOlive;
      });
      if (!isOlive && results.isNotEmpty) {
        _snack('⚠️ La plante ne semble pas être un olivier');
      }
    } catch (e) {
      _snack('Erreur lors de l\'identification : $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _detectDisease() async {
    if (_image == null) {
      _snack('Veuillez d\'abord sélectionner une image');
      return;
    }
    setState(() {
      _isLoading = true;
      _plantSuggestions = [];
      _diseaseResults = [];
      _isOliveDetected = null;
    });
    try {
      final results = await DiseaseIdentificationService.identifyDisease(_image!);
      setState(() => _diseaseResults = results);
      if (results.isEmpty) {
        _snack('Aucune maladie détectée — olivier sain');
      }
    } catch (e) {
      _snack('Erreur lors de la détection : $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _reset() => setState(() {
        _image = null;
        _plantSuggestions = [];
        _diseaseResults = [];
        _isOliveDetected = null;
        _isLoading = false;
      });

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: _kOliveGreen,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kOliveBg,
      appBar: AppBar(
        backgroundColor: _kOliveGreen,
        foregroundColor: Colors.white,
        title: Row(
          children: const [
            Text('🫒  Mode Olivier', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeaderCard(),
                const SizedBox(height: 16),
                _ImageSection(
                  image: _image,
                  onPick: _pickImage,
                  onFullscreen: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FullscreenImagePage(imageFile: _image!),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.local_florist,
                        label: 'Identifier',
                        color: _kOliveGreen,
                        onTap: _identifyPlant,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.biotech,
                        label: 'Détecter maladie',
                        color: const Color(0xFF7B4F1E),
                        onTap: _detectDisease,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  icon: const Icon(Icons.refresh, color: Colors.grey),
                  label: const Text('Réinitialiser', style: TextStyle(color: Colors.grey)),
                  onPressed: _reset,
                ),
                if (_isOliveDetected == false)
                  _WarningBanner(
                    'La plante détectée ne semble pas être un olivier. '
                    'Vérifiez votre image ou passez en mode général.',
                  ),
                if (_plantSuggestions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _PlantResultCard(suggestion: _plantSuggestions.first),
                ],
                if (_diseaseResults.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _DiseaseResultsList(results: _diseaseResults),
                ],
                if (_diseaseResults.isEmpty &&
                    _plantSuggestions.isEmpty &&
                    !_isLoading) ...[
                  const SizedBox(height: 24),
                  _OliveTipsSection(),
                ],
              ],
            ),
          ),
          if (_isLoading) LoadingAnimation(controller: _loadingController),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_kOliveGreen, _kOliveLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            '🌿 Analyse spécialisée Olivier',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            'Base de données locale : 7 maladies/ravageurs '
            'les plus fréquents au Maroc.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _ImageSection extends StatelessWidget {
  final File? image;
  final VoidCallback onPick;
  final VoidCallback onFullscreen;
  const _ImageSection({required this.image, required this.onPick, required this.onFullscreen});

  @override
  Widget build(BuildContext context) {
    if (image != null) {
      return GestureDetector(
        onTap: onFullscreen,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 220,
            color: Colors.black12,
            child: Image.file(image!, fit: BoxFit.cover, width: double.infinity),
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: onPick,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          border: Border.all(color: _kOliveLight, width: 2),
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add_a_photo, size: 48, color: _kOliveGreen),
            SizedBox(height: 8),
            Text('Photographier l\'olivier', style: TextStyle(color: _kOliveGreen, fontWeight: FontWeight.w600)),
            SizedBox(height: 4),
            Text('Feuille • Fruit • Rameau • Tronc', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onTap,
    );
  }
}

class _WarningBanner extends StatelessWidget {
  final String message;
  const _WarningBanner(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _PlantResultCard extends StatelessWidget {
  final PlantSuggestion suggestion;
  const _PlantResultCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final isOlive = OliveFilterService.isOlive(suggestion);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(isOlive ? Icons.check_circle : Icons.info, color: isOlive ? _kOliveGreen : Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isOlive ? '✅ Olivier confirmé' : '⚠️ Plante identifiée',
                    style: TextStyle(fontWeight: FontWeight.bold, color: isOlive ? _kOliveGreen : Colors.orange),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _kOliveGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${suggestion.probability.toStringAsFixed(1)} %',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: _kOliveGreen),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(suggestion.name, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 15)),
            if (suggestion.commonNames.isNotEmpty)
              Text(suggestion.commonNames.join(', '), style: const TextStyle(color: Colors.grey, fontSize: 13)),
            if (suggestion.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                suggestion.description.length > 200
                    ? '${suggestion.description.substring(0, 200)}…'
                    : suggestion.description,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiseaseResultsList extends StatelessWidget {
  final List<DiseaseResult> results;
  const _DiseaseResultsList({required this.results});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Maladies détectées', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ...results.map((r) {
          final local = OliveFilterService.matchDisease(r);
          return _DiseaseCard(result: r, local: local);
        }),
      ],
    );
  }
}

class _DiseaseCard extends StatelessWidget {
  final DiseaseResult result;
  final OliveDisease? local;
  const _DiseaseCard({required this.result, this.local});

  Color get _severityColor {
    switch (local?.severity) {
      case 'élevée': return Colors.red.shade700;
      case 'modérée': return Colors.orange.shade700;
      default: return Colors.green.shade700;
    }
  }

  IconData get _typeIcon {
    switch (local?.type) {
      case 'insecte': return Icons.bug_report;
      case 'bactérienne': return Icons.coronavirus_outlined;
      default: return Icons.grass;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: local != null ? _kOliveLight : Colors.grey.shade300),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(_typeIcon, color: _kOliveGreen),
          title: Text(local?.name ?? result.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Row(
            children: [
              Text('${result.probability.toStringAsFixed(1)} %', style: const TextStyle(fontSize: 12)),
              if (local != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _severityColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    local!.severity,
                    style: TextStyle(fontSize: 11, color: _severityColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (local != null) ...[
                    Text(local!.scientificName, style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(local!.description, style: const TextStyle(fontSize: 13)),
                    const SizedBox(height: 12),
                    _SectionTitle('Symptômes', Icons.search, Colors.purple),
                    ...local!.symptoms.map((s) => _Bullet(s)),
                    const SizedBox(height: 10),
                    _SectionTitle('Traitements', Icons.healing, Colors.blue),
                    ...local!.treatments.map((t) => _Bullet(t)),
                    const SizedBox(height: 10),
                    _SectionTitle('Prévention', Icons.health_and_safety, Colors.green),
                    ...local!.prevention.map((p) => _Bullet(p)),
                  ] else ...[
                    if (result.symptoms.isNotEmpty) ...[
                      _SectionTitle('Symptômes', Icons.search, Colors.purple),
                      ...result.symptoms.map((s) => _Bullet(s)),
                    ],
                    if (result.treatments.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _SectionTitle('Traitements', Icons.healing, Colors.blue),
                      ...result.treatments.map((t) => _Bullet(t)),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const _SectionTitle(this.text, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: _kOliveGreen, fontWeight: FontWeight.bold)),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TipCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _kOliveGreen),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey))),
        ],
      ),
    );
  }
}

class _OliveTipsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📸 Comment bien photographier ?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            _TipRow(Icons.wb_cloudy_outlined, 'Par temps nuageux : pas d\'ombre ni de reflet'),
            _TipRow(Icons.center_focus_weak, 'Focus sur la zone atteinte : 1 feuille ou 1 fruit'),
            _TipRow(Icons.straighten, 'Distance : 15–30 cm pour voir les détails'),
            _TipRow(Icons.brightness_high, 'Fond neutre (ciel ou sol) si possible'),
            const SizedBox(height: 16),
            const Text('🦠 Maladies surveillées', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: kOliveDiseases.map((d) => Chip(
                avatar: Icon(
                  d.type == 'insecte' ? Icons.bug_report : d.type == 'bactérienne' ? Icons.coronavirus_outlined : Icons.grass,
                  size: 14,
                  color: Colors.white,
                ),
                label: Text(d.name, style: const TextStyle(fontSize: 12, color: Colors.white)),
                backgroundColor: d.severity == 'élevée'
                    ? Colors.red.shade700
                    : d.severity == 'modérée'
                        ? Colors.orange.shade700
                        : _kOliveGreen,
                padding: EdgeInsets.zero,
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TipRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: _kOliveGreen),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
