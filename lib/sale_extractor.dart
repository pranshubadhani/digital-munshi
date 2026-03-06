// Rule-based extraction for Hindi sales entry
// Follows MVP spec: Hindi numbers, units, items, price

class SaleItem {
  String itemName;
  double quantity;
  String unit;
  SaleItem({required this.itemName, required this.quantity, required this.unit});
}

class SaleExtractionResult {
  List<SaleItem> items;
  int? totalAmount;
  bool valid;
  String? error;
  SaleExtractionResult({required this.items, this.totalAmount, this.valid = true, this.error});
}

class SaleExtractor {
  static const Map<String, double> hindiNumbers = {
    'एक': 1,
    'दो': 2,
    'तीन': 3,
    'आधा': 0.5,
    'पाव': 0.25,
    'सवा': 1.25,
    'चार': 4,
    'पांच': 5,
    'छह': 6,
    'सात': 7,
    'आठ': 8,
    'नौ': 9,
    'दस': 10,
  };

  static const List<String> units = [
    'kg', 'किलो', 'ग्राम', 'litre', 'लीटर', 'packet', 'पीस'
  ];

  static const List<String> itemsList = [
    'चावल', 'आटा', 'तेल', 'चीनी', 'दाल', 'बिस्किट'
  ];

  static const List<String> priceKeywords = [
    'total', 'टोटल', 'कुल', 'रुपये', 'रुपया', '₹'
  ];

  static double? parseHindiNumber(String word) {
    if (hindiNumbers.containsKey(word)) return hindiNumbers[word];
    // Try parsing as digit
    return double.tryParse(word);
  }

  static SaleExtractionResult extract(String rawText) {
    final words = rawText.split(RegExp(r'[\s,]+'));
    List<SaleItem> items = [];
    int? totalAmount;
    String? lastItem;
    double? lastQty;
    String? lastUnit;
    for (int i = 0; i < words.length; i++) {
      final w = words[i];
      // Quantity + unit
      final qty = parseHindiNumber(w);
      if (qty != null && i + 1 < words.length && units.contains(words[i + 1])) {
        lastQty = qty;
        lastUnit = words[i + 1];
        // Look for item nearby
        for (int j = i + 2; j < (i + 5) && j < words.length; j++) {
          if (itemsList.any((item) => words[j].contains(item))) {
            lastItem = itemsList.firstWhere((item) => words[j].contains(item));
            items.add(SaleItem(itemName: lastItem, quantity: lastQty, unit: lastUnit!));
            break;
          }
        }
      }
      // Price
      if (priceKeywords.contains(w)) {
        // Look for number nearby
        for (int j = i + 1; j < (i + 4) && j < words.length; j++) {
          final amt = int.tryParse(words[j]);
          if (amt != null) {
            totalAmount = amt;
            break;
          }
        }
      }
    }
    // Fallback: mark invalid if missing item or price
    bool valid = items.isNotEmpty && totalAmount != null;
    String? error;
    if (!valid) error = 'Missing item or price';
    return SaleExtractionResult(items: items, totalAmount: totalAmount, valid: valid, error: error);
  }
}
