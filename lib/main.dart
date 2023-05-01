import 'package:another_flutter_splash_screen/another_flutter_splash_screen.dart';
import 'package:challenge_up/pages/challenge_page.dart';
import 'package:challenge_up/pages/login_page.dart';
import 'package:challenge_up/pages/notification_page.dart';
import 'package:challenge_up/pages/profile_page.dart';
import 'package:challenge_up/pages/search_page.dart';
import 'package:challenge_up/pages/welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:challenge_up/pages/home_page.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

final pb = PocketBase(
    'https://8b09-2800-484-d382-84bc-e9d0-5a6c-b99d-b959.ngrok-free.app');
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();

  runApp(const MyApp());
}


class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool statusLogin = true;
  bool statustimef = false;

  Future<void> checklogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    statusLogin = prefs.getBool('SHARED_LOGGED') ?? false;
    statustimef = prefs.getBool('SHARED_FIRST_TIME') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Challenge Up',
      theme: ThemeData(
        bottomSheetTheme:
            const BottomSheetThemeData(backgroundColor: Colors.transparent),
      ),
      routes: {
        '/': (context) => const BottomMenu(),
        '/login': (context) => const LoginPage(),
        '/welcome': (context) => const WelcomePage(),
        '/splash': (context) => const SplashPage(),
      },
      initialRoute: '/splash',
    );
  }
}

class BottomMenu extends StatefulWidget {
  const BottomMenu({super.key});

  @override
  State<BottomMenu> createState() => _BottomMenuState();
}

class _BottomMenuState extends State<BottomMenu> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  static const List<Widget> _widgetOptions = <Widget>[
    HomePage(),
    SearchPage('none'),
    ChallengePage(),
    NotificationPage(),
    ProfilePage('none'),
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: MaterialApp(
        home: DefaultTabController(
          length: 5,
          child: Scaffold(
            body: _widgetOptions.elementAt(_selectedIndex),
            bottomNavigationBar: ConvexAppBar(
              items: const [
                TabItem(icon: Icons.home),
                TabItem(icon: Icons.video_collection),
                TabItem(icon: Icons.bolt),
                TabItem(icon: Icons.message),
                TabItem(icon: Icons.person),
              ],
              backgroundColor: const Color.fromARGB(240, 0, 0, 0),
              color: Colors.white,
              activeColor: const Color.fromARGB(255, 218, 218, 218),
              style: TabStyle.fixedCircle,
              onTap: _onItemTapped,
            ),
          ),
        ),
      ),
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool statusLogin = true;
  bool statustimef = false;

  Future<void> checklogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    statusLogin = prefs.getBool('SHARED_LOGGED') ?? false;
    statustimef = prefs.getBool('SHARED_FIRST_TIME') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: checklogin(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return FlutterSplashScreen.gif(
            gifPath: 'assets/gifs/splash.gif',
            gifWidth: 269,
            gifHeight: 474,
            defaultNextScreen: statusLogin == true
                ? const BottomMenu()
                : statustimef == true
                    ? const LoginPage()
                    : const WelcomePage(),
            duration: const Duration(milliseconds: 3515),
            onInit: () async {
              await Future.delayed(const Duration(milliseconds: 2000));
            },
            onEnd: () async {},
          );
        } else {
          // If the VideoPlayerController is still initializing, show a
          // loading spinner.
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          );
        }
      },
    );
  }
}
