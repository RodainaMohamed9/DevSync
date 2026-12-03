import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/core/localization/app_strings.dart';
import 'package:devsync/core/localization/locale_cubit.dart';
import 'package:devsync/core/localization/tr_material.dart' as translated;
import 'package:devsync/core/routes/app_router.dart';
import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/features/chat/data/models/chat_message_model.dart';
import 'package:devsync/features/chat/data/repo/chat_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('chat message parsing preserves raw user text and ignores legacy external image URLs', () {
    final message = ChatMessageModel.fromMap('id', {
      'senderId': 'member',
      'senderName': 'Home',
      'text': 'Home',
      'imageUrl': 'https://example.com/image.png',
      'createdAt': Timestamp.fromMillisecondsSinceEpoch(1000),
      'readBy': ['member', 'owner', 'owner', 12],
    });
    expect(message.text, 'Home');
    expect(message.senderName, 'Home');
    expect(message.hasImage, isFalse);
    expect(message.seenByOthers(), 1);
    expect(message.isReadBy('owner'), isTrue);
  });
  test('attachment checks reject unsupported and oversized inputs', () {
    expect(ChatRepo.supportedImage(Uint8List.fromList([1, 2, 3, 4])), isFalse);
    expect(
      ChatRepo.supportedImage(Uint8List(ChatRepo.maxImageBytes + 1)),
      isFalse,
    );
    expect(
      ChatRepo.supportedImage(Uint8List.fromList([255, 216, 255, 0, 255, 217])),
      isTrue,
    );
  });
  test(
    'latest explicit locale wins over startup preferences and is persisted',
    () async {
      SharedPreferences.setMockInitialValues({'locale': 'en'});
      final cubit = LocaleCubit();
      await Future.wait([
        cubit.change('ar'),
        cubit.change('en'),
        cubit.change('ar'),
      ]);
      expect(cubit.state.languageCode, 'ar');
      expect((await SharedPreferences.getInstance()).getString('locale'), 'ar');
      await cubit.change('fr');
      expect(cubit.state.languageCode, 'ar');
      await cubit.close();
    },
  );
  testWidgets(
    'Arabic locale is RTL and localized labels do not translate native user content',
    (tester) async {
      TextDirection? direction;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: LocaleCubit.supported,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              direction = Directionality.of(context);
              return const Scaffold(
                body: Column(children: [translated.Text('Home'), Text('Home')]),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(direction, TextDirection.rtl);
      expect(trText('Home', 'ar'), isNot('Home'));
      expect(find.text(trText('Home', 'ar')), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
    },
  );
  test('chat route is registered', () {
    final route = AppRouter.onGenerateRoute(
      const RouteSettings(name: AppRoutes.chat),
    );
    expect(route?.settings.name, AppRoutes.chat);
  });
}
