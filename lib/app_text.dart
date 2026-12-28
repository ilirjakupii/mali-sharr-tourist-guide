import 'package:flutter/foundation.dart';

class AppText {
  static String language = 'Shqip';

  static String tr(String sq, String en, String mk) {
    switch (language) {
      case 'English': return en;
      case 'Македонски': return mk;
      default: return sq;
    }
  }
}
