import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/features/notifications/data/inbox_notification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('incoming notification parses and opens incoming requests', () {
    final item = InboxNotification.tryParse('n1', {
      'event': 'created',
      'requestId': 'r1',
      'senderName': 'Developer',
      'projectTitle': 'App',
      'createdAt': Timestamp.fromMillisecondsSinceEpoch(1000),
      'read': false,
    })!;
    expect(item.isIncoming, isTrue);
    expect(item.read, isFalse);
    expect(item.message, contains('App'));
    expect(item.createdAt, isNotNull);
  });
  test('response opens sent requests', () {
    for (final event in ['accepted', 'declined']) {
      final item = InboxNotification.tryParse('n2', {
        'event': event,
        'requestId': 'r1',
        'read': true,
      })!;
      expect(item.isIncoming, isFalse);
      expect(item.read, isTrue);
    }
  });
  test('unknown event and malformed request are skipped', () {
    expect(
      InboxNotification.tryParse('n', {'event': 'other', 'requestId': 'r'}),
      isNull,
    );
    expect(
      InboxNotification.tryParse('n', {'event': 'created', 'requestId': null}),
      isNull,
    );
  });
}
