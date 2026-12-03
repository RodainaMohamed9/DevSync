
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../projects/data/models/discovery_project.dart';
import '../../data/repositories/requests_repository.dart';

class SendRequestButton extends StatefulWidget {
  final DiscoveryProject project;

  const SendRequestButton({super.key, required this.project});

  @override
  State<SendRequestButton> createState() => _SendRequestButtonState();
}

class _SendRequestButtonState extends State<SendRequestButton> {
  final RequestsRepository _repository = RequestsRepository();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  bool _sending = false;
  String? _existingStatus;

  @override
  void initState() {
    super.initState();
    _watchExistingRequest();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _watchExistingRequest() {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null || widget.project.isExternal) return;

    _subscription = FirebaseFirestore.instance
        .collection('requests')
        .where('senderId', isEqualTo: uid)
        .where('projectId', isEqualTo: widget.project.projectId)
        .snapshots()
        .listen((snapshot) {
      String? status;

      for (final doc in snapshot.docs) {
        final value = doc.data()['status']?.toString();

        if (value == 'accepted') {
          status = 'accepted';
          break;
        }

        if (value == 'pending') {
          status = 'pending';
        }
      }

      if (!mounted) return;

      setState(() => _existingStatus = status);
    }, onError: (_) {});
  }

  Future<void> _send() async {
    if (_sending || _existingStatus != null) return;

    if (!widget.project.canSendRequest) return;

    setState(() => _sending = true);

    try {
      await _repository.sendRequest(
        projectId: widget.project.projectId,
      );

      if (!mounted) return;

      setState(() => _existingStatus = 'pending');

      _showMessage('Collaboration request sent successfully.');
    } on ApiException catch (error) {
      if (!mounted) return;

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;

      _showMessage('Unable to send collaboration request.');
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _statusBox({
    required DevSyncColors colors,
    required IconData icon,
    required String message,
    required Color color,
    required double fontSize,
    required double iconSize,
    required double padding,
    VoidCallback? onTap,
  }) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 52),
          padding: EdgeInsets.symmetric(
            horizontal: padding,
            vertical: padding * 0.6,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: color.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: iconSize),
              SizedBox(width: padding * 0.7),
              Expanded(
                child: Text(
                  message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  color: colors.textSecondary,
                  size: iconSize,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = MediaQuery.of(context).size.width;

    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth >= 600;

    final buttonHeight = isSmallScreen
        ? 46.0
        : isTablet
        ? 58.0
        : 52.0;

    final fontSize = isSmallScreen
        ? 12.0
        : isTablet
        ? 16.0
        : 14.0;

    final iconSize = isSmallScreen ? 18.0 : 20.0;

    final padding = isSmallScreen
        ? 10.0
        : isTablet
        ? 20.0
        : 14.0;

    final project = widget.project;
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (project.isExternal) {
      return const SizedBox.shrink();
    }

    if (project.ownerId == uid) {
      return Text(
        'This is your project.',
        style: TextStyle(
          color: colors.textSecondary,
          fontSize: fontSize,
        ),
      );
    }

    if (_existingStatus == 'accepted') {
      return _statusBox(
        colors: colors,
        icon: Icons.verified_user_outlined,
        color: colors.success,
        fontSize: fontSize,
        iconSize: iconSize,
        padding: padding,
        message: 'You are already a member of this project’s channel.',
        onTap: () => AppRoutes.openWorkspace(
          context,
          project.projectId,
        ),
      );
    }

    if (_existingStatus == 'pending') {
      return _statusBox(
        colors: colors,
        icon: Icons.schedule_send_outlined,
        color: colors.primary,
        fontSize: fontSize,
        iconSize: iconSize,
        padding: padding,
        message:
        'You have already sent a collaboration request for this project. It is awaiting the owner’s response.',
      );
    }

    if (project.status == 'closed') {
      return Text(
        'This project is closed.',
        style: TextStyle(
          color: colors.textSecondary,
          fontSize: fontSize,
        ),
      );
    }

    if (uid == null ||
        project.ownerId == null ||
        project.ownerId!.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      height: buttonHeight,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _sending
                ? [
              colors.primary.withValues(alpha: 0.65),
              colors.secondary.withValues(alpha: 0.65),
            ]
                : [
              colors.primary,
              colors.secondary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ElevatedButton(
          onPressed: _sending ? null : _send,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(
              horizontal: padding,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _sending
              ? SizedBox(
            width: iconSize,
            height: iconSize,
            child: const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
              : Text(
            'Send collaboration request',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
