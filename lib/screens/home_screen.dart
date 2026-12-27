import 'dart:async';

import 'package:flutter/material.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:yoru/screens/app_drawer_screen.dart';
import 'package:yoru/screens/settings_screen.dart';
import 'package:yoru/widgets/main_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<AppInfo> _allApps = [];
  // ignore: unused_field
  late Timer _timer;
  DateTime _now = DateTime.now();

  final List<String> _pinnedPackages = ['org.telegram.messanger'];

  @override
  void initState() {
    super.initState();
    _loadApps();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  Future<void> _loadApps() async {
    final apps = await InstalledApps.getInstalledApps(excludeSystemApps: false);
    apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    setState(() => _allApps = apps);
  }

  void _pushScreen(Widget screen, bool opaque) {
    Navigator.of(context).push(
      PageRouteBuilder(
	  opaque: opaque,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => screen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timeStr =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';
    final pinnedApps = _allApps
        .where((app) => _pinnedPackages.contains(app.packageName))
        .toList();

    return PopScope(
      canPop: false,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () => _pushScreen(SettingsScreen(), false),
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity != null &&
              details.primaryVelocity! < -300) {
            _pushScreen(AppDrawerScreen(), true);
          }
        },
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 28.0,
                vertical: 48.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeStr,
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const Spacer(),
                  ...pinnedApps.map(
                    (app) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: GestureDetector(
                        onTap: () => InstalledApps.startApp(app.packageName),
                        child: Text(
                          app.name.toLowerCase(),
                          style: const TextStyle(
                            fontSize: 22,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  MainBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
