import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


Future<void> addToWatchlist({
  required String title,
  required String posterUrl,
  required String type, // 'movie' | 'tv'
  required int tmdbId,
}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) throw Exception('Not signed in');

  final ref = FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('watchlist');

  await ref.add({
    'title': title,
    'poster': posterUrl,
    'type': type,
    'tmdbId': tmdbId,
    'addedAt': FieldValue.serverTimestamp(),
  });
}


class WatchlistService {
  FirebaseAuth? get _auth => _safeAuth();
  FirebaseFirestore? get _db => _safeDb();

  FirebaseAuth? _safeAuth() { try { return FirebaseAuth.instance; } catch (_) { return null; } }
  FirebaseFirestore? _safeDb() { try { return FirebaseFirestore.instance; } catch (_) { return null; } }

  String? get _uid => _auth?.currentUser?.uid;

  Future<bool> toggleMovie(int movieId, Map<String, dynamic> payload) async {
    final db = _db; final uid = _uid;
    if (db == null || uid == null) { throw 'Not authenticated or Firebase not initialized'; }

    final ref = db.collection('users').doc(uid).collection('watchlist').doc('m_$movieId');
    final snap = await ref.get();
    if (snap.exists) { await ref.delete(); return false; }
    await ref.set({'type': 'movie', 'createdAt': FieldValue.serverTimestamp(), ...payload});
    return true;
  }

  Stream<List<Map<String, dynamic>>> streamItems() {
    final db = _db; final uid = _uid;
    if (db == null || uid == null) { return const Stream.empty(); }
    return db.collection('users').doc(uid).collection('watchlist')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...?d.data()}).toList());
  }
}
