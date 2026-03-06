
import 'package:flutter/material.dart';
import 'raw_text_preview_screen.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceRecordingScreen extends StatefulWidget {
  final String language;
  const VoiceRecordingScreen({super.key, required this.language});

  @override
  State<VoiceRecordingScreen> createState() => _VoiceRecordingScreenState();
}

class _VoiceRecordingScreenState extends State<VoiceRecordingScreen> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = '';
  bool _speechAvailable = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  void _initSpeech() async {
    _speechAvailable = await _speech.initialize();
    setState(() {});
  }

  void _startListening() async {
    if (!_speechAvailable) return;
    setState(() {
      _isListening = true;
      _text = '';
    });
    await _speech.listen(
      onResult: (result) {
        setState(() {
          _text = result.recognizedWords;
        });
      },
      localeId: widget.language,
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 2),
      partialResults: true,
      cancelOnError: true,
    );
  }

  void _stopListening() async {
    await _speech.stop();
    setState(() {
      _isListening = false;
    });
    if (_text.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('कोई आवाज़ नहीं मिली'),
          content: const Text('"Dobara boliye"'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ठीक है'),
            ),
          ],
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RawTextPreviewScreen(rawText: _text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('आवाज़ रिकॉर्ड करें')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_isListening ? Icons.mic : Icons.mic_none, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 24),
            Text(_isListening ? 'रिकॉर्डिंग चल रही है...' : '15 सेकंड तक बोलें', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _speechAvailable
                  ? () {
                      if (_isListening) {
                        _stopListening();
                      } else {
                        _startListening();
                      }
                    }
                  : null,
              child: Text(_isListening ? 'रोकें' : 'रिकॉर्डिंग शुरू करें'),
            ),
            const SizedBox(height: 24),
            if (_text.isNotEmpty && !_isListening)
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey[200],
                child: Text(_text, style: const TextStyle(fontSize: 20)),
              ),
          ],
        ),
      ),
    );
  }
}
