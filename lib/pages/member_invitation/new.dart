import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:slack_app_ui/pages/layouts/appbar.dart';
import 'package:slack_app_ui/pages/layouts/log_out.dart';
import 'package:slack_app_ui/pages/leftpannels/leftpannel.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import "package:http/http.dart" as http;
import 'package:slack_app_ui/pages/static_pages/home.dart';

class MemberInvite extends StatefulWidget {
  MemberInvite({super.key, required this.userworkspace});
  dynamic userworkspace;

  @override
  State<MemberInvite> createState() => _MemberInviteState();
}

class _MemberInviteState extends State<MemberInvite> {
  String? selectedItem;
  int? selectedItemValue;
  String? token;
  int? workspace_id;
  int? user_id;
  dynamic m_workspace = {};
  List<dynamic> m_channels = [];
  Timer? timer;

  // post member data
  Map<String, dynamic> user_workspace = {};
  String error = '';
  bool _isTextBoxVisible = false;

  late TextEditingController channelNameController = TextEditingController();
  late TextEditingController emailController = TextEditingController();

  Future<void> _fetchMemberData() async {
    token = await SharedPrefUtils.getStr("token");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");
    user_id = await SharedPrefUtils.getInt("userid");

    try {
      final response = await http.get(
        Uri.parse(
            "https://slackapi-team1.onrender.com/home?workspace_id=$workspace_id&user_id=$user_id"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          final dynamic data = jsonDecode(response.body);
          m_workspace = data['m_workspace'];
          m_channels = data['m_channels'];
        });
      } else {
        throw Exception("Failed to load data");
      }
    } catch (error) {
      print(error);
    }
  }

  Future<void> _postMemberData(
    String channelid,
    String email,
  ) async {
    final response = await http.post(
        Uri.parse(
            "https://slackapi-team1.onrender.com/member_invitation?workspace_id=$workspace_id"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'email': email,
          'channelid': selectedItemValue,
        }));
    final body = json.decode(response.body);
    if (body['error'] == null) {
      error = '';
      _isTextBoxVisible = false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '招待状が正常に送信されました',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    } else {
      error = body['error'];
      _isTextBoxVisible = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchMemberData();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBarWidget(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 30,
            ),
            const Center(
              child: Text(
                'メンバー招待',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Visibility(
              visible: _isTextBoxVisible,
              child: Container(
                width: 450.0,
                color: Color.fromARGB(255, 233, 201, 211), // Background color
                padding: EdgeInsets.all(8.0), // Padding around the text
                child: Center(
                  child: Text(
                    "$error",
                    style: TextStyle(
                      color: Color.fromARGB(255, 223, 59, 47), // Text color
                      // Add more text styling as needed
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            const Text(
              ' チャンネル名: ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            PopupMenuButton(
              itemBuilder: (context) {
                return m_channels.map((item) {
                  // selectedItemValue = item['id'];
                  return PopupMenuItem(
                    value: item['id'],
                    child: Text(item['channel_name']),
                  );
                }).toList();
              },
              onSelected: (value) {
                setState(() {
                  selectedItemValue = value as int;

                  // You may want to retrieve the corresponding channel name as well
                  selectedItem = m_channels.firstWhere(
                      (item) => item['id'] == value)['channel_name'];
                });
              },
              child: ListTile(
                title: Text(
                  selectedItem ?? 'チャンネルを選択してください',
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
                trailing: const Icon(Icons.arrow_drop_down),
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            const Text(
              'メール',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 5,
            ),
            TextFormField(
              cursorColor: Colors.black,
              controller: emailController,
              decoration: InputDecoration(
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Colors.amber), // Set your desired focus color
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  await _postMemberData(
                      channelNameController.text, emailController.text);
                  if (error == '') {
                    setState(() {
                      _isTextBoxVisible = false;
                    });
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MyHomePage(
                            title: "SLACK APP",
                          ),
                        ),
                        (route) => false);
                  } else {
                    setState(() {
                      _isTextBoxVisible = true;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.fromLTRB(40, 10, 40, 10),
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5)),
                ),
                child: const Text(
                  '招待',
                  style: TextStyle(
                      fontSize: 18,
                      color: Colors.amber,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
      drawer: Leftpannel(),
    );
  }
}
