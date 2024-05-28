import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pretty_animated_buttons/pretty_animated_buttons.dart';
import 'package:slack_app_ui/pages/layouts/appbar.dart';
import 'package:slack_app_ui/pages/layouts/log_out.dart';
import 'package:slack_app_ui/pages/leftpannels/leftpannel.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import "package:http/http.dart" as http;
import 'package:slack_app_ui/pages/static_pages/home.dart';

class ChangePassword extends StatefulWidget {
  ChangePassword({super.key, required this.userdata});
  dynamic userdata;

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmController = TextEditingController();

  String? token = "";
  int? user_id;
  bool _isTextBoxVisible = false;
  String error = '';
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(
        Duration(seconds: 2),
        (Timer t) => setState(() {
              if (member_status == false) {
                timerHome?.cancel();
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => Logout()),
                    (route) => false);
              }
            }));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> changepassword(String password, String confirmpassword) async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    final response = await http.get(
      Uri.parse("https://slackapi-team1.onrender.com/home?user_id=$user_id"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );

    final postResponse = await http.post(
        Uri.parse(
            "https://slackapi-team1.onrender.com/change_password?user_id=$user_id"),
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'm_user': {
            'password': password,
            'password_confirmation': confirmpassword,
          }
        }));

    final responseJson = jsonDecode(postResponse.body);

    if (responseJson['error'] == null) {
      error = '';

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Hello This is Snackbar'),
      ));
    } else {
      error = responseJson['error'];
    }
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 228, 225, 225),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 25,
            ),
            IconButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => MyHomePage(title: "slack app")),
                      (route) => false);
                },
                icon: Icon(
                  Icons.arrow_back,
                  size: 30,
                )),
            Container(
                width: 400,
                height: 230,
                child: Image.asset(
                  "assets/change.png",
                )),
            const SizedBox(
              height: 80.0,
            ),
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.only(topLeft: Radius.circular(50))),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Padding(
                          padding: EdgeInsets.only(top: 20.0, bottom: 30.0),
                          child: Center(
                            child: Text(
                              'パスワード更新',
                              style: TextStyle(
                                  fontSize: 30, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Visibility(
                          visible: _isTextBoxVisible,
                          child: Container(
                            width: 450.0,
                            color: Color.fromARGB(
                                255, 233, 201, 211), // Background color
                            padding:
                                EdgeInsets.all(8.0), // Padding around the text
                            child: Center(
                              child: Text(
                                '$error',
                                style: TextStyle(
                                  color: Color.fromARGB(
                                      255, 223, 59, 47), // Text color
                                  // Add more text styling as needed
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'メール',
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold),
                                ),
                                TextFormField(
                                  readOnly: true,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 10),
                                    focusedBorder: OutlineInputBorder(
                                        // Set your desired focus color
                                        ),
                                    border: OutlineInputBorder(),
                                    hintText: '${widget.userdata}',
                                    isDense: true,
                                  ),
                                ),
                              ]),
                        ),
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'パスワード',
                                style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold),
                              ),
                              TextFormField(
                                controller: passwordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 10),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Colors
                                            .amber), // Set your desired focus color
                                  ),
                                  border: OutlineInputBorder(),
                                  // hintText: 'Enter a search term',
                                  isDense: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'パスワード確認',
                                style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold),
                              ),
                              TextFormField(
                                controller: confirmController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 10),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Colors
                                            .amber), // Set your desired focus color
                                  ),
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 16),
                          child: Center(
                            child: PrettyWaveButton(
                              borderRadius: 7.0,
                              child: const Text(
                                '更新',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                              onPressed: () {
                                Future.delayed(Duration(milliseconds: 1000),
                                    () async {
                                  await changepassword(passwordController.text,
                                      confirmController.text);
                                  if (error == '') {
                                    setState(() {
                                      _isTextBoxVisible = false;
                                    });
                                    showSuccessDialog(context);
                                  } else {
                                    setState(() {
                                      _isTextBoxVisible = true;
                                    });
                                  }
                                });
                              },
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 14,
                        )
                      ],
                    ),
                  ),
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
        content: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'おめでとう！パスワードの更新は成功しました。',
            style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Close the dialog
              Navigator.of(context).pop();
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (context) => MyHomePage(
                            title: 'SLACK APP',
                          )),
                  (route) => false);
            },
            child: Text(
              'はい',
              style:
                  TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      );
    },
  );
}
