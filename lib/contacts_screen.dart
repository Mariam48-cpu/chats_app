import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'chat_room_screen.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select contact",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              "Available Users",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!.docs;
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index].data();
              if (user['uid'] == FirebaseAuth.instance.currentUser!.uid) {
                return SizedBox.shrink();
              }
              return ListTile(
                leading: const CircleAvatar(
                  radius: 25,
                  backgroundColor: Color(0xFF25D366),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(
                  user['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(user['email']),
                onTap: () async {
                  final rooms = await FirebaseFirestore.instance
                      .collection('chat_rooms')
                      .where(
                        "participants_id",
                        arrayContains: FirebaseAuth.instance.currentUser!.uid,
                      )
                      .get();
                  for (var room in rooms.docs) {
                    List commonRooms = room['participants_id'];
                    if (commonRooms.contains(user['uid'])) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatRoomScreen(
                            roomId: room.id,
                            peerName: user['name'],
                          ),
                        ),
                      );
                      return;
                    }
                  }
                  DocumentReference roomData = await FirebaseFirestore.instance
                      .collection('chat_rooms')
                      .add({
                        'participants_id': [
                          user['uid'],
                          FirebaseAuth.instance.currentUser!.uid,
                        ],
                        'participants_name': [
                          user['name'],
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(FirebaseAuth.instance.currentUser!.uid)
                              .get()
                              .then((value) => value["name"]),
                        ],
                        'lastMessage': '',
                        'time': DateTime.now(),
                      });
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatRoomScreen(
                        roomId: roomData.id,
                        peerName: user['name'],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
