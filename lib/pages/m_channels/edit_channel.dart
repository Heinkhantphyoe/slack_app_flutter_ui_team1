import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:slack_app_ui/pages/layouts/appbar.dart';
import 'package:slack_app_ui/pages/layouts/log_out.dart';
import 'package:slack_app_ui/pages/leftpannels/leftpannel.dart';
import 'package:slack_app_ui/pages/m_channels/show_channel.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'package:slack_app_ui/pages/static_pages/home.dart';

class EditChannel extends StatefulWidget {
  EditChannel(
      {super.key, required this.channelData, required this.channelName});

  dynamic channelData;
  String channelName;

  @override
  State<EditChannel> createState() => _EditChannelState();
}

class _EditChannelState extends State<EditChannel> {
  late TextEditingController channelNameController =
      TextEditingController(text: widget.channelName);
  int? channel_status;
  final _formKey = GlobalKey<FormState>();
  String? token;
  int? user_id;
  int? workspace_id;
  bool status = false;
  Timer? timer;

  Future editChannel(String channelName, int channelStatus) async {
    user_id = await SharedPrefUtils.getInt("userid");
    token = await SharedPrefUtils.getStr("token");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");
    final response = await http.put(
        Uri.parse(
            "https://slackapi-team1.onrender.com/m_channels/channelupdate/${widget.channelData["id"]}"),
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'm_channel': {
            'channel_name': channelName,
            'channel_status': channelStatus
          }
        }));
    if (response.statusCode == 200) {
      setState(() {
        status = true;
        widget.channelData['channel_name'] = channelName;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    channel_status = widget.channelData["channel_status"] ? 1 : 0;
    timer = Timer.periodic(
        Duration(seconds: 2),
        (Timer t) => setState(() {
              // print("ChangePassword");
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
        drawer: Leftpannel(),
        body: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  "チャンネル更新",
                  style: TextStyle(fontSize: 30.0, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  children: [
                    Radio(
                      value: 1,
                      groupValue: channel_status,
                      fillColor: MaterialStateColor.resolveWith(
                          (states) => Colors.amber),
                      onChanged: (value) {
                        setState(() {
                          channel_status = value;
                        });
                      },
                    ),
                    const Text(
                      '公共',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(
                        width: 20), // Add spacing between the radio buttons
                    Radio(
                      value: 0,
                      groupValue: channel_status,
                      fillColor: MaterialStateColor.resolveWith(
                          (states) => Colors.amber),
                      onChanged: (value) {
                        setState(() {
                          channel_status = value;
                        });
                      },
                    ),
                    const Text(
                      'プライベート',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                    cursorColor: Colors.black,
                    validator: (String? value) {
                      return value!.isEmpty ? 'チャンネル名を入力してください。' : null;
                    },
                    controller: channelNameController,
                    decoration: InputDecoration(
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(
                            color:
                                Colors.amber), // Set your desired focus color
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5)),
                      labelText: 'チャンネル名',
                    )),
              ),
              const SizedBox(height: 10.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          await editChannel(
                              channelNameController.text, channel_status!);
                          if (status == true) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ShowChannel(
                                      channelData: widget.channelData)),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.fromLTRB(40, 10, 40, 10),
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                      ),
                      child: const Text(
                        "更新",
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.amber,
                            fontWeight: FontWeight.bold),
                      )),
                  SizedBox(width: 10),
                  ElevatedButton(
                      onPressed: () async {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  ShowChannel(channelData: widget.channelData)),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.fromLTRB(40, 10, 40, 10),
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                      ),
                      child: const Text(
                        "戻る",
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.amber,
                            fontWeight: FontWeight.bold),
                      ))
                ],
              ),
            ],
          ),
        ));
  }
}
