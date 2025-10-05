import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'chatbot_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  final String language;
  const HomeScreen({super.key, required this.language});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterTts flutterTts = FlutterTts();
  List<dynamic> words = [];
  int currentIndex = 0;
  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    fetchWords();
  }

  Future<void> fetchWords() async {
    final res = await http.get(
      Uri.parse('http://127.0.0.1:8000/words/${widget.language.toLowerCase()}'),
    );
    if (res.statusCode == 200) {
      setState(() => words = jsonDecode(res.body));
    }
  }

  Future<void> speakWord(String text) async {
    String langCode;
    switch (widget.language.toLowerCase()) {
      case 'french':
        langCode = 'fr-FR';
        break;
      case 'urdu':
        langCode = 'ur-PK';
        break;
      case 'spanish':
        langCode = 'es-ES';
        break;
      default:
        langCode = 'en-US';
    }
    await flutterTts.setLanguage(langCode);
    await flutterTts.speak(text);
  }

  void addToFavorites() {
    final word = words[currentIndex];
    if (!favorites.contains(word)) {
      setState(() => favorites.add(word));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Added to Favorites 💜")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final word = words[currentIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.language} Words"),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FavoritesScreen(favorites: favorites),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatbotScreen(language: widget.language),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xff6a11cb), Color(0xff2575fc)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                word['word'],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                word['meaning'],
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 10),
              Text(
                word['example'],
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 20),
              IconButton(
                icon: const Icon(
                  Icons.volume_up,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () => speakWord(word['word']),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: addToFavorites,
                icon: const Icon(Icons.favorite_border),
                label: const Text("Add to Favorites"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (currentIndex < words.length - 1) {
                    setState(() => currentIndex++);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("You’ve reached the last word!"),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.deepPurple,
                ),
                child: const Text("Next Word"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
