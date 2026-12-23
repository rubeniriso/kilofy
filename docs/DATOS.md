# Datos — Kilofy

Qué se guarda, dónde y con qué forma. Todo está en el teléfono, en el directorio de documentos de la app (`getApplicationDocumentsDirectory()`):

| Archivo | Qué guarda | Quién lo escribe |
| --- | --- | --- |
| `gym.sqlite` | Rutinas, planes, registros, peso corporal, ajustes de gimnasio | Drift, vía `GymRepository` |
| `preferences.json` | Tema, idioma, unidad, avisos de descanso, estado de copias, Health Connect | `AppPreferences` |
| `kilo-before-restore-*.json` | Copia automática antes de restaurar (se guardan las 3 últimas) | `BackupService.restore` |

La base de datos es la fuente de verdad. `preferences.json` son preferencias de UI: si falta o está roto, la app arranca con los valores por defecto.

## Esquema

Drift sobre SQLite, `schemaVersion` **30**, con `PRAGMA foreign_keys = ON`. Definición en `lib/data/database.dart`; `database.g.dart` es generado (`dart run build_runner build --delete-conflicting-outputs`).

```mermaid
erDiagram
  app_settings |o--o| routines : current
  routines ||--o{ workouts : has
  routines ||--o{ routine_weekdays : "static week"
  routines ||--o{ training_slots : "pattern"
  routines ||--o{ day_picks : "swaps / dynamic"
  routines ||--o{ schedule_adjustments : "skips"
  routines ||--o{ sessions : logs
  routines ||--o{ exercise_starts : "start weights"
  routines ||--o{ next_adjustments : tweaks
  routines ||--o{ session_notes : notes
  workouts ||--o{ workout_exercises : contains
  workout_exercises ||--o{ workout_set_targets : "per-set plan"
  workout_exercises ||--o{ sprint_interval_targets : intervals
  workouts ||--o{ sessions : "done as"
  sessions ||--o{ exercise_logs : has
  exercise_logs ||--o{ set_logs : has

  routines {
    int id PK
    text name
    text kind "static | dynamic | pattern"
    text anchor_monday "12 semanas o inicio del patrón"
    int week_start "1 lunes … 7 domingo"
    text progression_mode "none | linear_weight | linear_volume | rpe | wave_531"
    real increment_amount "2.5"
    text increment_unit "kg | percent"
    int rest_seconds "90"
    int exercise_rest_seconds "120"
  }
  workout_exercises {
    int id PK
    int workout_id FK
    int position
    text exercise "clave de catálogo"
    int sets
    int reps
    int reps_max "rango"
    real target_weight_kg
    int group_id "superserie"
    text note
  }
  sessions {
    int id PK
    int routine_id FK
    text logged_on "YYYY-MM-DD, único por rutina"
    int workout_id FK
    datetime started_at
    datetime finished_at
    int gym_crowd "1-5, opcional"
  }
  set_logs {
    int id PK
    int exercise_log_id FK
    int set_index
    int reps
    real weight_kg
    bool is_warmup
    real rpe
    datetime completed_at
  }
```

### Tablas

**Configuración**

| Tabla | Clave | Para qué |
| --- | --- | --- |
| `app_settings` | `id` (siempre 1) | Rutina actual, modo avanzado, barra y discos del gimnasio (`bar_kg`, `plates_kg` = `25,20,15,10,5,2.5,1.25`) |
| `body_weights` | `day` | Peso corporal diario. `source` = `manual` o `health`; el manual nunca se sobrescribe |
| `custom_exercises` | `storage_key` | Ejercicios creados por el usuario (grupo muscular, equipo, tipo) |

**Plan**

| Tabla | Para qué |
| --- | --- |
| `routines` | Rutina con su tipo, progresión (incremento, volumen, descarga, RPE) y descansos por defecto |
| `workouts` | Entrenamientos de una rutina; pueden sobrescribir los descansos |
| `workout_exercises` | Ejercicios de un entrenamiento: series × reps (o rango), peso objetivo, minutos y km/h para jogging, descanso, incremento y paso de volumen propios, grupo de superserie, nota fija. Un ejercicio no se repite en el mismo entrenamiento |
| `workout_set_targets` | Series planificadas una a una (calentamientos primero). Sin filas, se repite `sets × reps` al peso objetivo |
| `sprint_interval_targets` | Intervalos de sprint: velocidad y duración |
| `routine_weekdays` | Semana de una rutina static: cada día, descanso o entrenamiento |
| `training_slots` | Secuencia de un patrón o de la plantilla de 12 semanas |
| `exercise_starts` | Peso de salida de cada básico al crear desde plantilla |

**Calendario**

| Tabla | Para qué |
| --- | --- |
| `day_picks` | Entrenamiento elegido un día (rutina dynamic, swap o día movido). `is_rest` lo convierte en descanso; `moved_from` es el día del que vino el entreno («Del jueves»). Una fila igual a la plantilla se borra |
| `upcoming_workouts` | Orden puesto a mano de los próximos entrenos de una rutina dynamic (`position`, `workout_id`, `since`). Cada sesión registrada desde `since` quita su entreno de la cola; vacía, vuelve la rotación |
| `schedule_adjustments` | Respuestas a días saltados: `postpone`, `pull`, `skip_today`, `skip`, `offset` (desfase a mano, no cuenta como respuesta a entrenos perdidos) y el antiguo `shift`. `shift_days` es el hueco (negativo para adelantar) |
| `next_adjustments` | Cambio de peso/series/reps para las N próximas sesiones de un ejercicio en un entrenamiento, desde `after_day` |

**Registro**

| Tabla | Para qué |
| --- | --- |
| `sessions` | Una sesión por rutina y día. `started_at`/`finished_at` solo si se hizo en Entrenar (o hoy a mano: fin al pulsar *Terminar*, inicio = primera serie); `gym_crowd` si se respondió |
| `exercise_logs` | Ejercicio hecho en la sesión, con `target_reps` (las reps del plan, que separan progresiones) |
| `set_logs` | Cada serie: reps, peso, velocidad/duración para cardio, calentamiento, drop (`is_drop`: cuenta para volumen, no para progresión ni récords), por tiempo (`is_timed`: reps en segundos, récord = el más largo, sin volumen), RPE, hora del tick y el rango de reps al que apuntaba |
| `session_notes` | Nota de la sesión (`exercise = ''`) o de un ejercicio, por día |
| `day_plan_exercises` | Plan propio de un día cuando su estructura cambió (series o ejercicios añadidos o quitados, swaps, calentamientos sobre la marcha). Una fila por ejercicio en orden, con `origin` (el ejercicio del entreno al que sustituye, vacío si se añadió) y `sets` en JSON (`r`, `x` = reps máx., `w` = kg, `k: "w"` calentamiento o `"d"` drop, `p` = % del drop). Solo cuenta si `workout_id` es el entreno del día. Entrenar y el registro lo leen y escriben los dos |
| `equipment_items` | Equipos del usuario: nombre, tipo base (`barbell`, `cable`, `dumbbell`, `none`), notas e incremento propio en kg |
| `exercise_equipment` | Con qué equipos se puede hacer cada ejercicio (clave del ejercicio + equipo) |
| `day_history` | Cambios hechos al entreno de un día, para deshacer: cada fila guarda en `snapshot` (JSON) los registros de fuerza y el plan del día de antes del cambio. Máximo 100 por día |

### Ejercicios

Un ejercicio se guarda como texto (su clave) con `ExerciseConverter`. El catálogo fijo está en `lib/domain/exercise.dart` (~60 levantamientos de barra, mancuerna, polea y peso corporal, más jogging y sprinting). Los personalizados se cargan de `custom_exercises` antes de leer cualquier fila que los nombre (`GymRepository.loadCatalog`).

- Tipo: `strength`, `jogging`, `sprinting`.
- Equipo: `barbell`, `cable`, `dumbbell`, `none` (peso corporal).
- Grupo: chest, back, shoulders, biceps, triceps, legs, core, cardio.

### Migraciones

Cada cambio de esquema sube `schemaVersion` y añade un bloque `if (from < N)` en `onUpgrade`. Solo se añaden columnas o tablas; los datos antiguos se convierten ahí mismo. Hitos:

| Versión | Cambio |
| --- | --- |
| 7 | `target_minutes` pasa de minutos a segundos (×60) |
| 10 | Plan serie a serie, rangos de reps, calentamientos, descanso entre ejercicios |
| 11–14 | Modos de progresión, volumen lineal, días saltados, RPE y modo avanzado |
| 15–17 | Ajustes para las próximas, inicio de semana, swap a descanso |
| 18–19 | Horas de sesión y serie, notas |
| 20 | Descargas, barra y discos |
| 21–23 | Peso corporal y su origen |
| 22 | Superseries y circuitos |
| 24 | Rango de reps guardado en cada serie |
| 25 | Plan propio del día y su historial de cambios |
| 26 | Dropsets: `is_drop` en `set_logs` y `workout_set_targets`, más `drop_percent` (peso del drop como % de la serie madre) |
| 27 | Series por tiempo: `workout_exercises.timed` (null = lo que diga el catálogo, p. ej. la plancha) y `set_logs.is_timed` (reps = segundos; marca las planchas ya registradas) |
| 28 | Equipos: tablas `equipment_items` y `exercise_equipment`, `equipment_id` en `set_logs` (equipo de la serie) y en `workout_exercises` (equipo por defecto) |
| 29 | Ajustar días: `day_picks.moved_from` y tabla `upcoming_workouts` |
| 30 | `sessions.gym_crowd`: cómo de lleno estaba el gimnasio (1 vacío … 5 a tope), preguntado al acabar |

Varias ramas en paralelo suelen chocar en el número de versión: al rebasar, renumerar.

## Copia de seguridad (`kilo-backup`)

Volcado completo de **todas** las tablas Drift más las preferencias. Código en `lib/backup/`.

```json
{
  "format": "kilo-backup",
  "schemaVersion": 24,
  "exportedAt": "2026-12-14T20:00:00.000",
  "preferences": { "theme": "dark", "language": "es", "weightUnit": "kg", "...": "..." },
  "tables": {
    "routines": [ { "id": 1, "name": "5x5", "...": "..." } ],
    "set_logs": [ "..." ]
  }
}
```

- **Restaurar** reemplaza todo en una transacción, con las claves foráneas diferidas. Se copian solo las columnas que existen en las dos versiones, así una copia antigua entra en una app nueva. Los cambios de valor entre versiones van en `_upgrade` (`lib/backup/backup.dart`).
- Una copia de un esquema **más nuevo** se rechaza (`BackupProblem.tooNew`).
- Antes de restaurar se guarda `kilo-before-restore-<fecha>.json`.
- El estado de copias (`backup` en `preferences.json`) nunca viaja dentro de una copia.

## Exportar una rutina (`gym-template`)

Desde la rutina, *Export* copia un JSON al portapapeles; *Import* lo crea en otro teléfono desde un archivo `.json` o pegando el texto. Formato en `lib/domain/template_file.dart` (`encodeTemplate` / `decodeTemplate`):

```json
{
  "format": "gym-template",
  "version": 1,
  "name": "Torso / pierna",
  "kind": "static",
  "increments": true,
  "progressionMode": "linear_weight",
  "customExercises": [ { "key": "...", "name": "...", "muscleGroup": "chest", "equipment": "dumbbell", "kind": "strength" } ],
  "weekdays": [ { "weekday": 1, "workout": "Torso A" } ],
  "pattern": [ { "position": 1, "workout": "Push" } ],
  "workouts": [
    { "name": "Torso A", "exercises": [
      { "exercise": "bench_press", "sets": 4, "reps": 6, "repsMax": 8, "targetWeightKg": 60,
        "note": "...", "group": 1, "customSets": [ { "reps": 6, "weightKg": 60, "warmup": false } ] }
    ] }
  ],
  "history": { "sessions": [ "..." ] }
}
```

`history` es opcional («con historial»): sesiones y series, días saltados o pospuestos, swaps y ajustes para las próximas. Los programas prediseñados (5/3/1, PPL, full body, torso/pierna) se generan como `TemplateFile` en `lib/domain/program_templates.dart` y entran por el mismo `importTemplate`.

## preferences.json

```json
{
  "theme": "system | light | dark",
  "language": "system | english | spanish",
  "weightUnit": "kg | lb",
  "restSound": true,
  "restVibration": true,
  "restWarnings": [5],
  "backup": { "lastAt": "...", "weekly": true, "folderUri": "content://...", "lastSessionId": 120 },
  "health": { "sendWorkouts": true, "readWeight": true, "sentUpTo": "...", "weightReadAt": "..." },
  "updates": { "dismissed": 29874512 }
}
```

`updates.dismissed` es el `versionCode` de la actualización a la que se dijo «Ahora no»: Inicio no vuelve a avisar hasta la siguiente.

Las preferencias nuevas del usuario van aquí (`lib/app_preferences.dart`), no en la base de datos.
