import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/features/developers/data/models/public_developer_model.dart';
import 'package:devsync/features/developers/presentation/widgets/public_profile_avatar.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/request_model.dart';

class CollaborationDetailScreen extends StatefulWidget {
  final CollaborationRequest request;
  const CollaborationDetailScreen({super.key, required this.request});
  @override
  State<CollaborationDetailScreen> createState() =>
      _CollaborationDetailScreenState();
}

class _CollaborationDetailScreenState extends State<CollaborationDetailScreen> {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  late final authStream = FirebaseAuth.instance.userChanges();
  late final stream = FirebaseFirestore.instance
      .collection('requests')
      .doc(widget.request.requestId)
      .snapshots();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: DevSyncAppBar(title: const Text('Collaboration')),
    body: StreamBuilder<User?>(
      stream: authStream,
      builder: (context, auth) {
        if (auth.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (auth.data?.uid != uid || auth.data?.emailVerified != true) {
          return const Center(child: Text('Session unavailable.'));
        }
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Unable to load collaboration.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snapshot.data?.data();
            if (data == null ||
                (data['receiverId'] != uid && data['senderId'] != uid)) {
              return const Center(child: Text('Collaboration unavailable.'));
            }
            final owner = data['receiverId'] == uid;
            final other =
                (owner ? data['senderId'] : data['receiverId']) as String;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      data['projectTitle']?.toString() ?? 'Project',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${data['status']} · ${owner ? 'Project owner' : 'Contributor'}',
                    ),
                    const SizedBox(height: 16),
                    _CollaboratorProfile(uid: other),
                    const SizedBox(height: 16),
                    if (data['status'] == 'accepted') ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Shared project workspace',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Follow the owner’s plan, assigned tasks, dependencies and team progress.',
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: () => AppRoutes.openWorkspace(
                                  context,
                                  data['projectId'] as String,
                                ),
                                icon: const Icon(Icons.account_tree_outlined),
                                label: const Text('Open workspace'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else
                      const Text(
                        'The workspace is available after acceptance.',
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

class _CollaboratorProfile extends StatefulWidget {
  final String uid;
  const _CollaboratorProfile({required this.uid});
  @override
  State<_CollaboratorProfile> createState() => _CollaboratorProfileState();
}

class _CollaboratorProfileState extends State<_CollaboratorProfile> {
  late final _stream = FirebaseFirestore.instance
      .collection('publicProfiles')
      .doc(widget.uid)
      .snapshots();
  @override
  Widget build(
    BuildContext context,
  ) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
    stream: _stream,
    builder: (context, snapshot) {
      if (snapshot.hasError) return const Text('Public profile unavailable.');
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final p = snapshot.data?.data();
      if (p == null) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'This developer has not enabled public profile discovery.',
            ),
          ),
        );
      }
      final skills = (p['skills'] as List? ?? []).whereType<String>();
      final c = Theme.of(context).extension<DevSyncColors>()!;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Collaborator profile',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  PublicProfileAvatar(
                    uid: widget.uid,
                    name: p['displayName']?.toString() ?? 'Developer',
                    photoUrl: p['photoUrl']?.toString() ?? '',
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['displayName']?.toString() ?? 'Developer',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '@${p['username'] ?? ''} · ${PublicDeveloperModel.displayLevel(p['level']?.toString() ?? '')}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(p['bio']?.toString() ?? ''),
              if ((p['githubUsername']?.toString() ?? '').isNotEmpty) ...[
                SelectableText('GitHub: ${p['githubUsername']}'),
                TextButton.icon(
                  onPressed: () => AppRoutes.openRepositories(
                    context,
                    p['githubUsername'].toString(),
                    publicOnly: true,
                  ),
                  icon: const Icon(Icons.code),
                  label: const Text('View public repositories'),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: skills
                    .map(
                      (s) => Chip(label: Text(s), backgroundColor: c.elevated),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
