import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_strings.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en')) {
    _load();
  }

  static const Map<String, String> names = {'en': 'English', 'ar': 'العربية'};
  static const List<Locale> supported = [Locale('en'), Locale('ar')];
  int _version = 0;
  Future<void> _writes = Future<void>.value();

  Future<void> _load() async {
    final version = _version;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (isClosed || _version != version) return;
      final saved = prefs.getString('locale') ?? 'en';
      final code = names.containsKey(saved) ? saved : 'en';
      AppLang.code = code;
      emit(Locale(code));
    } catch (_) {
      // A preferences failure must not block application startup.
    }
  }

  Future<void> change(String code) async {
    if (isClosed || !names.containsKey(code)) return;
    _version++;
    AppLang.code = code;
    emit(Locale(code));
    // Serialize preference writes; a late startup read cannot override a tap.
    _writes = _writes.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('locale', code);
      } catch (_) {
        // Keep the selected in-memory locale even if persistence fails.
      }
    });
    await _writes;
  }
}
