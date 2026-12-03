import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/core/localization/tr_material.dart';

class PublicProfileAvatar extends StatefulWidget {
  const PublicProfileAvatar({
    super.key,
    required this.uid,
    required this.name,
    required this.photoUrl,
    this.size = 56,
  });
  final String uid, name, photoUrl;
  final double size;
  @override
  State<PublicProfileAvatar> createState() => _PublicProfileAvatarState();
}

class _PublicProfileAvatarState extends State<PublicProfileAvatar> {
  late Stream<DocumentSnapshot<Map<String, dynamic>>> _stream;
  void _bind() {
    _stream = FirebaseFirestore.instance
        .collection('publicProfilePhotos')
        .doc(widget.uid)
        .snapshots();
  }

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(covariant PublicProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) _bind();
  }

  Widget _fallback() {
    final uri = Uri.tryParse(widget.photoUrl);
    final label = widget.name.trim();
    final initials = label.isEmpty ? 'D' : label.characters.first.toUpperCase();
    final placeholder = Center(
      child: Text(
        initials,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return placeholder;
    }
    return Image.network(
      uri.toString(),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(widget.size * .25),
    child: SizedBox.square(
      dimension: widget.size,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _stream,
          builder: (context, snapshot) {
            // Never show a cached photo on a denied or ended subscription.
            final data = snapshot.hasError ? null : snapshot.data?.data();
            final raw = data?['photoBase64'];
            if (data?['enabled'] == true &&
                raw is String &&
                raw.isNotEmpty &&
                raw.length <= 409600) {
              try {
                return Image.memory(
                  base64Decode(raw),
                  fit: BoxFit.cover,
                  cacheWidth: 160,
                  errorBuilder: (_, _, _) => _fallback(),
                );
              } on FormatException {
                return _fallback();
              }
            }
            return _fallback();
          },
        ),
      ),
    ),
  );
}
