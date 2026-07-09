import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'chat_room_screen.dart';
import 'contacts_screen.dart';

class WhatsAppHome extends StatefulWidget {
  const WhatsAppHome({super.key});

  @override
  State<WhatsAppHome> createState() => _WhatsAppHomeState();
}
class _WhatsAppHomeState extends State<WhatsAppHome> {
  TextEditingController searchController = TextEditingController();
  @override
  void dispose() {
    super.dispose();
    searchController;
  }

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
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextField(
                    controller: searchController,
                    onChanged: (_) {
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: "Search",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection("chat_rooms")
                        .where(
                          'participants_id',
                          arrayContains: FirebaseAuth.instance.currentUser!.uid,
                        )
                        .snapshots(),
                    builder: (context, asyncSnapshot) {
                      if (!asyncSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final docs = asyncSnapshot.data!.docs;
                      final filteredChats = docs.where((doc) {
                        final chat = doc.data();
                        final ids = List<String>.from(chat["participants_id"]);
                        final names = List<String>.from(
                          chat["participants_name"],
                        );
                        final myId = FirebaseAuth.instance.currentUser!.uid;
                        final peerId = ids.firstWhere(
                          (element) => element != myId,
                        );
                        final peerName = names[ids.indexOf(peerId)];
                        return peerName.toLowerCase().contains(
                          searchController.text.toLowerCase(),
                        );
                      }).toList();
                      return ListView.builder(
                        itemCount: filteredChats.length,
                        itemBuilder: (context, index) {
                          final chat = filteredChats[index].data();
                          final roomId = filteredChats[index].id;
                          return StreamBuilder(
                            stream: FirebaseFirestore.instance
                                .collection("chat_rooms")
                                .doc(roomId)
                                .collection("messages")
                                .orderBy('time', descending: true)
                                .limit(1)
                                .snapshots(),
                            builder: (context, asyncSnapshot) {
                              if (!asyncSnapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              if (asyncSnapshot.data!.docs.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              final message = asyncSnapshot.data!.docs.first
                                  .data();
                              Timestamp? timestamp = message['time'];
                              final ids = List<String>.from(
                                chat['participants_id'],
                              );
                              final names = List<String>.from(
                                chat['participants_name'],
                              );
                              final myId =
                                  FirebaseAuth.instance.currentUser!.uid;
                              final peerId = ids.firstWhere((id) => id != myId);
                              final indexName = ids.indexOf(peerId);
                              return ChatBarWidget(
                                roomId: roomId,
                                name: names[indexName],
                                lastMessage: message['message'],
                                time: timestamp?.toDate() ?? DateTime.now(),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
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
  const ChatBarWidget({
    super.key,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.roomId,
  });
  final String roomId;
  final String name;
  final String lastMessage;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday =
        time.day == now.day && time.month == now.month && time.year == now.year;
    return ListTile(
      leading: const CircleAvatar(
        radius: 25,
        backgroundColor: Color(0xFF25D366),
        child: Icon(Icons.group, color: Colors.white),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(lastMessage),
      trailing: Text(
        isToday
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
