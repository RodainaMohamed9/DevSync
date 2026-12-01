import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Do not keep displaying deleted native projects from recommendation caches.
class LiveProjectGuard extends StatefulWidget {
  const LiveProjectGuard({
    super.key,
    required this.projectId,
    required this.child,
    this.unavailable = const SizedBox.shrink(),
    this.requireOpen = true,
    this.loading = const SizedBox.shrink(),
  });
  final String projectId;
  final Widget child, unavailable, loading;
  final bool requireOpen;
  @override
  State<LiveProjectGuard> createState() => _LiveProjectGuardState();
}

class _LiveProjectGuardState extends State<LiveProjectGuard> {
  late Stream<DocumentSnapshot<Map<String, dynamic>>> _stream;
  Stream<DocumentSnapshot<Map<String, dynamic>>> _watch() => FirebaseFirestore
      .instance
      .collection('projects')
      .doc(widget.projectId)
      .snapshots();
  @override
  void initState() {
    super.initState();
    _stream = _watch();
  }

  @override
  void didUpdateWidget(covariant LiveProjectGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId != widget.projectId) {
      _stream = _watch();
    }
  }

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        key: ValueKey(widget.projectId),
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return widget.unavailable;
          if (!snapshot.hasData) return widget.loading;
          final data = snapshot.data?.data();
          if (data == null || (widget.requireOpen && data['status'] != 'open'))
            return widget.unavailable;
          return widget.child;
        },
      );
}
