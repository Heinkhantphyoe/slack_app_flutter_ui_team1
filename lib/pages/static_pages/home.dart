import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gif/gif.dart';
import 'package:slack_app_ui/pages/layouts/appbar.dart';
import 'package:slack_app_ui/pages/layouts/log_out.dart';
import 'package:slack_app_ui/pages/leftpannels/leftpannel.dart';
import "package:http/http.dart" as http;
import 'package:slack_app_ui/pages/member_invitation/new.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import 'package:pretty_animated_buttons/pretty_animated_buttons.dart';

bool? member_status;
Timer? timerHome;
String userName = '';

class MyHomePage extends StatefulWidget {
  MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with TickerProviderStateMixin {
  String? token = "";
  int? workspace_id;
  int? user_id;
  String? workspaceName;
  late final GifController controller1;

  @override
  void initState() {
    super.initState();
    controller1 = GifController(vsync: this);

    fetchData();
    refresh();
    timerHome =
        Timer.periodic(Duration(seconds: 2), (Timer t) => memberStatus());
  }

  Future<void> memberStatus() async {
    user_id = await SharedPrefUtils.getInt("userid");
    final response = await http.get(
      Uri.parse(
          "https://slackapi-team1.onrender.com/memberStatus?user_id=$user_id"),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
    dynamic data;
    data = json.decode(response.body);
    member_status = data["memberStatus"];
  }

  @override
  void dispose() {
    timerHome?.cancel();
    controller1.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    token = await SharedPrefUtils.getStr("token");
    user_id = await SharedPrefUtils.getInt("userid");
    await http.get(
      Uri.parse("https://slackapi-team1.onrender.com/refresh?user_id=$user_id"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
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
        userName = '${body["m_user"]['name']}';
        workspaceName = '${body["m_workspace"]["workspace_name"]}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 226, 223, 223),
      appBar: MyAppBarWidget(),
      body: Center(
        child: Padding(
          padding: EdgeInsets.only(top: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 15),
              Container(
                  width: 400,
                  height: 300,
                  child: Gif(
                    image: AssetImage("assets/homee.gif"),
                    controller: controller1,
                    autostart: Autostart.loop,
                    onFetchCompleted: () {
                      controller1.reset();
                      controller1.forward();
                    },
                  )),
              const SizedBox(
                height: 80.0,
              ),
              Text(
                'Hi! $userName',
                style: const TextStyle(
                    fontSize: 25,
                    color: Colors.amber,
                    fontWeight: FontWeight.bold),
              ),
              const Text(
                'Welcome from Slack App.',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const SizedBox(
                height: 80,
              ),
              PrettyWaveButton(
                borderRadius: 7.0,
                child: const Text(
                  'メンバー招待',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                ),
                onPressed: () {
                  Future.delayed(Duration(milliseconds: 800), () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              MemberInvite(userworkspace: workspaceName)),
                    );
                  });
                },
              ),
            ],
          ),
        ),
      ),
      drawer: Leftpannel(),
    );
  }
}
