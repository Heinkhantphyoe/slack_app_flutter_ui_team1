import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:http/http.dart' as http;
import 'package:pretty_animated_buttons/pretty_animated_buttons.dart';
import 'package:slack_app_ui/pages/sessions/new.dart';
import 'dart:convert';

import 'package:slack_app_ui/pages/static_pages/welcome.dart';

class workspacenew extends StatefulWidget {
  const workspacenew({super.key});
  @override
  State<workspacenew> createState() => _workspacenewState();
}

class _workspacenewState extends State<workspacenew> {
  late TextEditingController workspaceNameController = TextEditingController();
  late TextEditingController channelNameController = TextEditingController();
  late TextEditingController nameController = TextEditingController();
  late TextEditingController emailController = TextEditingController();
  late TextEditingController passwordController = TextEditingController();
  late TextEditingController passwordConfirmController =
      TextEditingController();
  List<dynamic> error = [];
  bool _isTextBoxVisible = false;
  bool status = false;
  Future<bool> createMWorkspace(
    String name,
    String email,
    String password,
    String password_confirmation,
    String profile_image,
    String remember_digest,
  ) async {
    final response = await http.post(
        Uri.parse("https://slackapi-team1.onrender.com/m_users"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password_confirmation,
          'profile_image': profile_image,
          'remember_digest': remember_digest,
          'admin': 1,
        }));
    final responseJson = jsonDecode(response.body);

    if (response.statusCode == 201) {
      setState(() {
        status = true;
      });
      return status;
    } else {
      setState(() {
        error = responseJson['error'];
      });
      return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amber,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 80.0),
                child: Text(
                  'ワークスペース作成',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 30.0,
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              // Adjust top padding as needed
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.only(topLeft: Radius.circular(80))),
                margin: EdgeInsets.only(top: 50),
                padding: EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40.0),
                    Visibility(
                      visible: _isTextBoxVisible,
                      child: ListView.builder(
                        shrinkWrap: true, // Adjust to fit children size
                        itemCount: error.length, // Number of error messages
                        itemBuilder: (context, index) {
                          return Row(
                            // Row to add bullets before each error message
                            crossAxisAlignment: CrossAxisAlignment
                                .start, // Align messages to the top
                            children: [
                              Container(
                                // Bullet container
                                margin: EdgeInsets.only(
                                    top: 4.0), // Align bullet with the text
                                width: 8.0,
                                height: 8.0,
                                decoration: BoxDecoration(
                                  color: Colors.red, // Bullet color
                                  shape: BoxShape.circle, // Bullet shape
                                ),
                              ),
                              SizedBox(
                                  width:
                                      8.0), // Spacing between bullet and text
                              Expanded(
                                // Expanded to fill available width
                                child: Text(
                                  error[index], // Display current error message
                                  style: TextStyle(
                                      color: Colors.red), // Text color
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const Text(
                      'ワークスペース名称',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                    SizedBox(
                      height: 45,
                      child: TextField(
                        controller: workspaceNameController,
                        decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    const Text(
                      'チャンネル名称',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                    SizedBox(
                      height: 45,
                      child: TextField(
                        controller: channelNameController,
                        decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.0),
                    Text(
                      '名称',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                    SizedBox(
                      height: 45,
                      child: TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.0),
                    Text(
                      'メール',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                    SizedBox(
                      height: 45,
                      child: TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.0),
                    Text(
                      'パスワード',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                    SizedBox(
                      height: 45,
                      child: TextField(
                        obscureText: true,
                        controller: passwordController,
                        decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.0),
                    Text(
                      'パスワード確認',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                    SizedBox(height: 8.0),
                    SizedBox(
                      height: 45,
                      child: TextField(
                        obscureText: true,
                        controller: passwordConfirmController,
                        decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 25.0),
                    Center(
                      child: PrettyWaveButton(
                        borderRadius: 7.0,
                        child: const Text(
                          'アカウントを作る',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.amber,
                          ),
                        ),
                        onPressed: () {
                          Future.delayed(Duration(milliseconds: 1000),
                              () async {
                            bool status1 = await createMWorkspace(
                              nameController.text,
                              emailController.text,
                              passwordController.text,
                              passwordConfirmController.text,
                              channelNameController.text,
                              workspaceNameController.text,
                            );
                            if (status1 == true) {
                              showSuccessDialog(context);
                            } else {
                              _isTextBoxVisible = true;
                            }
                          });
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "アカウントをお持ちですか？",
                          style: TextStyle(
                              fontSize: 16.0, fontWeight: FontWeight.bold),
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
                            child: Text(
                              "ログイン",
                              style: TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber),
                            ))
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void showSuccessDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.black,
        content: Text(
          'おめでとう！サインアップは成功しました。',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const Welcome()),
                  (route) => false);
            },
            child: Text(
              'はい',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
            ),
          ),
        ],
      );
    },
  );
}
