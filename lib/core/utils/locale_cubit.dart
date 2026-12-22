import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/language_enum.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(Locale(AppLanguage.ar.name));

  void changeLanguage(AppLanguage languageCode) {
    emit(Locale(languageCode.name));
  }

  void toggleLanguage() {
    emit(
      state.languageCode == AppLanguage.ar.name
          ? Locale(AppLanguage.en.name)
          : Locale(AppLanguage.ar.name),
    );
  }
}
