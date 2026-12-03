
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';

class _ActiveProject {
  final String projectId;
  final String title;
  final bool isOwner;

  const _ActiveProject({
    required this.projectId,
    required this.title,
    required this.isOwner,
  });
}

class HomeActiveProjectsSection extends StatefulWidget {
  const HomeActiveProjectsSection({super.key});

  @override
  State<HomeActiveProjectsSection> createState() =>
      _HomeActiveProjectsSectionState();
}

class _HomeActiveProjectsSectionState
    extends State<HomeActiveProjectsSection> {
  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _subscriptions = [];

  Map<String, _ActiveProject> _joined = {};
  Map<String, _ActiveProject> _owned = {};

  bool _joinedLoaded = false;
  bool _ownedLoaded = false;

  @override
  void initState() {
    super.initState();

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    _listen(uid, 'senderId', false);
    _listen(uid, 'receiverId', true);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  void _listen(String uid, String field, bool isOwner) {
    final subscription = FirebaseFirestore.instance
        .collection('requests')
        .where(field, isEqualTo: uid)
        .where('status', isEqualTo: 'accepted')
        .snapshots()
        .listen((snapshot) {
      final items = <String, _ActiveProject>{};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final projectId = data['projectId']?.toString() ?? '';

        if (projectId.isEmpty) continue;

        items[projectId] = _ActiveProject(
          projectId: projectId,
          title: data['projectTitle']?.toString() ?? '',
          isOwner: isOwner,
        );
      }

      if (!mounted) return;

      setState(() {
        if (isOwner) {
          _owned = items;
          _ownedLoaded = true;
        } else {
          _joined = items;
          _joinedLoaded = true;
        }
      });
    }, onError: (_) {
      if (!mounted) return;

      setState(() {
        if (isOwner) {
          _ownedLoaded = true;
        } else {
          _joinedLoaded = true;
        }
      });
    });

    _subscriptions.add(subscription);
  }

  @override
  Widget build(BuildContext context) {
    if (!_joinedLoaded || !_ownedLoaded) {
      return const SizedBox.shrink();
    }

    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth >= 600;

    final horizontalPadding = screenWidth * 0.04;
    final verticalPadding = screenHeight * 0.015;

    final titleFontSize = (screenWidth * 0.047).clamp(15.0, 24.0);

    final projectFontSize = (screenWidth * 0.039).clamp(12.0, 19.0);

    final subtitleFontSize = (screenWidth * 0.032).clamp(10.0, 15.0);

    final iconSize = (screenWidth * 0.055).clamp(18.0, 28.0);

    final arrowSize = (screenWidth * 0.045).clamp(14.0, 22.0);

    final cardPadding = (screenWidth * 0.038).clamp(10.0, 22.0);

    final cardSpacing = (screenHeight * 0.01).clamp(6.0, 12.0);

    final sectionSpacing = (screenHeight * 0.014).clamp(8.0, 18.0);

    final borderRadius = (screenWidth * 0.043).clamp(12.0, 22.0);

    final emptyPadding = (screenWidth * 0.04).clamp(12.0, 22.0);

    final minCardHeight = (screenHeight * 0.075).clamp(55.0, 78.0);

    final projects = {..._joined, ..._owned}.values.toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: screenHeight * 0.022,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Active projects',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: titleFontSize,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: sectionSpacing),

          if (projects.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(emptyPadding),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(color: colors.border),
              ),
              child: Text(
                'You are not part of any project yet.',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: projectFontSize,
                  height: 1.4,
                ),
              ),
            )
          else
            ...projects.take(5).map(
                  (project) {
                return Padding(
                  padding: EdgeInsets.only(bottom: cardSpacing),
                  child: Material(
                    color: colors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(borderRadius),
                      side: BorderSide(color: colors.border),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(borderRadius),
                      onTap: () => AppRoutes.openWorkspace(
                        context,
                        project.projectId,
                      ),
                      child: Container(
                        width: double.infinity,
                        constraints: BoxConstraints(
                          minHeight: minCardHeight,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: cardPadding,
                          vertical: verticalPadding,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_tree_outlined,
                              color: colors.primary,
                              size: iconSize,
                            ),

                            SizedBox(width: horizontalPadding * 0.7),

                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    project.title.isEmpty
                                        ? 'Project'
                                        : project.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: colors.textMain,
                                      fontSize: projectFontSize,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  SizedBox(
                                    height: screenHeight * 0.003,
                                  ),

                                  Text(
                                    project.isOwner
                                        ? 'Project owner'
                                        : 'Contributor',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: colors.textSecondary,
                                      fontSize: subtitleFontSize,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(width: horizontalPadding * 0.4),

                            Icon(
                              Icons.chevron_right,
                              color: colors.textSecondary,
                              size: arrowSize,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
