import 'package:flutter/material.dart';

import 'app_network_image.dart';

/// Banner cu imagine si text peste ea (New collection, Top collection,
/// promo pe categorii). Textul poate fi aliniat la stanga sau la dreapta.
class PromoBannerCard extends StatelessWidget {
  const PromoBannerCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.label = '',
    this.height = 160,
    this.alignRight = false,
    this.textWidthFactor = 0.6,
    this.onTap,
  });

  final String imageUrl;
  final String label;
  final String title;
  final double height;
  final bool alignRight;

  /// Cat din latimea bannerului poate ocupa textul.
  final double textWidthFactor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final alignment = alignRight ? Alignment.centerRight : Alignment.centerLeft;
    final crossAxis =
        alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(url: imageUrl),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: alignRight
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    end: alignRight
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    colors: const [Color(0xB3000000), Color(0x00000000)],
                  ),
                ),
              ),
              Align(
                alignment: alignment,
                child: FractionallySizedBox(
                  widthFactor: textWidthFactor,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: crossAxis,
                      children: [
                        if (label.isNotEmpty)
                          Text(
                            label,
                            textAlign:
                                alignRight ? TextAlign.right : TextAlign.left,
                            style: const TextStyle(
                              color: Color(0xDDFFFFFF),
                              fontSize: 12,
                              letterSpacing: 0.5,
                            ),
                          ),
                        if (label.isNotEmpty) const SizedBox(height: 6),
                        Text(
                          title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textAlign:
                              alignRight ? TextAlign.right : TextAlign.left,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
