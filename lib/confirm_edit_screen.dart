import 'package:flutter/material.dart';
import 'sale_extractor.dart';
import 'db_helper.dart';

class ConfirmEditScreen extends StatefulWidget {
  final String rawText;
  final SaleExtractionResult extractionResult;
  const ConfirmEditScreen({super.key, required this.rawText, required this.extractionResult});

  @override
  State<ConfirmEditScreen> createState() => _ConfirmEditScreenState();
}

class _ConfirmEditScreenState extends State<ConfirmEditScreen> {
  late List<SaleItem> items;
  late int? totalAmount;
  late bool valid;

  @override
  void initState() {
    super.initState();
    items = List.from(widget.extractionResult.items);
    totalAmount = widget.extractionResult.totalAmount;
    valid = widget.extractionResult.valid;
  }

  @override
  Widget build(BuildContext context) {
    final hasInvalid = items.any((item) => item.itemName.isEmpty || item.quantity <= 0 || item.unit.isEmpty) || totalAmount == null || totalAmount! <= 0;
    return Scaffold(
      appBar: AppBar(title: const Text('पुष्टि और संपादन')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('सभी फ़ील्ड संपादन योग्य हैं।', style: TextStyle(fontSize: 16)),
            if (!widget.extractionResult.valid)
              const Text('कुछ जानकारी गायब है, कृपया सही करें।', style: TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, idx) {
                  final item = items[idx];
                  return Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: item.itemName,
                          decoration: InputDecoration(
                            labelText: 'आइटम',
                            errorText: item.itemName.isEmpty ? 'आवश्यक' : null,
                          ),
                          style: TextStyle(color: item.itemName.isEmpty ? Colors.red : null),
                          onChanged: (val) => setState(() => item.itemName = val),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 60,
                        child: TextFormField(
                          initialValue: item.quantity.toString(),
                          decoration: InputDecoration(
                            labelText: 'मात्रा',
                            errorText: item.quantity <= 0 ? 'आवश्यक' : null,
                          ),
                          style: TextStyle(color: item.quantity <= 0 ? Colors.red : null),
                          keyboardType: TextInputType.number,
                          onChanged: (val) => setState(() => item.quantity = double.tryParse(val) ?? 0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 60,
                        child: TextFormField(
                          initialValue: item.unit,
                          decoration: InputDecoration(
                            labelText: 'इकाई',
                            errorText: item.unit.isEmpty ? 'आवश्यक' : null,
                          ),
                          style: TextStyle(color: item.unit.isEmpty ? Colors.red : null),
                          onChanged: (val) => setState(() => item.unit = val),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => items.removeAt(idx)),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('कुल राशि:', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: totalAmount?.toString() ?? '',
                    decoration: InputDecoration(
                      errorText: (totalAmount == null || totalAmount! <= 0) ? 'आवश्यक' : null,
                    ),
                    style: TextStyle(color: (totalAmount == null || totalAmount! <= 0) ? Colors.red : null),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => setState(() => totalAmount = int.tryParse(val)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: !hasInvalid
                  ? () async {
                      // Save to SQLite
                      final db = await DBHelper().db;
                      final now = DateTime.now();
                      final saleId = await db.insert('sales', {
                        'date': now.toIso8601String().substring(0, 10),
                        'time': now.toIso8601String().substring(11, 19),
                        'total_amount': totalAmount,
                        'raw_text': widget.rawText,
                      });
                      for (final item in items) {
                        await db.insert('sale_items', {
                          'sale_id': saleId,
                          'item_name': item.itemName,
                          'quantity': item.quantity,
                          'unit': item.unit,
                        });
                      }
                      if (context.mounted) {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      }
                    }
                  : null,
              child: const Text('सेव करें'),
            ),
            if (hasInvalid)
              const Text('सभी फ़ील्ड भरना अनिवार्य है।', style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
