import 'package:flutter/material.dart';

const Map<String, String> _currencySymbols = {
  'USD': r'$',
  'EUR': '€',
  'GBP': '£',
};

/// Formateaza pretul: 39.99 + USD -> "$39.99".
String formatPrice(double price, String currency) {
  final value = price.toStringAsFixed(2);
  final symbol = _currencySymbols[currency.toUpperCase()];
  return symbol != null ? '$symbol$value' : '$value $currency';
}

/// Transforma un sir de forma "#RRGGBB" sau "#AARRGGBB" intr-o culoare.
Color parseHexColor(String hex, {Color fallback = Colors.grey}) {
  var value = hex.replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';
  final parsed = int.tryParse(value, radix: 16);
  return parsed == null ? fallback : Color(parsed);
}
