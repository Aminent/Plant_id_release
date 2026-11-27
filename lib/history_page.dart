import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'firebase_helper.dart';
import 'main.dart';
import 'theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Filtre
// ─────────────────────────────────────────────────────────────────────────────
enum _Filter { all, healthy, diseased }

class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<PlantSearch> _all = [];
  bool _loading = true;
  _Filter _filter = _Filter.all;
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await FirebaseHelper.getAllSearches();
      if (mounted) setState(() { _all = items; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<PlantSearch> get _filtered {
    switch (_filter) {
      case _Filter.healthy:  return _all.where((e) => e.isHealthy).toList();
      case _Filter.diseased: return _all.where((e) => !e.isHealthy).toList();
      case _Filter.all:      return _all;
    }
  }

  // Compteur "ce mois"
  int get _thisMonthCount {
    final now = DateTime.now();
    return _all.where((e) {
      try {
        final d = DateTime.parse(e.dateTime.replaceAll(' ', 'T'));
        return d.year == now.year && d.month == now.month;
      } catch (_) { return false; }
    }).length;
  }

  Future<void> _confirmDeleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Supprimer tout ?', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Cette action est irréversible.', style: GoogleFonts.poppins(color: AppColors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.disease, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseHelper.deleteAllSearches();
      _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Historique supprimé.')));
    }
  }

  void _showDetails(PlantSearch item) => showDialog(
    context: context, builder: (_) => _DetailsDialog(item: item));

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = _filtered;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Text('Historique',
                      style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.text)),
                  const Spacer(),
                  // Toggle vue
                  _IconBtn(
                    icon: _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
                    onTap: () => setState(() => _isGridView = !_isGridView),
                  ),
                  const SizedBox(width: 6),
                  // Theme toggle
                  _IconBtn(
                    icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    onTap: () => themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark,
                  ),
                ],
              ),
            ),

            // ── Compteur ce mois ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _MonthCounter(count: _thisMonthCount, total: _all.length),
            ),

            // ── Filtres ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: _FilterRow(current: _filter, onChanged: (f) => setState(() => _filter = f)),
            ),

            const SizedBox(height: 10),

            // ── Liste / Grille ────────────────────────────────────────────
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.green))
                  : items.isEmpty
                      ? _EmptyHistory()
                      : _isGridView
                          ? _GridView(items: items, onTap: _showDetails)
                          : _ListView(items: items, onTap: _showDetails),
            ),

            // ── Bouton supprimer ──────────────────────────────────────────
            if (_all.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text('Réinitialiser l\'historique', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.disease,
                      side: const BorderSide(color: AppColors.disease),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _confirmDeleteAll,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compteur ce mois
// ─────────────────────────────────────────────────────────────────────────────
class _MonthCounter extends StatelessWidget {
  final int count;
  final int total;
  const _MonthCounter({required this.count, required this.total});

  @override
  Widget build(BuildContext context) {
    final monthName = _monthFr(DateTime.now().month);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.greenBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_rounded, size: 18, color: AppColors.greenDark),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.greenDark),
                children: [
                  TextSpan(text: '$count ', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  TextSpan(text: 'analyse${count > 1 ? 's' : ''} ce mois ($monthName)'),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.greenDark, borderRadius: BorderRadius.circular(999)),
            child: Text('$total au total',
                style: GoogleFonts.poppins(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  static String _monthFr(int m) => const [
    '', 'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
    'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
  ][m];
}

// ─────────────────────────────────────────────────────────────────────────────
// Filtre chips
// ─────────────────────────────────────────────────────────────────────────────
class _FilterRow extends StatelessWidget {
  final _Filter current;
  final void Function(_Filter) onChanged;
  const _FilterRow({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(label: 'Toutes', selected: current == _Filter.all, onTap: () => onChanged(_Filter.all)),
        const SizedBox(width: 8),
        _Chip(label: 'Saines', selected: current == _Filter.healthy,
            color: AppColors.greenDark, onTap: () => onChanged(_Filter.healthy)),
        const SizedBox(width: 8),
        _Chip(label: 'Malades', selected: current == _Filter.diseased,
            color: AppColors.disease, onTap: () => onChanged(_Filter.diseased)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.selected, this.color = AppColors.greenDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? color : const Color(0xFFDCE6DA)),
        ),
        child: Text(label,
            style: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.grey)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// État vide historique
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 56, color: AppColors.green.withOpacity(0.25)),
          const SizedBox(height: 16),
          Text('Aucune analyse', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
          const SizedBox(height: 6),
          Text('Vos analyses apparaîtront ici', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Grille
// ─────────────────────────────────────────────────────────────────────────────
class _GridView extends StatelessWidget {
  final List<PlantSearch> items;
  final void Function(PlantSearch) onTap;
  const _GridView({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 0.78, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: items.length,
      itemBuilder: (_, i) => _GridCard(item: items[i], onTap: () => onTap(items[i])),
    );
  }
}

class _GridCard extends StatelessWidget {
  final PlantSearch item;
  final VoidCallback onTap;
  const _GridCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8ECE6)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: Image.file(File(item.imageUrl), fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.greenBg,
                        child: const Icon(Icons.eco_rounded, size: 32, color: AppColors.green))),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(item.plantName,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text)),
                    Text(_relDate(item.dateTime),
                        style: GoogleFonts.poppins(fontSize: 10, color: AppColors.grey)),
                    Row(
                      children: [
                        Icon(item.isHealthy ? Icons.check_circle : Icons.warning_rounded,
                            size: 12, color: item.isHealthy ? AppColors.greenDark : AppColors.disease),
                        const SizedBox(width: 4),
                        Text(item.isHealthy ? 'Saine' : 'Malade',
                            style: GoogleFonts.poppins(fontSize: 11,
                                color: item.isHealthy ? AppColors.greenDark : AppColors.disease)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Liste
// ─────────────────────────────────────────────────────────────────────────────
class _ListView extends StatelessWidget {
  final List<PlantSearch> items;
  final void Function(PlantSearch) onTap;
  const _ListView({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _ListCard(item: items[i], onTap: () => onTap(items[i])),
    );
  }
}

class _ListCard extends StatelessWidget {
  final PlantSearch item;
  final VoidCallback onTap;
  const _ListCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8ECE6)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.025), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(File(item.imageUrl), width: 62, height: 62, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(width: 62, height: 62, color: AppColors.greenBg,
                      child: const Icon(Icons.eco_rounded, color: AppColors.green))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.plantName,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text)),
                  const SizedBox(height: 2),
                  Text(_relDate(item.dateTime),
                      style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(item.isHealthy ? Icons.check_circle : Icons.warning_rounded,
                          size: 12, color: item.isHealthy ? AppColors.greenDark : AppColors.disease),
                      const SizedBox(width: 4),
                      Text(item.isHealthy ? 'Plante saine' : 'Maladie détectée',
                          style: GoogleFonts.poppins(fontSize: 11,
                              color: item.isHealthy ? AppColors.greenDark : AppColors.disease,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dialog détail
// ─────────────────────────────────────────────────────────────────────────────
class _DetailsDialog extends StatelessWidget {
  final PlantSearch item;
  const _DetailsDialog({required this.item});

  @override
  Widget build(BuildContext context) {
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
                child: Image.file(File(item.imageUrl), fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.greenBg,
                        child: const Icon(Icons.eco, size: 48, color: AppColors.green))),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.plantName,
                        style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.greenDark)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.schedule, size: 12, color: AppColors.grey),
                      const SizedBox(width: 4),
                      Text(_relDate(item.dateTime),
                          style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey)),
                      const Spacer(),
                      _StatusBadge(isHealthy: item.isHealthy),
                    ]),
                    if (!item.isHealthy) ...[
                      if (item.symptoms?.isNotEmpty == true) ...[
                        const SizedBox(height: 14), const Divider(),
                        _Section(emoji: '🌿', title: 'Symptômes', text: item.symptoms!),
                      ],
                      if (item.precautions?.isNotEmpty == true)
                        _Section(emoji: '🛡️', title: 'Préventions', text: item.precautions!),
                      if (item.solutions?.isNotEmpty == true)
                        _Section(emoji: '💊', title: 'Traitements', text: item.solutions!),
                    ],
                    if (item.isHealthy) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(10)),
                        child: Row(children: [
                          const Icon(Icons.check_circle, color: AppColors.greenDark, size: 18),
                          const SizedBox(width: 8),
                          Text('Aucune maladie détectée',
                              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.greenDark, fontWeight: FontWeight.w500)),
                        ]),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: _ShareBtn(item: item)),
                      const SizedBox(width: 8),
                      Expanded(child: _PdfBtn(item: item)),
                    ]),
                    const SizedBox(height: 8),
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

class _Section extends StatelessWidget {
  final String emoji;
  final String title;
  final String text;
  const _Section({required this.emoji, required this.title, required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$emoji $title',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text)),
          const SizedBox(height: 4),
          ...text.split(',').map((s) => Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('• ', style: TextStyle(color: AppColors.grey)),
              Expanded(child: Text(s.trim(), style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey))),
            ]),
          )),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isHealthy;
  const _StatusBadge({required this.isHealthy});
  @override
  Widget build(BuildContext context) {
    final color = isHealthy ? AppColors.greenDark : AppColors.disease;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(isHealthy ? Icons.check_circle : Icons.warning_rounded, size: 12, color: color),
        const SizedBox(width: 4),
        Text(isHealthy ? 'Saine' : 'Malade',
            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
      ]),
    );
  }
}

class _ShareBtn extends StatelessWidget {
  final PlantSearch item;
  const _ShareBtn({required this.item});
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.share, size: 15),
      label: Text('Partager', style: GoogleFonts.poppins(fontSize: 12)),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.greenDark,
        side: const BorderSide(color: AppColors.greenDark),
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: () async {
        final content = StringBuffer()
          ..writeln('Plante : ${item.plantName} (${item.isHealthy ? "Saine" : "Malade"})')
          ..writeln('Date : ${item.dateTime.substring(0, 16)}');
        if (!item.isHealthy) {
          if (item.symptoms?.isNotEmpty == true) content.writeln('Symptômes : ${item.symptoms}');
          if (item.solutions?.isNotEmpty == true) content.writeln('Traitements : ${item.solutions}');
        }
        await Share.share(content.toString(), subject: 'Résultat identification plante');
      },
    );
  }
}

class _PdfBtn extends StatelessWidget {
  final PlantSearch item;
  const _PdfBtn({required this.item});
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.picture_as_pdf, size: 15),
      label: Text('PDF', style: GoogleFonts.poppins(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.greenDark,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 0,
      ),
      onPressed: () async {
        try {
          final dir = await getTemporaryDirectory();
          final safeName = item.plantName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
          final doc = pw.Document();
          doc.addPage(pw.Page(
            margin: const pw.EdgeInsets.all(32),
            build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('Identification de plante', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
              pw.Divider(color: PdfColors.green300),
              pw.SizedBox(height: 8),
              pw.Text('Plante : ${item.plantName}', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
              pw.Text('État : ${item.isHealthy ? "Saine" : "Malade"}'),
              pw.Text('Date : ${item.dateTime.substring(0, 16)}'),
              if (!item.isHealthy) ...[
                pw.SizedBox(height: 12),
                if (item.symptoms?.isNotEmpty == true) ...[
                  pw.Text('Symptômes :', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(item.symptoms!),
                  pw.SizedBox(height: 8),
                ],
                if (item.solutions?.isNotEmpty == true) ...[
                  pw.Text('Traitements :', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(item.solutions!),
                ],
              ],
            ]),
          ));
          final path = '${dir.path}/${safeName}_result.pdf';
          await File(path).writeAsBytes(await doc.save());
          await Share.shareXFiles([XFile(path)], text: 'Résultat : ${item.plantName}');
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur PDF : $e')));
        }
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper icône bouton
// ─────────────────────────────────────────────────────────────────────────────
class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE7EDE5)),
        ),
        child: Icon(icon, size: 17, color: AppColors.text),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date relative (partagée)
// ─────────────────────────────────────────────────────────────────────────────
String _relDate(String dateTime) {
  try {
    final date = DateTime.parse(dateTime.replaceAll(' ', 'T'));
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
    return dateTime.length >= 10 ? dateTime.substring(0, 10) : dateTime;
  } catch (_) { return dateTime.length >= 10 ? dateTime.substring(0, 10) : dateTime; }
}
