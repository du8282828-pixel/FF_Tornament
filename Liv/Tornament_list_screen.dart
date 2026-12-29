import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';

import 'tornament_detail_screen.dart';

class TournamentListScreen extends StatelessWidget {
  const TournamentListScreen({super.key});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Widget _banner() {
    final items = [
      {
        'title': 'WhatsApp Channel',
        'sub': 'Room updates ke liye join karo',
        'url': 'https://whatsapp.com/channel/0029VbEfHJcJUM2cRYEDjF0l',
        'color': Colors.green,
      },
      {
        'title': 'YouTube Channel',
        'sub': 'Subscribe karo',
        'url': 'https://www.youtube.com/@LASTCIRCLE48',
        'color': Colors.red,
      },
      {
        'title': 'Instagram Page',
        'sub': 'Follow karo',
        'url': 'https://www.instagram.com/lastcircleff',
        'color': Colors.purple,
      },
    ];
    return SizedBox(
      height: 90,
      child: PageView(
        controller: PageController(viewportFraction: 0.92),
        children: items.map((e) {
          return GestureDetector(
            onTap: () => _open(e['url'] as String),
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: e['color'] as Color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.open_in_new, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e['title'] as String,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        Text(e['sub'] as String,
                            style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _list(BuildContext context,
      List<QueryDocumentSnapshot<Map<String, dynamic>>> all, String status) {
    final docs = all
        .where((d) => (d.data()['status'] ?? 'upcoming') == status)
        .toList();
    if (docs.isEmpty) {
      return const Center(child: Text('Abhi koi tournament nahi hai'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: docs.length,
      itemBuilder: (context, i) {
        final t = docs[i].data();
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
                  builder: (_) =>
                      TournamentDetailScreen(tournamentId: docs[i].id),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Last Circle'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await GoogleSignIn().signOut();
                await FirebaseAuth.instance.signOut();
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Ongoing'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: Column(
          children: [
            _banner(),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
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
                  final all = snapshot.data!.docs;
                  return TabBarView(
                    children: [
                      _list(context, all, 'upcoming'),
                      _list(context, all, 'ongoing'),
                      _list(context, all, 'completed'),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
