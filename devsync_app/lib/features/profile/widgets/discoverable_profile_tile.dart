
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../developers/data/repositories/developer_repository.dart';

class DiscoverableProfileTile extends StatefulWidget {
  const DiscoverableProfileTile({super.key});

  @override
  State<DiscoverableProfileTile> createState() =>
      _DiscoverableProfileTileState();
}

class _DiscoverableProfileTileState
    extends State<DiscoverableProfileTile> {
  final DeveloperRepository _repository =
      DeveloperRepository();

  Stream<DocumentSnapshot<Map<String, dynamic>>>?
      _profileStream;

  bool _busy = false;

  @override
  void initState() {
    super.initState();

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid != null) {
      _profileStream = FirebaseFirestore.instance
          .collection('publicProfiles')
          .doc(uid)
          .snapshots();
    }
  }

  Future<void> _update(bool enabled) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      if (enabled) {
        await _repository.publishMyProfile();
      } else {
        await _repository.unpublishMyProfile();
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to update profile visibility.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<
        DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profileStream,
      builder: (context, snapshot) {
        final published =
            snapshot.data?.exists ?? false;

        final ready = snapshot.hasData &&
            !snapshot.hasError &&
            !_busy;

        return Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary:
                  const Icon(Icons.visibility_outlined),
              title:
                  const Text('Discoverable Profile'),
              subtitle: Text(
                snapshot.hasError
                    ? 'Visibility settings unavailable.'
                    : 'Allow verified developers to see '
                        'your public profile and skills.',
              ),
              value: published,
              onChanged: ready ? _update : null,
            ),
            if (published)
              TextButton.icon(
                onPressed:
                    ready ? () => _update(true) : null,
                icon: const Icon(Icons.sync),
                label: const Text(
                  'Update public profile',
                ),
              ),
          ],
        );
      },
    );
  }
}
