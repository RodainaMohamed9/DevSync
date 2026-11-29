
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../auth/data/repositories/auth_repository.dart';

class LinkedAccounts extends StatefulWidget {
  const LinkedAccounts({super.key});

  @override
  State<LinkedAccounts> createState() => _LinkedAccountsState();
}

class _LinkedAccountsState extends State<LinkedAccounts> {
  final _repository = AuthRepository();

  final _userStream = FirebaseAuth.instance.userChanges();
  bool _busy = false;

  Future<void> _link(String provider) async {
    if (_busy) return;

    setState(() => _busy = true);

    final error = await _repository.linkAccount(provider);

    if (!mounted) return;

    setState(() => _busy = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Account linked successfully.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return StreamBuilder<User?>(
      stream: _userStream,
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final providers = FirebaseAuth.instance.currentUser?.providerData
            .map((p) => p.providerId)
            .toSet() ??
            <String>{};

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Linked Accounts',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: screenWidth * 0.045,
              ),
            ),

            SizedBox(height: screenHeight * 0.008),

            Text(
              'Manage your sign-in methods.',
              style: TextStyle(
                fontSize: screenWidth * 0.035,
              ),
            ),

            SizedBox(height: screenHeight * 0.01),

            for (final entry
            in {'google.com': 'Google', 'github.com': 'GitHub'}.entries)
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.02,
                ),
                title: Text(
                  entry.value,
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                  ),
                ),
                subtitle: Text(
                  providers.contains(entry.key) ? 'Linked' : 'Not linked',
                  style: TextStyle(
                    fontSize: screenWidth * 0.032,
                  ),
                ),
                trailing: OutlinedButton(
                  onPressed: _busy || providers.contains(entry.key)
                      ? null
                      : () => _link(entry.key),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                      vertical: screenHeight * 0.01,
                    ),
                  ),
                  child: Text(
                    providers.contains(entry.key) ? 'Linked' : 'Link',
                    style: TextStyle(
                      fontSize: screenWidth * 0.033,
                    ),
                  ),
                ),
              ),

            if (_busy)
              const LinearProgressIndicator(),
          ],
        );
      },
    );
  }
}
