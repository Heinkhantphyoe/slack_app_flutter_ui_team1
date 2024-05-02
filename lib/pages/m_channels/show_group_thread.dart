import 'dart:async';
import 'dart:convert';
import 'package:flutter_mentions/flutter_mentions.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:slack_app_ui/pages/layouts/appbar.dart';
import 'package:slack_app_ui/pages/leftpannels/leftpannel.dart';
import 'package:slack_app_ui/pages/m_channels/show_channel.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';

class ShowGroupThread extends StatefulWidget {
  ShowGroupThread({
    super.key,
    required this.message,
    required this.channelId,
  });

  dynamic message;
  int channelId;

  @override
  State<ShowGroupThread> createState() => _ShowGroupThreadState();
}

class _ShowGroupThreadState extends State<ShowGroupThread> {
  String channelName = "";
  int userCount = 0;
  String tGroupMessage = "";
  int tGroupMessageId = 0;
  String tGroupMessageUsername = "";
  final DateFormat formatter = DateFormat('jm');
  final DateFormat ymd = DateFormat('yyyy-MM-dd');
  String tGroupMessageSendHour = "";
  String tGroupMessageYMD = "";
  dynamic tGroupThread = [];
  dynamic tGroupThreadStarMsgids = [];
  dynamic channelUsersLists = [];
  String? token;
  int? user_id;
  int? workspace_id;
  bool isLoading = true;
  List mentionedNameList = [];
  Timer? timer;
  dynamic channelData;

  Future showThreadMessage(int channelId, int messageId) async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");

    final respone = await http.post(
        Uri.parse(
            "https://slackapi-team1.onrender.com/t_group_message/?s_channel_id=$channelId&user_id=$user_id&s_group_message_id=$messageId&workspace_id=$workspace_id"),
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{'mention_name': mentionedNameList}));
    final dynamic data = json.decode(respone.body);

    if (respone.statusCode == 200) {
      //setState(() {
      isLoading = false;
      channelName = data["retrieveGroupThread"]["s_channel"]["channel_name"];
      userCount = data["retrieveGroupThread"]["u_count"];
      tGroupMessage =
          data["retrieveGroupThread"]["t_group_message"]["groupmsg"];
      tGroupMessageId = data["retrieveGroupThread"]["t_group_message"]["id"];
      tGroupMessageUsername = widget.message["name"];
      dynamic tGroupMessageTime = widget.message["created_at"];
      DateTime time = DateTime.parse(tGroupMessageTime);
      tGroupMessageSendHour = formatter.format(time);
      tGroupMessageYMD = ymd.format(time);
      tGroupThread = data["retrieveGroupThread"]["t_group_threads"];
      tGroupThreadStarMsgids =
          data["retrieveGroupThread"]["t_group_star_thread_msgids"];
      //});
    } else {
      throw Exception("failed to load");
    }
  }

  Future<void> retrieveGroupMessage() async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");
    final response = await http.get(
        Uri.parse(
            "https://slackapi-team1.onrender.com/m_channels/channelshow/?id=${widget.channelId}&user_id=${user_id}&workspace_id=${workspace_id}"),
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        });
    final dynamic data = json.decode(response.body);
    if (response.statusCode == 200) {
      //setState(() {
      channelData = data["retrieveGroupMessage"]["s_channel"];
      channelUsersLists = data["retrieveGroupMessage"]["m_channel_users"];

      // });
    }
  }

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(
        Duration(seconds: 2),
        (Timer t) => setState(() {
              showThreadMessage(widget.channelId, widget.message["id"]);
              retrieveGroupMessage();
            }));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ScrollController threadScroller = ScrollController();
    ScrollController scroller = ScrollController();
    return Scaffold(
      appBar: MyAppBarWidget(),
      drawer: Leftpannel(),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
              color: Colors.amber,
            ))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                  color: const Color.fromARGB(255, 66, 66, 66),
                  child: Row(
                    children: [
                      IconButton(
                          onPressed: () {
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        ShowChannel(channelData: channelData)),
                                (route) => false);
                          },
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.amber,
                          )),
                      Expanded(
                        child: Text(channelName,
                            style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10.0),
                      const Icon(Icons.people, color: Colors.amber),
                      const SizedBox(width: 10.0),
                      Text(userCount.toString(),
                          style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 20.0,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10.0),
                    ],
                  ),
                ),
                const SizedBox(height: 20.0),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Text("$tGroupMessageYMD",
                      style: const TextStyle(
                          fontSize: 22.0,
                          color: Colors.amber,
                          fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    children: [
                      const Text("1.", style: TextStyle(fontSize: 18.0)),
                      const SizedBox(width: 10.0),
                      Expanded(
                        flex: 3,
                        child: Text(tGroupMessageUsername,
                            style: const TextStyle(fontSize: 18.0)),
                      ),
                      Expanded(
                        child: Text("$tGroupMessageSendHour",
                            style: const TextStyle(fontSize: 18.0)),
                      )
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 0, 0, 0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_forward),
                      const SizedBox(width: 15.0),
                      Expanded(
                        child: Container(
                          height: 80,
                          child: SingleChildScrollView(
                            child: Text(tGroupMessage,
                                style: const TextStyle(fontSize: 18.0)),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 10.0),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 0, 20),
                  child: Divider(
                    color: Colors.grey,
                    thickness: 1.0,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Text("返事",
                      style: TextStyle(
                          fontSize: 18.0,
                          color: Colors.amber,
                          fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: threadScroller,
                    itemCount: tGroupThread.length,
                    itemBuilder: (BuildContext context, int index) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                            child: Text(
                              "${ymd.format(DateTime.parse(tGroupThread[index]["created_at"]))}",
                              style: const TextStyle(
                                  fontSize: 22.0,
                                  color: Colors.amber,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "${index + 1}.",
                                  style: const TextStyle(fontSize: 18.0),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    tGroupThread[index]["name"],
                                    style: const TextStyle(fontSize: 18.0),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    "${formatter.format(DateTime.parse(tGroupThread[index]["created_at"]))}",
                                    style: const TextStyle(fontSize: 18.0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 0, 0, 0),
                            child: Row(
                              children: [
                                const Icon(Icons.arrow_forward),
                                const SizedBox(width: 18.0),
                                Expanded(
                                  child: Text(
                                    tGroupThread[index]["groupthreadmsg"],
                                    style: const TextStyle(fontSize: 20.0),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(50, 0, 0, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (tGroupThreadStarMsgids
                                    .contains(tGroupThread[index]["id"]))
                                  IconButton(
                                    onPressed: () async {
                                      await destroyThreadStar(
                                          tGroupThread[index]["id"]);
                                      // if (status == true) {
                                      //   Navigator.pushAndRemoveUntil(
                                      //       context,
                                      //       MaterialPageRoute(
                                      //           builder: (context) =>
                                      //               ShowGroupThread(
                                      //                   message: widget.message,
                                      //                   channelId:
                                      //                       widget.channelId)),
                                      //       (route) => false);
                                      // }
                                    },
                                    icon: const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                    ),
                                  )
                                else
                                  IconButton(
                                    onPressed: () async {
                                      await createThreadStar(
                                          tGroupThread[index]["id"]);
                                      // if (status == true) {
                                      //   Navigator.pushAndRemoveUntil(
                                      //       context,
                                      //       MaterialPageRoute(
                                      //           builder: (context) =>
                                      //               ShowGroupThread(
                                      //                   message: widget.message,
                                      //                   channelId:
                                      //                       widget.channelId)),
                                      //       (route) => false);
                                      // }
                                    },
                                    icon: const Icon(
                                      Icons.star_outline,
                                      color: Colors.amber,
                                    ),
                                  ),
                                IconButton(
                                    onPressed: () async {
                                      await deleteGroupThreadMessage(
                                          tGroupThread[index]["id"],
                                          widget.channelId);
                                      // if (status == true) {
                                      //   Navigator.pushAndRemoveUntil(
                                      //       context,
                                      //       MaterialPageRoute(
                                      //           builder: (context) =>
                                      //               ShowGroupThread(
                                      //                   message: widget.message,
                                      //                   channelId:
                                      //                       widget.channelId)),
                                      //       (route) => false);
                                      // }
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline_outlined,
                                      color: Colors.amber,
                                    ))
                              ],
                            ),
                          ),
                          const Divider(
                            thickness: 1,
                            color: Colors.grey,
                          )
                        ],
                      );
                    },
                  ),
                ),
                SendGroupThreadMessage(
                    channelUsersLists: channelUsersLists,
                    sGroupMessageId: widget.message["id"],
                    message: widget.message,
                    channelId: widget.channelId)
              ],
            ),
    );
  }
}

Future createThreadStar(int msgId) async {
  String? token;
  int? user_id;
  token = await SharedPrefUtils.getStr("token");
  user_id = await SharedPrefUtils.getInt("userid");
  final request = await http.post(
      Uri.parse("https://slackapi-team1.onrender.com/groupstarthread"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'threadmsgid': msgId,
        'user_id': user_id,
      }));

  // if (request.statusCode == 201) {
  //   status = true;
  // }
}

Future destroyThreadStar(int msgId) async {
  String? token;
  int? user_id;
  int? workspace_id;
  token = await SharedPrefUtils.getStr("token");
  user_id = await SharedPrefUtils.getInt("userid");
  workspace_id = await SharedPrefUtils.getInt("workspaceid");

  final request = await http.post(
      Uri.parse("https://slackapi-team1.onrender.com/groupunstarthread"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'threadmsgid': msgId,
        'user_id': user_id,
      }));

  // if (request.statusCode == 201) {
  //   status = true;
  // }
}

Future deleteGroupThreadMessage(int msgId, int channelId) async {
  String? token;
  int? user_id;
  token = await SharedPrefUtils.getStr("token");
  user_id = await SharedPrefUtils.getInt("userid");

  final request = await http.post(
      Uri.parse("https://slackapi-team1.onrender.com/delete_groupthread"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'threadmsgid': msgId,
        'user_id': user_id,
        's_channel_id': channelId
      }));

  // if (request.statusCode == 200) {
  //   status = true;
  // }
}

class SendGroupThreadMessage extends StatefulWidget {
  SendGroupThreadMessage(
      {super.key,
      required this.channelUsersLists,
      required this.sGroupMessageId,
      required this.message,
      required this.channelId});

  int sGroupMessageId;
  dynamic channelUsersLists;
  dynamic message;
  int channelId;
  List<Map<String, dynamic>> channelUsers = [];

  @override
  State<SendGroupThreadMessage> createState() => _SendGroupThreadMessageState();
}

class _SendGroupThreadMessageState extends State<SendGroupThreadMessage> {
  String threadMsg = "";
  List mentionedNameList = [];

  GlobalKey<FlutterMentionsState> key = GlobalKey<FlutterMentionsState>();
  void handleMentionAdd(Map<String, dynamic> mentionData) {
    mentionedNameList.add(mentionData['display']);
  }

  @override
  Widget build(BuildContext context) {
    for (var user in widget.channelUsersLists) {
      widget.channelUsers
          .add({"id": user["id"].toString(), "display": user["name"]});
    }

    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 5, left: 5),
            child: FlutterMentions(
              onChanged: (value) {
                threadMsg = value;
              },
              onMentionAdd: handleMentionAdd,
              key: key,
              suggestionPosition: SuggestionPosition.Top,
              maxLines: 1,
              minLines: 1,
              decoration: const InputDecoration(
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Colors.amber), // Set your desired focus color
                  ),
                  enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.amber)),
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  hintText: 'メッセージ',
                  border: OutlineInputBorder()),
              mentions: [
                Mention(
                    trigger: '@',
                    style: const TextStyle(color: Colors.amber, fontSize: 18),
                    data: widget.channelUsers,
                    matchAll: false,
                    suggestionBuilder: (data) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 0, 0),
                        child: Container(
                          padding: EdgeInsets.all(10.0),
                          child: Row(
                            children: <Widget>[
                              SizedBox(
                                width: 20.0,
                              ),
                              Column(
                                children: <Widget>[
                                  Text(
                                    data['display'],
                                    style: const TextStyle(fontSize: 20.0),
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
        const SizedBox(width: 5.0),
        Padding(
          padding: const EdgeInsets.only(bottom: 5, right: 5),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5)),
            ),
            onPressed: () async {
              await sendGroupThreadMessage(
                  threadMsg, widget.sGroupMessageId, mentionedNameList);
              if (status == true) {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ShowGroupThread(
                            message: widget.message,
                            channelId: widget.channelId)),
                    (route) => false);
              }
            },
            child: const Text(
              "送信",
              style: TextStyle(
                  fontSize: 20,
                  color: Colors.amber,
                  fontWeight: FontWeight.bold),
            ),
          ),
        )
      ],
    );
  }

  Future sendGroupThreadMessage(
      String message, int sGroupMessageId, List mentionedNameList) async {
    String? token;
    int? user_id;
    int? workspace_id;
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");

    if (message.isEmpty) {
      return;
    } else {
      final request = await http.post(
          Uri.parse("https://slackapi-team1.onrender.com/groupthreadmsg"),
          headers: <String, String>{
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, dynamic>{
            'threadmsg': message,
            'workspace_id': workspace_id,
            'user_id': user_id,
            's_group_message_id': sGroupMessageId,
            'mention_name': mentionedNameList
          }));
      if (request.statusCode == 201) {
        status = true;
      }
    }
  }
}
