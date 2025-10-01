import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/watchlist_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final watchlistServiceProvider = Provider<WatchlistService>((ref) => WatchlistService());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});
