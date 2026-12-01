import 'package:flutter/material.dart';

/// Theme-adaptive pathology advisory card with 18sp readable body text.
class AdvisoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final String? body;
  final List<String> bullets;
  final String? subheading;
  final Widget? child;
  final bool highlighted;

  const AdvisoryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    this.body,
    this.bullets = const [],
    this.subheading,
    this.child,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final background = highlighted
        ? accentColor.withValues(alpha: 0.11)
        : scheme.surface;
    final borderColor = highlighted
        ? accentColor.withValues(alpha: 0.6)
        : Theme.of(context).dividerColor;

    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: highlighted ? 1.5 : 1.1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (subheading != null && subheading!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subheading!,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (body != null && body!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              body!,
              style: textTheme.bodyLarge,
            ),
          ],
          if (bullets.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...bullets.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 9),
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (child != null) ...[
            const SizedBox(height: 12),
            child!,
          ],
        ],
      ),
    );
  }
}
