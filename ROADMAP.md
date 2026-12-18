# Roadmap — Kilofy

El roadmap vive en [GitHub Issues](https://github.com/rubeniriso/small-gym-app/issues): una épica (etiqueta `épica`) con sub-issues, cada una con su `área: …`. Una sub-issue terminada = una PR contra `main`, en español, con `flutter test` en verde. Este archivo es el resumen; el detalle está en cada issue.

**Siguiente:** entrenamiento flexible (#174, #180, #184, #188, #193) y ajustes de días en rutinas semanales y dinámicas (#108).

**Después:** modo coach (#195).

## Hecho

### v1 — dic 2026 (6–9 dic)

- [x] #1 Temporizador de descanso y notificaciones: sonido 5 s antes y al terminar, −/+ al descanso
- [x] #2 Autopilot: sesión global con cabecera, resumen antes y durante, siguiente serie, ir atrás, swap de ejercicio (#27)
- [x] #3 Editor de rutinas: cápsulas desplegables, series una a una, rangos de reps, calentamientos, descansos por defecto
- [x] #4 Progresión modular: manual, peso lineal, volumen lineal, RPE (modo avanzado), override y ajustes para las próximas
- [x] #5 Workouts saltados: correr el calendario o saltarlos, posponer, saltar hoy, saltar al siguiente
- [x] #46 Reordenar días del plan arrastrando (tarjetas en semana, patrón numerado)
- [x] #54, #59 Calendarios por meses en Progress y en Plan
- [x] #66 Modo Entrenar (antes autopilot) y barra bajo la cabecera
- [x] #67 Editar series en el registro, registrar días pasados
- [x] #68 Notificación de Entrenar con botones
- [x] Preferencias persistentes (tema, idioma, avisos), firma de APK estable, swap de día a otro entreno o a descanso

### v2 — dic 2026 (11 dic)

- [x] #120 Copia de seguridad y restaurar, copia semanal en carpeta
- [x] #124 Resumen del entreno, récords y estadísticas (volumen semanal, comparación con la última vez)
- [x] #130 Ayudas en Entrenar: discos por lado, última vez, notas
- [x] #135 Descargas, unidades kg/lb, incrementos por ejercicio, barra y discos del gimnasio
- [x] #139 Peso corporal y ejercicios sin barra (lastre/asistencia, isométricos)
- [x] #144 Superseries y circuitos
- [x] #148 Programas: 5/3/1, PPL, full body, torso/pierna
- [x] #154 Widgets de inicio y Health Connect

### Después de v2

- [x] Hojas inferiores que respetan la barra de navegación (#165)
- [x] Rango de reps: apuntar las reps hechas y barrita del rango (PR #171)
- [x] #220 Resumen en Inicio (#221 cifras de sesión, #216 antes de entrenar, #217 en curso, #218 tras registrar, #219 día de descanso)

## Pendiente

### Entrenamiento flexible (14 dic)

- [ ] #174 Sincronizar Entrenar y el registro (#172 cada tick se guarda al momento, #173 cambios de estructura en los dos sentidos)
- [ ] #180 Editar el entreno sobre la marcha (#175 quitar series, #176 añadir series, #177 añadir ejercicios, #178 «aplicar a la rutina», #179 historial con deshacer)
- [ ] #184 Calentamiento a posteriori y dropsets (#181, #182, #183)
- [ ] #188 Series por tiempo y autopilot (#185 editor, #186 temporizador en Entrenar, #187 autopilot)
- [ ] #193 Equipamiento por ejercicio (#189 modelo, #190 gestión, #191 elegir en Entrenar, #192 progreso por equipo)
- [ ] #194 Selector de reps deslizable

### Calendario

- [ ] #108 Ajustar días en rutinas semanales y dinámicas (#109 modelo, #110 Inicio, #111 Plan › Esta semana, #112 próximos entrenos en dinámica). Decisiones: adelantar un entreno deja su día de origen en descanso; los cambios pueden cruzar a la semana siguiente; solo afectan a esta semana.
- [ ] #105 Inicio: tocar días de la semana y botón de calendario

### Modo coach

- [ ] #195 Modo coach, local y sin servidor (#196 identidad y sobres cifrados, #197 emparejamiento por QR, #198 validación estricta, #199 modelo de datos, #200 transporte, #201 enviar rutinas, #202 logs y peso del cliente, #203 sincronización con conflictos, #204 QR de rutina, #205 menús, #206 auditoría de seguridad). Diseño en [docs/INFRA.md](docs/INFRA.md#8-modo-coach-previsto).

## Fuera, por ahora

- iOS, tiendas, cuentas, nube.
- CI en GitHub Actions (ver [docs/INFRA.md](docs/INFRA.md#7-qué-no-hace-falta-todavía)).
