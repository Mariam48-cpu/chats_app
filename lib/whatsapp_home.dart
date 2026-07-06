import 'package:flutter/material.dart';

import 'chat_room_screen.dart';
import 'contacts_screen.dart';

class WhatsAppHome extends StatelessWidget {
  const WhatsAppHome({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF075E54),
          foregroundColor: Colors.white,
          title: const Text(
            "WhatsApp",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.logout),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: "CHATS"),
              Tab(text: "STATUS"),
              Tab(text: "CALLS"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              children: [
                ChatBarWidget(
                  roomId: "dummy_room_1",
                  name: "Flutter Dev",
                  lastMessage: "Are you ready for the course?",
                  time: DateTime.now(),
                ),
                ChatBarWidget(
                  roomId: "dummy_room_2",
                  name: "UI Designer",
                  lastMessage: "Send me the colors.",
                  time: DateTime.now().subtract(const Duration(days: 1)),
                ),
              ],
            ),

            const Center(child: Text("Status Tab")),
            const Center(child: Text("Calls Tab")),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF25D366),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const ContactsScreen()),
            );
          },
          child: const Icon(Icons.message, color: Colors.white),
        ),
      ),
    );
  }
}

class ChatBarWidget extends StatelessWidget {
  ChatBarWidget({
    super.key,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.roomId,
  });
  String roomId;
  String name;
  String lastMessage;
  DateTime time;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(
        radius: 25,
        backgroundColor: Color(0xFF25D366),
        child: Icon(Icons.group, color: Colors.white),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(lastMessage),
      trailing: Text(
        time.day == DateTime.now().day
            ? "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}"
            : "${time.month}/${time.day}/${time.year}",
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatRoomScreen(roomId: roomId, peerName: name),
          ),
        );
      },
    );
  }
}