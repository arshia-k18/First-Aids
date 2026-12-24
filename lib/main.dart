import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/features/auth/login_screen.dart';
import 'package:lifeready_mobile/features/auth/consent_screen.dart';
import 'package:lifeready_mobile/features/home/presentation/pages/home_page.dart';
import 'package:lifeready_mobile/features/home/presentation/pages/course_library_page.dart';
import 'package:lifeready_mobile/features/home/presentation/pages/scenario_hub_page.dart';
import 'package:lifeready_mobile/features/home/presentation/pages/progress_dashboard_page.dart';
import 'package:lifeready_mobile/features/home/part_list_screen.dart';
import 'package:lifeready_mobile/features/home/lesson_list_screen.dart';
import 'package:lifeready_mobile/features/lesson_player/lesson_player_screen.dart';
import 'package:lifeready_mobile/features/scenario/scenario_screen.dart';
import 'package:lifeready_mobile/core/models/lesson.dart';
import 'package:lifeready_mobile/core/models/scenario.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiService();
  await api.loadToken();
  runApp(LifeReadyApp(api: api));
}

class LifeReadyApp extends StatelessWidget {
  final ApiService api;
  const LifeReadyApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeReady',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1A73E8),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black87),
          bodyLarge: TextStyle(color: Colors.black87),
          titleLarge: TextStyle(color: Colors.black87),
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      localizationsDelegates: const [],
      supportedLocales: const [Locale('fa'), Locale('en')],
      home: api.isLoggedIn ? HomePage(api: api) : LoginScreen(api: api),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/course-detail':
            final args = settings.arguments as Map<String, dynamic>?;
            if (args == null) {
              return MaterialPageRoute(
                builder: (_) => CourseLibraryPage(api: api),
              );
            }
            return MaterialPageRoute(
              builder: (_) => PartListScreen(course: args, api: api),
            );
          case '/lesson-list':
            return MaterialPageRoute(
              builder: (_) => LessonListScreen(
                args: settings.arguments as Map<String, dynamic>,
                api: api,
              ),
            );
          case '/lesson':
            final lesson = settings.arguments as Lesson;
            return MaterialPageRoute(
              builder: (_) => LessonPlayerScreen(lesson: lesson, api: api),
            );
          case '/scenario':
            final args = settings.arguments as Scenario?;
            if (args == null) {
              return MaterialPageRoute(
                builder: (_) => ScenarioHubPage(api: api),
              );
            }
            return MaterialPageRoute(
              builder: (_) => ScenarioScreen(scenario: args, api: api),
            );
          case '/login':
            return MaterialPageRoute(builder: (_) => LoginScreen(api: api));
          case '/consent':
            return MaterialPageRoute(builder: (_) => ConsentScreen(api: api));
          case '/progress':
            return MaterialPageRoute(
                builder: (_) => ProgressDashboardPage(api: api));
          case '/home':
            return MaterialPageRoute(builder: (_) => HomePage(api: api));
          default:
            return null;
        }
      },
    );
  }
}