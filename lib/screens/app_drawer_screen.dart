import 'package:flutter/material.dart';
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
  final String _query = '';
  final _appsService = AppsService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    return Scaffold(
      body: ListView.builder(
        itemCount: _apps.length,
        itemBuilder: (context, index) {
          final app = _apps[index];
          return ListTile(
            title: Text(app.label),
            trailing: app.isShelter
                ? const Icon(Icons.work_outlined, size: 18)
                : null,
          );
        },
      ),
    );
  }
}
