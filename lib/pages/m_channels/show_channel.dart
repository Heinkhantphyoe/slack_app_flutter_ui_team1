// ignore_for_file: avoid_unnecessary_containers

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_mentions/flutter_mentions.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:slack_app_ui/pages/layouts/appbar.dart';
import 'package:slack_app_ui/pages/leftpannels/leftpannel.dart';
import 'package:slack_app_ui/pages/m_channels/channel_users.dart';
import 'package:slack_app_ui/pages/m_channels/edit_channel.dart';
import 'package:slack_app_ui/pages/m_channels/show_group_thread.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'package:slack_app_ui/pages/static_pages/home.dart';

bool status = false;

class ShowChannel extends StatefulWidget {
  ShowChannel({super.key, required this.channelData});

  dynamic channelData;

  @override
  State<ShowChannel> createState() => _ShowChannelState();
}

class _ShowChannelState extends State<ShowChannel> {
  int userCount = 0;
  dynamic tGroupMessage = [];
  dynamic tGroupMessageDates = [];
  dynamic tGroupMessageDatesSizes = [];
  dynamic tGroupStarMsgids = [];
  final DateFormat formatter = DateFormat('jm');
  final DateFormat ymd = DateFormat('yyyy-MM-dd');
  int channelId = 0;
  dynamic channelData = [];
  dynamic channelUsersLists = [];
  int? user_id;
  int? workspace_id;
  String? token = "";
  dynamic mChannelIds = [];
  bool isLoading = true;
  List<String> mentionedNameList = [];
  Timer? timer;
  int? r_group_size;

  Future<void> fetchData() async {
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

    final dynamic body = json.decode(response.body);

    if (response.statusCode == 200) {
      // setState(() {
      mChannelIds = body["m_channelsids"];
      // });
    }
  }

  Future<void> retrieveGroupMessage() async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");
    r_group_size = await SharedPrefUtils.getInt("rgroupsize");

    final response = await http.get(
      Uri.parse(
          "https://slackapi-team1.onrender.com/m_channels/channelshow?id=${widget.channelData["id"]}&user_id=$user_id&workspace_id=$workspace_id&r_group_size=$r_group_size"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
    final dynamic data = json.decode(response.body);
    if (response.statusCode == 200) {
      // setState(() {
      isLoading = false;
      userCount = data["retrieveGroupMessage"]["u_count"];
      tGroupMessageDates =
          data["retrieveGroupMessage"]["t_group_message_dates"];
      tGroupMessageDatesSizes =
          data["retrieveGroupMessage"]["t_group_message_datesize"];
      tGroupMessage = data["retrieveGroupMessage"]["t_group_messages"];
      channelId = data["retrieveGroupMessage"]["s_channel"]["id"];
      channelData = data["retrieveGroupMessage"]["s_channel"];
      tGroupStarMsgids = data["retrieveGroupMessage"]["t_group_star_msgids"];
      channelUsersLists = data["retrieveGroupMessage"]["m_channel_users"];

      // });
    }
  }

  Future<void> _refreshGroupMessages() async {
    r_group_size = await SharedPrefUtils.getInt("rgroupsize");
    token = await SharedPrefUtils.getStr("token");

    try {
      final response = await http.get(
          Uri.parse(
              "https://slackapi-team1.onrender.com/refresh_group?r_group_size=$r_group_size"),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          });
      if (response.statusCode == 200) {
        setState(() {
          final data = jsonDecode(response.body);
          SharedPrefUtils.saveInt("rgroupsize", data);
          retrieveGroupMessage();
          // s_user_name = data['refresh_direct']['s_user']['name'];
          // t_direct_msg = data['refresh_direct']['t_direct_messages'];
          // t_direct_star_msgids = data['refresh_direct']['t_direct_star_msgids'];
          // if (showLastTen) {
          //   t_direct_msg = t_direct_msg.reversed.take(10).toList(); // Reversed
          // } else {
          //   t_direct_msg = t_direct_msg.reversed.toList(); // Unreversed
          // }
          // showLastTen = !showLastTen; // Toggle showLastTen state
        });
      } else {
        throw Exception("Failed to refresh group messages");
      }
    } catch (error) {
      print(error);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
    timer = Timer.periodic(
        Duration(seconds: 2),
        (Timer t) => setState(() {
              retrieveGroupMessage();
            }));
  }

  @override
  void dispose() {
    print("#####");
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBarWidget(),
      drawer: const Leftpannel(),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.amber,
              ),
            )
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10.0),
                  color: const Color.fromARGB(255, 66, 66, 66),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(widget.channelData["channel_name"],
                            style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10.0),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    ChannelUsers(channelData: channelData)),
                          );
                        },
                        icon: const Icon(Icons.people, color: Colors.amber),
                        label: Text(userCount.toString(),
                            style: const TextStyle(
                                color: Colors.amber, fontSize: 20.0)),
                      ),
                      const SizedBox(width: 10.0),
                      Row(
                        children: [
                          if (mChannelIds.contains(channelId))
                            IconButton(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => EditChannel(
                                            channelData: widget.channelData)),
                                  );
                                },
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.amber,
                                )),
                          if (mChannelIds.contains(channelId))
                            IconButton(
                                onPressed: () {
                                  timer?.cancel();
                                  showDialog<String>(
                                    context: context,
                                    builder: (BuildContext context) =>
                                        AlertDialog(
                                      backgroundColor: Colors.black,
                                      title: const Text(
                                        '削除してもよろしいですか？',
                                        style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.amber,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      actions: <Widget>[
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, 'キャンセル'),
                                          child: const Text(
                                            'キャンセル',
                                            style: TextStyle(
                                                color: Colors.amber,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            timer?.cancel();
                                            deleteChannel(
                                                widget.channelData["id"]);
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      MyHomePage(
                                                        title: 'SLACK APP',
                                                      )),
                                            );
                                          },
                                          child: const Text(
                                            'はい',
                                            style: TextStyle(
                                                color: Colors.amber,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.amber,
                                ))
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15.0),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        // Load more items when the button is clicked
                        setState(() {
                          // _refreshDirectMessages();
                          if (r_group_size! > tGroupMessage.length) {
                            SharedPrefUtils.saveInt("rgroupsize", 0);
                          }
                          _refreshGroupMessages();
                        });
                      },
                      icon: const Icon(
                        Icons.refresh,
                        size: 28,
                        color: Color.fromARGB(255, 48, 47, 47),
                      ),
                    ),
                    const Text(
                      'もっと読み込む',
                      style: TextStyle(fontSize: 22, color: Colors.black),
                    ),
                  ],
                ),
                Expanded(
                    flex: 3,
                    child: showMessages(
                        tGroupMessageDates,
                        tGroupMessageDatesSizes,
                        tGroupMessage,
                        formatter,
                        ymd,
                        tGroupStarMsgids,
                        channelData)),
                isLoading
                    ? const Text("")
                    : sendGroupMessageInput(
                        mChannelIds: mChannelIds,
                        channelId: channelId,
                        channelData: channelData,
                        channelUsersLists: channelUsersLists)
              ],
            ),
    );
  }
}

Future channelJoin(int sChannelId) async {
  String? token;
  int? userId;
  token = await SharedPrefUtils.getStr("token");
  userId = await SharedPrefUtils.getInt("userid");

  final request = await http.post(
      Uri.parse("https://slackapi-team1.onrender.com/channelUserJoin"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(
          <String, dynamic>{'s_channel_id': sChannelId, 'userid': userId}));

  if (request.statusCode == 200) {
    status = true;
  }
}

Future createStar(int msgId) async {
  String? token;
  int? userId;
  userId = await SharedPrefUtils.getInt("userid");
  token = await SharedPrefUtils.getStr("token");
  final response = await http.post(
      Uri.parse("https://slackapi-team1.onrender.com/groupstarmsg"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'msgid': msgId,
        'user_id': userId,
      }));

  // if (response.statusCode == 201) {
  //   status = true;
  // }
}

Future destroyStar(int msgId) async {
  String? token;
  int? userId;
  userId = await SharedPrefUtils.getInt("userid");
  token = await SharedPrefUtils.getStr("token");
  final response = await http.post(
      Uri.parse("https://slackapi-team1.onrender.com/groupunstar"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'msgid': msgId,
        'user_id': userId,
      }));
  // if (response.statusCode == 200) {
  //   status = true;
  // }
}

Future deleteGroupMessage(int msgId, int channelId) async {
  String? token;
  int? userId;
  userId = await SharedPrefUtils.getInt("userid");
  token = await SharedPrefUtils.getStr("token");
  final request = await http.post(
      Uri.parse("https://slackapi-team1.onrender.com/delete_groupmsg"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'id': msgId,
        'user_id': userId,
        'channel_id': channelId
      }));

  // if (request.statusCode == 200) {
  //   status = true;
  // }
}

Future deleteChannel(int channelId) async {
  String? token;
  token = await SharedPrefUtils.getStr("token");
  final response = await http.post(
      Uri.parse("https://slackapi-team1.onrender.com/delete_channel"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{'s_channel_id': channelId}));
}

Widget showMessages(
    dynamic tGroupMessageDates,
    dynamic tGroupMessageDatesSizes,
    dynamic tGroupMessage,
    DateFormat formatter,
    DateFormat ymd,
    dynamic tGroupStarMsgids,
    dynamic channelData) {
  ScrollController groupMessageDateScroller = ScrollController();
  ScrollController groupMessageScroller = ScrollController();

  // SchedulerBinding.instance.addPostFrameCallback((_) {
  //   groupMessageDateScroller.animateTo(
  //     groupMessageDateScroller.position.maxScrollExtent,
  //     duration: const Duration(milliseconds: 1000),
  //     curve: Curves.linear,
  //   );
  // });

  return Scrollbar(
    child: ListView.builder(
      controller: groupMessageDateScroller,
      itemCount: tGroupMessageDates.length,
      scrollDirection: Axis.vertical,
      itemBuilder: (context, index1) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tGroupMessageDatesSizes
              .contains(tGroupMessageDates[index1]["created_date"]))
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
                  child: Text(
                    tGroupMessageDates[index1]["created_date"],
                    style: const TextStyle(
                        fontSize: 22.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber),
                  ),
                ),
                ListView.builder(
                  controller: groupMessageScroller,
                  shrinkWrap: true, // important
                  itemCount: tGroupMessage.length,
                  itemBuilder: (context, index) => Column(
                    children: <Widget>[
                      if (tGroupMessageDates[index1]["created_date"]
                              .toString() ==
                          ymd.format(DateTime.parse(
                              tGroupMessage[index]["created_at"].toString())))
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Row(
                                children: <Widget>[
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Text("${index + 1}."),
                                  const SizedBox(width: 5),
                                  Expanded(
                                      flex: 4,
                                      child: Text(
                                        tGroupMessage[index]["name"],
                                        style: const TextStyle(fontSize: 16.0),
                                      )),
                                  Expanded(
                                    flex: 2,
                                    child: Text(formatter.format(DateTime.parse(
                                        tGroupMessage[index]["created_at"]))),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                              child: Row(
                                children: <Widget>[
                                  const Padding(
                                    padding: EdgeInsets.fromLTRB(10, 0, 20, 0),
                                    child: Icon(Icons.arrow_forward),
                                  ),
                                  Expanded(
                                    child: Text(
                                        tGroupMessage[index]["groupmsg"],
                                        style: const TextStyle(fontSize: 18)),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => ShowGroupThread(
                                              message: tGroupMessage[index],
                                              channelId: channelData["id"])),
                                    );
                                  },
                                  icon: const Icon(Icons.message),
                                  color: Colors.amber,
                                ),
                                Text(
                                  tGroupMessage[index]["count"].toString(),
                                  style: const TextStyle(color: Colors.amber),
                                ),
                                if (tGroupStarMsgids
                                    .contains(tGroupMessage[index]["id"]))
                                  IconButton(
                                      onPressed: () async {
                                        await destroyStar(
                                            tGroupMessage[index]["id"]);
                                        // if (status == true) {
                                        //   Navigator.pushAndRemoveUntil(
                                        //       context,
                                        //       MaterialPageRoute(
                                        //           builder: (context) =>
                                        //               ShowChannel(
                                        //                   channelData:
                                        //                       channelData)),
                                        //       (route) => false);
                                        // }
                                      },
                                      icon: const Icon(Icons.star,
                                          color: Colors.amber))
                                else
                                  IconButton(
                                      onPressed: () async {
                                        await createStar(
                                            tGroupMessage[index]["id"]);
                                        // if (status == true) {
                                        //   Navigator.pushAndRemoveUntil(
                                        //       context,
                                        //       MaterialPageRoute(
                                        //           builder: (context) =>
                                        //               ShowChannel(
                                        //                   channelData:
                                        //                       channelData)),
                                        //       (route) => false);
                                        // }
                                      },
                                      icon: const Icon(Icons.star_outline,
                                          color: Colors.amber)),
                                IconButton(
                                  onPressed: () async {
                                    await deleteGroupMessage(
                                        tGroupMessage[index]["id"],
                                        channelData["id"]);
                                    // if (status == true) {
                                    //   Navigator.pushAndRemoveUntil(
                                    //       context,
                                    //       MaterialPageRoute(
                                    //           builder: (context) => ShowChannel(
                                    //               channelData: channelData)),
                                    //       (route) => false);
                                    // }
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.amber,
                                  ),
                                )
                              ],
                            ),
                            Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color:
                                            Color.fromARGB(255, 182, 181, 181),
                                        width: 1.0),
                                  ),
                                )),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            )
        ],
      ),
    ),
  );
}

class sendGroupMessageInput extends StatefulWidget {
  sendGroupMessageInput(
      {super.key,
      required this.mChannelIds,
      required this.channelId,
      required this.channelData,
      required this.channelUsersLists});

  dynamic mChannelIds;
  int channelId;
  dynamic channelData;
  dynamic channelUsersLists;
  List<Map<String, dynamic>> channelUsers = [];

  @override
  State<sendGroupMessageInput> createState() => _sendGroupMessageInputState();
}

class _sendGroupMessageInputState extends State<sendGroupMessageInput> {
  String sendText = "";
  GlobalKey<FlutterMentionsState> key = GlobalKey<FlutterMentionsState>();
  List<String> mentionedNameList = [];

  void handleMentionAdd(Map<String, dynamic> mentionData) {
    // Extract relevant information from mentionData
    //final String mentionId = mentionData['id'];
    //final String mentionDisplay = mentionData['display'];

    // Handle the mention as needed (e.g., add it to a list, update UI, etc.)
    mentionedNameList.add(mentionData['display']);
  }

  @override
  Widget build(BuildContext context) {
    for (var user in widget.channelUsersLists) {
      widget.channelUsers
          .add({"id": user["id"].toString(), "display": user["name"]});
    }
    return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: widget.mChannelIds.contains(widget.channelId)
            ? Row(
                children: [
                  Expanded(
                    child: Container(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 0, left: 5),
                        child: FlutterMentions(
                          onChanged: (value) {
                            sendText = value;
                          },
                          onMentionAdd: handleMentionAdd,
                          key: key,
                          suggestionPosition: SuggestionPosition.Top,
                          maxLines: 1,
                          minLines: 1,
                          suggestionListDecoration: BoxDecoration(
                            color: Colors.white, // Background color
                            borderRadius:
                                BorderRadius.circular(10.0), // Border radius
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  blurRadius: 5.0)
                            ], // Shadow
                          ),
                          decoration: const InputDecoration(
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: Colors
                                        .amber), // Set your desired focus color
                              ),
                              enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.amber)),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 10),
                              hintText: 'メッセージ',
                              border: OutlineInputBorder()),
                          mentions: [
                            Mention(
                                trigger: '@',
                                style: const TextStyle(
                                  color: Colors.amber,
                                ),
                                data: widget.channelUsers,
                                matchAll: false,
                                suggestionBuilder: (data) {
                                  return Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(20, 0, 0, 0),
                                    child: Container(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Row(
                                        children: <Widget>[
                                          const SizedBox(
                                            width: 20.0,
                                          ),
                                          Column(
                                            children: <Widget>[
                                              Text(
                                                data['display'],
                                                style: const TextStyle(
                                                    fontSize: 20.0),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5.0),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 10),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                      ),
                      onPressed: () async {
                        await sendGroupMessage(sendText, widget.channelId);
                        if (status == true) {
                          Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ShowChannel(
                                      channelData: widget.channelData)),
                              (route) => false);
                        }
                      },
                      child: const Text(
                        "送信",
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.amber,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                ],
              )
            : ElevatedButton(
                onPressed: () async {
                  await channelJoin(widget.channelId);
                  if (status == true) {
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                ShowChannel(channelData: widget.channelData)),
                        (route) => false);
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.fromLTRB(40, 10, 40, 10),
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5)),
                ),
                child: const Text(
                  "参加",
                  style: TextStyle(
                      fontSize: 18,
                      color: Colors.amber,
                      fontWeight: FontWeight.bold),
                ),
              ));
  }

  Future sendGroupMessage(String message, int channelId) async {
    String? token;
    int? userId;
    int? workspaceId;

    token = await SharedPrefUtils.getStr("token");
    userId = await SharedPrefUtils.getInt("userid");
    workspaceId = await SharedPrefUtils.getInt("workspaceid");
    // List sendMessageWords = message.split(" ");

    // for (var word in sendMessageWords) {
    //   if (word.startsWith("@")) {
    //     mentionedNameList.add(word);
    //   }
    // }

    if (message.isEmpty) {
      return;
    } else {
      final response = await http.post(
          Uri.parse("https://slackapi-team1.onrender.com/groupmsg"),
          headers: <String, String>{
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, dynamic>{
            'message': message,
            'workspace_id': workspaceId,
            'user_id': userId,
            's_channel_id': channelId,
            'mention_name': mentionedNameList
          }));
      setState(() {
        if (response.statusCode == 200) {
          status = true;
        }
      });
    }
  }
}
