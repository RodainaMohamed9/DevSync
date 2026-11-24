import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../auth/data/repositories/auth_repository.dart';

class LinkedAccounts extends StatefulWidget {
  const LinkedAccounts({super.key});
  @override
  State<LinkedAccounts> createState() => _LinkedAccountsState();
}

class _LinkedAccountsState extends State<LinkedAccounts> {
  final _repository = AuthRepository();
  bool _busy = false;

  Future<void> _link(String provider) async {
    if (_busy) return;
    setState(() => _busy = true);
    final error = await _repository.linkAccount(provider);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error ?? 'Account linked successfully.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final providers = snapshot.data?.providerData.map((p) => p.providerId).toSet() ?? <String>{};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Linked Accounts', style: Theme.of(context).textTheme.titleMedium),
            const Text('Manage your sign-in methods.'),
            for (final entry in {'google.com': 'Google', 'github.com': 'GitHub'}.entries)
              ListTile(
                title: Text(entry.value),
                subtitle: Text(providers.contains(entry.key) ? 'Linked' : 'Not linked'),
                trailing: OutlinedButton(
                  onPressed: _busy || providers.contains(entry.key) ? null : () => _link(entry.key),
                  child: Text(providers.contains(entry.key) ? 'Linked' : 'Link'),
                ),
              ),
            if (_busy) const LinearProgressIndicator(),
          ],
        );
      },
    );
  }
}
