import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';

class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    required this.currency,
    this.fontSize = 15,
  });

  final double price;
  final String currency;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      formatPrice(price, currency),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      ),
    );
  }
}
