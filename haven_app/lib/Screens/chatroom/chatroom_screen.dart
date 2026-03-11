import 'package:flutter/material.dart';
import 'package:haven_app/models/user_model.dart';

class StudentCommunityScreen extends StatefulWidget {
  final UserModel user;
  const StudentCommunityScreen({super.key, required this.user});

  @override
  State<StudentCommunityScreen> createState() => _StudentCommunityScreenState();
}

class _StudentCommunityScreenState extends State<StudentCommunityScreen> {
  String activeSection = "Academic Stress";
  final List<String> sections = ["Academic Stress", "Depression", "Social Anxiety", "General Support"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002366),
      body: Column(
        children: [
          _buildHeader(),
          _buildSectionTabs(),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: _buildMessageList(),
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Safe Space", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                Text("You are not alone.", style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          // Toggle for Anonymity
          Column(
            children: [
              const Text("Anonymous", style: TextStyle(color: Colors.white70, fontSize: 10)),
              Switch(value: true, onChanged: (val) {}, activeColor: Colors.greenAccent),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSectionTabs() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: sections.length,
        itemBuilder: (context, index) {
          bool isActive = activeSection == sections[index];
          return GestureDetector(
            onTap: () => setState(() => activeSection = sections[index]),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isActive ? Colors.white : Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  sections[index],
                  style: TextStyle(
                    color: isActive ? const Color(0xFF002366) : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 5, // Mock count
      itemBuilder: (context, index) {
        bool isMe = index == 0; // Mock current user logic
        return _chatBubble(isMe);
      },
    );
  }

  Widget _chatBubble(bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (!isMe)
            const Text("Anonymous Student", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 5),
            padding: const EdgeInsets.all(12),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFF0047AB) : Colors.grey[200],
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(15),
                topRight: const Radius.circular(15),
                bottomLeft: isMe ? const Radius.circular(15) : Radius.zero,
                bottomRight: isMe ? Radius.zero : const Radius.circular(15),
              ),
            ),
            child: Text(
              isMe ? "I've been feeling the same way about exams." : "Does anyone else feel overwhelmed lately?",
              style: TextStyle(color: isMe ? Colors.white : Colors.black87),
            ),
          ),
          if (!isMe)
            GestureDetector(
              onTap: () => _reportMessage(),
              child: const Text("Report", style: TextStyle(color: Colors.redAccent, fontSize: 10)),
            ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(15),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Share your thoughts in $activeSection...",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 10),
            CircleAvatar(
              backgroundColor: const Color(0xFF0047AB),
              child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: () {}),
            )
          ],
        ),
      ),
    );
  }

  void _reportMessage() {
    // Logic: This will flip 'isFlagged' to true in your FastAPI backend
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Message reported to Haven counsellors.")));
  }
}