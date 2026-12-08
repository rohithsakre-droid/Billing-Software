class PdfLayoutConfig {
  static const double defaultTopMargin = 24.0;
  static const double defaultRowPadding = 5.0;
  static const List<double> defaultColWidths = [
    0.5, // #
    3.4, // Item name
    1.1, // HSN/SAC
    1.0, // Quantity
    0.9, // Unit
    1.5, // Price/Unit
    1.5, // GST
    1.6, // Amount
  ];

  static const List<String> columnLabels = [
    '#',
    'Item',
    'HSN',
    'Qty',
    'Unit',
    'Price',
    'GST',
    'Amount',
  ];

  final double topMargin;
  final double rowPadding;
  final List<double> colWidths;

  const PdfLayoutConfig({
    this.topMargin = defaultTopMargin,
    this.rowPadding = defaultRowPadding,
    this.colWidths = defaultColWidths,
  });

  PdfLayoutConfig copyWith({
    double? topMargin,
    double? rowPadding,
    List<double>? colWidths,
  }) {
    return PdfLayoutConfig(
      topMargin: topMargin ?? this.topMargin,
      rowPadding: rowPadding ?? this.rowPadding,
      colWidths: colWidths ?? List<double>.from(this.colWidths),
    );
  }

  PdfLayoutConfig withColumnWidth(int index, double width) {
    final updated = List<double>.from(colWidths);
    if (index >= 0 && index < updated.length) {
      updated[index] = width.clamp(0.3, 6.0);
    }
    return copyWith(colWidths: updated);
  }

  String encodeColWidths() =>
      colWidths.map((w) => w.toStringAsFixed(2)).join(',');

  static List<double> decodeColWidths(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return List<double>.from(defaultColWidths);
    }
    final parts = raw.split(',');
    if (parts.length != defaultColWidths.length) {
      return List<double>.from(defaultColWidths);
    }
    final parsed = <double>[];
    for (int i = 0; i < parts.length; i++) {
      final v = double.tryParse(parts[i].trim());
      if (v == null || v <= 0) {
        return List<double>.from(defaultColWidths);
      }
      parsed.add(v.clamp(0.3, 6.0));
    }
    return parsed;
  }
}
