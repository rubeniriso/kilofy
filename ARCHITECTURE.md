# Arquitectura — Kilofy

Kilofy es una app de entrenamiento de fuerza para Android, **local**: sin cuenta, sin servidor y sin suscripción. Todo vive en el teléfono, en SQLite. La interfaz está en inglés y español.

Este documento describe cómo está hecha la app. Qué hace cada pantalla: [docs/PRODUCTO.md](docs/PRODUCTO.md). Tablas y formatos de archivo: [docs/DATOS.md](docs/DATOS.md). Compilación, firma, permisos, integraciones y copias: [docs/INFRA.md](docs/INFRA.md).

## Vista general

```mermaid
flowchart LR
  subgraph Teléfono
    UI[Pantallas Flutter<br/>lib/screens, lib/widgets]
    RP[Riverpod<br/>lib/providers.dart]
    Repo[GymRepository<br/>lib/data]
    Dom[Dominio puro<br/>lib/domain]
    DB[(gym.sqlite<br/>Drift)]
    Prefs[(preferences.json)]
    AP[Entrenar<br/>lib/autopilot]
    Bind[Binders<br/>avisos, copias, integraciones]
  end
  Notif[Notificaciones Android]
  HC[Health Connect]
  W[Widgets de inicio]
  Files[Carpeta SAF / compartir]

  UI --> RP --> Repo --> DB
  Repo --> Dom
  UI --> AP
  AP --> Repo
  Bind --> AP
  Bind --> Notif
  Bind --> HC
  Bind --> W
  Bind --> Files
  UI --> Prefs
```

Una sola app, una sola base de datos, ningún backend. Lo único que sale del teléfono lo decide el usuario: una copia de seguridad, una rutina exportada, Health Connect.

## Carpetas

```
small-gym-app/
├── AGENTS.md  ARCHITECTURE.md  ROADMAP.md  README.md  docs/
├── Makefile                  run, APK de release, clave de firma
├── pubspec.yaml              paquete Dart `gym_app`
├── assets/branding/          logo (SVG + PNG)
├── android/                  proyecto Gradle, manifest, widgets Kotlin
├── linux/                    ventana de escritorio para desarrollo
├── lib/
│   ├── main.dart             carga preferences.json y lanza GymApp
│   ├── app.dart              ProviderScope, MaterialApp.router, binders
│   ├── router.dart           rutas go_router
│   ├── providers.dart        providers de datos (FutureProvider por pantalla)
│   ├── app_preferences.dart  tema, idioma, unidad, avisos, copias, Health
│   ├── theme.dart            Material 3, semilla azul 0xFF1565C0, ámbar de acento
│   ├── data/                 Drift (tablas, migraciones), GymRepository, consultas de estadísticas
│   ├── domain/               lógica pura: progresión, calendario, récords, discos, unidades…
│   ├── autopilot/            modo Entrenar: controlador global, cabecera, resumen
│   ├── rest_alerts/          notificación de descanso, sonidos y botones −/+/saltar
│   ├── backup/               copia completa, restauración, copia semanal en carpeta
│   ├── integrations/         Health Connect y widgets de la pantalla de inicio
│   ├── updates/              aviso de versión nueva en Google Play
│   ├── l10n/                 textos EN/ES a mano (AppStrings, TrainStrings, StatsStrings)
│   ├── screens/              una pantalla por ruta
│   └── widgets/              piezas compartidas (tarjetas de plan, editores, hojas…)
└── test/                     ~260 tests (lógica, repositorio y widgets)
```

## Versiones

| Pieza | Versión |
| --- | --- |
| Flutter | stable (Dart SDK `^3.13.5`; probado con Dart 3.14) |
| drift / drift_dev | 2.35 (SQLite vía `sqlite3_flutter_libs`) |
| flutter_riverpod | 3.4 |
| go_router | 18.1 |
| flutter_local_notifications | 23.0 (+ `timezone`) |
| health | 14.0 (Health Connect) |
| home_widget | 0.10 |
| file_picker, share_plus, saf_util, saf_stream | copias de seguridad |
| Android Gradle Plugin | 9.3.1 |
| Gradle | 9.5.1 |
| Kotlin | 2.4.21 |
| compileSdk / minSdk | 37 / 26 |
| Java | 17 (target), JDK 21 para compilar |

Preguntar antes de añadir dependencias.

## Capas

1. **Dominio** (`lib/domain/`). Dart puro, sin Flutter ni base de datos. Aquí está todo lo que se puede equivocar: progresión, calendario, entrenos saltados, récords, discos, superseries, unidades, plantillas y el formato de exportación. Se prueba con tests unitarios.
2. **Datos** (`lib/data/`). `database.dart` define las tablas Drift y las migraciones; `database.g.dart` es generado. `GymRepository` es la única puerta a la base: lee, escribe y arma los modelos de vista (`HomeData`, `TodayView`, `PlanDay`, `LogFormData`…). `stats_queries.dart` añade las consultas de estadísticas como extensión, y `equipment_queries.dart` las de los equipos del usuario.
3. **Estado** (`lib/providers.dart`, Riverpod 3). `databaseProvider` abre `gym.sqlite` (en tests, una base en memoria). Cada pantalla lee un `FutureProvider` que observa `dataRevisionProvider`: tras cualquier escritura se llama a `bump()` y todo lo visible se recarga. `clockProvider` da la hora, y los tests la fijan.
4. **UI** (`lib/screens/`, `lib/widgets/`). Material 3, temas claro y oscuro. Todas las rutas se envuelven en `AppShell` (barra de arriba, las cuatro pestañas de abajo y la cabecera de Entrenar).

### Arranque

`main()` lee `preferences.json` antes del primer frame, así la app abre ya con su tema, idioma y unidad. `GymApp` monta el `ProviderScope` (con overrides para tests) y `GymScaffold` el `MaterialApp.router`. Encima de todas las rutas hay tres *binders*, widgets sin UI que viven toda la sesión:

| Binder | Qué hace |
| --- | --- |
| `RestAlertsBinder` | Refleja Entrenar en la notificación (serie en curso o cuenta atrás) y devuelve al controlador los botones −/+/saltar |
| `AutoBackupBinder` | Al abrir o volver a la app, hace la copia semanal si toca; avisa si la carpeta ya no es accesible |
| `IntegrationsBinder` | Actualiza los widgets y Health Connect al abrir, al volver y tras cada cambio; abre Entrenar desde `kilo://train` |

### Rutas

| Ruta | Pantalla |
| --- | --- |
| `/` | Hoy: rutina actual y el día de hoy |
| `/plan` | Pestaña Plan: la rutina actual, o la lista si no hay |
| `/progress?view=calendar` | Pestaña Progreso de la rutina actual |
| `/more` | Pestaña Más: ejercicios, equipos, pesos, datos y preferencias |
| `/autopilot`, `/routines/:id/autopilot` | Entrenar (nombre interno: autopilot) |
| `/log`, `/routines/:id/log?day=YYYY-MM-DD` | Registrar sesión, también días pasados |
| `/summary?routine=&day=` | Resumen de una sesión terminada |
| `/routines`, `/routines/new`, `/routines/new/template` | Lista, nueva rutina (programas), plantilla de 12 semanas |
| `/routines/:id?tab=0..2` | Una rutina abierta desde la lista: esta semana, mes, rutina |
| `/routines/:id/days/:iso` | Un día del plan |
| `/routines/:id/workouts/:workoutId` | Editor de un entrenamiento |
| `/routines/:id/progress` | Progreso de esa rutina |
| `/routines/:id/progress/:exerciseKey?reps=` | Página de un ejercicio, filtrada por la rutina (la misma que `/exercises/:key/history`; en cardio, su gráfica) |
| `/records` | Todos los récords |
| `/exercises`, `/exercises/:key/history` | Catálogo e historial de un ejercicio |
| `/weights`, `/bodyweight`, `/health`, `/backup` | Pantallas de Más |

## Conceptos del dominio

### Rutinas

Varias rutinas, una **actual** (`app_settings.current_routine_id`), que es la que enseña Inicio. El tipo (`RoutineKind`) decide solo el calendario:

| Tipo | Clave | Calendario |
| --- | --- | --- |
| Static | `static` | Semana fija: cada día de la semana es descanso o un entrenamiento (`routine_weekdays`). La semana puede empezar en cualquier día (`week_start`) |
| Dynamic | `dynamic` | Sin días fijos: cada día se elige el entrenamiento (`day_picks`) |
| Custom pattern | `pattern` | Secuencia numerada que se repite desde una fecha (`training_slots`, `anchor_monday`) |

La plantilla de 12 semanas (A/B, lunes-miércoles-viernes) es una static con `anchor_monday`: fuera de esas 12 semanas no hay sesión (`lib/domain/schedule.dart`).

### Qué toca un día

`GymRepository._resolveToday` decide el entrenamiento de un día, en este orden:

1. **Sesión registrada.** Un día registrado no cambia aunque se mueva el plan. Sí puede cambiar de entrenamiento (swap), pero no pasar a descanso.
2. **Swap del día** (`day_picks`, con `is_rest` para cambiar a descanso).
3. **Plan**, después de aplicar los ajustes de calendario (`schedule_adjustments`):
   - `postpone`: hueco de N días de descanso desde `from_day`; lo que venía después se corre.
   - `pull` («Saltar al siguiente»): desplazamiento negativo, el siguiente entreno se adelanta a hoy.
   - `skip_today`: hoy no se entrena y se guarda en mañana.
   - `skip`: se dan por perdidos los entrenos saltados y el calendario sigue igual.
   - `shift`: formato antiguo de postpone (guarda el final del hueco).

Al correr el plan (`postpone`, `pull`, `offset`), las filas de `day_picks` sin registrar desde ese día se corren igual (`_shiftPicks`); si no, los días cambiados a mano se quedarían con el plan viejo.

La aritmética está en `lib/domain/skipped.dart` (`scheduleDate`, `inScheduleGap`). Reordenar días (`moveDay`) mueve el contenido y deja fijas las etiquetas.

### Progresión

Cada rutina tiene un `ProgressionMode` y cada modo una `ProgressionStrategy` (`lib/domain/progression.dart`). Un modo nuevo es una estrategia nueva y una entrada en `progressionStrategy`; nada más cambia.

| Modo | Clave | Regla |
| --- | --- | --- |
| Manual | `none` | Repite el último peso registrado |
| Peso lineal | `linear_weight` | Si la sesión anterior sumó más de 24 reps, suma el incremento (2,5 kg por defecto, o un %). Tras N sesiones fallidas seguidas al mismo peso (3 por defecto), descarga un 10 % redondeado al incremento |
| Volumen lineal | `linear_volume` | Suma reps o series con el peso fijo. Con rango de reps, al pasar el tope sube el peso y vuelve al mínimo (doble progresión) |
| RPE | `rpe` | Modo avanzado. Compara el RPE medio con el objetivo: cada punto por debajo suma kg (o reps), cada punto por encima resta |
| 5/3/1 | `wave_531` | Training max = 90 % del 1RM; ciclos de 4 semanas (5s, 3s, 5/3/1, descarga); cada ciclo suma 2,5 kg arriba y 5 kg abajo |

Reglas que atraviesan todos los modos:

- La única entrada es la **sesión anterior de ese ejercicio en esa rutina**. Los registros se agrupan por las reps del plan (`target_reps`), así el press de banca a 4 y a 8 son progresiones distintas. La sentadilla de A y B es una sola porque las dos son a 5.
- Las sugerencias son propuestas. El usuario registra lo que quiera, y la siguiente sesión parte de lo registrado.
- Los calentamientos no cuentan para progresión ni volumen.
- Ejercicios con peso corporal (`Equipment.none`): se registran reps y un lastre (+) o asistencia (−). En peso lineal suben una rep por sesión hasta el tope y luego añaden lastre. Los isométricos (`Exercise.timed`, plancha) cuentan segundos y suben 5 s.
- **Ajustes para las próximas** (`next_adjustments`): tras registrar, se puede subir peso, series o reps para las N siguientes sesiones de ese entrenamiento sin tocar la rutina.

### Entrenar (autopilot)

`AutopilotController` (`lib/autopilot/autopilot_controller.dart`) es un `Notifier` global: la sesión sigue viva aunque el usuario navegue por la app o la deje en segundo plano. `AutopilotHeader` la enseña bajo la barra en todas las pantallas.

- Se abre en un **resumen** del entreno y empieza con *Start*.
- Fases: `perform` (serie en curso), `rest` (descanso), `finished`. Los descansos usan la hora real (`package:clock`), no un contador, así que sobreviven a pantalla bloqueada.
- Al acabar el descanso pasa sola a la siguiente serie. 💤+ devuelve 30 s si se ha pasado.
- Superseries y circuitos: los ejercicios con el mismo `group_id` se intercalan (A1, A2, A1…) sin descanso dentro de la ronda (`lib/domain/supersets.dart`).
- Calentamientos añadidos sobre la marcha se guardan antes de las series efectivas.
- Ayudas en cada serie: discos por lado (`lib/domain/plates.dart`), «la última vez», notas del ejercicio y de la sesión, récords batidos.
- Cada tick guarda la serie en `set_logs` con `completed_at`; la sesión guarda `started_at`/`finished_at` para el resumen.
- **Entrenar y el registro son el mismo entreno.** Los cambios de estructura (añadir o quitar series, añadir ejercicios, swaps, calentamientos, convertir una serie hecha en calentamiento) se guardan como plan propio del día (`day_plan_exercises`); `loadLogForm` lo usa en lugar del entreno de la rutina, y `AutopilotController.reload()` reconstruye Entrenar tras un cambio hecho en el registro o al deshacer. «Guardar en la rutina de ahora en adelante» cambia además `workout_exercises`.
- **Deshacer**: `GymRepository.recordDayChange` guarda el día tal como estaba antes de cada cambio (`day_history`) y `undoDayChange` lo restaura. Botón de deshacer e historial en Entrenar (menú ⋮) y en Editar registro.

### Avisos de descanso

`lib/rest_alerts/` con `flutter_local_notifications`. Una notificación fija (id 4099, estilo multimedia con el logo) durante series y descansos, con botones −/+/saltar que llegan desde un isolate en segundo plano. Sonido corto en los avisos elegidos (5 s antes por defecto; ids 4101+segundos) y otro al terminar (4100). Se programan como alarmas exactas para que suenen con la pantalla bloqueada.

### Idioma, unidades y tema

- Textos en `lib/l10n/` escritos a mano (`AppStrings(locale, unit:)`), no ARB. «System» usa español si el teléfono está en español, si no inglés.
- Los pesos se guardan **siempre en kg**. La unidad (kg/lb) solo cambia lo que se lee y se escribe (`lib/domain/units.dart`). Todo texto con peso pasa por `s.weight…`, nunca `formatKg … kg`.
- Tema system/light/dark. Los tres se guardan en `preferences.json`.

## Pruebas

`flutter test` es la puerta de cada PR (no hay CI). Tres niveles:

- **Dominio**: progresión, calendario, récords, discos, plantillas.
- **Repositorio** con `AppDatabase.memory()`.
- **Widgets** montando `GymApp` con base en memoria, reloj fijo y fakes de notificaciones, copias y Health (modelo: `test/home_flow_test.dart`). Las hojas nuevas se prueban a tamaño móvil (`_usePhone`).

Detalles y trampas conocidas: [AGENTS.md](AGENTS.md).

## Fuera de alcance (por ahora)

- Backend, cuentas, sincronización en la nube.
- iOS y publicación en tiendas: la APK se instala a mano.
- El **modo coach** (épica #195) se diseña sin servidor: emparejamiento por QR y sobres firmados y cifrados entre teléfonos. Ver [ROADMAP.md](ROADMAP.md) y [docs/INFRA.md](docs/INFRA.md#8-modo-coach-previsto).
