import 'package:flutter/material.dart';
import 'package:yoru/screens/home_screen.dart';

void main() => runApp(const YoruApp());

class YoruApp extends StatelessWidget {
       const YoruApp({super.key});


       @override
         Widget build(BuildContext context) {
                 return MaterialApp(
                 title: 'Yoru',
                 debugShowCheckedModeBanner: false,
                 theme: ThemeData.dark().copyWith(
                 scaffoldBackgroundColor: const Color(0xFF000000),
                 splashFactory: NoSplash.splashFactory,
                 highlightColor: Colors.transparent
               ),
               home: const HomeScreen(),
               );
         }
}
