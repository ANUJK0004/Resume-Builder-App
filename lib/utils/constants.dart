import 'dart:io';

import 'package:flutter/foundation.dart';

class Constants {
  // Base URL of your FastAPI backend
  static String get apiBaseUrl {
    if (kIsWeb) {
      return "http://localhost:8000";
    }
    if (Platform.isAndroid) {
      // Android emulator uses 10.0.2.2
      return "http://10.0.2.2:8000";
    }
    if (Platform.isIOS) {
      // iOS simulator uses localhost
      return "http://127.0.0.1:8000";
    }
    // Physical device → replace with your PC LAN IP
    return "http://10.244.190.10:8000"; // ⚠️ update with your actual IP
  }


  // Auth Endpoints
  static const String loginEndpoint = "/auth/login";
  static const String signupEndpoint = "/auth/signup";
  static const String profileEndpoint = "/auth/profile";
  static const String refreshEndpoint = "/auth/refresh";

  // Resume Endpoints
  static const String resumeEndpoint = "/resume"; // POST, GET, PUT, DELETE
  static const String atsScoreEndpoint = "/resume/ats-score";

  // JD Endpoints
  static const String jdUploadEndpoint = "/jd/upload";
  static const String jdAnalyzeEndpoint = "/jd/analyze";

  // Storage keys
  static const String jwtTokenKey = "jwt_token";
  static const String userKey = "user_data";
}