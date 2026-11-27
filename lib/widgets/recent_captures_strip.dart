import 'dart:io';
import 'package:flutter/material.dart';
import '../firebase_helper.dart';
import '../theme/app_theme.dart';

// Nombre de cards visibles simultanément (décimal = aperçu de la suivante)
const double _kVisibleCards = 2.3;
// Espacement entre les cards
const double _kGap = 10.0;
// Padding horizontal interne de la liste
const double _kListPadding = 12.0;

class RecentCapturesStrip extends StatefulWidget {
  final void Function(PlantSearch item)? onTap;

  const RecentCapturesStrip({Key? key, this.onTap}) : super(key: key);

  @override
  State<RecentCapturesStrip> createState() => RecentCapturesStripState();
}

class RecentCapturesStripState extends State<RecentCapturesStrip> {
  late Future<List<PlantSearch>> _future;

  @override
  void initState() {
    super.initState();
    _future = FirebaseHelper.getAllSearches();
  }

  void refresh() {
    setState(() {
      _future = FirebaseHelper.getAllSearches();
    });
  }

  /// Calcule la largeur d'une card pour afficher [_kVisibleCards] cards.
  double _cardWidth(double availableWidth) {
    final totalGaps = (_kVisibleCards - 1) * _kGap;
    final totalPadding = _kListPadding * 2;
    return (availableWidth - totalPadding - totalGaps) / _kVisibleCards;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cw = _cardWidth(constraints.maxWidth);
        // Hauteur de la card : image (70% de la largeur) + zone texte fixe
        final imageH = cw * 0.70;
        const textH = 52.0;
        const verticalPadding = 16.0;
        final stripH = imageH + textH + verticalPadding;

        return FutureBuilder<List<PlantSearch>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _shell(
                stripHeight: stripH,
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              );
            }

            final items = snapshot.data ?? [];

            if (items.isEmpty) {
              return _shell(
                stripHeight: stripH,
                child: Opacity(
                  opacity: 0.45,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: _kListPadding, vertical: 8),
                    itemCount: _kVisibleCards.ceil(),
                    itemBuilder: (_, __) => _EmptyCard(
                      width: cw,
                      imageHeight: imageH,
                    ),
                  ),
                ),
              );
            }

            return _shell(
              stripHeight: stripH,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: _kListPadding, vertical: 8),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: _kGap),
                itemBuilder: (context, index) => _CaptureCard(
                  item: items[index],
                  width: cw,
                  imageHeight: imageH,
                  onTap: widget.onTap,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _shell({required double stripHeight, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history_rounded, size: 15,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 5),
            Text(
              'Captures récentes',
              style: AppTextStyles.labelMedium.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(height: stripHeight, child: child),
      ],
    );
  }
}

// ── Card vide (placeholder) ──────────────────────────────────────────────────

class _EmptyCard extends StatelessWidget {
  final double width;
  final double imageHeight;

  const _EmptyCard({required this.width, required this.imageHeight});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      margin: const EdgeInsets.only(right: _kGap),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant, width: 1.2),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
            child: Container(
              width: width,
              height: imageHeight,
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(Icons.image_outlined,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  size: width * 0.35),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Aucune\ncapture',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Card réelle ──────────────────────────────────────────────────────────────

class _CaptureCard extends StatelessWidget {
  final PlantSearch item;
  final double width;
  final double imageHeight;
  final void Function(PlantSearch)? onTap;

  const _CaptureCard({
    required this.item,
    required this.width,
    required this.imageHeight,
    this.onTap,
  });

  bool get _isNetworkUrl =>
      item.imageUrl.startsWith('http://') ||
      item.imageUrl.startsWith('https://');

  Widget _buildImage() {
    const radius = BorderRadius.only(
      topLeft: Radius.circular(10),
      topRight: Radius.circular(10),
    );
    final errorBox = Container(
      width: width,
      height: imageHeight,
      color: AppColors.primary900,
      child: const Icon(Icons.broken_image, color: Colors.white54, size: 24),
    );

    if (_isNetworkUrl) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.network(
          item.imageUrl,
          width: width,
          height: imageHeight,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => errorBox,
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return Container(
              width: width,
              height: imageHeight,
              color: AppColors.primary900,
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white54,
                    value: progress.expectedTotalBytes != null
                        ? progress.cumulativeBytesLoaded /
                            progress.expectedTotalBytes!
                        : null,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: Image.file(
        File(item.imageUrl),
        width: width,
        height: imageHeight,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => errorBox,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHealthy = item.isHealthy;

    return GestureDetector(
      onTap: () => onTap?.call(item),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.93),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isHealthy ? AppColors.primary200 : AppColors.disease.withOpacity(0.4),
            width: 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildImage(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.plantName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B5E20),
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          isHealthy
                              ? Icons.check_circle
                              : Icons.warning_amber,
                          size: 13,
                          color: isHealthy ? AppColors.healthy : AppColors.disease,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            isHealthy ? 'Saine' : 'Malade',
                            style: TextStyle(
                              fontSize: 11,
                              color: isHealthy
                                  ? AppColors.healthy
                                  : AppColors.disease,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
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
