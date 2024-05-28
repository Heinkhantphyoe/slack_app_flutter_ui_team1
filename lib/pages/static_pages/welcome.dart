import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:slack_app_ui/pages/m_workspace/new.dart';
import 'package:slack_app_ui/pages/sessions/new.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:pretty_animated_buttons/pretty_animated_buttons.dart';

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
      backgroundColor: Color.fromARGB(255, 250, 245, 245),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 20),
          Container(
              child: Image.asset(
            "assets/welcome.jpg",
          )),
          SizedBox(height: 50.0),
          Container(
            decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.only(
                    topRight: Radius.circular(50),
                    topLeft: Radius.circular(50))),
            height: 430,
            width: double.infinity,
            child: Column(
              children: [
                SizedBox(height: 40),
                Center(
                    child: Animate(
                  child: AnimatedTextKit(
                    animatedTexts: [
                      TypewriterAnimatedText('SLACK APP へようこそ',
                          textStyle: TextStyle(
                              fontSize: 27, fontWeight: FontWeight.bold),
                          speed: Duration(milliseconds: 150)),
                    ],
                    onTap: () {
                      print("Tap Event");
                    },
                    isRepeatingAnimation: false,
                  ),
                )),
                SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "素敵な思い出を",
                    style:
                        TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "SLACK APPで作りましょう...",
                    style:
                        TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 50.0),
                PrettyWaveButton(
                  backgroundColor: Colors.black,
                  child: const Text(
                    'ログイン',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white),
                  ),
                  onPressed: () {
                    Future.delayed(Duration(milliseconds: 1000), () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Login(),
                        ),
                      );
                    });
                  },
                ),
                SizedBox(height: 10),
                PrettyWaveButton(
                  child: const Text(
                    'ワークスペース作成',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () {
                    Future.delayed(Duration(milliseconds: 1000), () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const workspacenew(),
                        ),
                      );
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
