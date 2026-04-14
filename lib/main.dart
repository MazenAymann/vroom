import 'package:flutter/material.dart';
import 'package:vroom/app.dart';
import 'package:vroom/api/dev_auth_seed.dart';
import 'package:vroom/api/token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final navigatorKey = GlobalKey<NavigatorState>();

  final access = kDevAccessToken;
  if (access.isNotEmpty && access != 'PASTE_ACCESS_TOKEN_HERE') {
    final store = TokenStore();
    await store.writeAccessToken(access);
  }

  runApp(VroomApp(navigatorKey: navigatorKey));
}

