# Producto — Kilofy

App local de entrenamiento para Android. La interfaz está en inglés o en español. Los datos se quedan en el teléfono. No hay cuenta ni suscripción: es una alternativa a las apps de gimnasio de pago.

El logo está en `assets/branding/`: una barra con discos que crecen como un gráfico de progreso, y el último disco, en ámbar, es la siguiente subida de 2,5 kg.

Cómo está hecho: [ARCHITECTURE.md](../ARCHITECTURE.md).

## Navegación

Una barra abajo con cuatro pestañas: **Hoy** (Inicio), **Plan** (la rutina actual; *Cambiar rutina* abre la lista), **Progreso** y **Más**. Las pantallas que se abren desde ellas, y Entrenar y Registrar, no la llevan: tienen volver. Atrás desde una pestaña va primero a Hoy.

En **Más**:

| Entrada | Qué hace |
| --- | --- |
| Actualizar Kilofy | Solo sale si Google Play tiene una versión nueva |
| Ejercicios | Catálogo e historial |
| Tema | System, light o dark |
| Idioma | System, English o Español. System usa español si el teléfono está en español; si no, inglés |
| Avisos de descanso | Sonido, vibración, avisos antes del final y preparación |
| Modo avanzado | Enseña RPE y la progresión por RPE |
| Pesos y progresión | Unidad (kg/lb), barra y discos de tu gimnasio, cuánto sube cada ejercicio (el valor por defecto y los que has cambiado) y descargas |
| Mis equipos | Crear, editar y borrar equipos propios (p. ej. polea de dentro y de fuera), con tipo, notas e incremento propio |
| Widget y Health Connect | Mandar entrenos a Health Connect, leer el peso de la báscula, widgets |
| Copia de seguridad | Guardar, compartir, restaurar y copia semanal en una carpeta |

## Inicio

Sin ninguna rutina, Inicio explica qué es una, enseña un ejemplo y los tres pasos para crearla, y ofrece **Crear rutina**, **Importar rutina** y **Restaurar copia**. Con rutinas pero ninguna actual, pide elegir una. La primera vez que hay un entreno que enseñar salen tres consejos sobre Entrenar, la semana y la barra de abajo; se ven una sola vez (`homeTips` en `preferences.json`).

Si Google Play tiene una versión más nueva, arriba sale un aviso con **Actualizar** (Play la descarga, la instala y reinicia la app) y **Ahora no**, que lo quita hasta la versión siguiente. No sale con un entreno en marcha.

Qué toca hoy en la rutina **actual**, a primera vista (épica #236):

- El título es lo que hay hoy: «Hoy toca Pierna A», «Pierna A en curso», «Pierna A, hecho» u «Hoy descansas».
- La semana enseña qué entreno tiene cada día, los hechos con un tic y «N de M entrenos esta semana». Tocar un día lo abre debajo. Mantener pulsado un entreno y arrastrarlo lo mueve a un descanso de esa semana, o lo intercambia con otro entreno; solo cambian esas fechas, con deshacer.
- Una sola tarjeta con lo de hoy:
  - Antes de entrenar: duración estimada (45 s por serie más descansos), cuántos suben de peso, los ejercicios en una línea (con más de 6 se pliegan), **Registrar a mano** y **Hoy no puedo entrenar**. Tocar un ejercicio enseña su detalle y **Anterior** (sus series de la última vez).
  - Con un entreno en marcha: qué toca ahora, «N de M series», el descanso que queda, cómo va cada ejercicio y **Reanudar**.
  - Ya registrado: las cifras (volumen frente a la vez anterior) y **Objetivo vs. real**, una fila por serie con su diferencia. En rutinas de progresión manual, si todas las series cumplen, **Aplicar** sube el peso solo en la próxima sesión de ese entreno (se deshace tocando otra vez).
  - Día de descanso: el próximo entreno con sus ejercicios, y hacerlo hoy.
- **Entrenar** queda fijo sobre la barra de abajo mientras falte el entreno de hoy.
- Debajo de la tarjeta, el próximo entreno y **Última sesión** con reps hechas/objetivo, volumen y series en objetivo. En descanso, también **Esta semana** (volumen por día y % de reps hechas).

Una serie está en objetivo si llega al mínimo del rango y al peso previsto. Calentamientos, drops, series por tiempo y cardio no cuentan.

**Hoy no puedo entrenar** ofrece, en rutinas de patrón o plantilla:

- Posponer N días: hoy y los siguientes pasan a descanso y el resto del plan se corre.
- Saltar hoy, con deshacer.
- Saltar al siguiente: adelanta el próximo entreno a hoy.

En rutinas semanales solo cambian fechas concretas, nunca la plantilla, y todo tiene deshacer:

- Mover a otro día libre (también de la semana que viene): hoy queda de descanso.
- Empujar hasta el próximo descanso: hoy y los siguientes se corren un día.
- Saltar hoy.
- «Hacer hoy el del jueves»: trae otro día a hoy y ese día queda de descanso. En descanso, «Elegir otro día» deja escoger cuál.

Los días registrados no se mueven. En Plan, **Esta semana** muestra los 7 días con fecha: se arrastran para cambiarlos solo esa semana, con flechas para cambiar de semana, etiquetas «Del jueves» / «Pasó al miércoles» y **Restablecer semana**. Hoy lleva *Entrenar* y las opciones de «Hoy no puedo entrenar». En **Mes** se mantiene pulsado un día con entreno y se arrastra: sobre un descanso lo mueve, sobre otro entreno los intercambia. Solo cambian esas fechas, con deshacer.

Los días pasados sin registrar también se mueven (arrastrando en el calendario de Plan o en el de actividad, o con «Mover este día» al abrirlos): a otro día libre de la semana anterior hasta dos semanas después de hoy, o se dejan de descanso. Solo cambian esas dos fechas, el resto de la rutina no se corre. Un entreno ya registrado se arrastra a otro día hasta hoy sin registro, para cuando se hizo otro día: se lleva sus series y notas, y el entreno que había en ese día pasa al suyo (o queda de descanso). El calendario de actividad muestra también los entrenos planeados de las rutinas semanales. Un día pasado se puede abrir en Entrenar: las series quedan apuntadas en ese día.

**Desfase del calendario** (en ⋮ de Plan, rutinas semanales y de patrón): mueve todo el plan desde el día que elijas, N días más tarde (esos días quedan de descanso) o antes. Los días movidos o cambiados a mano se corren con el plan, también en la semana en curso; los registrados no. La hoja lista todos los desfases, también los de posponer y adelantar, y cada uno se quita con la X. Quitar uno de posponer o adelantar no vuelve a preguntar por los entrenos que se perdieron.

En rutinas dynamic no hay días fijos: Plan muestra **Próximos entrenos** (reordenables arrastrando, saltar el siguiente, volver a la rotación) e Inicio ofrece «Saltar X» y «Hoy descanso» (el entreno queda para el próximo día).

Si se han saltado entrenos sin decir nada, la app pregunta: **Hacerlo hoy** (corre el calendario y el primer día perdido pasa a hoy) o **Saltarlo** y seguir igual. También se puede registrar ese día, y en **Más opciones** correr más días o moverlo a un día libre. En los dos casos la progresión parte de la última sesión hecha, no de la que «tocaría».

## Rutinas

Varias rutinas, una actual. La primera que se crea o importa queda como actual. Al crear una se elige:

- **Desde cero**: static (sigue la semana), dynamic (cada día eliges el entrenamiento) o patrón (secuencia numerada que se repite desde una fecha, p. ej. Push, Pull, Legs, Rest, Rest). Una static se puede pasar a dynamic; no al revés.
  Mientras no se pueda seguir, la rutina y el Inicio enseñan una guía de tres pasos (crear un entreno, añadir ejercicios, repartirlos en la semana) con un botón para el siguiente; el editor de entrenos sugiere ejercicios que suelen ir con los que ya hay (`lib/domain/exercise_suggestions.dart`).
- **Programa**: 5/3/1, Push/Pull/Legs de 3 o 6 días, full body 3 días o torso/pierna 4 días. Son tres pasos: días por semana y plantilla que encaje, pesos con − y + (de tus récords, o la barra vacía con **No sé mis pesos**) y repaso de la semana, donde se arrastran los entrenos a otro día y se pone nombre.
- **Plantilla de 12 semanas** al estilo 5×5 (ver abajo).
- **Importar** un JSON que otra persona te haya pasado, eligiendo el archivo `.json` o pegando el texto. *Export* copia ese JSON, con o sin historial.

Plan enseña la rutina actual; las demás se abren igual desde *Cambiar rutina*. Cada una tiene tres vistas:

**Esta semana.** Los 7 días con fecha: lo hecho, lo previsto con su duración y los descansos, con + para poner un entreno. Tocar un día abre sus objetivos y deja registrarlo (también días pasados) o cambiarlo por otro entrenamiento o descanso.

**Mes.** El calendario: relleno lo hecho, con borde lo previsto. Tocar un día lo enseña debajo, con *Ver entreno* y *Mover este día*. Un día ya registrado no cambia aunque se mueva el plan.

En una dynamic, en vez de esas dos está **Próximos**: la lista de entrenamientos y el orden en que tocan.

**Rutina.** La semana tipo (o el patrón), que se reordena arrastrando: las etiquetas se quedan y el contenido se mueve. Debajo, los ajustes: progresión, incrementos, descansos y día en que empieza la semana. Tocar un día abre el editor de su entrenamiento.

Cambiar el tipo, desfasar el calendario y compartir la rutina están en ⋮.

- Fuerza: series, repeticiones (fijas o rango, p. ej. 8–12) y peso. El peso es de ese entrenamiento, no del ejercicio en general. Cada serie se puede editar una a una, y los calentamientos van aparte, con otro color.
- Peso corporal: solo reps, con lastre (+) o asistencia (−). La plancha va en segundos.
- Jogging: minutos y km/h. Sprint: cada intervalo con su velocidad y duración.
- Descanso entre series y entre ejercicios, de la rutina o propio del entrenamiento o del ejercicio.
- Superseries y circuitos: agrupar con el anterior desde el menú ⋮ del ejercicio. En Entrenar, el icono de enlace del resumen une el ejercicio actual o uno pendiente con el siguiente solo para hoy: las series que quedan se alternan por rondas y las hechas no se mueven (Deshacer lo revierte).
- Nota fija por ejercicio («Rack en el agujero 12»).

**Progreso** (la pestaña, o ⋮ de una rutina que no es la actual). Cuatro vistas:

- *Ejercicios*: cada uno con cuánto ha subido y desde cuándo, su línea y el último peso (si el mismo ejercicio tiene objetivos de reps distintos, cada uno tiene su fila). Arriba, los ejercicios con récord esta semana, que llevan a todos los récords. Tocar un ejercicio abre su página: más peso, 1RM estimado, gráfica, mejor por repeticiones y todas las sesiones, con filtros de rutina, reps y equipo.
- *Volumen*: series por grupo muscular y toneladas, por semanas.
- *Calendario*: días registrados y previstos.
- *Peso*: el corporal. Se apunta arriba; debajo, el último, el cambio en 30 días, la gráfica y los registros (se borran en ⋮, con deshacer).

En la cabecera de la rutina se elige el **modo de progresión**:

| Modo | Qué hace |
| --- | --- |
| Manual | Repite lo último. Tú cambias los pesos |
| Peso lineal | Si la sesión anterior sumó más de 24 reps, sube el incremento (2,5 kg por defecto). Tras 3 sesiones fallidas al mismo peso, descarga un 10 %; el resumen lo avisa y permite mantener |
| Volumen lineal | Suma reps o series. Con rango, al pasar el tope sube peso y vuelve abajo |
| RPE (avanzado) | Sube o baja peso o reps según lo duro que fue, redondeado a 2,5 kg |
| 5/3/1 | Ciclos de 4 semanas sobre el training max |

Siempre se puede sobrescribir cualquier peso o serie al registrar. Y tras registrar, **ajustar las próximas** N sesiones de un ejercicio (más peso, series o reps) sin tocar la rutina.

## Entrenar

Recorre el entreno serie a serie, también con la app en segundo plano.

1. Abre con el resumen del entreno y lo que suele durar. *Start* empieza.
2. En cada serie, arriba: «la última vez», el peso en grande (tocar para corregirlo), los discos por lado y las notas si las hay. Abajo, cerca del pulgar: las reps hechas, *Calentar*, *Cambiar* (swap filtrado por grupo muscular), *Equipo*, *Nota* y el botón principal.
3. *Serie hecha* guarda la serie tal como está en pantalla y abre el descanso con −10, +10, +30 y Dropset (−30, −5 y +5, en ⋮). Ahí se corrige la serie guardada, o se le quita la marca. Al terminar pasa sola a la siguiente; 💤+ da 30 s más si te has pasado. El autopilot (en ⋮) solo encadena las series por tiempo.
4. Se puede ir atrás y adelante por las series deslizando o tocando la barra de progreso, y reordenar los ejercicios pendientes desde el resumen.
5. El selector de reps se desliza (izquierda/derecha o arriba/abajo) con una vibración por paso; − / + siguen ahí.
6. Editar sobre la marcha (menú ⋮): añadir series (efectivas o de calentamiento), quitar la serie en pantalla (o deslizarla en el resumen), añadir un ejercicio (después del actual o al final) y ver los cambios de hoy. El swap y el ejercicio añadido preguntan «Guardar en la rutina de ahora en adelante». Deshacer (↶) quita el último cambio; en el historial, tocar un cambio deshace hasta ahí.
7. Dropsets: en el editor de rutinas, «Añadir drop» pone un drop tras la última serie (80 % por defecto; en la hoja de la serie se cambia el peso, el % de la serie anterior o las reps). En Entrenar los drops van seguidos de su serie sin descanso, con la marca «D», y también se añaden sobre la marcha («Añadir serie › Dropset», o el botón «Dropset» junto al descanso, que corta el descanso y pasa directo al drop). Cuentan para el volumen, no para la progresión ni los récords.
8. Series por tiempo: cualquier ejercicio de fuerza puede ir por «Reps | Tiempo» (selector en el editor de rutinas, también al añadirlo). En Entrenar, *Empezar* abre una cuenta atrás grande por reloj de pared con pausa y «terminar ya» (guarda el tiempo real); al acabar vibra y suena según los avisos, y la notificación cuenta el final (−/+ cambian la duración, *Terminar* la corta). Con el autopilot las series por tiempo del mismo ejercicio se encadenan: preparación (3 s por defecto, en los avisos), serie, descanso y la siguiente, hasta una serie por reps o el final del ejercicio. ⏸ pausa todo el ciclo, también el descanso. El récord de una serie por tiempo es el tiempo más largo; no suma volumen y la progresión lineal añade 5 s.
9. Convertir en calentamiento una serie ya hecha pregunta si mantener las series efectivas (añade una al final) o quedarse con una menos.
10. Entrenar tiene su propia cabecera: volver, entreno, hora de fin, deshacer, lista de series y ⋮ (que incluye *Terminar entrenamiento*). Una barra bajo la cabecera del resto de pantallas, con una pesa o un reloj, enseña la serie o el descanso en curso. La notificación hace lo mismo, con botones, y suena 5 s antes y al terminar el descanso.
11. Predicción: bajo el nombre del entreno, «Acabas ~19:02 · quedan 25 min». Sale del tiempo por serie de los últimos 6 entrenos iguales terminados (mediana; si no hay, de cualquier entreno) y se mezcla con el ritmo de hoy, que pesa más cuanto más avanzado vas. Sin historial aparece tras dos series. En Inicio, la tarjeta En curso enseña la hora prevista. Lógica en `lib/domain/duration_estimate.dart`.
12. Al acabar, pregunta cómo de lleno estaba el gimnasio (vacío, poca gente, normal, lleno, a tope; se puede saltar). Luego el resumen: día, hora de inicio y fin, duración, volumen, gimnasio (se puede cambiar), comparación con la última vez y récords batidos.

Los intervalos de sprint van con su cronómetro: 5 s de gracia, el primer intervalo es el calentamiento, el círculo se llena en el sentido de las agujas del reloj y enseña la velocidad y el intervalo (2/8).

## Registrar a mano

Solo está abierto el ejercicio en curso; los demás ocupan una línea con lo previsto o lo hecho, y se abren al tocarlos. Al completar uno se abre el siguiente pendiente.

Cada serie sale con el objetivo. Tocarla la marca hecha y la guarda (si no cambias nada, se guarda el objetivo); mantenerla pulsada la edita. En series con rango, se apuntan las reps hechas y una barrita muestra dónde cae en el rango. Bajo las series están *Serie*, *Equipo*, *Nota* y *Cambiar* (cambia el ejercicio solo en esa sesión, o en la rutina si se marca); al final, «Añadir ejercicio». La hoja de una serie la borra o la convierte en calentamiento. Las series se reordenan manteniendo pulsada una y soltándola sobre otra; los ejercicios, con el asa del abierto o manteniendo pulsado uno cerrado. Deshacer va arriba, en gris si no hay nada que deshacer; ⋮ tiene *Cambiar entreno*, *Cambios de hoy* y *Ajustar la próxima vez*. Abajo, *Entrenar* y *Terminar*. Todo lo que cambia aquí aparece en Entrenar, y al revés. Se pueden registrar días pasados, no futuros.

## Plantilla de 12 semanas

Eliges un lunes de inicio y el peso de salida de cada básico. Son 12 semanas, lunes, miércoles y viernes, alternando:

- A: sentadilla, press de banca, remo con barra.
- B: sentadilla, press militar, peso muerto.

Todo a 5×5, peso muerto incluido. La sentadilla es una sola progresión aunque esté en A y en B. Fuera de esas 12 semanas el plan no tiene sesión.

## Ejercicios

Catálogo agrupado por músculo, con dos desplegables para filtrar por músculo y por material. Se pueden crear ejercicios propios con el + de arriba. Cada uno tiene su historial con récords (1RM estimado por Epley, más pesado, mejor serie, récords a 1/3/5/8/10 reps).

Editor de un entreno: el nombre se cambia con el lápiz de arriba, los descansos dicen si son los de la rutina, cada ejercicio es una fila que se abre para ver sus series y su menú sirve para moverlo, agruparlo o quitarlo. «Añadir ejercicio» está fijo abajo; crear uno nuevo se hace desde esa misma lista.

Equipos: un ejercicio puede hacerse con varios equipos que pesan distinto. En la página del ejercicio se eligen sus equipos (o se crea uno) y el historial se filtra por equipo. En el editor de rutinas cada ejercicio tiene un equipo por defecto: la progresión lee solo las sesiones con ese equipo (o sin etiqueta) y usa su incremento si lo tiene. En Entrenar, el botón del equipo cambia el de la serie actual y las que quedan, con el peso de la última vez con ese equipo; «la última vez» enseña la del mismo equipo. En el registro, el botón del equipo lo cambia para todas las series del ejercicio. Borrar un equipo deja las series con su peso y sin etiqueta.

## Fuera del teléfono

- **Copias**: guardar o compartir un archivo, restaurarlo, y copia semanal automática en una carpeta (se quedan las 5 últimas).
- **Health Connect**: manda los entrenos terminados y lee el peso de la báscula. Un día apuntado a mano gana.
- **Widgets**: «Hoy» (entreno con pesos y botón Entrenar) y «Semana» (entrenos de la semana y racha).
