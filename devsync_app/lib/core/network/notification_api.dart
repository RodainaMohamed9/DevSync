import 'api_client.dart';

enum RequestNotificationEvent {
  created,
  accepted,
  declined,
}

class NotificationApi {
  final ApiClient _client;

  NotificationApi({ApiClient? client})
      : _client = client ?? ApiClient();

  Future<void> notifyRequestEvent({
    required String requestId,
    required RequestNotificationEvent event,
  }) async {
    await _client.post(
      '/api/notifications/request-event',
      body: {
        'requestId': requestId,
        'event': event.name,
      },
    );
  }
}