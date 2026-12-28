import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yoru/models/app_model.dart';

class AppsService {
  static const _channel = MethodChannel('launcher/apps');
  static const _cacheKey = 'cached_apps_list';

  Future<List<AppInfo>> getCachedApps() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cacheKey);
    if (jsonString == null) return [];

    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((e) => AppInfo.fromMap(e)).toList();
  }

  Future<List<AppInfo>> cacheApps() async {
    final List<dynamic> rawList = await _channel.invokeMethod('getApps');

    final apps = rawList.map((e) => AppInfo.fromMap(e)).toList();
    apps.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));

    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(apps.map((e) => e.toJson()).toList());
    await prefs.setString(_cacheKey, jsonString);

    return apps;
  }

  Future<void> launchApp(AppInfo app) async {
    await _channel.invokeMethod('launchApp', {
      'packageName': app.packageName,
      'className': app.className,
      'userSerial': app.userSerial,
    });
  }

  Future<void> uninstallApp(AppInfo app) async {
    await _channel.invokeMethod('uninstallApp', {
      'packageName': app.packageName,
      'className': app.className,
      'userSerial': app.userSerial,
    });
  }
}
