import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../features/editor/presentation/editor_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/projects/presentation/project_organizer_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/privacy_policy_screen.dart';
import 'app_shell.dart';

part 'router.g.dart';

@riverpod
GoRouter router(RouterRef ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'privacy',
                name: 'privacy_policy',
                builder: (context, state) => const PrivacyPolicyScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/project/:id',
            name: 'project_detail',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ProjectOrganizerScreen(projectId: id);
            },
            routes: [
              GoRoute(
                path: 'editor',
                name: 'editor',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return EditorScreen(projectId: id);
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Error: ${state.error}'),
      ),
    ),
  );
}
