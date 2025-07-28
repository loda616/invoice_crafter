import 'package:flutter/animation.dart' show Color;

enum InvoiceTemplate {
  modern,
  classic,
  minimal,
  colorful,
  professional
}

class InvoiceTheme {
  final InvoiceTemplate template;
  final Color primaryColor;
  final Color secondaryColor;
  final String fontFamily;
  final bool showLogo;
  final bool showBankDetails;
  final bool showTaxId;

  InvoiceTheme({
    required this.template,
    required this.primaryColor,
    required this.secondaryColor,
    required this.fontFamily,
    this.showLogo = true,
    this.showBankDetails = true,
    this.showTaxId = true,
  });
}