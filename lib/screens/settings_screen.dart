import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
	backgroundColor: Colors.transparent,
      body: Container(decoration: BoxDecoration(color: Color(0xB2000000))),
    );
  }
}
