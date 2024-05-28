import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pretty_animated_buttons/pretty_animated_buttons.dart';
//import 'package:show_hide_password/show_hide_password.dart';
import 'package:slack_app_ui/pages/m_workspace/new.dart';
import 'dart:convert';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'package:slack_app_ui/pages/static_pages/home.dart';
import 'package:slack_app_ui/pages/static_pages/welcome.dart';
//import 'package:iconsax/iconsax.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  bool member_status = false;
  bool invalid_message = false;
  bool deactivate_message = false;
  String token = "";
  Map<String, dynamic> user_workspace = {};

  late TextEditingController workspaceNameController = TextEditingController();
  late TextEditingController emailController = TextEditingController();
  late TextEditingController passwordController = TextEditingController();
  String error = '';
  bool _isTextBoxVisible = false;

  Future<void> CreateSignIn(
      String workspace_name, String email, String password) async {
    final response = await http.post(
        Uri.parse("https://slackapi-team1.onrender.com/signin"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'workspace_name': workspace_name,
          'email': email,
          'password': password
        }));
    final body = json.decode(response.body);
    if (body['errors'] == null) {
      error = '';
      token = body['token'];
      user_workspace = body['user_workspace'];
      SharedPrefUtils.saveStr("token", body['token']);
      SharedPrefUtils.saveInt("userid", body['user_workspace']['userid']);
      SharedPrefUtils.saveInt(
          "workspaceid", body['user_workspace']['workspaceid']);
      SharedPrefUtils.saveInt("rdirectsize", 10);
      SharedPrefUtils.saveInt("rgroupsize", 10);
    } else {
      error = body['errors'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(255, 255, 255, 1),
      appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => Welcome()),
                    (route) => false);
              },
              icon: Icon(
                Icons.arrow_back,
                size: 30,
              ))),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              child: Image(image: AssetImage("assets/signin.jpg")),
            ),
            Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 5,
                    ),
                    const Center(
                      child: Text(
                        'ログイン',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Visibility(
                      visible: _isTextBoxVisible,
                      child: Container(
                        width: 450.0,
                        color: Color.fromARGB(
                            255, 233, 201, 211), // Background color
                        padding: EdgeInsets.all(8.0), // Padding around the text
                        child: Center(
                          child: Text(
                            "$error",
                            style: TextStyle(
                              color: Color.fromARGB(
                                  255, 223, 59, 47), // Text color
                              // Add more text styling as needed
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                    const Text(
                      'ワークスペース名称',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextFormField(
                      controller: workspaceNameController,
                      decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(5))),
                          contentPadding: EdgeInsets.all(5.0)),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    const Text(
                      'メール',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(5))),
                          contentPadding: EdgeInsets.all(5.0)),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    const Text(
                      'パスワード',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors
                                    .amber), // Set your desired focus color
                          ),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(5))),
                          contentPadding: EdgeInsets.all(5.0)),
                    ),
                    // ShowHidePassword(
                    //   hidePassword: false,
                    //   iconSize: 18,
                    //   visibleOffIcon: Iconsax.eye_slash,
                    //   visibleOnIcon: Iconsax.eye,
                    //   passwordField: (hidePassword) {
                    //     return TextField(
                    //       keyboardType: TextInputType.text,
                    //       obscureText: hidePassword,
                    //       controller: passwordController,
                    //       decoration: const InputDecoration(

                    //           focusedBorder: OutlineInputBorder(
                    //             borderSide: BorderSide(
                    //                 color: Colors
                    //                     .amber), // Set your desired focus color
                    //           ),
                    //           border: OutlineInputBorder(
                    //               borderRadius:
                    //                   BorderRadius.all(Radius.circular(5))),
                    //           contentPadding: EdgeInsets.all(5.0)),
                    //     );
                    //   },
                    // ),
                    const SizedBox(
                      height: 40,
                    ),
                    Center(
                      child: PrettyWaveButton(
                        borderRadius: 7,
                        child: const Text(
                          'ログイン',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                        onPressed: () async {
                          await CreateSignIn(
                            workspaceNameController.text,
                            emailController.text,
                            passwordController.text,
                          );
                          if (error == '') {
                            setState(() {
                              _isTextBoxVisible = false;
                            });
                            Future.delayed(Duration(milliseconds: 1000), () {
                              Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => MyHomePage(
                                            title: "Slack App",
                                          )),
                                  (route) => false);
                            });
                          } else {
                            setState(() {
                              _isTextBoxVisible = true;
                            });
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 5),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "アカウントを持っていませんが?",
                            style: TextStyle(
                                fontSize: 16.0, fontWeight: FontWeight.bold),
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
                              child: Text(
                                "作成",
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber),
                              ))
                        ],
                      ),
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
