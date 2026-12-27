import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TournamentDetailScreen extends StatelessWidget {
  final String tournamentId;
  const TournamentDetailScreen({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final tRef =
        FirebaseFirestore.instance.collection('tournaments').doc(tournamentId);
    final pRef = tRef.collection('players').doc(uid);

    return Scaffold(
      appBar: AppBar(title: const Text('Tournament')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: tRef.snapshots(),
        builder: (context, tSnap) {
          if (!tSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final t = tSnap.data!.data() as Map<String, dynamic>? ?? {};
          final total = (t['totalSlots'] ?? 0) as int;
          final filled = (t['filledSlots'] ?? 0) as int;

          return StreamBuilder<DocumentSnapshot>(
            stream: pRef.snapshots(),
            builder: (context, pSnap) {
              final joined = pSnap.hasData && pSnap.data!.exists;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    '${t['name'] ?? 'Tournament'}',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Mode: ${t['mode'] ?? 'Squad'}'),
                  Text('Slots: $filled / $total'),
                  const SizedBox(height: 24),
                  if (!joined)
                    ElevatedButton(
                      onPressed: filled >= total
                          ? null
                          : () async {
                              await pRef.set({
                                'name': FirebaseAuth
                                        .instance.currentUser!.displayName ??
                                    'Player',
                                'joinedAt': FieldValue.serverTimestamp(),
                              });
                              await tRef.update(
                                  {'filledSlots': FieldValue.increment(1)});
                            },
                      child: Text(filled >= total ? 'Full' : 'Join'),
                    ),
                  if (joined) ...[
                    const Text('Aap join ho chuke hain',
                        style: TextStyle(color: Colors.green)),
                    const SizedBox(height: 16),
                    Card(
                      child: ListTile(
                        title: const Text('Room ID'),
                        subtitle: SelectableText('${t['roomId'] ?? 'Jaldi aayega'}',
                            style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        title: const Text('Password'),
                        subtitle: SelectableText(
                            '${t['roomPassword'] ?? 'Jaldi aayega'}',
                            style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
