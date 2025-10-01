import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = snap.data;

        if (user == null) {
          return Center(
            child: ElevatedButton(
              onPressed: () async {
                try {
                  final googleUser = await GoogleSignIn().signIn();
                  if (googleUser == null) return;

                  final googleAuth = await googleUser.authentication;
                  final cred = GoogleAuthProvider.credential(
                    accessToken: googleAuth.accessToken,
                    idToken: googleAuth.idToken,
                  );
                  await FirebaseAuth.instance.signInWithCredential(cred);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Sign in failed: $e')),
                  );
                }
              },
              child: const Text('Sign in with Google'),
            ),
          );
        }

        final uid = user.uid;
        final watchlistRef = FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('watchlist')
            .orderBy('addedAt', descending: true);

        return Column(
          children: [
            const SizedBox(height: 16),
            ListTile(
              leading: CircleAvatar(
                radius: 24,
                backgroundImage:
                user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                child: user.photoURL == null
                    ? const Icon(Icons.person)
                    : null,
              ),
              title: Text(user.displayName ?? 'No name'),
              subtitle: Text(user.email ?? ''),
              trailing: IconButton(
                tooltip: 'Sign out',
                onPressed: () async {
                  await GoogleSignIn().signOut();
                  await FirebaseAuth.instance.signOut();
                },
                icon: const Icon(Icons.logout),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: watchlistRef.snapshots(),
                builder: (context, listSnap) {
                  if (listSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (listSnap.hasError) {
                    return Center(
                      child: Text('Error: ${listSnap.error}'),
                    );
                  }
                  final docs = listSnap.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Your watchlist is empty.\nOpen any movie/TV details and tap the bookmark icon.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final data = docs[i].data();
                      final title = data['title'] as String? ?? 'Untitled';
                      final poster = data['poster'] as String?;
                      final type = data['type'] as String? ?? 'movie';
                      return ListTile(
                        leading: poster != null
                            ? Image.network(
                          poster,
                          width: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image_not_supported),
                        )
                            : const Icon(Icons.movie),
                        title: Text(title),
                        subtitle: Text(type.toUpperCase()),
                        trailing: IconButton(
                          tooltip: 'Remove',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            await docs[i].reference.delete();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Removed')),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
