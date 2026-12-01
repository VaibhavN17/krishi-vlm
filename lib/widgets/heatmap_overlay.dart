import 'dart:io';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

/// Displays the 1:1 center-cropped leaf photo with an optional 4x4 occlusion heatmap.
class HeatmapOverlay extends StatelessWidget {
  final String imagePath;
  final List<List<double>>? heatmap;
  final bool showHeatmap;
  final bool isComputing;
  final double borderRadius;

  const HeatmapOverlay({
    super.key,
    required this.imagePath,
    this.heatmap,
    this.showHeatmap = false,
    this.isComputing = false,
    this.borderRadius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final file = File(imagePath);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (file.existsSync())
                  Image.file(
                    file,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        _missingImagePlaceholder(context),
                  )
                else
                  _missingImagePlaceholder(context),
                if (showHeatmap && heatmap != null && heatmap!.length == 4)
                  CustomPaint(
                    painter: _OcclusionGridPainter(heatmap: heatmap!),
                  ),
                if (isComputing)
                  Container(
                    color: Colors.black.withValues(alpha: 0.55),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: scheme.secondary),
                          const SizedBox(height: 12),
                          Text(
                            l10n.computingHeatmap,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (showHeatmap && heatmap != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'AI Focus:',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.aiFocusLow,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0x3338BDF8),
                        Color(0xAAF59E0B),
                        Color(0xDDF97316),
                        Color(0xEEEF4444),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.aiFocusHigh,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _missingImagePlaceholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_outlined,
              size: 44,
              color: Theme.of(context).hintColor,
            ),
            const SizedBox(height: 8),
            Text(
              'Leaf image unavailable',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _OcclusionGridPainter extends CustomPainter {
  final List<List<double>> heatmap;

  _OcclusionGridPainter({required this.heatmap});

  @override
  void paint(Canvas canvas, Size size) {
    const gridSize = 4;
    final cellW = size.width / gridSize;
    final cellH = size.height / gridSize;

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = Colors.white.withValues(alpha: 0.24);

    for (var r = 0; r < gridSize; r++) {
      final row = heatmap[r];
      if (row.length < gridSize) continue;
      for (var c = 0; c < gridSize; c++) {
        final intensity = row[c].clamp(0.0, 1.0);
        final rect = Rect.fromLTWH(c * cellW, r * cellH, cellW, cellH);

        final fillPaint = Paint()
          ..style = PaintingStyle.fill
          ..color = _heatColor(intensity);
        canvas.drawRect(rect, fillPaint);
        canvas.drawRect(rect, borderPaint);

        if (intensity >= 0.45) {
          final tp = TextPainter(
            text: TextSpan(
              text: '${(intensity * 100).round()}%',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                shadows: const [
                  Shadow(color: Colors.black87, blurRadius: 4),
                ],
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();

          tp.paint(
            canvas,
            Offset(
              rect.center.dx - tp.width / 2,
              rect.center.dy - tp.height / 2,
            ),
          );
        }
      }
    }
  }

  Color _heatColor(double v) {
    if (v <= 0.05) {
      return const Color(0xFF38BDF8).withValues(alpha: 0.06);
    }
    if (v < 0.4) {
      final t = (v - 0.05) / 0.35;
      return Color.lerp(
        const Color(0xFF38BDF8).withValues(alpha: 0.16),
        const Color(0xFFF59E0B).withValues(alpha: 0.45),
        t,
      )!;
    }
    if (v < 0.75) {
      final t = (v - 0.4) / 0.35;
      return Color.lerp(
        const Color(0xFFF59E0B).withValues(alpha: 0.45),
        const Color(0xFFF97316).withValues(alpha: 0.62),
        t,
      )!;
    }
    final t = (v - 0.75) / 0.25;
    return Color.lerp(
      const Color(0xFFF97316).withValues(alpha: 0.62),
      const Color(0xFFEF4444).withValues(alpha: 0.74),
      t,
    )!;
  }

  @override
  bool shouldRepaint(covariant _OcclusionGridPainter oldDelegate) {
    return oldDelegate.heatmap != heatmap;
  }
}
