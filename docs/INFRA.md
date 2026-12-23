# Infraestructura de Kilofy

Kilofy no tiene servidor. Su «infraestructura» es el teléfono, la cadena de compilación de Android, los servicios del sistema que usa (notificaciones, Health Connect, widgets, almacenamiento) y el entorno donde se desarrolla. Regla de fondo, igual que en kangym: **KISS**. Una pieza nueva tiene que pagar su complejidad, y nada sale del teléfono sin que el usuario lo pida.

## 1. Repo y ramas

| Repo | Qué lleva | Se distribuye |
| --- | --- | --- |
| `rubeniriso/small-gym-app` | App Flutter completa: Dart, proyecto Android, docs | APK instalada a mano |

- `main` es lo que se compila e instala. Cada cambio va en una rama y una PR contra `main`, con texto en español.
- No hay CI ni GitHub Actions. La puerta es `flutter test` (y `flutter analyze`) antes de fusionar.
- El roadmap vive en GitHub Issues (épicas + sub-issues, etiquetas `área: …`). Ver [ROADMAP.md](../ROADMAP.md).

## 2. Dónde viven los datos

```mermaid
flowchart LR
  App[Kilofy] --> DB[(gym.sqlite)]
  App --> P[(preferences.json)]
  App -- copia manual --> SAF[Guardar como / compartir]
  App -- copia semanal --> Folder[Carpeta elegida SAF<br/>últimas 5]
  App -- export rutina --> Clip[Portapapeles JSON]
  App -- opcional --> HC[Health Connect]
  App --> Widgets[Widgets de inicio]
```

- Todo en el directorio de documentos privado de la app: `gym.sqlite` y `preferences.json` (detalle en [DATOS.md](DATOS.md)).
- Desinstalar la app **borra todo**. Por eso existen las copias.

## 3. Copias de seguridad

`lib/backup/`, pantalla `/backup` (Más › Copia de seguridad).

| Tipo | Cómo | Dónde |
| --- | --- | --- |
| Manual | *Guardar como* (diálogo del sistema) o *Compartir* (share sheet) | Donde elija el usuario: Drive, Descargas, Telegram… |
| Semanal | Se elige una carpeta una vez (Storage Access Framework). Al abrir o volver a la app, si la última copia tiene 7 días **y** hay sesiones nuevas, guarda `kilo-YYYY-MM-DD….json` | Esa carpeta; se conservan las 5 más recientes |
| Antes de restaurar | Automática | Documentos de la app, `kilo-before-restore-*.json`, las 3 últimas |

- Si la carpeta deja de ser accesible (permiso revocado, tarjeta quitada) se marca `folderLost` y la app pide elegirla de nuevo.
- La copia es un volcado genérico de todas las tablas: una tabla nueva entra sola, sin tocar el código de copias.
- Restaurar acepta copias de esquemas anteriores y rechaza las de uno más nuevo.
- Plugins: `file_picker`, `share_plus`, `saf_util`, `saf_stream`.

## 4. Android

### Proyecto

| Ajuste | Valor |
| --- | --- |
| `applicationId` / namespace | `com.kilofy.app` (fijo para siempre una vez subido a Google Play) |
| Nombre visible | Kilofy (`android:label`) |
| minSdk | 26 (lo exige Health Connect) |
| compileSdk | 37 (lo exigen `flutter_local_notifications` y androidx.core 1.19) |
| targetSdk | el de Flutter |
| Java / Kotlin | target 17, desugaring de `java.time` activado |
| AGP / Gradle / Kotlin | 9.3.1 / 9.5.1 / 2.4.21 |
| Actividad | `MainActivity` es `FlutterFragmentActivity` (lo pide `package:health`) |

### Permisos

| Permiso | Para qué |
| --- | --- |
| `POST_NOTIFICATIONS` | Notificación de Entrenar y avisos de descanso |
| `VIBRATE` | Vibración de los avisos |
| `SCHEDULE_EXACT_ALARM` | Que el aviso de 5 s y el final suenen a su hora con la pantalla bloqueada. Google Play solo permite `USE_EXACT_ALARM` a apps de alarma o calendario; en Android 14+ el usuario lo concede en «Alarmas y recordatorios» y, si no, los avisos van sin hora exacta |
| `health.WRITE_EXERCISE` | Mandar entrenos a Health Connect (solo si se activa) |
| `health.READ_WEIGHT` | Leer el peso de la báscula (solo si se activa) |

La APK de release no pide `INTERNET`: la app no habla con ningún servidor. Solo los manifest de debug y profile lo añaden, para el depurador de Flutter.

### Firma y versiones

```bash
make android-keystore     # una vez
make mobile-flutter-apk   # cada versión
```

- `make android-keystore` crea `~/.android/gym-app/release.jks` y `key.properties` (RSA 2048, alias `gym`, contraseña aleatoria), **fuera del repo**. Busca `keytool` en el JDK 21, `JAVA_HOME`, el PATH, el JDK de Flutter y el de Android Studio.
- Gradle busca `android/key.properties` (ignorado por git) y luego `~/.android/gym-app/key.properties`. Sin ninguno firma con la clave de debug de la máquina y avisa.
- El `versionCode` es **minutos desde 1970** (`--build-number`), así cada APK se instala encima de la anterior. El `versionName` sale de `pubspec.yaml`.
- Android solo actualiza si la clave es la misma. Perder `~/.android/gym-app` obliga a desinstalar (y perder datos sin copia). Hay que guardar esa carpeta.

Salida: `build/app/outputs/flutter-apk/app-release.apk`.

### Aviso de versión nueva

`lib/updates/`, con `in_app_update` (Play In-App Updates, modo *immediate*). Pregunta a la app de Google Play al abrir y al volver a Kilofy, como mucho cada 6 horas; Kilofy sigue sin necesitar `INTERNET`. Solo funciona en copias instaladas desde Play: en una APK instalada a mano Play responde con un error y no sale nada. El `versionCode` en minutos vale tal cual para decidir qué versión es más nueva.

Para probarlo: instalar una versión desde la prueba interna de Play, subir otra y abrir la app.

### Distribución

Sin tienda. La APK se pasa al teléfono y se instala a mano (orígenes desconocidos). Antes del primer cambio de clave, exportar con historial o hacer copia.

## 5. Servicios del sistema

### Notificaciones de descanso

`lib/rest_alerts/`, `flutter_local_notifications` + `timezone`.

| Id | Qué es |
| --- | --- |
| 4099 | Notificación fija durante Entrenar: serie en curso o cuenta atrás, estilo multimedia con logo y botones −/+/saltar |
| 4100 | Sonido de fin de descanso |
| 4101 + s | Aviso s segundos antes del fin (por defecto 5) |

Los botones llegan por un isolate en segundo plano y vuelven al controlador de Entrenar por `RestAlertsBinder`. Sonidos: `res/raw/rest_warning.wav` y `rest_end.wav`. Iconos: `ic_stat_kilo` (pequeño) y `drawable-nodpi/notification_logo`. Los drawables que solo se nombran desde Dart deben listarse en `res/raw/keep.xml` o R8 los quita.

### Health Connect

`lib/integrations/health_*.dart`, `package:health`.

- **Escribir entrenos**: cada sesión terminada en Entrenar se manda como ejercicio. Al activarlo se apunta la hora (`sentUpTo`), así no se manda el historial viejo. Reenviar la misma sesión la reemplaza.
- **Leer peso**: importa el peso de la báscula a `body_weights` con `source = health`. Un día apuntado a mano gana.
- Disponibilidad: Android 14+ lo trae; en 9–13 hace falta la app de Health Connect (se abre su ficha de Play Store). El manifest declara la *rationale* de permisos y el alias `ViewPermissionUsageActivity` (Android 14+).

### Widgets de la pantalla de inicio

`lib/integrations/home_widget_*.dart` + `android/app/src/main/kotlin/com/example/gym_app/KiloWidgets.kt`, con `home_widget`.

| Widget | Muestra |
| --- | --- |
| Hoy (`TodayWidgetProvider`) | Entreno del día con pesos y botón *Entrenar* (`kilo://train`) |
| Semana (`WeekWidgetProvider`) | Entrenos de la semana y racha |

La app escribe los valores de **hoy y de mañana** en SharedPreferences. El widget elige por fecha, así cambia a medianoche sin abrir la app.

## 6. Desarrollo

### En local (Linux del usuario)

| Herramienta | Ruta que usa el Makefile |
| --- | --- |
| Flutter stable | `$HOME/sdks/flutter/bin` |
| Android SDK | `$HOME/Android/Sdk` |
| JDK | `$HOME/sdks/jdk-21` si existe; si no `JAVA_HOME` o el JDK que detecte Flutter |

```bash
make mobile-flutter                  # pub get + run; sin móvil abre la ventana de Linux
make mobile-flutter ARGS="-d <id>"   # móvil o emulador
make mobile-flutter-apk              # APK de release firmada
```

### En sesiones en la nube (Claude Code)

- No hay Flutter: `git clone --depth 1 -b stable https://github.com/flutter/flutter.git ~/sdks/flutter` (~1 min) y luego `flutter test`, `flutter analyze`.
- No hay Android SDK (dl.google.com está bloqueado): no se puede compilar la APK ni verificar cambios de Gradle o del manifest. Eso se prueba en local con `make mobile-flutter-apk`.
- `flutter pub get` reescribe `pubspec.lock` y `dart format` toca archivos ajenos con versiones nuevas: revertirlos antes de commitear.

### Generación de código

Tras cambiar tablas: `dart run build_runner build --delete-conflicting-outputs`. Se commitea `database.g.dart`.

## 7. Qué no hace falta (todavía)

- Servidor, cuentas, base de datos remota, sincronización en la nube.
- CI: con un solo desarrollador y `flutter test` en cada PR basta. Si se añade, un workflow de GitHub Actions con `flutter analyze` + `flutter test` y, más adelante, la APK como artefacto.
- Tiendas: requieren `applicationId` propio, política de privacidad y la revisión de Health Connect.

## 8. Modo coach (previsto)

Épica #195, sin implementar. Un entrenador y sus clientes comparten rutinas y registros **sin servidor**:

- Identidad por dispositivo: claves Ed25519 + X25519 en el Keystore, nunca en copias.
- Emparejamiento en persona con QR mutuo y código de seguridad.
- Sobres firmados y cifrados con número de secuencia (anti-replay) y validación estricta de todo lo que llega.
- Transporte, en orden: Wi-Fi local (mDNS) › P2P por Internet (DHT pública + UDP hole punching, si los dos tienen la app abierta) › archivo `.kilo` cifrado por la share sheet. Un buzón ciego en la nube solo si el P2P no alcanza.
- Los datos del cliente van en tablas `peer_*` aparte. El cliente decide los permisos; el coach solo propone.
