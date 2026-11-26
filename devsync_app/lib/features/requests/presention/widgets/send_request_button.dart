
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../projects/data/models/discovery_project.dart';
import '../../data/repositories/requests_repository.dart';

class SendRequestButton extends StatefulWidget {
  final DiscoveryProject project;

  const SendRequestButton({
    super.key,
    required this.project,
  });

  @override
  State<SendRequestButton> createState() =>
      _SendRequestButtonState();
}

class _SendRequestButtonState
    extends State<SendRequestButton> {
  final RequestsRepository _repository =
      RequestsRepository();

  bool _sending = false;
  bool _sent = false;

  Future<void> _send() async {
    if (_sending || _sent) return;

    if (widget.project.isExternal) {
      final uri = Uri.tryParse(widget.project.repositoryUrl.trim());
      if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showMessage(
          'External GitHub project. Contribute directly through its repository.',
        );
      }
      return;
    }

    setState(() => _sending = true);

    try {
      await _repository.sendRequest(
        projectId: widget.project.projectId,
      );

      if (!mounted) return;

      setState(() => _sent = true);

      _showMessage(
        'Collaboration request sent successfully.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        'Unable to send collaboration request.',
      );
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final project = widget.project;
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (!project.isExternal && project.ownerId == uid) {
      return Text(
        'This is your project.',
        style: TextStyle(color: colors.textSecondary),
      );
    }

    if (!project.isExternal && project.status == 'closed') {
      return Text(
        'This project is closed.',
        style: TextStyle(color: colors.textSecondary),
      );
    }

    if (!project.isExternal &&
        (uid == null ||
            project.ownerId == null ||
            project.ownerId!.isEmpty)) {
      return const SizedBox.shrink();
    }

    final isDisabled = _sending || _sent;

    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        gradient: _sent
            ? null
            : LinearGradient(
                colors: _sending
                    ? [
                        colors.primary.withValues(alpha: 0.65),
                        colors.secondary.withValues(alpha: 0.65),
                      ]
                    : [colors.primary, colors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        color: _sent ? colors.success : null,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ElevatedButton(
        onPressed: isDisabled ? null : _send,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _sending
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                _sent
                    ? 'Request Sent'
                    : 'Send collaboration request',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}