import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../theme/app_theme.dart';

class MoodCheckerScreen extends StatefulWidget {
  const MoodCheckerScreen({super.key});

  @override
  State<MoodCheckerScreen> createState() => _MoodCheckerScreenState();
}

class _MoodCheckerScreenState extends State<MoodCheckerScreen> {
  int selectedMoodIndex = 2; // Default to Neutral
  final List<Map<String, dynamic>> moods = [
    {'label': 'Awful', 'emoji': '😫', 'color': Colors.red, 'score': 1},
    {'label': 'Sad', 'emoji': '😔', 'color': Colors.orange, 'score': 2},
    {'label': 'Neutral', 'emoji': '😐', 'color': Colors.amber, 'score': 3},
    {'label': 'Good', 'emoji': '😊', 'color': Colors.lightGreen, 'score': 4},
    {'label': 'Rad', 'emoji': '🤩', 'color': Colors.green, 'score': 5},
  ];

  final List<String> availableTags = ['Exams', 'Family', 'Friends', 'Sleep', 'Health', 'Grades', 'Love'];
  List<String> selectedTags = [];
  final TextEditingController _noteController = TextEditingController();

  Future<void> _saveMood() async {
    const storage = FlutterSecureStorage();
    String? token = await storage.read(key: 'jwt_token');

    final response = await http.post(
      Uri.parse('http://192.168.100.5:8000/mood/log'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'mood_label': moods[selectedMoodIndex]['label'],
        'mood_score': moods[selectedMoodIndex]['score'],
        'note': _noteController.text,
        'tags': selectedTags.join(','),
      }),
    );

    if (response.statusCode == 200 && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mood logged! Be kind to yourself today.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("How are you?"), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Pick your current mood", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Mood Selector Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(moods.length, (index) {
                bool isSelected = selectedMoodIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => selectedMoodIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? moods[index]['color'].withOpacity(0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: isSelected ? moods[index]['color'] : Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        Text(moods[index]['emoji'], style: const TextStyle(fontSize: 30)),
                        const SizedBox(height: 4),
                        Text(moods[index]['label'], style: TextStyle(fontSize: 10, color: isSelected ? moods[index]['color'] : Colors.grey)),
                      ],
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 40),
            const Text("What's influencing your mood?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: availableTags.map((tag) {
                bool isSelected = selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  onSelected: (bool selected) {
                    setState(() {
                      selected ? selectedTags.add(tag) : selectedTags.remove(tag);
                    });
                  },
                  selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
                  checkmarkColor: AppTheme.primaryBlue,
                );
              }).toList(),
            ),

            const SizedBox(height: 40),
            const Text("Briefly, what happened?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Journal your thoughts here...",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveMood,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Complete Check-in", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}