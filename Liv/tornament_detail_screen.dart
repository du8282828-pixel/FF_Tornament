import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

const String kRewardedAdId = 'ca-app-pub-3940256099942544/5224354917';

class TournamentDetailScreen extends StatefulWidget {
  final String tournamentId;
  const TournamentDetailScreen({super.key, required this.tournamentId});

  @override
  State<TournamentDetailScreen> createState() => _TournamentDetailScreenState();
}

class _TournamentDetailScreenState extends State<TournamentDetailScreen> {
  bool _busy = false;

  DocumentReference<Map<String, dynamic>> get _tRef => FirebaseFirestore.instance
      .collection('tournaments')
      .doc(widget.tournamentId);

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> _showAd() {
    final done = Completer<void>();
    RewardedAd.load(
      adUnitId: kRewardedAdId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (a) {
              a.dispose();
              if (!done.isCompleted) done.complete();
            },
            onAdFailedToShowFullScreenContent: (a, e) {
              a.dispose();
              if (!done.isCompleted) done.complete();
            },
          );
          ad.show(onUserEarnedReward: (a, r) {});
        },
        onAdFailedToLoad: (e) {
          if (!done.isCompleted) done.complete();
        },
      ),
    );
    return done.future.timeout(const Duration(seconds: 25), onTimeout: () {});
  }

  Future<String?> _askName() {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Game Name'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Free Fire game name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final n = c.text.trim();
              if (n.isNotEmpty) Navigator.pop(ctx, n);
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  Future<void> _join() async {
    setState(() => _busy = true);
    await _showAd();
    if (!mounted) return;
    final name = await _askName();
    if (name == null || !mounted) {
      setState(() => _busy = false);
      return;
    }
    final batch = FirebaseFirestore.instance.batch();
    batch.set(_tRef.collection('players').doc(_uid), {
      'gameName': name,
      'email': FirebaseAuth.instance.currentUser?.email,
      'joinedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_tRef, {'filledSlots': FieldValue.increment(1)});
    try {
      await batch.commit();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Join nahi hua, dobara try karo')),
        );
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tournament')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _tRef.snapshots(),
        builder: (context, tSnap) {
          if (!tSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final t = tSnap.data!.data() ?? {};
          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _tRef.collection('players').doc(_uid).snapshots(),
            builder: (context, pSnap) {
              final joined = pSnap.data?.exists ?? false;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('${t['name'] ?? 'Tournament'}',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Mode: ${t['mode'] ?? 'Squad'}'),
                  Text(
                      'Slots: ${t['filledSlots'] ?? 0}/${t['totalSlots'] ?? 0}'),
                  const SizedBox(height: 24),
                  if (joined) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Game Name: ${pSnap.data?.data()?['gameName'] ?? ''}'),
                            const SizedBox(height: 8),
                            SelectableText('Room ID: ${t['roomId'] ?? '-'}'),
                            SelectableText(
                                'Password: ${t['roomPassword'] ?? '-'}'),
                          ],
                        ),
                      ),
                    ),
                  ] else
                    ElevatedButton(
                      onPressed: _busy ? null : _join,
                      child: Text(_busy
                          ? 'Wait...'
                          : 'Join (ad dekho, Room ID pao)'),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
