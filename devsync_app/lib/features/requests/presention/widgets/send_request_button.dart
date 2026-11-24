
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/network/api_client.dart';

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
    final project = widget.project;

    final uid =
        FirebaseAuth.instance.currentUser?.uid;

    if (project.isExternal) {
      return const Text(
        'External GitHub project. Contribute directly '
        'through its GitHub repository.',
      );
    }

    if (project.ownerId == uid) {
      return const Text('This is your project.');
    }

    if (project.status == 'closed') {
      return const Text(
        'This project is closed.',
      );
    }

    if (uid == null ||
        project.ownerId == null ||
        project.ownerId!.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _sending || _sent
            ? null
            : _send,
        icon: _sending
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
            : Icon(
                _sent
                    ? Icons.check_circle_outline
                    : Icons.handshake_outlined,
              ),
        label: Text(
          _sent
              ? 'Request Sent'
              : _sending
                  ? 'Sending...'
                  : 'Send Collaboration Request',
        ),
      ),
    );
  }
}
