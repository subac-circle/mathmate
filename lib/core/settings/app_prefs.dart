import 'package:flutter/foundation.dart';

class AppPrefs {
  const AppPrefs({this.somali = true, this.dark = false});

  final bool somali;
  final bool dark;

  AppPrefs copyWith({bool? somali, bool? dark}) =>
      AppPrefs(somali: somali ?? this.somali, dark: dark ?? this.dark);
}

final appPrefs = ValueNotifier(const AppPrefs());

/// Picks the Somali or English text.
String tr(String so, String en) => appPrefs.value.somali ? so : en;
