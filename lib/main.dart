import 'package:flutter/material.dart';
import 'package:flutter_mentions/flutter_mentions.dart';
import 'package:slack_app_ui/pages/logo/logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(Portal(
      child: MaterialApp(
    home: LogoPage(),
    debugShowCheckedModeBanner: false,
  )));
}
