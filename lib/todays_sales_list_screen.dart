import 'package:flutter/material.dart';

class TodaysSalesListScreen extends StatelessWidget {
  const TodaysSalesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Fetch and display today's sales from SQLite
    return Scaffold(
      appBar: AppBar(title: const Text('आज की बिक्री')),
      body: const Center(
        child: Text('आज की बिक्री की लिस्ट यहाँ दिखेगी'),
      ),
    );
  }
}
