import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../developers/data/repositories/developer_repository.dart';
import '../../../../core/network/api_client.dart';

class DiscoverableProfileTile extends StatefulWidget {
  const DiscoverableProfileTile({super.key});

  @override
  State<DiscoverableProfileTile> createState() =>
      _DiscoverableProfileTileState();
}

class _DiscoverableProfileTileState extends State<DiscoverableProfileTile> {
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

  Future<void> _update(bool enabled, {bool? includePhoto}) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      if (enabled) {
        await _repository.publishMyProfile(includePhoto: includePhoto);
      } else {
        await _repository.unpublishMyProfile();
      }
    } catch (e) {
      if (!mounted) return;
      final message = e is ApiException
          ? e.message
          : e is FirebaseException
          ? (e.code == 'permission-denied'
                ? 'Visibility denied. Verify your email and ask the administrator to check published Firestore rules.'
                : 'Unable to update visibility (${e.code}).')
          : e is StateError
          ? e.message.toString()
          : 'Unable to update profile visibility.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = ResponsiveLayout.metricsOf(context).width;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profileStream,
      builder: (context, snapshot) {
        final published = snapshot.data?.exists ?? false;

        final ready = snapshot.hasData && !snapshot.hasError && !_busy;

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
                style: TextStyle(fontSize: screenWidth * 0.04),
              ),
              subtitle: Text(
                snapshot.hasError
                    ? 'Visibility settings unavailable.'
                    : 'Allow verified developers to see '
                          'your public profile and skills.',
                style: TextStyle(fontSize: screenWidth * 0.032, height: 1.4),
              ),
              value: published,
              onChanged: ready ? _update : null,
            ),
            if (published)
              Builder(
                builder: (context) {
                  final sharing = snapshot.data?.data()?['uploadedPhotoShared'];
                  // Older public profiles have no consent metadata. Refreshing
                  // migrates it on the server using the previous photo document.
                  if (sharing is! bool) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.account_circle_outlined),
                      title: const Text('Profile photo sharing'),
                      subtitle: const Text(
                        'Update public profile to load your photo sharing preference.',
                      ),
                      trailing: IconButton(
                        tooltip: 'Load photo preference',
                        onPressed: ready ? () => _update(true) : null,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    );
                  }
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.account_circle_outlined),
                    title: const Text('Share uploaded profile photo'),
                    subtitle: const Text(
                      'Verified developers can view this photo. Turn off to remove it from your public profile.',
                    ),
                    value: sharing,
                    onChanged: ready
                        ? (value) => _update(true, includePhoto: value)
                        : null,
                  );
                },
              ),
            if (published)
              TextButton.icon(
                onPressed: ready ? () => _update(true) : null,
                icon: Icon(Icons.sync, size: screenWidth * 0.05),
                label: Text(
                  'Update public profile',
                  style: TextStyle(fontSize: screenWidth * 0.035),
                ),
              ),
          ],
        );
      },
    );
  }
}
