import 'package:flutter/material.dart';
import 'package:requests_inspector/requests_inspector.dart';
import 'package:vroom/ui/chats/chats_page.dart';

class VroomApp extends StatelessWidget {
  const VroomApp({super.key, required this.navigatorKey});

  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF5B5FEF);

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'VROOM',
      builder: (context, child) {
        return RequestsInspector(
          enabled: true,
          navigatorKey: navigatorKey,
          hideInspectorBanner: true,
          showInspectorOn: ShowInspectorOn.LongPress,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B0F19),
      ),
      themeMode: ThemeMode.dark,
      home: const ChatsPage(),
    );
  }
}

