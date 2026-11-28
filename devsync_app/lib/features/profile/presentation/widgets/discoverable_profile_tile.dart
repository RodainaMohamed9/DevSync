
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../developers/data/repositories/developer_repository.dart';

class DiscoverableProfileTile extends StatefulWidget {
  const DiscoverableProfileTile({super.key});

  @override
  State<DiscoverableProfileTile> createState() =>
      _DiscoverableProfileTileState();
}

class _DiscoverableProfileTileState
    extends State<DiscoverableProfileTile> {
  final DeveloperRepository _repository = DeveloperRepository();

  Stream<DocumentSnapshot<Map<String, dynamic>>>? _profileStream;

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
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profileStream,
      builder: (context, snapshot) {
        final published = snapshot.data?.exists ?? false;

        final ready = snapshot.hasData &&
            !snapshot.hasError &&
            !_busy;

        return Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.visibility_outlined,
                size: screenWidth * 0.06,
              ),
              title: Text(
                'Discoverable Profile',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                ),
              ),
              subtitle: Text(
                snapshot.hasError
                    ? 'Visibility settings unavailable.'
                    : 'Allow verified developers to see '
                    'your public profile and skills.',
                style: TextStyle(
                  fontSize: screenWidth * 0.032,
                  height: 1.4,
                ),
              ),
              value: published,
              onChanged: ready ? _update : null,
            ),
            if (published)
              TextButton.icon(
                onPressed: ready ? () => _update(true) : null,
                icon: Icon(
                  Icons.sync,
                  size: screenWidth * 0.05,
                ),
                label: Text(
                  'Update public profile',
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
