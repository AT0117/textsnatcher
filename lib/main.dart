import 'package:flutter/material.dart';
import 'package:textsnatcher/home.dart';

void main() {
  runApp(TextSnatcherApp());
}

class TextSnatcherApp extends StatefulWidget {
  const TextSnatcherApp({super.key});

  @override
  State<TextSnatcherApp> createState() => _TextSnatcherAppState();
}

class _TextSnatcherAppState extends State<TextSnatcherApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Text Snatcher',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: HomePage(),
    );
  }
}
