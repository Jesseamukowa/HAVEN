import 'package:flutter/material.dart';
import 'package:haven_app/models/user_model.dart';

class CommunityScreen extends StatefulWidget {
  final UserModel user;
  const CommunityScreen({super.key, required this.user});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController _broadcastController = TextEditingController();

  // Track the active section
  String activeSection = "Academic Stress";

  final List<String> sections = [
    "Academic Stress",
    "Depression",
    "Social Anxiety",
    "General Support"
  ];

  // Mock Data: Filtered by activeSection
  final List<Map<String, dynamic>> messages = [
    {
      "id": "1",
      "senderName": "Grace W.",
      "section": "Academic Stress",
      "message": "The CATs are coming up and I feel paralyzed. Any advice?",
      "time": "10:05 AM",
      "isFlagged": false,
    },
    {
      "id": "2",
      "senderName": "Kevin M.",
      "section": "Academic Stress",
      "message": "Just start with one page. You've got this!",
      "time": "10:10 AM",
      "isFlagged": false,
    },
    {
      "id": "3",
      "senderName": "Anonymous",
      "section": "Depression",
      "message": "I haven't left my room in three days. Everything feels heavy.",
      "time": "Yesterday",
      "isFlagged": false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Backend Logic: This is where you'd filter your PostgreSQL/Firebase query
    final filteredMessages = messages.where((m) => m['section'] == activeSection).toList();

    return Column(
      children: [
        _buildCommunityHeader(),
        _buildSectionSwitcher(),
        const SizedBox(height: 10),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: filteredMessages.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: filteredMessages.length,
              separatorBuilder: (context, index) => const SizedBox(height: 15),
              itemBuilder: (context, index) => _messageBubble(filteredMessages[index]),
            ),
          ),
        ),
        _buildBroadcastInput(),
      ],
    );
  }

  Widget _buildCommunityHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Safe Spaces",
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                "Moderating designated sections",
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings_suggest_outlined, color: Colors.white),
            onPressed: () {}, // Channel settings logic
          )
        ],
      ),
    );
  }

  Widget _buildSectionSwitcher() {
    return SizedBox(
      height: 45,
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isActive ? Colors.white : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(
                  sections[index],
                  style: TextStyle(
                    color: isActive ? const Color(0xFF002366) : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _messageBubble(Map<String, dynamic> msg) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: msg['isFlagged'] ? Colors.red[50] : Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                msg['senderName'],
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF002366), fontSize: 14),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, size: 18),
                onSelected: (val) => _moderate(val, msg['id']),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'delete', child: Text("Remove Message")),
                  const PopupMenuItem(value: 'ban', child: Text("Restrict User")),
                ],
              ),
            ],
          ),
          Text(msg['message'], style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildBroadcastInput() {
    return Container(
      padding: const EdgeInsets.all(15),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _broadcastController,
                decoration: InputDecoration(
                  hintText: "Post in $activeSection...",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 10),
            CircleAvatar(
              backgroundColor: const Color(0xFF0047AB),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: () {
                  // Logic: Send to specific section in DB
                  _broadcastController.clear();
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 50, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text("No messages in $activeSection yet.", style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  void _moderate(String action, String id) {
    // Backend: Call your PostgreSQL service to delete/update status
    print("Mod action: $action on message $id");
  }
}