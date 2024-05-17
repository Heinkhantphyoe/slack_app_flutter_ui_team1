import 'package:flutter/material.dart';
import 'package:slack_app_ui/pages/static_pages/deep_link_handler.dart';

class LogoPage extends StatefulWidget {
  LogoPage({super.key});

  @override
  State<LogoPage> createState() => _LogoPageState();
}

class _LogoPageState extends State<LogoPage> {
  @override
  void initState() {
    Future.delayed(Duration(milliseconds: 2500), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DeepLinkHandler()),
      );
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 4, 3, 30),
      body: Container(
          width: double.infinity,
          height: double.infinity,
          child: Image.asset("assets/slack_logo.png")),
    );
  }
}
