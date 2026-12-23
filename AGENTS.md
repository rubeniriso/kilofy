# AGENTS.md — Kilofy

App local de entrenamiento de fuerza para Android, en Flutter. Sin backend: los datos viven en el teléfono, en SQLite. Paquete Dart `gym_app`. En local, `flutter run` sin móvil abre una ventana de Linux, igual que en kangym.

Producto en [docs/PRODUCTO.md](docs/PRODUCTO.md), diseño en [ARCHITECTURE.md](ARCHITECTURE.md), tablas y formatos en [docs/DATOS.md](docs/DATOS.md), Android y entorno en [docs/INFRA.md](docs/INFRA.md), fases en [ROADMAP.md](ROADMAP.md).

## Stack

- Flutter stable, Material 3, tema system/light/dark.
- Drift sobre SQLite. Sin API remota.
- Riverpod 3 para el estado; go_router para todas las rutas.
- Textos EN/ES escritos a mano en `lib/l10n/` (`AppStrings`), no ARB.

## Comandos

```bash
make mobile-flutter                  # pub get + run (ARGS= pasa flags a flutter run)
make mobile-flutter-apk              # APK de release firmada
make mobile-flutter-aab              # App bundle para Google Play (exige la clave propia)
make android-keystore                # una vez, clave en ~/.android/gym-app
flutter test                         # la puerta de cada PR (no hay CI)
flutter analyze
dart run build_runner build --delete-conflicting-outputs   # tras cambiar tablas Drift
```

Flutter está en `$HOME/sdks/flutter`, el Android SDK en `$HOME/Android/Sdk` y JDK 21 en `$HOME/sdks/jdk-21` (fuera del PATH por defecto; el Makefile los añade).

En la nube no hay Flutter (clonar stable en `~/sdks/flutter`) ni Android SDK: la APK, Gradle y el manifest solo se verifican en local.

## Cómo sale un cambio

1. Issue en español (épica + sub-issues, etiqueta `área: …`).
2. Rama, código, tests. Una sub-issue terminada = una PR contra `main`, texto en español.
3. `flutter test` en verde antes de fusionar.
4. Antes de commitear, revertir lo que reescriben las herramientas sin querer: `pubspec.lock` tras `flutter pub get` y archivos ajenos tras `dart format`.

## Fácil de equivocarse

- La plantilla base pone el peso muerto a 5×5, como el resto.
- La progresión solo lee la sesión anterior de ese ejercicio en esa rutina, agrupada por las reps del plan (`PrescribedExercise.planReps`), no por las reps prescritas. Más de 24 reps suma 2,5 kg. La sentadilla es una sola progresión en A y B. Peso lineal descarga tras N sesiones fallidas seguidas al mismo peso (3 por defecto, 10 %, `deloadWeight`).
- Un modo de progresión nuevo = una `ProgressionStrategy` nueva en `lib/domain/progression.dart`. 5/3/1 usa `ProgressionMode.wave`: el peso de salida es el training max (90 % del 1RM) y la semana sale de cuántas sesiones de ese ejercicio hay antes (`sessionsBefore`).
- Los pesos se guardan en kg; kg/lb solo cambia lo que se lee y escribe (`lib/domain/units.dart`). Todo texto con peso pasa por `AppStrings.weight*`, nunca `formatKg … kg`. En `initState`, `AppStringsScope.read(context)`.
- Qué toca un día: sesión registrada › swap del día (`day_picks`) › plan con `schedule_adjustments`. Un día registrado no cambia al mover el plan; puede cambiar de entreno pero no pasar a descanso.
- Muchas rutinas, una actual. Inicio abre la actual.
- Entrenar se llama `autopilot*` en el código. Su estado es global (`autopilotProvider`) y los descansos usan la hora real (`package:clock`).
- Preferencias nuevas del usuario van en `preferences.json` (`lib/app_preferences.dart`), no en la base.
- Una tabla nueva entra sola en las copias. Un cambio de valor entre esquemas va en `_upgrade` de `lib/backup/backup.dart`.
- Varias ramas en paralelo chocan en `schemaVersion`: al rebasar, renumerar.
- `AppShell` pone la barra de abajo en las cuatro pestañas (`/`, `/plan`, `/progress`, `/more`, hijas de `/`) y volver en el resto. Una pantalla con acciones propias usa `ScreenBar` o `TabHeading` y se añade a `ownBar`.
- `AppShell` ya deja libre la barra de navegación de Android: las pantallas no necesitan `SafeArea` abajo. `test/safe_area_test.dart` las recorre; una ruta nueva se añade ahí.
- Hojas inferiores siempre con `showAppBottomSheet` (`lib/widgets/bottom_sheet.dart`), nunca `showModalBottomSheet` directo.
- Widgets e integración con Health Connect: `lib/integrations/` y `android/app/src/main/kotlin/.../KiloWidgets.kt`. La app escribe los valores de hoy y de mañana para que el widget cambie solo a medianoche. `body_weights.source`: `manual` gana a `health`. `MainActivity` es `FlutterFragmentActivity` (lo pide `package:health`); minSdk 26.
- Drawables que solo se nombran desde Dart deben ir en `res/raw/keep.xml`.

## Tests

- Modelo para widgets: `test/home_flow_test.dart` (monta `GymApp` con base en memoria y reloj fijo). Hojas nuevas, a tamaño móvil (`_usePhone`).
- No usar `tester.runAsync` con el repositorio Drift y `ProviderContainer`: se cuelga.
- Entrenar abre en el resumen: en tests hay que pulsar `Key('autopilot-start')`.
- Entrenar usa `ThumbLayout`: contenido arriba y controles abajo. Las acciones menos usadas van en ⋮, no en la cabecera.
- Navegar en tests: `openTab`, `openMore`, `openRoutines` y `openRoutineView` de `test/nav_helpers.dart`; en Entrenar, `tapTrainMenu` y `expectTrainSet` de `test/train_helpers.dart`.
- Tests que tocan el portapapeles necesitan un handler falso en `SystemChannels.platform`.

## Plan

El plan de producto original está en español y vive solo en el Project store. No copiarlo a este repo.

`/home/rubeniriso/.local/state/cursor/agent-stores/cursor_agent_stores/bc-1f4db54c-3b7a-4933-b02c-bef26e0bc75d/files/docs/first-steps.md`

## Google Play

Id de paquete `com.kilofy.app`: no se puede cambiar una vez subido. Pasos, ficha y política de privacidad en [docs/PLAY_STORE.md](docs/PLAY_STORE.md). Nada de `USE_EXACT_ALARM` (Play lo limita a apps de alarma o calendario).

## Fuera de alcance

- Backend en la nube, API remota o sincronización por servidor (el modo coach previsto es P2P, ver [docs/INFRA.md](docs/INFRA.md#8-modo-coach-previsto)).
- Cuentas o login.
