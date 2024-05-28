import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:slack_app_ui/pages/direct_show/show.dart';
import 'package:slack_app_ui/pages/layouts/appbar.dart';
import 'package:slack_app_ui/pages/layouts/log_out.dart';
import 'package:slack_app_ui/pages/leftpannels/leftpannel.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'package:slack_app_ui/pages/static_pages/home.dart';

class DirectThreadShow extends StatefulWidget {
  const DirectThreadShow({super.key, required this.id});
  final int id;
  @override
  State<DirectThreadShow> createState() => _DirectThreadShowState();
}

class _DirectThreadShowState extends State<DirectThreadShow> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBarWidget(),
      body: Column(
        children: [
          Expanded(
            child: DirectThreadMessageLists(id: widget.id),
          ),
          // SizedBox(width: 10),
          SizedBox(
            height: 70,
            child: SendDirectThreadMessage(id: widget.id),
          ),
        ],
      ),
      drawer: const Leftpannel(),
    );
  }
}

class DirectThreadMessageLists extends StatefulWidget {
  final int id;
  const DirectThreadMessageLists({super.key, required this.id});

  @override
  State<DirectThreadMessageLists> createState() =>
      _DirectThreadMessageListsState();
}

class _DirectThreadMessageListsState extends State<DirectThreadMessageLists> {
  String s_user_name = "";
  dynamic t_direct_msg = [];
  dynamic t_direct_thread = [];
  dynamic t_direct_star_msgids = [];
  dynamic t_direct_star_thread_msgids = [];
  String send_user_name = "";
  String? token = "";
  int? user_id;
  int? s_user_id;
  String directMsg = "";
  String directMsgDate = "";
  Timer? timer;
  bool isLoading = true;

  // Map<String,dynamic>? t_direct;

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
              _fetchDirectThreadMsg(widget.id);
            }));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchDirectThreadMsg(int tDirectMessageId) async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    s_user_id = await SharedPrefUtils.getInt("s_user_id");

    final response = await http.get(
      Uri.parse(
          "https://slackapi-team1.onrender.com/directthreadmsg?t_direct_message_id=$tDirectMessageId&user_id=$user_id&s_user_id=$s_user_id"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
    if (response.statusCode == 200) {
      isLoading = false;
      final data = jsonDecode(response.body);
      s_user_name = data['s_user']['name'];
      t_direct_msg = data['t_direct_message'];
      t_direct_thread = data['t_direct_threads'];
      t_direct_star_thread_msgids = data['t_direct_star_thread_msgids'];
      send_user_name = data['send_user']['name'];
      directMsg = data['t_direct_message']["directmsg"];
      directMsgDate = DateFormat('yyyy-MM-dd hh:m a').format(
          DateTime.parse(t_direct_msg['created_at'].toString()).toLocal());
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<void> _deleteDirectThreadMsg(int id) async {
    token = await SharedPrefUtils.getStr("token");
    s_user_id = await SharedPrefUtils.getInt("s_user_id");
    user_id = await SharedPrefUtils.getInt("userid");

    try {
      await http.delete(
        Uri.parse(
            "https://slackapi-team1.onrender.com/directthreadmsg?directthreadid=$id&user_id=$user_id"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );
    } catch (error) {
      print(error);
    }
  }

  Future<void> _createStarDirectThreadMsg(int id) async {
    int tDirectMessageId = t_direct_msg['id'];
    token = await SharedPrefUtils.getStr("token");
    s_user_id = await SharedPrefUtils.getInt("s_user_id");
    user_id = await SharedPrefUtils.getInt("userid");

    try {
      await http.post(
          Uri.parse(
              "https://slackapi-team1.onrender.com/starthread?directthreadid=$id&user_id=$user_id&s_user_id=$s_user_id"),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, dynamic>{
            't_direct_message_id': tDirectMessageId,
          }));
    } catch (error) {
      print(error);
    }
  }

  Future<void> _deleteStarDirectThreadMsg(int id) async {
    int tDirectMessageId = t_direct_msg['id'];
    token = await SharedPrefUtils.getStr("token");
    s_user_id = await SharedPrefUtils.getInt("s_user_id");
    user_id = await SharedPrefUtils.getInt("userid");

    try {
      await http.delete(
          Uri.parse(
              "https://slackapi-team1.onrender.com/unstarthread?directthreadid=$id&user_id=$user_id&s_user_id=$s_user_id"),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, dynamic>{
            't_direct_message_id': tDirectMessageId,
          }));
    } catch (error) {
      print(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Center(
            child: LoadingAnimationWidget.staggeredDotsWave(
              color: Colors.amber,
              size: 50,
            ),
          )
        : CustomScrollView(
            slivers: <Widget>[
              SliverList(
                delegate: SliverChildListDelegate(
                  [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => directmsgshow()),
                              );
                            },
                            icon: Icon(Icons.arrow_back_ios_new_outlined),
                            color: Colors.amber,
                          ),
                          SizedBox(width: 10),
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
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            s_user_name,
                            style: const TextStyle(
                                fontSize: 30,
                                color: Colors.amber,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                        child: Container(
                      margin: const EdgeInsets.all(8.0),
                      color: Color.fromARGB(255, 245, 247, 209),
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            directMsgDate,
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
                              const Text(
                                '${1}.',
                                style: TextStyle(
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              Text(
                                send_user_name,
                                style: const TextStyle(
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(
                                width: 120,
                              ),
                            ],
                          ),
                          Container(
                            height: 80,
                            child: Row(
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
                                  child: SingleChildScrollView(
                                    child: Text(
                                      directMsg,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate(
                  [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: const Text(
                        '返信',
                        style: TextStyle(
                            fontSize: 22,
                            color: Colors.amber,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(
                        height:
                            5), // Add some space between "Reply" and the list items
                    for (int index = 0; index < t_direct_thread.length; index++)
                      Container(
                        decoration: BoxDecoration(
                            color:
                                (t_direct_thread[index]["m_user_id"] == user_id)
                                    ? Color.fromARGB(255, 245, 247, 209)
                                    : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.amber,
                              width: 2.0,
                            )),
                        margin: const EdgeInsets.all(8.0),
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('yyyy-MM-dd hh:m a').format(
                                  DateTime.parse(
                                          t_direct_thread[index]['created_at'])
                                      .toLocal()),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '${index + 1}.',
                                  style: const TextStyle(
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  flex: 4,
                                  child: Text(
                                    t_direct_thread[index]["name"],
                                    style: const TextStyle(
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 120),
                                if (t_direct_star_thread_msgids
                                    .contains(t_direct_thread[index]['id']))
                                  IconButton(
                                    onPressed: () {
                                      _deleteStarDirectThreadMsg(
                                          t_direct_thread[index]['id']);
                                    },
                                    icon: const Icon(
                                      Icons.star,
                                      size: 25,
                                      color: Colors.amber,
                                    ),
                                  ),
                                if (!t_direct_star_thread_msgids
                                    .contains(t_direct_thread[index]['id']))
                                  IconButton(
                                    onPressed: () {
                                      _createStarDirectThreadMsg(
                                          t_direct_thread[index]['id']);
                                    },
                                    icon: const Icon(
                                      Icons.star_border_outlined,
                                      size: 25,
                                      color: Colors.amber,
                                    ),
                                  ),
                                if (t_direct_thread[index]["m_user_id"] ==
                                    user_id)
                                  IconButton(
                                    onPressed: () {
                                      _deleteDirectThreadMsg(
                                          t_direct_thread[index]['id']);
                                    },
                                    icon: const Icon(
                                      Icons.delete,
                                      size: 25,
                                      color: Colors.amber,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const SizedBox(width: 15),
                                const Text(
                                  '--> ',
                                  style: TextStyle(
                                    fontSize: 18,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    t_direct_thread[index]['directthreadmsg'],
                                    style: const TextStyle(
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
  }
}

class SendDirectThreadMessage extends StatefulWidget {
  const SendDirectThreadMessage({super.key, required this.id});
  final int id;

  @override
  State<SendDirectThreadMessage> createState() =>
      _SendDirectThreadMessageState();
}

class _SendDirectThreadMessageState extends State<SendDirectThreadMessage> {
  late TextEditingController messageController = TextEditingController();
  String s_user_name = "";
  bool status = false;
  String? token = "";
  int? user_id;
  int? s_user_id;
  bool _btnActive = false;
  String message = "";

  Future<void> _sendDirectThread(int id, String message) async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    s_user_id = await SharedPrefUtils.getInt("s_user_id");

    if (message.isEmpty) {
      print(
          "messge is empty"); // Show an error message or handle empty message case
      return;
    } else {
      print(message);
    }
    final response = await http.post(
        Uri.parse(
            "https://slackapi-team1.onrender.com/directthreadmsg?t_direct_message_id=$id&m_user_id=$user_id&receive_user_id=$s_user_id"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(
          <String, dynamic>{'directthreadmsg': message.trim()},
        ));
    setState(() {
      if (response.statusCode == 200) {
        status = true;
      }
    });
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
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(5))),
                  contentPadding: EdgeInsets.all(5)),
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: () {
              _btnActive ? _sendDirectThread(widget.id, message) : null;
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
              '送信',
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
