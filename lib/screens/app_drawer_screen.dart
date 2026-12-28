import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yoru/models/app_model.dart';
import 'package:yoru/services/apps_service.dart';

class AppDrawerScreen extends StatefulWidget {
  const AppDrawerScreen({super.key});

  @override
  State<AppDrawerScreen> createState() => _AppDrawerScreenState();
}

class _AppDrawerScreenState extends State<AppDrawerScreen>
    with WidgetsBindingObserver {
  List<AppInfo> _apps = [];
  String _query = '';
  final _appsService = AppsService();
  bool _isWorkProfileVisible = false;
  static const _workProfileKey = "is_work_profile_visible";

  Future<void> loadPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isWorkProfileVisible = prefs.getBool(_workProfileKey) ?? false;
    });
  }

  void _setWorkProfileVisible(bool value) async {
    setState(() {
      _isWorkProfileVisible = value;
    });

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool(_workProfileKey, value);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadPreferences();
    _loadApps();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshFromSystem();
    }
  }

  Future<void> _launchApp(AppInfo app) async {
    try {
      await _appsService.launchApp(app);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint('Failed to launch ${app.packageName}: $e');
    }
  }

  Future<void> _uninstallApp(AppInfo app) async {
    try {
      _appsService.uninstallApp(app);
    } catch (e) {
      debugPrint('Failed to uninstall ${app.packageName}: $e');
    }
  }

  Future<void> _loadApps() async {
    final cached = await _appsService.getCachedApps();
    if (cached.isNotEmpty && mounted) {
      setState(() => _apps = cached);
    }
    await _refreshFromSystem();
  }

  Future<void> _refreshFromSystem() async {
    final fresh = await _appsService.cacheApps();
    if (mounted) {
      setState(() => _apps = fresh);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _apps
        .where(
          (app) =>
              app.label.toLowerCase().contains(_query.toLowerCase()) &&
              (!app.isShelter || _isWorkProfileVisible),
        )
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      style: const TextStyle(
                        fontSize: 20,
                        fontFamily: 'Roboto',
                      ),
                      decoration: const InputDecoration(
                        hintText: 'search...',
                        border: InputBorder.none,
                      ),
                      onChanged: ((value) {
                        final nextFiltered = _apps
                            .where(
                              (app) =>
                                  app.label.toLowerCase().contains(
                                    value.toLowerCase(),
                                  ) &&
                                  (!app.isShelter || _isWorkProfileVisible),
                            )
                            .toList();
                        setState(() => _query = value);
                        if (nextFiltered.length == 1 && value.isNotEmpty) {
                          _launchApp(nextFiltered.first);
                        }
                      }),
                    ),
                  ),
                  const Icon(Icons.work_outlined, size: 16),
                  Switch(
                    value: _isWorkProfileVisible,
                    onChanged: _setWorkProfileVisible,
                  ),
                ],
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: ((context, index) {
                    final app = filtered[index];

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _launchApp(app),
                      onLongPress: () => _uninstallApp(app),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Row(
                          children: [
                            Text(
                              app.label.toLowerCase(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontFamily: 'Roboto',
                              ),
                            ),
                            if (app.isShelter) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.work_outlined, size: 16),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
