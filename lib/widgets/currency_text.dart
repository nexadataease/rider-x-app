import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Widget currencyText({
  required double? amount,
  String? precedingText = "",
  String? trailingText = "",
  TextStyle style = const TextStyle(
    color: Colors.black,
    fontSize: 12,
    fontWeight: FontWeight.bold,
  ),
  TextStyle? decimalStyle,
  String? currency = "NGN",
}) {
  final formatted = formatAmount(amount, currency);
  
  if (decimalStyle != null && formatted.contains('.')) {
    final parts = formatted.split('.');
    return RichText(
      textAlign: TextAlign.start,
      text: TextSpan(
        text: '$precedingText${parts[0]}',
        style: style,
        children: [
          TextSpan(
            text: '.${parts[1]}',
            style: decimalStyle,
          ),
          if (trailingText != null && trailingText.isNotEmpty)
            TextSpan(text: ' $trailingText', style: style),
        ],
      ),
    );
  }

  return RichText(
    textAlign: TextAlign.start,
    text: TextSpan(
      text: '$precedingText$formatted $trailingText',
      style: style,
    ),
  );
}

String formatAmount(double? amount, [String? currency = '']) {
  var formatter = NumberFormat("#,##0.00", "en_US");
  return "${getCurrencySymbol(currency)} ${formatter.format(amount)}";
}

String getCurrencySymbol(String? currency) {
  if (currency == null || currency.trim().isEmpty) return "";

  final code = currency.toUpperCase().trim();

  switch (code) {
    case "USD":
      return "\u{0024}"; // $ - US Dollar
    case "GBP":
      return "\u{00A3}"; // £ - British Pound
    case "EUR":
      return "\u{20AC}"; // € - Euro
    case "NGN":
      return "\u{20A6}"; // ₦ - Nigerian Naira
    case "HUF":
      return "Ft"; // Hungarian Forint
    case "CAD":
      return "CA\u{0024}"; // CA$ - Canadian Dollar
    case "JPY":
      return "\u{00A5}"; // ¥ - Japanese Yen
    case "XAF":
      return "FCFA"; // Central African CFA Franc
    case "XOF":
      return "CFA"; // West African CFA Franc
    case "GHS":
      return "GH\u{20B5}"; // GH₵ - Ghanaian Cedi
    default:
      return code;
  }
}

