import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Données : maladies courantes
// ─────────────────────────────────────────────────────────────────────────────
class _Disease {
  final String name;
  final String emoji;
  final String plantType;
  final String symptoms;
  final String treatment;
  final String season;
  final Color color;

  const _Disease({
    required this.name,
    required this.emoji,
    required this.plantType,
    required this.symptoms,
    required this.treatment,
    required this.season,
    required this.color,
  });
}

const _diseases = [
  _Disease(
    name: 'Oïdium',
    emoji: '🤍',
    plantType: 'Tomate, Concombre, Blé',
    symptoms: 'Taches blanches poudreuses sur les feuilles et tiges. Les feuilles se crispent et jaunissent progressivement.',
    treatment: 'Soufre en poudre, bicarbonate de soude dilué, fongicide à base de potassium.',
    season: 'Été',
    color: Color(0xFF5C7A9E),
  ),
  _Disease(
    name: 'Mildiou',
    emoji: '🟫',
    plantType: 'Tomate, Vigne, Pomme de terre',
    symptoms: 'Taches huileuses jaune-brun sur le dessus des feuilles, duvet blanc-grisâtre dessous.',
    treatment: 'Bouillie bordelaise, fongicide à base de cuivre, retrait des feuilles atteintes.',
    season: 'Printemps / Automne',
    color: Color(0xFF7B5E3A),
  ),
  _Disease(
    name: 'Rouille',
    emoji: '🟠',
    plantType: 'Olivier, Rosier, Haricot',
    symptoms: 'Pustules orange ou rouille sur le dessous des feuilles. Défoliation précoce.',
    treatment: 'Fongicide au soufre, cuivre, élimination des feuilles tombées.',
    season: 'Printemps',
    color: Color(0xFFB85C1A),
  ),
  _Disease(
    name: 'Alternariose',
    emoji: '⚫',
    plantType: 'Tomate, Carotte, Chou',
    symptoms: 'Taches brunes à noires avec halo jaune, souvent concentriques.',
    treatment: 'Fongicides à base de mancozèbe, rotation des cultures.',
    season: 'Été / Automne',
    color: Color(0xFF3A3A3A),
  ),
  _Disease(
    name: 'Anthracnose',
    emoji: '🌑',
    plantType: 'Olivier, Haricot, Fraise',
    symptoms: 'Taches brunes enfoncées, fruits pourris, tiges noircies.',
    treatment: 'Bouillie bordelaise, taille des parties atteintes, fongicides au cuivre.',
    season: 'Automne / Hiver',
    color: Color(0xFF2D5214),
  ),
  _Disease(
    name: 'Verticilliose',
    emoji: '🟡',
    plantType: 'Tomate, Fraise, Aubergine',
    symptoms: 'Jaunissement et flétrissement des feuilles à partir du bas, vaisseaux brunis.',
    treatment: 'Pas de traitement curatif — rotation des cultures, variétés résistantes.',
    season: 'Toute l\'année',
    color: Color(0xFF8A7A12),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Données : astuces saisonnières
// ─────────────────────────────────────────────────────────────────────────────
class _Tip {
  final String season;
  final String emoji;
  final Color color;
  final List<String> tips;
  const _Tip({required this.season, required this.emoji, required this.color, required this.tips});
}

const _tips = [
  _Tip(
    season: 'Printemps',
    emoji: '🌸',
    color: Color(0xFFD45FA0),
    tips: [
      'Surveillez l\'oïdium dès les premières chaleurs',
      'Traitez à la bouillie bordelaise avant les pluies',
      'Inspectez les jeunes pousses chaque semaine',
    ],
  ),
  _Tip(
    season: 'Été',
    emoji: '☀️',
    color: Color(0xFFE07A10),
    tips: [
      'Arrosez en soirée pour éviter les brûlures et champignons',
      'L\'oïdium est très actif — surveillez les cucurbitacées',
      'Évitez de mouiller le feuillage lors des arrosages',
    ],
  ),
  _Tip(
    season: 'Automne',
    emoji: '🍂',
    color: Color(0xFF9B6B1A),
    tips: [
      'Ramassez toutes les feuilles tombées (source de spores)',
      'Taillez les branches atteintes avant l\'hiver',
      'Appliquez un traitement préventif après les vendanges',
    ],
  ),
  _Tip(
    season: 'Hiver',
    emoji: '❄️',
    color: Color(0xFF3A7BBF),
    tips: [
      'Traitez à l\'huile de paraffine pour les cochenilles',
      'Désinfectez vos outils de taille',
      'Préparez vos plans de rotation des cultures',
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────
class DiscoveriesPage extends StatefulWidget {
  const DiscoveriesPage({Key? key}) : super(key: key);

  @override
  State<DiscoveriesPage> createState() => _DiscoveriesPageState();
}

class _DiscoveriesPageState extends State<DiscoveriesPage> {
  _Disease? _selected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : AppColors.background,
      body: SafeArea(
        child: _selected != null
            ? _DiseaseDetail(disease: _selected!, onBack: () => setState(() => _selected = null))
            : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Text('Découvertes',
                              style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.text)),
                          const SizedBox(height: 2),
                          Text('Maladies & conseils pratiques',
                              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey)),
                          const SizedBox(height: 20),

                          // Section galerie maladies
                          _SectionHeader(emoji: '🔬', title: 'Galerie des maladies'),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),

                  // Grid des maladies
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => _DiseaseCard(
                          disease: _diseases[i],
                          onTap: () => setState(() => _selected = _diseases[i]),
                        ),
                        childCount: _diseases.length,
                      ),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.1,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                    ),
                  ),

                  // Section astuces saisonnières
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionHeader(emoji: '📅', title: 'Astuces saisonnières'),
                          const SizedBox(height: 12),
                          ..._tips.map((t) => _TipCard(tip: t)),
                          const SizedBox(height: 8),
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
// Card maladie (grille)
// ─────────────────────────────────────────────────────────────────────────────
class _DiseaseCard extends StatelessWidget {
  final _Disease disease;
  final VoidCallback onTap;
  const _DiseaseCard({required this.disease, required this.onTap});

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header coloré
            Container(
              height: 52,
              decoration: BoxDecoration(
                color: disease.color.withOpacity(0.12),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Center(
                child: Text(disease.emoji, style: const TextStyle(fontSize: 28)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(disease.name,
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)),
                    Text(disease.plantType,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 10, color: AppColors.grey)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: disease.color.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(disease.season,
                          style: GoogleFonts.poppins(fontSize: 9, color: disease.color, fontWeight: FontWeight.w600)),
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
// Détail maladie
// ─────────────────────────────────────────────────────────────────────────────
class _DiseaseDetail extends StatelessWidget {
  final _Disease disease;
  final VoidCallback onBack;
  const _DiseaseDetail({required this.disease, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec back
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(color: disease.color.withOpacity(0.12)),
            child: Stack(
              children: [
                Center(child: Text(disease.emoji, style: const TextStyle(fontSize: 64))),
                Positioned(
                  top: 10, left: 10,
                  child: GestureDetector(
                    onTap: onBack,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.text),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(disease.name,
                      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.text))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: disease.color.withOpacity(0.12), borderRadius: BorderRadius.circular(999)),
                    child: Text(disease.season,
                        style: GoogleFonts.poppins(fontSize: 11, color: disease.color, fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 4),
                Text('Affecte : ${disease.plantType}',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey)),
                const SizedBox(height: 20),
                _DetailSection(icon: Icons.visibility_rounded, color: const Color(0xFF5C7A9E),
                    title: 'Symptômes', text: disease.symptoms),
                const SizedBox(height: 16),
                _DetailSection(icon: Icons.healing_rounded, color: AppColors.greenDark,
                    title: 'Traitements', text: disease.treatment),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String text;
  const _DetailSection({required this.icon, required this.color, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 7),
            Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
          ]),
          const SizedBox(height: 8),
          Text(text, style: GoogleFonts.poppins(fontSize: 12.5, color: AppColors.grey, height: 1.6)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card astuce saisonnière
// ─────────────────────────────────────────────────────────────────────────────
class _TipCard extends StatefulWidget {
  final _Tip tip;
  const _TipCard({required this.tip});
  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.tip;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _expanded ? t.color.withOpacity(0.4) : const Color(0xFFE8ECE6)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.025), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: t.color.withOpacity(0.12), shape: BoxShape.circle),
                  child: Center(child: Text(t.emoji, style: const TextStyle(fontSize: 18))),
                ),
                const SizedBox(width: 12),
                Text(t.season,
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
                const Spacer(),
                Icon(_expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.grey, size: 20),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              ...t.tips.map((tip) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.check_circle_outline_rounded, size: 14, color: t.color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tip, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey, height: 1.5))),
                ]),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header section
// ─────────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String emoji;
  final String title;
  const _SectionHeader({required this.emoji, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(title,
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
      ],
    );
  }
}
