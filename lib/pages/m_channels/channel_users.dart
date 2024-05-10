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

class ChannelUsers extends StatefulWidget {
  ChannelUsers({super.key, required this.channelData});
  dynamic channelData;

  @override
  State<ChannelUsers> createState() => _ChannelUsersState();
}

class _ChannelUsersState extends State<ChannelUsers> {
  dynamic mChannelsIds = [];
  List<dynamic> wUsers = [];
  List<dynamic> cUsers = [];
  List<dynamic> cUserIds = [];
  int sChannelId = 0;
  int? workspace_id;
  int? user_id;
  String? token;
  bool status = false;
  Timer? timer;

  List<String> nameLists = [];
  String _name = "";

  @override
  void initState() {
    super.initState();
    getChannelUserData();
    getHome();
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

  Future<void> getChannelUserData() async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");

    final response = await http.get(
      Uri.parse(
          "https://slackapi-team1.onrender.com/channelusers?workspace_id=$workspace_id&s_channel_id=${widget.channelData["id"]}"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
    final dynamic data = json.decode(response.body);
    if (response.statusCode == 200) {
      setState(() {
        wUsers = data["w_users"];
        cUsers = data["c_users"];
        cUserIds = data["c_users_id"];
        sChannelId = data["s_channel"]["id"];
        for (var wUser in wUsers) {
          if (!cUserIds.contains(wUser["id"])) {
            nameLists.add(wUser["name"]);
          }
        }
      });
    }
  }

  Future<void> getHome() async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");
    final response = await http.get(
      Uri.parse(
          "https://slackapi-team1.onrender.com/home?workspace_id=$workspace_id&user_id=$user_id"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
    final dynamic data = json.decode(response.body);
    if (response.statusCode == 200) {
      setState(() {
        mChannelsIds = data["m_channelsids"];
      });
    }
  }

  Future<void> removeChannelUser(int sChannelId, int userId) async {
    token = await SharedPrefUtils.getStr("token");
    final response = await http.delete(
      Uri.parse(
          "https://slackapi-team1.onrender.com/channeluser/destroy/?s_channel_id=$sChannelId&user_id=$userId"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
    if (response.statusCode == 200) {
      status = true;
    }
  }

  Future createChannelUser(int userId) async {
    token = await SharedPrefUtils.getStr("token");
    final response = await http.post(
        Uri.parse("https://slackapi-team1.onrender.com/channeluser/create"),
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(
            <String, dynamic>{"user_id": userId, "s_channel_id": sChannelId}));
    if (response.statusCode == 200) {
      status = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBarWidget(),
      drawer: const Leftpannel(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              color: const Color.fromARGB(255, 66, 66, 66),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
              child: Row(
                children: [
                  IconButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ShowChannel(
                                    channelData: widget.channelData)),
                            (route) => false);
                      },
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.amber,
                      )),
                  Text(widget.channelData["channel_name"],
                      style: const TextStyle(
                          fontSize: 20.0,
                          color: Colors.amber,
                          fontWeight: FontWeight.bold)),
                ],
              )),
          if (mChannelsIds.contains(sChannelId))
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 15, 12),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  if (mChannelsIds.contains(sChannelId))
                    Expanded(
                      child: Material(
                        borderRadius: BorderRadius.circular(8.0),
                        elevation: 2,
                        borderOnForeground: true,
                        child: DropdownButtonFormField(
                          items: nameLists.map((String name) {
                            return DropdownMenuItem(
                              value: name,
                              child: Row(
                                children: <Widget>[
                                  Text(name),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setState(() => _name = newValue!);
                          },
                          hint: const Text("名称を選択してください"),
                          decoration: const InputDecoration(
                            border:
                                OutlineInputBorder(), // Customize the border as needed
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10.0, vertical: 10.0),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 5.0),
                  if (mChannelsIds.contains(sChannelId))
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.fromLTRB(25, 10, 25, 10),
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                      ),
                      onPressed: () async {
                        for (var wUser in wUsers) {
                          if (wUser["name"] == _name) {
                            await createChannelUser(wUser["id"]);
                          }
                        }

                        if (status == true) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ChannelUsers(
                                    channelData: widget.channelData)),
                          );
                        }
                      },
                      child: const Text(
                        "追加",
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.amber,
                            fontWeight: FontWeight.bold),
                      ),
                    )
                ],
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(10, 30, 10, 0),
            child: Row(
              children: [
                Expanded(
                    flex: 2,
                    child: Text("名称",
                        style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(
                    flex: 7,
                    child: Text("メール",
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          const SizedBox(height: 20.0),
          showChannelUser(),
        ],
      ),
    );
  }

  Expanded showChannelUser() {
    return Expanded(
      child: ListView.builder(
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        itemCount: cUsers.length,
        itemBuilder: (BuildContext context, int index) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(flex: 2, child: Text(cUsers[index]["name"])),
                Expanded(flex: 5, child: Text(cUsers[index]["email"])),
                if (cUsers[index]["created_admin"] == false &&
                    mChannelsIds.contains(sChannelId))
                  Expanded(
                    flex: 2,
                    child: TextButton(
                        onPressed: () async {
                          await removeChannelUser(
                              sChannelId, cUsers[index]["id"]);
                          if (status == true &&
                              cUsers[index]["id"] != user_id) {
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => ChannelUsers(
                                        channelData: widget.channelData)),
                                (route) => false);
                          } else {
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        MyHomePage(title: "slack app")),
                                (route) => false);
                          }
                        },
                        child: Text(
                          "解除",
                          style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        )),
                  )
                else
                  const Expanded(flex: 2, child: Text('')),
              ],
            ),
          );
        },
      ),
    );
  }
}
