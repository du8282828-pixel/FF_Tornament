import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'tornament_detail_screen.dart';

class TournamentListScreen extends StatelessWidget {
  const TournamentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournaments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await GoogleSignIn().signOut();
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('tournaments')
            .orderBy('startTime')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Kuch gadbad ho gayi'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('Abhi koi tournament nahi hai'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final t = docs[i].data() as Map<String, dynamic>;
              final start = (t['startTime'] as Timestamp?)?.toDate();
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.emoji_events, color: Colors.orange),
                  title: Text(t['name'] ?? 'Tournament'),
                  subtitle: Text(
                    '${t['mode'] ?? 'Squad'}  |  Slots: ${t['filledSlots'] ?? 0}/${t['totalSlots'] ?? 0}'
                    '${start != null ? '\n${start.day}/${start.month}  ${start.hour}:${start.minute.toString().padLeft(2, '0')}' : ''}',
                  ),
                  isThreeLine: start != null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {


Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => TournamentDetailScreen(tournamentId: docs[i].id),
  ),
);




                    
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
