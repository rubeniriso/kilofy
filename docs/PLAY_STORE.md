# Publicar Kilofy en Google Play

Id de paquete: **`com.kilofy.app`**. Una vez subido a Play no se puede cambiar nunca.

> Cambiar el id hace que Android trate Kilofy como una app nueva: no se instala encima de la antigua `com.example.gym_app` y no hereda sus datos. Antes de instalar la de Play, haz una copia en la app antigua (Copia de seguridad → Guardar) y restáurala en Kilofy.

## 1. Generar el bundle (en tu ordenador)

```bash
make android-keystore   # solo si aún no tienes ~/.android/gym-app/key.properties
make mobile-flutter-aab
```

Sale `build/app/outputs/bundle/release/app-release.aab`. El número de compilación son los minutos desde 1970, así que cada bundle sube por encima del anterior. La versión visible sale de `pubspec.yaml` (`1.0.0`).

**La clave de `~/.android/gym-app/` es tu clave de subida.** Con Play App Signing, Google guarda la clave de firma final y tú solo firmas las subidas con esta. Haz copia de esa carpeta: si se pierde, se puede pedir a Google un cambio de clave de subida, pero es un trámite.

## 2. Play Console

1. Cuenta de desarrollador en <https://play.google.com/console> (pago único de 25 USD; las cuentas personales nuevas deben pasar una **prueba cerrada con al menos 12 testers durante 14 días** antes de poder pedir producción).
2. **Crear app**: nombre Kilofy, idioma por defecto Español (España), App, Gratis.
3. **Probar y publicar → Pruebas → Prueba interna**: crea una versión, acepta Play App Signing y sube el `.aab`. Esta prueba no pasa revisión larga y sirve para instalar desde Play en tu móvil.
4. Después, **Prueba cerrada** con los 12 testers y, pasados 14 días, **Producción**.

## 3. Contenido de la app (Política → Contenido de la app)

| Sección | Respuesta |
| --- | --- |
| Política de privacidad | URL pública de [PRIVACY.md](PRIVACY.md) (ver abajo) |
| Anuncios | No contiene anuncios |
| Acceso a la app | Todo accesible sin credenciales |
| Clasificación de contenido | Cuestionario IARC, categoría «Utilidad/Productividad/Otros»: todo «No» → PEGI 3 |
| Público objetivo | 18+ (o 13+); no dirigida a niños |
| Seguridad de los datos | Ver tabla de abajo |
| Permisos de Health Connect | Declarar `WRITE_EXERCISE` y `READ_WEIGHT` con el texto de abajo |
| App de salud | Marcar «Fitness / entrenamiento» |
| Gobierno, finanzas, noticias, COVID | No |

### Seguridad de los datos

- ¿Recoge o comparte datos? **No.** Google cuenta como «recogido» solo lo que sale del dispositivo hacia ti o terceros. Kilofy no envía nada a ningún servidor; Health Connect y las copias son locales o los elige el usuario.
- El aviso de versión nueva usa la librería In-App Updates de Google Play. Según [su documentación](https://developer.android.com/guide/playcore/in-app-updates), recoge metadatos del dispositivo, la versión de la app y los módulos instalados para saber si hay actualización; van cifrados y no se ceden a terceros. Google deja en tus manos cómo reflejarlo en el formulario: repásalo antes de enviar esta respuesta.
- Cifrado en tránsito: no aplica. Borrado: desinstalar la app.

### Declaración de Health Connect

- **WRITE_EXERCISE**: «Kilofy escribe en Health Connect cada entreno de fuerza terminado (hora de inicio, fin y título) para que el usuario lo vea en sus otras apps de salud. Solo si el usuario lo activa en Ajustes → Widget y Health Connect.»
- **READ_WEIGHT**: «Kilofy lee el peso corporal para calcular el volumen de los ejercicios con peso corporal y mostrarlo en la app. Solo si el usuario lo activa. El dato no sale del dispositivo.»
- Puede que Google pida un vídeo corto enseñando dónde se activa cada permiso.

### Alarmas exactas

Kilofy pide `SCHEDULE_EXACT_ALARM` (no `USE_EXACT_ALARM`, que Play reserva a apps de alarma y calendario). En Android 14+ el usuario lo concede en Ajustes → Apps → Kilofy → Alarmas y recordatorios; sin él, los avisos de descanso van sin hora exacta.

## 4. Ficha de Play Store

**Nombre:** Kilofy

**Descripción breve (≤80):**
- ES: `Registra tus entrenos de fuerza y sube de peso con progresión automática.`
- EN: `Log strength workouts and add weight with automatic progression.`

**Descripción completa (ES):**

```
Kilofy es tu cuaderno de gimnasio: planifica rutinas, registra cada serie y deja que la app te diga cuánto peso toca hoy.

• Progresión automática: lineal, por RPE o 5/3/1, con descargas cuando te atascas.
• Modo Entrenar: series, descansos con aviso, y la carga de discos de tu barra.
• Rutinas semanales o por patrón, plantillas y días que puedes mover, saltar o cambiar.
• Historial, volumen semanal y objetivo vs. real de cada sesión.
• Widgets de Hoy y Semana para la pantalla de inicio.
• Health Connect opcional: envía tus entrenos y lee tu peso.
• Copias de seguridad en la carpeta que elijas.

Sin cuenta, sin anuncios y sin suscripción. Tus datos se quedan en tu móvil.
```

**Full description (EN):**

```
Kilofy is your gym notebook: plan routines, log every set and let the app tell you what weight to lift today.

• Automatic progression: linear, RPE-based or 5/3/1, with deloads when you stall.
• Train mode: sets, rest timer alerts and the plates to load on your bar.
• Weekly or pattern routines, templates, and days you can move, skip or swap.
• History, weekly volume and target vs. actual for every session.
• Today and Week home screen widgets.
• Optional Health Connect: send your workouts and read your body weight.
• Backups to a folder you choose.

No account, no ads, no subscription. Your data stays on your phone.
```

**Gráficos** (en `docs/play-store/`):

| Recurso | Archivo | Medida |
| --- | --- | --- |
| Icono | `icon-512.png` | 512×512 |
| Gráfico de funciones | `feature-graphic.png` | 1024×500 |
| Capturas de móvil | hacerlas en el móvil (mín. 2, recomendadas 4–8) | 1080×1920 o similar |

Categoría: **Salud y bienestar**. Etiquetas: entrenamiento, gimnasio, fuerza.

## 5. Política de privacidad pública

Play exige una URL pública. El repo es privado, así que [PRIVACY.md](PRIVACY.md) hay que publicarla aparte: una página compartida públicamente, GitHub Pages de un repo público, o Google Sites. Pega esa URL en la Console y en la ficha.
