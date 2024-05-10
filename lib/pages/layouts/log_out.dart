import 'package:flutter/material.dart';
import 'package:slack_app_ui/pages/sessions/new.dart';
import 'package:slack_app_ui/pages/share_pref_utils.dart';
import "package:http/http.dart" as http;
import 'package:slack_app_ui/pages/static_pages/welcome.dart';

class Logout extends StatefulWidget {
  const Logout({super.key});

  @override
  State<Logout> createState() => _LogoutState();
}

class _LogoutState extends State<Logout> {
  @override
  Widget build(BuildContext context) {
    return Welcome();
  }

  @override
  void initState() {
    super.initState();
    _Logout();
  }

  dynamic user_id;

  @override
  Future<void> _Logout() async {
    await SharedPrefUtils.remove("token");
    await SharedPrefUtils.remove("workspaceid");
    user_id = await SharedPrefUtils.getInt("userid");
    await http.delete(Uri.parse(
        "https://slackapi-team1.onrender.com/logout?user_id=$user_id"));
    await SharedPrefUtils.remove("userid");
  }
}
