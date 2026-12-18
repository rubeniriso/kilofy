# Kilofy

App local de entrenamiento de fuerza para Android, en Flutter. Sin cuenta, sin servidor y sin suscripción: los datos se quedan en el teléfono, en SQLite. Interfaz en inglés y español, tema claro y oscuro.

```bash
make android-keystore     # una vez: clave de firma fuera del repo
make mobile-flutter       # lanza la app (sin móvil, ventana de Linux)
make mobile-flutter-apk   # APK de release: build/app/outputs/flutter-apk/app-release.apk
```

## Documentación

| Documento | Qué cuenta |
| --- | --- |
| [docs/PRODUCTO.md](docs/PRODUCTO.md) | Qué hace la app: rutinas, Entrenar, progresión, calendario, estadísticas, copias |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Cómo está hecha: capas, rutas, estado, dominio, progresión, Entrenar, pruebas |
| [docs/DATOS.md](docs/DATOS.md) | Esquema SQLite, migraciones, formato de copias y de rutinas exportadas, preferencias |
| [docs/INFRA.md](docs/INFRA.md) | Android (firma, versiones, permisos), notificaciones, Health Connect, widgets, copias, entorno de desarrollo |
| [ROADMAP.md](ROADMAP.md) | Qué está hecho y qué viene, con sus issues |
| [AGENTS.md](AGENTS.md) | Para agentes (Claude Code, Cursor): comandos, convenciones y trampas |

## Requisitos

Flutter stable en `$HOME/sdks/flutter`, Android SDK en `$HOME/Android/Sdk` y JDK 21 en `$HOME/sdks/jdk-21` (o el que detecte Flutter). El Makefile los pone en el `PATH`. Para un móvil o emulador: `make mobile-flutter ARGS="-d <id>"`.

Cada APK lleva un `versionCode` nuevo (minutos desde 1970) y se instala encima de la anterior si está firmada con la misma clave. Guarda `~/.android/gym-app/`: si la pierdes, hay que desinstalar. Detalle en [docs/INFRA.md](docs/INFRA.md#firma-y-versiones).
