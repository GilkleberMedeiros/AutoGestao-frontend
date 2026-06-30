import 'package:flutter/material.dart';
import "package:flutter/services.dart";

import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";
import "package:flutter_dotenv/flutter_dotenv.dart";

import "color_scheme.dart";
import "notifiers/user_notifier.dart";
import "screens/dashboard_screen.dart";
import "screens/auth/register_screen.dart";
import "screens/auth/login_screen.dart";
import "screens/email_validation_block_screen.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  // Locks app orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details); // Força a exibição no console
    print("--- ERRO DO FLUTTER ---");
    print(details.stack.toString()); // Mostra exatamente a linha do erro
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: 'AutoGestão',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: colorScheme,
        textTheme: GoogleFonts.interTextTheme(),
      ),
      initialRoute: "/",
      routes: {
        "/": (context) => const DashboardScreen(),
        "/register": (context) => RegisterScreen(),
        "/login": (context) => LoginScreen(),
        "/verify-email": (context) => EmailValidationBlockScreen(),
      },
    );

    return ScreenUtilInit(
      designSize: Size(402, 874),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) => ValueListenableBuilder(
        valueListenable: UserNotifier(),
        builder: (context, _, __) {
          return app;
        },
      ),
    );
  }
}
