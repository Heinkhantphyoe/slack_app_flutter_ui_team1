import 'package:flutter/material.dart';
import 'package:slack_app_ui/pages/m_workspace/new.dart';
import 'package:slack_app_ui/pages/sessions/new.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:slack_app_ui/pages/static_pages/home.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amber,
      body: Padding(
        padding: const EdgeInsets.all(35.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 170.0),
            Container(
                width: 140, height: 140, child: Image.asset("assets/chat.png")),
            SizedBox(height: 50.0),
            Center(
                child: Animate(
                    child: Text(
              'スラックアプリ',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ))),
            const Center(
              child: Text(
                'からようこそ',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),
            ),
            const SizedBox(
              height: 50,
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Login(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.fromLTRB(53, 10, 53, 10),
                  backgroundColor: Colors.black,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(5)))),
              child: const Text(
                'ログイン',
                style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const workspacenew(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  backgroundColor: Colors.black,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(5)))),
              child: const Text(
                'ワークスペース作成',
                style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
