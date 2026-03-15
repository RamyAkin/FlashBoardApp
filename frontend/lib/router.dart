import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/chat_screen.dart';
import 'screens/flashcard_screen.dart';
import 'screens/home_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/modules_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/quiz_select_screen.dart';

final appRouter = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          redirect: (context, state) async {
            final prefs = await SharedPreferences.getInstance();
            final userId = prefs.getString('flashboard_user_id');
            final name = prefs.getString('flashboard_user_name');
            if (userId != null && name != null && name.isNotEmpty) {
              return '/home';
            }
            return null;
          },
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/modules',
          builder: (context, state) => const ModuleManagementScreen(),
        ),
        GoRoute(
          path: '/flashcard/:moduleId',
          builder: (context, state) => FlashcardScreen(
            moduleId: state.pathParameters['moduleId']!,
          ),
        ),
        GoRoute(
          path: '/quiz-select',
          builder: (context, state) => const QuizSelectScreen(),
        ),
        GoRoute(
          path: '/quiz/:quizId',
          builder: (context, state) => QuizScreen(
            quizId: state.pathParameters['quizId']!,
          ),
        ),
        GoRoute(
          path: '/chat',
          builder: (context, state) => const ChatScreen(),
        ),
        GoRoute(
          path: '/chat/:moduleId',
          builder: (context, state) => ChatScreen(
            moduleId: state.pathParameters['moduleId'],
          ),
        ),
        GoRoute(
          path: '/leaderboard',
          builder: (context, state) => const LeaderboardScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        backgroundColor: const Color(0xFF2D455C),
        body: Center(
          child: Text(
            'Page not found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
