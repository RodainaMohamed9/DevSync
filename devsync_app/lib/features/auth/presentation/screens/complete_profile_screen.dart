import 'package:devsync/features/main/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/auth/data/models/user_model.dart';
import 'package:devsync/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CompleteProfileScreen extends StatefulWidget {
  final UserModel user;
  const CompleteProfileScreen({super.key, required this.user});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _usernameController = TextEditingController();
  final _githubController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Complete Your Profile'), backgroundColor: colors.background, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text('Welcome, ${widget.user.name}!', style: TextStyle(color: colors.textMain, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Please complete your profile to continue.', style: TextStyle(color: colors.textSecondary)),
            const SizedBox(height: 32),
            AuthTextField(controller: _usernameController, label: 'USERNAME', hint: 'johndoe', icon: Icons.alternate_email, validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 20),
            AuthTextField(controller: _githubController, label: 'GITHUB USERNAME', hint: 'e.g. torvalds', icon: Icons.code, validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  if (_usernameController.text.isNotEmpty && _githubController.text.isNotEmpty) {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
                        'username': _usernameController.text.trim(),
                        'githubUsername': _githubController.text.trim(),
                        'isProfileComplete': true,
                      });
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainScreen()), (route) => false);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: colors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Finish Setup'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}