import 'package:flutter/material.dart';
import "package:flutter/services.dart";

import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";
import "package:flutter_dotenv/flutter_dotenv.dart";
import 'package:go_router/go_router.dart';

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
    final GoRouter _router = GoRouter(
      refreshListenable: UserNotifier(),
      initialLocation: '/',
      redirect: (BuildContext context, GoRouterState state) {
        final user = UserNotifier().value;
        final loc = state.fullPath;

        if (user == null && UserNotifier().isLoading) {
          return '/loading-user';
        }

        // If no user, redirect to login unless already going to login or register
        if (user == null) {
          if (loc == '/login' || loc == '/register') return null;
          return '/login';
        }

        // If user exists but email not validated, force /verify-email
        if (!user.isEmailValid) {
          if (loc == '/verify-email') return null;
          return '/verify-email';
        }

        // User exists and email validated: prevent access to verify screen
        if (loc == '/verify-email') return '/';

        return null;
      },
      routes: <GoRoute>[
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          // TODO: Add properly loading screen.
          path: "/loading-user",
          builder: (context, state) =>
              Center(child: CircularProgressIndicator()),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => RegisterScreen(),
        ),
        GoRoute(path: '/login', builder: (context, state) => LoginScreen()),
        GoRoute(
          path: '/verify-email',
          builder: (context, state) => EmailValidationBlockScreen(),
        ),
      ],
    );

    final app = MaterialApp.router(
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
      routerConfig: _router,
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
