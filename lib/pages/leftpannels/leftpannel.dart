import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:slack_app_ui/pages/allunread/show.dart';
import 'package:slack_app_ui/pages/direct_show/show.dart';
import 'package:slack_app_ui/pages/m_channels/channel_create.dart';
import 'package:slack_app_ui/pages/m_channels/show_channel.dart';
import "package:http/http.dart" as http;
import 'package:slack_app_ui/pages/mentionlists/show.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'package:slack_app_ui/pages/starlists/show.dart';
import 'package:slack_app_ui/pages/threadlists/show.dart';
import 'package:slack_app_ui/pages/user_edit/show.dart';
import 'package:slack_app_ui/pages/user_manage/usermanage.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';

class Leftpannel extends StatefulWidget {
  const Leftpannel({super.key});

  @override
  State<Leftpannel> createState() => _LeftpannelState();
}

class _LeftpannelState extends State<Leftpannel> {
  String userName = "";
  String workspaceName = "";
  String admin = "";
  dynamic mChannels = [];
  dynamic musers = [];
  dynamic muser = [];
  String? token = "";
  int? workspace_id;
  int? user_id;
  int all_unread_count = 0;
  dynamic direct_msgcounts = [];
  dynamic mChannelIds = [];
  dynamic mPublicChannels = [];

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
        userName = '${body["m_user"]['name']}';
        workspaceName = '${body["m_workspace"]["workspace_name"]}';
        admin = '${body['m_user']['admin']}';
        mChannels = body["m_channels"];
        musers = body['m_users'];
        muser = body['m_user'];
        all_unread_count = body['all_unread_count'];
        direct_msgcounts = body['direct_msgcounts'];
        mChannelIds = body["m_channelsids"];
        mPublicChannels = body["m_p_channels"];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    int count = 0;
    return Drawer(
      backgroundColor: Colors.white,
      child: Scrollbar(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.black),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 30.0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.workspaces_filled,
                            color: Colors.amber,
                          ),
                          SizedBox(width: 10),
                          Text(
                            workspaceName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.amber,
                                fontSize: 20.0),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.person,
                            color: Colors.amber,
                          ),
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => UserEdit()),
                            );
                          },
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Text(
                          userName,
                          style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 20.0,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ]),
            ),
            ListTile(
              leading: const Icon(Icons.menu, color: Colors.amber),
              title: const Text('全未読',
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              trailing: all_unread_count > 0
                  ? Text(
                      all_unread_count.toString(),
                      style: const TextStyle(
                          color: Colors.red,
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold),
                    )
                  : const Text(""),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const AllUnread()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.message, color: Colors.amber),
              title: const Text('スレッド',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const Thread()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: const Text('スター',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const StarLists()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.alternate_email, color: Colors.amber),
              title: const Text('アクティピテイ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  )),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const MentionLists()),
                );
              },
            ),
            if (admin == 'true')
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.amber),
                title: const Text('ユーザ管理',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const UserManage()),
                  );
                },
              ),
            SizedBox(
              child: ListTile(
                leading: const Icon(Icons.add, color: Colors.amber),
                title: const Text(
                  'チャンネル',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => ChannelCreate()),
                  );
                },
              ),
            ),
            ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                shrinkWrap: true, // important
                itemCount: mChannels.length,
                itemBuilder: (context, index) => Container(
                      padding: const EdgeInsets.fromLTRB(40, 0, 0, 0),
                      child: ListTile(
                        trailing: Text(
                          mChannels[index]["message_count"] > 0
                              ? mChannels[index]["message_count"].toString()
                              : '',
                          style: TextStyle(fontSize: 20.0, color: Colors.red),
                        ),
                        leading: mChannels[index]["channel_status"]
                            ? const Icon(Icons.public,
                                size: 15, color: Colors.amber)
                            : const Icon(Icons.lock,
                                size: 15, color: Colors.amber),
                        title: Text(mChannels[index]["channel_name"],
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        onTap: () {
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ShowChannel(
                                        channelData: mChannels[index],
                                      )));
                        },
                        // dense: true,
                      ),
                    )),
            ListView.builder(
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                shrinkWrap: true, // important
                itemCount: mPublicChannels.length,
                itemBuilder: (context, index) {
                  if (!mChannelIds.contains(mPublicChannels[index]["id"])) {
                    return Container(
                      padding: const EdgeInsets.fromLTRB(40, 0, 0, 0),
                      child: ListTile(
                        leading: const Icon(
                          Icons.public,
                          size: 15,
                          color: Colors.amber,
                        ),
                        title: Text(mPublicChannels[index]["channel_name"],
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ShowChannel(
                                    channelData: mPublicChannels[index])),
                          );
                        },
                        dense: true,
                      ),
                    );
                  } else {
                    return Container();
                  }
                }),
            ListTile(
              leading: const Icon(
                Icons.messenger_rounded,
                color: Colors.amber,
              ),
              title: const Text('ダイレクトメッセージ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 0, 0),
              child: ListTile(
                leading: const Icon(
                  Icons.person,
                  color: Colors.green,
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$userName',
                        style: const TextStyle(
                            fontSize: 16,
                            color: Colors.green,
                            fontWeight: FontWeight.bold)),
                    Text('(自分)',
                        style: const TextStyle(
                            fontSize: 16,
                            color: Colors.green,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            Column(
              children: musers
                  // .where((user) => user['admin'] == false)
                  .map<Widget>((user) {
                count++;
                return Container(
                  padding: const EdgeInsets.fromLTRB(40, 0, 0, 0),
                  child: ListTile(
                    leading: const Icon(Icons.person, color: Colors.amber),
                    title: user["active_status"]
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                user["name"],
                                style: const TextStyle(fontSize: 14),
                              ),
                              const Padding(
                                padding: EdgeInsets.fromLTRB(10, 1.5, 10, 0),
                                child: Icon(Icons.circle,
                                    size: 11,
                                    color: Color.fromARGB(255, 32, 203, 38)),
                              )
                            ],
                          )
                        : Text(
                            user["name"],
                            style: const TextStyle(fontSize: 14),
                          ),
                    dense: true,
                    onTap: () {
                      SharedPrefUtils.saveInt("s_user_id", user['id']);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const directmsgshow()));
                    },
                    trailing: direct_msgcounts[count - 1] != 0
                        ? Text(direct_msgcounts[count - 1].toString(),
                            style: const TextStyle(
                                color: Colors.red,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold))
                        : const Text(""),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
