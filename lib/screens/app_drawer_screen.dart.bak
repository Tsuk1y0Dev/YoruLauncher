import 'package:flutter/material.dart';
import 'package:installed_apps/installed_apps.dart';

class AppDrawerScreen extends StatefulWidget {
  final List<AppInfo> apps;
  const AppDrawerScreen({super.key, required this.apps});

  @override
  State<AppDrawerScreen> createState() => _AppDrawerScreen();
}

class _AppDrawerScreen extends State<AppDrawerScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.apps
        .where((app) => app.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              TextField(
                autofocus: true,
                style: const TextStyle(fontSize: 20, fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  hintText: '> search...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() => _query = value);
                  if (filtered.length == 1 && value.isNotEmpty) {
                    InstalledApps.startApp(filtered.first.packageName);
                    Navigator.of(context).pop();
                  }
                },
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final app = filtered[index];
                    return GestureDetector(
                      onTap: () {
                        InstalledApps.startApp(app.packageName);
                        Navigator.of(context).pop();
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          app.name.toLowerCase(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
