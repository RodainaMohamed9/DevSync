import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_strings.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en')) {
    _load();
  }

  static const Map<String, String> names = {
    'en': 'English',
    'ar': 'العربية',
  };

  static const List<Locale> supported = [
    Locale('en'),
    Locale('ar'),
  ];

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (isClosed) return;

    final code = prefs.getString('locale') ?? 'en';
    final isSupported = supported.any((l) => l.languageCode == code);
    final finalCode = isSupported ? code : 'en';

    AppLang.code = finalCode;
    emit(Locale(finalCode));
  }

  Future<void> change(String code) async {
    final isSupported = supported.any((l) => l.languageCode == code);
    if (!isSupported) return;

    AppLang.code = code;
    emit(Locale(code));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', code);
  }
}