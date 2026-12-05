import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'home.dart';
import 'services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await Store.init();
  await Sfx.init();
  await Voice.init();
  Ads.init(); // ads load in background, game never waits for them
  runApp(const BalloonApp());
}

class BalloonApp extends StatelessWidget {
  const BalloonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Balloon Pop Kids',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFFF7043),
      ),
      home: const HomeScreen(),
    );
  }
}
