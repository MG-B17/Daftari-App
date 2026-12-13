import 'package:flutter/material.dart';

import '../config/app_links.dart';

abstract final class AppConstants {
  static const designSize = Size(390, 844);
  static const defaultLocale = Locale('ar');
  static const supportedLocales = [Locale('ar'), Locale('en')];
  static const fontFamily = 'Cairo';
  static const appVersion = '1.0.0';
  static const supportEmail = AppLinks.supportEmail;
  static const privacyPolicyVersion = '1.0';
}
