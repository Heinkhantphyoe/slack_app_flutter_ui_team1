import 'package:flutter/material.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:http/http.dart' as http;
import 'package:pretty_animated_buttons/pretty_animated_buttons.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'dart:convert';

import 'package:slack_app_ui/pages/static_pages/welcome.dart';

class MemberConfirm extends StatefulWidget {
  String? email;
  String? channel_name;
  String? workspace_name;
  String? workspaceid;
  MemberConfirm(
      this.email, this.channel_name, this.workspace_name, this.workspaceid,
      {super.key});
  @override
  _MemberConfirmState createState() {
    return _MemberConfirmState(
        email, channel_name, workspace_name, workspaceid);
  }
}

class _MemberConfirmState extends State<MemberConfirm> {
  String? email;
  String? channel_name;
  String? workspace_name;
  String? workspaceid;
  _MemberConfirmState(
      this.email, this.channel_name, this.workspace_name, this.workspaceid);

  late TextEditingController nameController = TextEditingController();
  late TextEditingController passwordController = TextEditingController();
  late TextEditingController passwordConfirmController =
      TextEditingController();

  List<dynamic> error = [];
  bool _isTextBoxVisible = false;
  bool status = false;
  String? token;

  Future<bool> createNewMember(
    String name,
    String password,
    String passwordConfirmation,
  ) async {
    token = await SharedPrefUtils.getStr("token");
    final response = await http.post(
        Uri.parse(
            "https://slackapi-team1.onrender.com/m_users?invite_workspaceid=$workspaceid"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'profile_image': channel_name,
          'remember_digest': workspace_name,
          'admin': 0,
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
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipPath(
              clipper: WaveClipperTwo(),
              child: Container(
                width: double.infinity,
                height: 120,
                color: Colors.amber,
              ),
            ),
            Container(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      '会員確認',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 30.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  Visibility(
                    visible: _isTextBoxVisible,
                    child: ListView.builder(
                      shrinkWrap: true, // Adjust to fit children size
                      itemCount: error.length, // Number of error messages
                      itemBuilder: (context, index) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment
                              .start, // Align messages to the top
                          children: [
                            Container(
                              // Bullet container
                              margin: const EdgeInsets.only(
                                  top: 4.0), // Align bullet with the text
                              width: 8.0,
                              height: 8.0,
                              decoration: const BoxDecoration(
                                color: Colors.red, // Bullet color
                                shape: BoxShape.circle, // Bullet shape
                              ),
                            ),
                            const SizedBox(
                                width: 8.0), // Spacing between bullet and text
                            Expanded(
                              // Expanded to fill available width
                              child: Text(
                                error[index], // Display current error message
                                style: const TextStyle(
                                    color: Colors.red), // Text color
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 10),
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
                      readOnly: true,
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                              color:
                                  Colors.amber), // Set your desired focus color
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        hintText: '${widget.workspace_name}',
                        border: OutlineInputBorder(),
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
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
                      readOnly: true,
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                              color:
                                  Colors.amber), // Set your desired focus color
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        hintText: '${widget.channel_name}',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  const Text(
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
                      decoration: const InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                              color:
                                  Colors.amber), // Set your desired focus color
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        border: OutlineInputBorder(),
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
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
                      readOnly: true,
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                              color:
                                  Colors.amber), // Set your desired focus color
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        hintText: '${widget.email}',
                        border: OutlineInputBorder(),
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  const Text(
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
                              color:
                                  Colors.amber), // Set your desired focus color
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        border: OutlineInputBorder(),
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  const Text(
                    'パスワード確認',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.0,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  SizedBox(
                    height: 45,
                    child: TextField(
                      obscureText: true,
                      controller: passwordConfirmController,
                      decoration: const InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                              color:
                                  Colors.amber), // Set your desired focus color
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        border: OutlineInputBorder(),
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30.0),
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
                        Future.delayed(Duration(milliseconds: 1000), () async {
                          bool status1 = await createNewMember(
                            nameController.text,
                            passwordController.text,
                            passwordConfirmController.text,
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
                ],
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
        content: const Text(
          'おめでとう！サインアップは成功しました。',
          style: TextStyle(
              fontSize: 18, color: Colors.amber, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Close the dialog
              Navigator.of(context).pop();
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const Welcome()),
                  (route) => false);
            },
            child: const Text(
              'OK',
              style:
                  TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      );
    },
  );
}
