# Dayora — Especificación de la aplicación móvil

**Tipo:** aplicación móvil multiplataforma Android/iOS, local-first.  
**Nombre:** Dayora.  
**Alcance:** descripción del producto, comportamiento, flujos, requisitos y tecnologías. No incluye cronograma ni plan de implementación.

## 1. Idea y propósito

Una aplicación móvil para organizar el día siguiente desde la noche anterior, registrar tareas y hábitos, seguir rutinas de ejercicio y consultar o completar actividades desde widgets de la pantalla de inicio. Su objetivo es reducir la fricción entre planificar y ejecutar: el usuario puede marcar una actividad sin abrir la aplicación.

La aplicación será útil sin conexión. La lógica de negocio, los cálculos, la planificación y los recordatorios se ejecutarán en el dispositivo mediante Dart y Flutter, con integración nativa cuando sea necesaria. Supabase se utilizará de forma opcional y limitada a autenticación y almacenamiento de archivos o copias de seguridad, sin desarrollar una API backend propia.

## 2. Público y casos de uso

- Estudiantes que organizan clases, estudio y entregas.
- Personas que desean establecer hábitos de lectura, ejercicio o descanso.
- Usuarios que prefieren consultar pendientes desde la pantalla de inicio.
- Personas que desean revisar su constancia y ajustar su rutina.

Ejemplo: por la noche, el usuario prepara las actividades de mañana, añade una rutina de ejercicio y programa recordatorios. Al día siguiente marca tareas desde el widget. Al finalizar consulta su progreso y decide qué hacer con lo pendiente.

## 3. Alcance y conceptos

- **Tarea:** actividad puntual con título, fecha, prioridad y estado; puede tener hora, descripción y subtareas.
- **Hábito:** actividad recurrente con frecuencia y objetivo; cada fecha tiene su propio registro.
- **Rutina:** plantilla ordenada de actividades reutilizables que puede aplicarse a una fecha.
- **Checklist:** conjunto de elementos marcables dentro de una tarea o rutina.
- **Ejercicio:** actividad con registro opcional de duración, series y repeticiones; no sustituye orientación médica.
- **Widget:** vista configurable de datos existentes en la pantalla de inicio del dispositivo.
- **Recordatorio:** notificación asociada a una actividad y a una fecha u horario.

No se incluyen inicialmente redes sociales, pagos, entrenador médico, seguimiento GPS ni generación mediante IA. No son necesarios para que el producto funcione.

## 4. Navegación y pantallas

### 4.1 Inicio y bienvenida
Explica brevemente el propósito, permite continuar como invitado o iniciar sesión si se habilita la cuenta. La cuenta no es obligatoria para usar las funciones locales. Se solicita permiso de notificaciones cuando el usuario activa recordatorios, no sin contexto.

### 4.2 Hoy
Muestra fecha, progreso, actividades ordenadas por hora y actividades sin hora. Permite completar, desmarcar, abrir detalles y añadir tareas. Los pendientes de días anteriores se muestran aparte para evitar confundirlos con los de hoy.

### 4.3 Planificar
Calendario y selector de fecha, con acceso rápido a mañana. Permite crear tareas, aplicar rutinas, ordenar actividades y revisar conflictos de horario. La aplicación advierte de solapamientos sin impedir necesariamente guardar.

### 4.4 Hábitos
Lista de hábitos activos, frecuencia, objetivo, racha y registro del día. Permite crear, editar, pausar y archivar hábitos. El historial permite corregir registros anteriores.

### 4.5 Rutinas y ejercicio
Permite guardar plantillas de actividades y aplicarlas a una fecha. Para ejercicio se pueden registrar nombre, duración prevista y, opcionalmente, series y repeticiones realizadas. No prescribe entrenamientos.

### 4.6 Estadísticas
Resumen semanal y mensual con tareas completadas, hábitos realizados y constancia. Los filtros permiten seleccionar fechas y categorías. Los gráficos deben indicar qué miden y mostrar estados vacíos.

### 4.7 Personalización de widgets
Permite configurar tipo, filtro, apariencia y contenido. Explica cómo añadir el widget desde el selector del sistema. La aplicación no puede colocar libremente widgets en la pantalla de inicio sin intervención del usuario. En iOS se deben respetar las restricciones de WidgetKit y la versión del sistema.

### 4.8 Ajustes y cuenta
Tema, preferencias de notificaciones, inicio de semana, gestión de cuenta, exportación y restauración de copias, y eliminación de datos locales. Las operaciones destructivas requieren confirmación.

## 5. Flujos principales

### 5.1 Planificar mañana
1. Abrir Planificar y seleccionar mañana.
2. Añadir una tarea o aplicar una plantilla de rutina.
3. Definir hora opcional, prioridad, categoría y recordatorio.
4. Revisar la lista y posibles conflictos.
5. Guardar; las actividades quedan disponibles en el dispositivo y en los widgets pertinentes.

### 5.2 Completar una actividad
1. El usuario marca una tarea en Hoy o en un widget.
2. La lógica valida el identificador y actualiza el estado local.
3. Se recalcula el progreso y se actualizan las vistas y widgets.
4. Si se desmarca, se revierte el estado sin duplicar registros.

### 5.3 Registrar un hábito
1. Crear un hábito con nombre, frecuencia y objetivo.
2. Mostrarlo en las fechas que correspondan.
3. Registrar cumplimiento o cantidad realizada.
4. Actualizar historial y racha según los días programados; los días no programados no rompen la racha.

### 5.4 Reprogramar pendientes
Al cambiar de día, las tareas incompletas permanecen en el historial. La aplicación ofrece moverlas a otra fecha, conservarlas como vencidas o descartarlas. No las mueve automáticamente sin una preferencia explícita. Las tareas completadas no se trasladan.

### 5.5 Configurar un widget
1. El usuario añade el widget mediante el selector del sistema.
2. Selecciona un tipo y configura su contenido.
3. El widget muestra las actividades correspondientes.
4. Al marcar un elemento, se actualizan los datos locales y las demás vistas.
5. Si el tamaño no permite mostrar todo, se indica que hay más elementos y se ofrece abrir la aplicación.

### 5.6 Cuenta y copia opcional
El usuario inicia sesión mediante Supabase Auth. Puede subir una copia exportable a Supabase Storage si habilita esa función. La restauración requiere conexión, selección de copia y confirmación antes de reemplazar datos. La sesión no es necesaria para planificar localmente. Cerrar sesión no borra automáticamente los datos locales; la interfaz debe explicar qué datos permanecen en el dispositivo.

## 6. Requisitos funcionales

| ID | Requisito |
|---|---|
| RF-01 | Crear, consultar, editar y eliminar tareas. |
| RF-02 | Asignar fecha, hora opcional, prioridad y categoría. |
| RF-03 | Marcar y desmarcar tareas y elementos de checklist. |
| RF-04 | Planificar una fecha futura y consultar el calendario. |
| RF-05 | Crear hábitos recurrentes y registrar su cumplimiento por fecha. |
| RF-06 | Calcular rachas respetando la frecuencia del hábito. |
| RF-07 | Crear y aplicar plantillas de rutina sin duplicarlas accidentalmente. |
| RF-08 | Registrar actividades de ejercicio y sus datos opcionales. |
| RF-09 | Programar, editar y cancelar recordatorios. |
| RF-10 | Mostrar notificaciones y abrir la actividad asociada. |
| RF-11 | Mostrar widgets de pendientes, hábitos y progreso. |
| RF-12 | Permitir completar elementos desde widgets compatibles. |
| RF-13 | Configurar filtros y apariencia de cada instancia de widget. |
| RF-14 | Mostrar estadísticas por periodo y categoría. |
| RF-15 | Gestionar tareas vencidas y reprogramarlas explícitamente. |
| RF-16 | Guardar datos localmente y operar sin conexión. |
| RF-17 | Permitir autenticación opcional con Supabase. |
| RF-18 | Subir y recuperar copias de seguridad mediante Supabase Storage, si se habilita. |
| RF-19 | Exportar datos localmente en un formato documentado. |
| RF-20 | Configurar tema, notificaciones y preferencias. |

## 7. Requisitos no funcionales

- **Usabilidad:** navegación clara, acciones frecuentes accesibles y mensajes comprensibles.
- **Rendimiento:** apertura ágil y actualización fluida de listas; evitar operaciones de red o disco en el hilo principal.
- **Disponibilidad:** funciones principales disponibles sin internet.
- **Persistencia:** conservar datos tras cerrar la app o reiniciar el dispositivo; migraciones de base de datos sin pérdida prevista.
- **Accesibilidad:** etiquetas para lectores de pantalla, contraste suficiente, tamaños de texto adaptables y objetivos táctiles adecuados.
- **Privacidad:** recopilar solo los datos necesarios; informar antes de subir copias a la nube.
- **Seguridad:** proteger sesiones mediante almacenamiento adecuado, no incluir claves privilegiadas en la aplicación y restringir acceso a archivos de cada cuenta.
- **Mantenibilidad:** separar interfaz, lógica de dominio y acceso a datos; pruebas de reglas y migraciones.
- **Compatibilidad:** definir versiones mínimas de Android e iOS y probar widgets en distintos dispositivos y tamaños.
- **Eficiencia energética:** evitar trabajo periódico innecesario; respetar restricciones de ejecución en segundo plano.
- **Recuperación:** informar fallos de copia o restauración y conservar los datos existentes si la operación falla.

## 8. Reglas de negocio

- Una tarea completada conserva su fecha de cumplimiento.
- Un hábito tiene registros independientes por fecha; no se cuenta dos veces el mismo día salvo que su objetivo sea cuantitativo.
- El progreso diario se calcula sobre las actividades programadas para ese día; se define por separado el progreso de tareas y hábitos para evitar dobles conteos.
- Las rutinas generan actividades independientes al aplicarse; editar la plantilla no cambia días anteriores.
- Los recordatorios se actualizan o cancelan cuando cambia o se elimina la actividad.
- Las fechas y horas deben considerar la zona horaria del dispositivo y los cambios de horario.
- Las acciones repetidas desde widgets deben ser idempotentes o manejarse de forma segura ante concurrencia.
- Una restauración valida la versión y el contenido de la copia antes de reemplazar datos.

## 9. Tecnologías y responsabilidades

| Tecnología | Uso |
|---|---|
| Flutter | Interfaz multiplataforma para Android e iOS. |
| Dart | Lenguaje principal, reglas de negocio y validaciones. |
| Riverpod | Gestión de estado e inyección de dependencias. |
| Drift + SQLite | Persistencia local, consultas y migraciones. |
| GoRouter | Navegación y rutas de la aplicación. |
| Supabase Auth | Registro e inicio de sesión opcionales. |
| Supabase Storage | Copias de seguridad y archivos opcionales. |
| Notificaciones locales | Recordatorios mediante integración con el sistema operativo. |
| Widgets nativos | Widgets de inicio mediante integración específica de Android e iOS. |
| Android Studio | SDK de Android, emulador y herramientas de desarrollo. |
| VS Code | Editor principal recomendado para Flutter y Dart. |
| Git | Control de versiones y documentación. |

Flutter incluye el SDK de Dart. La interfaz se comparte entre plataformas, pero los widgets de inicio y ciertas funciones en segundo plano requieren integración específica: Android mediante APIs nativas y iOS mediante WidgetKit, según compatibilidad. No se presupone paridad de funciones interactivas entre sistemas.

## 10. Arquitectura propuesta

- **Presentación:** pantallas Flutter, estado con Riverpod y widgets nativos.
- **Dominio:** casos de uso para completar tareas, calcular rachas, aplicar rutinas y reprogramar.
- **Datos:** repositorios, DAO de Drift y adaptadores opcionales de Supabase.
- **Servicios del dispositivo:** programación de recordatorios, notificaciones y actualización de widgets.

Flujo de datos: interfaz o widget → caso de uso → repositorio → Drift/SQLite → observación de cambios → actualización de vistas. Los widgets deben actualizarse explícitamente cuando corresponda. Los datos locales son la fuente principal de verdad.

No se construirá un servidor propio con Spring Boot, FastAPI u otro framework. Supabase es un servicio backend administrado, aunque no exista una API propia. Si se usa solo Auth y Storage, las tareas no se sincronizan automáticamente entre dispositivos: una copia manual permite restaurar, pero no ofrece sincronización en tiempo real ni resolución de conflictos. Para sincronización futura habría que añadir una capa de datos remota y reglas de acceso, fuera de este alcance.

## 11. Modelo de datos orientativo

- **Task:** id, título, descripción, fecha, hora opcional, prioridad, categoría, estado, fecha de finalización.
- **ChecklistItem:** id, taskId, texto, orden, completado.
- **Habit:** id, nombre, frecuencia, objetivo, unidad, estado.
- **HabitEntry:** id, habitId, fecha, cantidad o cumplimiento; clave única por hábito y fecha.
- **Routine:** id, nombre y estado.
- **RoutineItem:** id, routineId, título, orden, hora opcional.
- **Reminder:** id, referencia de actividad, fecha y hora, estado.
- **ExerciseEntry:** id, actividad, fecha, duración, series y repeticiones opcionales.
- **WidgetConfig:** id de instancia, tipo, filtros y preferencias visuales.
- **Backup metadata:** versión de formato, fecha de exportación y datos incluidos.

Las relaciones deben preservar integridad referencial y definir qué ocurre al eliminar un registro padre. Los identificadores deben mantenerse estables para evitar duplicados.

## 12. Widgets y límites de Android

Tipos propuestos: pendientes de hoy, checklist de una tarea, hábitos del día y progreso. Cada instancia puede tener filtros y configuración propios. La personalización está limitada por el sistema, el tamaño y las APIs nativas de widgets; no se garantiza transparencia arbitraria ni diseño libre. Las acciones interactivas dependen de la versión del sistema y del soporte del widget. En iOS, la interactividad depende de WidgetKit y de la versión de iOS; en Android, de las APIs de widgets disponibles. Cuando no sea posible ejecutar una acción directamente, se abrirá la pantalla correspondiente.

## 13. Recordatorios y permisos

Android e iOS pueden requerir permiso de notificaciones y, para alarmas exactas, permisos o acceso especial según la versión y el caso de uso. La aplicación debe funcionar aunque se denieguen. Los recordatorios ordinarios pueden ser inexactos por ahorro de energía. Tras reiniciar el dispositivo se deben restaurar las alarmas necesarias cuando el sistema lo permita. No se garantiza entrega puntual bajo todas las restricciones del fabricante.

## 14. Supabase y privacidad

La autenticación será opcional. Las credenciales se gestionan mediante Supabase Auth, no en tablas propias. Las copias se guardarán en un bucket privado con políticas que limiten acceso al propietario. La clave pública del cliente no sustituye las políticas de acceso; nunca se incluirá una clave service_role en el APK. Las copias pueden contener información personal: se debe informar de su contenido y evaluar cifrado antes de ofrecer respaldo en la nube. La eliminación de cuenta y archivos remotos debe definir claramente su alcance; las operaciones privilegiadas pueden requerir funciones administradas seguras y no deben ejecutarse con secretos en el cliente.

## 15. Casos alternativos y errores

- Sin internet: continuar localmente; mostrar que la copia remota no está disponible.
- Permiso denegado: explicar la limitación y permitir seguir usando la app.
- Tarea eliminada desde otro lugar: el widget se refresca y no intenta modificarla.
- Copia inválida o incompatible: no sobrescribir la base local.
- Sesión caducada: solicitar autenticación para operaciones remotas, sin bloquear tareas locales.
- Lista vacía: mostrar una acción para crear la primera actividad.
- Cambio de fecha: actualizar el contenido del día y los widgets sin perder el historial.

## 16. Criterios de aceptación

- Crear una tarea para mañana y verla en la fecha correcta tras reiniciar la app.
- Marcar una tarea desde un widget compatible y comprobar el mismo estado en la app.
- Registrar un hábito recurrente sin duplicar su cumplimiento diario.
- Crear, modificar y cancelar un recordatorio; reflejar el cambio en la programación.
- Utilizar tareas y hábitos sin conexión ni cuenta.
- Exportar y restaurar una copia válida sin perder datos por un fallo de validación.
- Impedir que una cuenta acceda a copias de otra mediante las políticas de Storage.
- Mantener estadísticas coherentes al completar, desmarcar o reprogramar actividades.

## 17. Pruebas y calidad

Pruebas unitarias para rachas, progreso, recurrencias y reprogramación; pruebas de Drift/SQLite y migraciones; pruebas de interfaz para los flujos principales; pruebas de widgets, permisos, reinicio y funcionamiento sin conexión en dispositivos o emuladores. Probar también acceso a copias con cuentas distintas y restauración de archivos dañados.

## 18. Resultado esperado

Una aplicación móvil multiplataforma funcional para Android e iOS, con planificación diaria y hábitos persistentes, recordatorios y widgets interactivos, diseñada para funcionar sin servidor propio. Supabase añade identidad y almacenamiento opcionales; la lógica y los datos operativos permanecen en el dispositivo. La sincronización automática entre dispositivos, IA y monetización quedan fuera del alcance definido.

## 19. Estado de configuración del entorno

- Plataforma de desarrollo actual: Fedora Linux.
- Flutter SDK y Dart: se está configurando el SDK estable y su disponibilidad en el PATH. El plugin de Flutter por sí solo no instala el SDK.
- Android Studio: instalar o habilitar los plugins Flutter y Dart, configurar la ruta del Flutter SDK y comprobar Android SDK y emulador.
- Verificación pendiente: `flutter --version` y `flutter doctor`.
- El desarrollo y las pruebas de iOS requieren macOS y Xcode; Fedora permite trabajar en Android y en el código compartido.

## 20. Decisiones vigentes

- Nombre del producto: Dayora.
- Flutter y Dart sustituyen la propuesta inicial de Android nativo con Kotlin y Compose.
- Arquitectura local-first con Riverpod y Drift/SQLite.
- Supabase únicamente para autenticación y almacenamiento opcional; sin backend propio.
- Se mantiene el alcance funcional completo, sin cronograma ni plan de construcción.
