import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MyApp());
}

const String apiKey = "9f06f95a-08e2-4d1d-a3fd-b11de7803aea";

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        primaryColor: Colors.deepPurple,
      ),
      home: const DictionaryScreen(),
    );
  }
}

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final TextEditingController controller = TextEditingController();
  String word = "";
  String definition = "";
  String audioUrl = "";
  bool isLoading = false;

  final AudioPlayer player = AudioPlayer();

  Future<void> searchWord(String query) async {
    if (query.isEmpty) return;

    setState(() {
      isLoading = true;
    });

    final url =
        "https://www.dictionaryapi.com/api/v3/references/collegiate/json/$query?key=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data is List && data.isNotEmpty && data[0] is Map) {
        final first = data[0];

        setState(() {
          word = first['meta']['id'] ?? query;
          definition = first['shortdef']?.join(", ") ?? "No definition found";

          final audio = first['hwi']?['prs']?[0]?['sound']?['audio'];
          if (audio != null) {
            audioUrl = getAudioUrl(audio);
          } else {
            audioUrl = "";
          }
        });
      } else {
        setState(() {
          definition = "No results found";
        });
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  String getAudioUrl(String audio) {
    String subfolder = audio[0];
    if (audio.startsWith("bix")) subfolder = "bix";
    if (audio.startsWith("gg")) subfolder = "gg";
    if (RegExp(r'^[0-9]').hasMatch(audio)) subfolder = "number";

    return "https://media.merriam-webster.com/audio/prons/en/us/mp3/$subfolder/$audio.mp3";
  }

  void playAudio() async {
    if (audioUrl.isNotEmpty) {
      await player.play(UrlSource(audioUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dictionary"),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Enter a word...",
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF1A1A1A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onSubmitted: searchWord,
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => searchWord(controller.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text("Search"),
            ),

            const SizedBox(height: 30),

            if (isLoading)
              const CircularProgressIndicator(),

            if (word.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    definition,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (audioUrl.isNotEmpty)
                    IconButton(
                      onPressed: playAudio,
                      icon: const Icon(Icons.volume_up, color: Colors.white),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}