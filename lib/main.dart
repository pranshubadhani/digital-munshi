import 'package:flutter/material.dart';
import 'voice_recording_screen.dart';
import 'todays_sales_list_screen.dart';
import 'db_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Munshi',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<Map<String, dynamic>>> fetchTodaysSales() async {
    final db = await DBHelper().db;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return db.query('sales', where: 'date = ?', whereArgs: [today], orderBy: 'time DESC');
  }

  String _selectedLanguage = 'hi_IN';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Munshi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: 'आज की बिक्री',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TodaysSalesListScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Language: '),
              DropdownButton<String>(
                value: _selectedLanguage,
                items: const [
                  DropdownMenuItem(value: 'hi_IN', child: Text('Hindi')),
                  DropdownMenuItem(value: 'en_IN', child: Text('English')),
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedLanguage = val ?? 'hi_IN';
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(40),
                backgroundColor: Colors.deepPurple,
              ),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VoiceRecordingScreen(language: _selectedLanguage)),
                );
                setState(() {}); // Refresh sales list after returning
              },
              child: const Icon(Icons.mic, size: 48, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: fetchTodaysSales(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final sales = snapshot.data ?? [];
                if (sales.isEmpty) {
                  return const Center(child: Text('आज की कोई बिक्री नहीं'));
                }
                final total = sales.fold<int>(0, (sum, s) => sum + ((s['total_amount'] ?? 0) as int));
                return Column(
                  children: [
                    Text('आज का कुल: ₹$total', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: sales.length,
                        itemBuilder: (context, idx) {
                          final sale = sales[idx];
                          return ListTile(
                            title: Text('₹${sale['total_amount']}'),
                            subtitle: Text(sale['raw_text'] ?? ''),
                            trailing: Text(sale['time'] ?? ''),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
