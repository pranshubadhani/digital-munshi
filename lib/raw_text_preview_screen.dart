
import 'package:flutter/material.dart';
import 'sale_extractor.dart';
import 'confirm_edit_screen.dart';

class RawTextPreviewScreen extends StatelessWidget {
  final String rawText;
  const RawTextPreviewScreen({super.key, required this.rawText});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('रिकॉर्डिंग का परिणाम')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('पहले कच्चा टेक्स्ट दिखाएँ:', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[200],
              child: Text(rawText, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Extract sale info and go to confirm/edit
                final extraction = SaleExtractor.extract(rawText);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ConfirmEditScreen(
                      rawText: rawText,
                      extractionResult: extraction,
                    ),
                  ),
                );
              },
              child: const Text('आगे बढ़ें'),
            ),
          ],
        ),
      ),
    );
  }
}
