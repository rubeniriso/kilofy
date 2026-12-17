import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/screens/autopilot_screen.dart';
import 'package:gym_app/screens/backup_screen.dart';
import 'package:gym_app/screens/body_weight_screen.dart';
import 'package:gym_app/screens/weights_screen.dart';
import 'package:gym_app/screens/session_summary_screen.dart';
import 'package:gym_app/screens/create_template_screen.dart';
import 'package:gym_app/screens/health_screen.dart';
import 'package:gym_app/screens/new_routine_screen.dart';
import 'package:gym_app/screens/day_screen.dart';
import 'package:gym_app/screens/equipment_screen.dart';
import 'package:gym_app/screens/exercise_history_screen.dart';
import 'package:gym_app/screens/exercises_screen.dart';
import 'package:gym_app/screens/home_screen.dart';
import 'package:gym_app/screens/log_session_screen.dart';
import 'package:gym_app/screens/progress_screen.dart';
import 'package:gym_app/screens/routine_editor_screen.dart';
import 'package:gym_app/screens/routines_screen.dart';
import 'package:gym_app/screens/workout_editor_screen.dart';
import 'package:gym_app/locale_controller.dart';
import 'package:gym_app/theme_mode_controller.dart';
import 'package:gym_app/widgets/app_shell.dart';

GoRouter createRouter(ThemeModeController themeMode, LocaleController locale) {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: const HomeScreen(),
          );
        },
      ),
      GoRoute(
        path: '/autopilot',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: AutopilotScreen(day: _logDay(state)),
          );
        },
      ),
      GoRoute(
        path: '/log',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: LogSessionScreen(day: _logDay(state)),
          );
        },
      ),
      GoRoute(
        path: '/summary',
        builder: (context, state) {
          final params = state.uri.queryParameters;
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: SessionSummaryScreen(
              routineId: int.parse(params['routine']!),
              day: parseIsoDate(params['day']!),
            ),
          );
        },
      ),
      GoRoute(
        path: '/bodyweight',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: const BodyWeightScreen(),
          );
        },
      ),
      GoRoute(
        path: '/weights',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: const WeightsScreen(),
          );
        },
      ),
      GoRoute(
        path: '/equipment',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: const EquipmentScreen(),
          );
        },
      ),
      GoRoute(
        path: '/health',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: const HealthScreen(),
          );
        },
      ),
      GoRoute(
        path: '/backup',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: const BackupScreen(),
          );
        },
      ),
      GoRoute(
        path: '/exercises',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: const ExercisesScreen(),
          );
        },
        routes: [
          GoRoute(
            path: ':key/history',
            builder: (context, state) {
              return AppShell(
                themeMode: themeMode,
                locale: locale,
                child: ExerciseHistoryScreen(
                  exerciseKey: state.pathParameters['key']!,
                ),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/routines',
        builder: (context, state) {
          return AppShell(
            themeMode: themeMode,
            locale: locale,
            child: const RoutinesScreen(),
          );
        },
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) {
              return AppShell(
                themeMode: themeMode,
                locale: locale,
                child: const NewRoutineScreen(),
              );
            },
          ),
          GoRoute(
            path: 'new/template',
            builder: (context, state) {
              return AppShell(
                themeMode: themeMode,
                locale: locale,
                child: const CreateTemplateScreen(),
              );
            },
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              final query = state.uri.queryParameters;
              final tab = int.tryParse(query['tab'] ?? '') ?? 0;
              return AppShell(
                themeMode: themeMode,
                locale: locale,
                child: RoutineEditorScreen(
                  routineId: id,
                  initialTab: tab.clamp(0, 3),
                  initialCalendar: query['view'] == 'calendar',
                ),
              );
            },
            routes: [
              GoRoute(
                path: 'days/:iso',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return AppShell(
                    themeMode: themeMode,
                    locale: locale,
                    child: DayScreen(
                      routineId: id,
                      iso: state.pathParameters['iso']!,
                    ),
                  );
                },
              ),
              GoRoute(
                path: 'autopilot',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return AppShell(
                    themeMode: themeMode,
                    locale: locale,
                    child: AutopilotScreen(routineId: id, day: _logDay(state)),
                  );
                },
              ),
              GoRoute(
                path: 'log',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return AppShell(
                    themeMode: themeMode,
                    locale: locale,
                    child: LogSessionScreen(routineId: id, day: _logDay(state)),
                  );
                },
              ),
              GoRoute(
                path: 'progress',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return AppShell(
                    themeMode: themeMode,
                    locale: locale,
                    child: ProgressScreen(routineId: id),
                  );
                },
                routes: [
                  GoRoute(
                    path: ':exerciseKey',
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      final reps = int.tryParse(
                        state.uri.queryParameters['reps'] ?? '',
                      );
                      return AppShell(
                        themeMode: themeMode,
                        locale: locale,
                        child: ExerciseProgressScreen(
                          routineId: id,
                          exerciseKey: state.pathParameters['exerciseKey']!,
                          targetReps: reps,
                        ),
                      );
                    },
                  ),
                ],
              ),
              GoRoute(
                path: 'workouts/:workoutId',
                builder: (context, state) {
                  final workoutId = int.parse(
                    state.pathParameters['workoutId']!,
                  );
                  return AppShell(
                    themeMode: themeMode,
                    locale: locale,
                    child: WorkoutEditorScreen(workoutId: workoutId),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// The past day a log route asks for, as `?day=YYYY-MM-DD`.
DateTime? _logDay(GoRouterState state) {
  final iso = state.uri.queryParameters['day'];
  if (iso == null) {
    return null;
  }
  try {
    return parseIsoDate(iso);
  } on Object {
    return null;
  }
}
