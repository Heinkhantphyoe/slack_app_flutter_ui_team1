import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gif/gif.dart';
import 'package:http/http.dart' as http;
import 'package:pretty_animated_buttons/pretty_animated_buttons.dart';
import 'package:slack_app_ui/pages/change_password/new.dart';
import 'package:slack_app_ui/pages/layouts/log_out.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'package:slack_app_ui/pages/static_pages/home.dart';

class UserEdit extends StatefulWidget {
  UserEdit({super.key});

  @override
  State<UserEdit> createState() => _UserEditState();
}

class _UserEditState extends State<UserEdit> with TickerProviderStateMixin {
  TextEditingController nameController = TextEditingController();
  TextEditingController workspace_nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  String? userName;
  String? email;
  String? workspace_name;
  String? token;
  int? user_id;
  int? workspace_id;
  bool status = false;

  final _formKey = GlobalKey<FormState>();
  late final GifController controller1;

  @override
  void initState() {
    controller1 = GifController(vsync: this);

    super.initState();
    fetchData();
  }

  @override
  void dispose() {
    controller1.dispose();
    super.dispose();
  }

  Future<void> fetchData() async {
    token = await SharedPrefUtils.getStr("token");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");
    user_id = await SharedPrefUtils.getInt("userid");
    final response = await http.get(
      Uri.parse(
          "https://slackapi-team1.onrender.com/home?workspace_id=$workspace_id&user_id=$user_id"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );

    final dynamic body = json.decode(response.body);
    if (response.statusCode == 200) {
      setState(() {
        email = '${body["m_user"]['email']}';
        userName = '${body["m_user"]['name']}';
        workspace_name = '${body["m_workspace"]["workspace_name"]}';
        nameController = TextEditingController(text: userName);
        workspace_nameController = TextEditingController(text: workspace_name);
        emailController = TextEditingController(text: email);
      });
    }
  }

  Future editUser(String name) async {
    user_id = await SharedPrefUtils.getInt("userid");
    token = await SharedPrefUtils.getStr("token");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");
    final response = await http.post(
        Uri.parse(
            "https://slackapi-team1.onrender.com/m_users/edit?user_id=$user_id"),
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'name': name.trim(),
        }));
    if (response.statusCode == 200) {
      setState(() {
        status = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 550,
              decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey,
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    )
                  ],
                  color: Colors.amber,
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50))),
              child: Column(
                children: [
                  SizedBox(height: 50),
                  Row(
                    children: [
                      IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      MyHomePage(title: 'Slack App')),
                            );
                          },
                          icon: Icon(
                            Icons.arrow_back,
                            size: 30,
                          )),
                      SizedBox(
                        width: 80,
                      ),
                      Text(
                        "プロフィール",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                            border: Border.all(width: 2, color: Colors.black),
                            color: Colors.white,
                            shape: BoxShape.circle),
                        child: Icon(Icons.person, size: 180),
                        // child: Gif(
                        //   image: AssetImage("assets/bunny.gif"),
                        //   controller: controller1,
                        //   autostart: Autostart.loop,
                        //   onFetchCompleted: () {
                        //     controller1.reset();
                        //     controller1.forward();
                        //   },
                        // )
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        nameController.text,
                        style: TextStyle(
                            fontSize: 25, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        emailController.text,
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                  SizedBox(height: 50),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          MyHomePage(title: 'Slack App')),
                                );
                              },
                              icon: Icon(
                                Icons.home,
                                color: Colors.black,
                                size: 35,
                              )),
                          Text(
                            "ホーム",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          )
                        ],
                      ),
                      Column(
                        children: [
                          IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => ChangePassword(
                                          userdata: emailController.text)),
                                );
                              },
                              icon: Icon(
                                Icons.lock,
                                color: Colors.black,
                                size: 35,
                              )),
                          Text(
                            "パスワード変更",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          )
                        ],
                      ),
                      Column(
                        children: [
                          IconButton(
                              onPressed: () {
                                Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => Logout()),
                                    (route) => false);
                              },
                              icon: Icon(
                                Icons.logout,
                                color: Colors.black,
                                size: 35,
                              )),
                          Text(
                            "ログアウト",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          )
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
            SizedBox(
              height: 70,
            ),
            Container(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 15,
                      ),
                      Text(
                        '名称を変更したいですか?',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Form(
                      key: _formKey,
                      child: TextFormField(
                          cursorColor: Colors.black,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '名称を入力してください。';
                            }
                            return null;
                          },
                          controller: nameController,
                          decoration: InputDecoration(
                            focusedBorder: const OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: Colors
                                      .amber), // Set your desired focus color
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5)),
                            labelText: '名称',
                          )),
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PrettyWaveButton(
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
                          Future.delayed(Duration(milliseconds: 800), () async {
                            if (_formKey.currentState!.validate()) {
                              await editUser(nameController.text);
                              if (status == true) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => UserEdit()),
                                );
                              }
                            }
                            ;
                          });
                        },
                      ),
                      SizedBox(width: 10),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
