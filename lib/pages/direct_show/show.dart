import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:slack_app_ui/pages/layouts/appbar.dart';
import 'package:slack_app_ui/pages/layouts/log_out.dart';
import 'package:slack_app_ui/pages/leftpannels/leftpannel.dart';
import 'package:slack_app_ui/pages/direct_thread_show/showthread.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'package:slack_app_ui/pages/static_pages/home.dart';

class directmsgshow extends StatefulWidget {
  const directmsgshow({super.key});

  @override
  State<directmsgshow> createState() => _directmsgshowState();
}

class _directmsgshowState extends State<directmsgshow> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBarWidget(),
      body: Column(
        children: [
          Expanded(
            child: DirectMessageLists(),
          ),
          SizedBox(
            height: 70,
            child: SendDirectMessage(),
          ),
        ],
      ),
      drawer: Leftpannel(),
    );
  }
}

class DirectMessageLists extends StatefulWidget {
  const DirectMessageLists({super.key});

  @override
  State<DirectMessageLists> createState() => _DirectMessageListsState();
}

class _DirectMessageListsState extends State<DirectMessageLists> {
  String s_user_name = "";
  dynamic t_direct_msg = [];
  dynamic t_direct_star_msgids = [];
  String? token = "";
  int? user_id;
  int? s_user_id;
  int? r_direct_size;
  int? workspace_id;
  Timer? timer;
  bool isLoading = true;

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
              _fetchDirectMsgLists();
            }));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchDirectMsgLists() async {
    token = await SharedPrefUtils.getStr("token");
    s_user_id = await SharedPrefUtils.getInt("s_user_id");
    user_id = await SharedPrefUtils.getInt("userid");
    r_direct_size = await SharedPrefUtils.getInt("rdirectsize");
    final response = await http.get(
      Uri.parse(
          "https://slackapi-team1.onrender.com/m_users/$s_user_id?user_id=$user_id&r_direct_size=$r_direct_size"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
    if (response.statusCode == 200) {
      isLoading = false;
      final data = jsonDecode(response.body);
      s_user_name = data['s_user']['name'];
      t_direct_msg = data['t_direct_messages'];
      t_direct_star_msgids = data['t_direct_star_msgids'];
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<void> _deleteDirectMsg(int id) async {
    try {
      await http.delete(
          Uri.parse("https://slackapi-team1.onrender.com/directmsg/$id"),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          });
    } catch (error) {
      print(error);
    }
  }

  Future<void> _createStarDirectMsg(int id) async {
    try {
      await http.post(
          Uri.parse(
              "https://slackapi-team1.onrender.com/star?directmsgid=$id&user_id=$user_id"),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          });
    } catch (error) {
      print(error);
    }
  }

  Future<void> _deleteStarDirectMsg(int id) async {
    try {
      await http.delete(
          Uri.parse(
              "https://slackapi-team1.onrender.com/unstar?directmsgid=$id"),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          });
    } catch (error) {
      print(error);
    }
  }

  Future<void> _directmsgshow(int id) async {
    setState(() {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DirectThreadShow(id: id)),
      );
    });
  }

  Future<void> _refreshDirectMessages() async {
    r_direct_size = await SharedPrefUtils.getInt("rdirectsize");
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    workspace_id = await SharedPrefUtils.getInt("workspaceid");
    s_user_id = await SharedPrefUtils.getInt("s_user_id");

    try {
      final response = await http.get(
          Uri.parse(
              "https://slackapi-team1.onrender.com/refresh_direct?r_direct_size=$r_direct_size&user_id=$user_id&workspace_id=$workspace_id&id=$s_user_id"),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          });
      if (response.statusCode == 200) {
        setState(() {
          final data = jsonDecode(response.body);
          SharedPrefUtils.saveInt("rdirectsize", data);
          _fetchDirectMsgLists();
        });
      } else {
        throw Exception("Failed to refresh direct messages");
      }
    } catch (error) {
      print(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    ScrollController directMessageScroller = ScrollController();

    return isLoading
        ? Center(
            child: LoadingAnimationWidget.staggeredDotsWave(
              color: Colors.amber,
              size: 50,
            ),
          )
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.person,
                      size: 35,
                    ),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, color: Colors.amber),
                  ),
                  SizedBox(width: 10),
                  Text(
                    s_user_name,
                    style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber),
                  ),
                ],
              ),
            ),
            if (t_direct_msg.length > 0)
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      // Load more items when the button is clicked
                      setState(() {
                        if (r_direct_size! > t_direct_msg.length) {
                          SharedPrefUtils.saveInt("rdirectsize", 0);
                        }
                        _refreshDirectMessages();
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
              child: Scrollbar(
                child: SizedBox(
                  height: 550,
                  child: ListView.builder(
                      controller: directMessageScroller,
                      itemCount: t_direct_msg.length,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context, index) {
                        final tDirect = t_direct_msg[index];

                        return Container(
                          margin: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                              color: (tDirect["send_user_id"] == user_id)
                                  ? Color.fromARGB(255, 245, 247, 209)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.amber,
                                width: 2.0,
                              )),
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('yyyy-MM-dd hh:m a').format(
                                    DateTime.parse(tDirect['created_at'])
                                        .toLocal()),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${index + 1}.',
                                    style: const TextStyle(
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: Text(
                                      tDirect['name'],
                                      style: const TextStyle(
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      _directmsgshow(tDirect['id']);
                                    },
                                    icon: const Icon(
                                      Icons.message,
                                      size: 25,
                                      color: Colors.amber,
                                    ),
                                  ),
                                  Text(
                                    tDirect['count'].toString(),
                                    style: const TextStyle(color: Colors.amber),
                                  ),
                                  if (t_direct_star_msgids
                                      .contains(tDirect['id']))
                                    IconButton(
                                      onPressed: () {
                                        _deleteStarDirectMsg(tDirect['id']);
                                      },
                                      icon: const Icon(
                                        Icons.star,
                                        size: 25,
                                        color: Colors.amber,
                                      ),
                                    ),
                                  if (!t_direct_star_msgids
                                      .contains(tDirect['id']))
                                    IconButton(
                                      onPressed: () {
                                        _createStarDirectMsg(tDirect['id']);
                                      },
                                      icon: const Icon(
                                        Icons.star_border_outlined,
                                        size: 25,
                                        color: Colors.amber,
                                      ),
                                    ),
                                  if (user_id == tDirect["send_user_id"])
                                    IconButton(
                                      onPressed: () {
                                        _deleteDirectMsg(tDirect['id']);
                                      },
                                      icon: const Icon(
                                        Icons.delete,
                                        size: 25,
                                        color: Colors.amber,
                                      ),
                                    )
                                ],
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              Row(
                                children: [
                                  const SizedBox(
                                    width: 15,
                                  ),
                                  const Text(
                                    '--> ',
                                    style: TextStyle(
                                      fontSize: 18,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      tDirect['directmsg'],
                                      style: const TextStyle(
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                ),
              ),
            ),
          ]);
  }
}

class SendDirectMessage extends StatefulWidget {
  const SendDirectMessage({super.key});

  @override
  State<SendDirectMessage> createState() => _SendDirectMessageState();
}

class _SendDirectMessageState extends State<SendDirectMessage> {
  String s_user_name = ''; // Variable to hold sender's name
  String t_direct_msg = ''; // Variable to hold direct messages
  late final TextEditingController messageController = TextEditingController();
  String? token = "";
  int? user_id;
  int? s_user_id;
  bool _btnActive = false;
  String message = "";

  Future<void> sendDirectmsgLists(String message) async {
    token = await SharedPrefUtils.getStr("token");
    s_user_id = await SharedPrefUtils.getInt("s_user_id");
    user_id = await SharedPrefUtils.getInt("userid");

    if (message.isEmpty) {
      print(
          "messge is empty"); // Show an error message or handle empty message case
      return;
    } else {
      print(message);
    }
    final response = await http.post(
      Uri.parse(
          "https://slackapi-team1.onrender.com/directmsg?send_user_id=$user_id&receive_user_id=$s_user_id"),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'message': message.trim(),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              onChanged: (dynamic value) {
                message = value;
                setState(() {
                  _btnActive = value.isNotEmpty && value[0] != " " ||
                          value.contains(RegExp(
                              r"[a-zA-Z一-龯ぁ-んァ-ン0-9$&+,:;=?@#|'<>.^*()%!-]"))
                      ? true
                      : false;
                });
              },
              controller: messageController,
              decoration: const InputDecoration(
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Colors.amber), // Set your desired focus color
                ),
                enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.amber)),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(5))),
                contentPadding: EdgeInsets.all(5.0),
                hintText: 'メッセージ',
              ),
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: () {
              _btnActive ? sendDirectmsgLists(message) : null;
              messageController.clear();
              setState(() {
                _btnActive = false;
              });
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              backgroundColor: _btnActive
                  ? Colors.black
                  : Color.fromARGB(255, 129, 128, 128),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5)),
            ),
            child: const Text(
              "送信",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.amber,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
