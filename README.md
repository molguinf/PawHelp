# PawHelp

Aplicación Flutter para coordinar ayuda comunitaria a animales en situación de vulnerabilidad. **Pequeñas acciones, grandes huellas.**

- Integrante única: Mariana Olguin.
- Tarea 1: 02/12/2026. Entrega final: 07/12/2026.
- [Tablero de trabajo](https://trello.com/b/YFjWw6Ru/pawhelp)

## Inicio rápido

Instala Flutter estable y ejecuta `flutter doctor`. Para web usa Chrome. Para Android, configura Android SDK y un emulador o dispositivo.

```bash
flutter pub get
flutter run -d chrome
flutter devices
flutter run -d <id-android>
```

Validación: `flutter analyze`, `flutter test`, `flutter build web` y `flutter build apk --debug`.

## Estructura

- `lib/app/`: configuración de la aplicación.
- `lib/core/theme/`: tema de Material 3 (verde salvia, terracota y crema).
- `lib/features/home/`: pantalla de inicio adaptable.
- `android/` y `web/`: plataformas del proyecto.

## MVP acordado

- Registro, inicio de sesión y gestión del perfil.
- Publicación de casos con foto, consulta de casos y edición o eliminación de publicaciones propias.
- Filtrado de casos por ciudad y tipo de ayuda.
- Ofrecimientos de colaboración y aceptación o rechazo por quien publicó el caso.
- Actualización del estado del caso y consulta del historial.

La Tarea 1 entrega la estructura y la pantalla inicial. Los flujos del MVP están planificados en Trello.


## Plan técnico del sprint

El recorrido de demostración inicia con una sesión, publica un caso con foto y ubicación aproximada, consulta el caso en el mapa y lo guarda como favorito en el dispositivo. Desde una segunda cuenta se ofrece ayuda y la persona responsable del caso responde y actualiza su estado.

| Requisito | Implementación prevista y evidencia |
| --- | --- |
| MVVM y rutas | Views, ViewModels y Repositories por funcionalidad. `go_router` para Inicio de sesión, Casos, Detalle y Mapa. El formulario de publicación requiere sesión. |
| Base local | SQLite con Drift en Android y SQLite WebAssembly en web. Guarda y recupera favoritos por usuario después de reabrir la app. |
| Base en nube | Firestore almacena perfiles, casos, ofrecimientos e historial. Una segunda sesión comprueba que puede consultar un caso publicado. |
| Autenticación | Firebase Authentication con correo y contraseña. Demostrar inicio, cierre y acceso protegido. |
| Mapas | OpenStreetMap con `flutter_map`, marcador de un caso y atribución visible. Usar una ubicación aproximada. |
| Archivos | Cloudinary para subir y mostrar fotos. La firma se genera en un servicio autenticado con los secretos en servidor. Firestore guarda la URL y el identificador público de la foto. |
| Asincronía y errores | `async/await`, indicador de carga, validación antes de enviar y mensajes comprensibles si falla la persistencia o la subida. |

### Datos previstos

- Firestore `profiles/{uid}`: nombre visible y ciudad.
- Firestore `cases/{caseId}`: responsable, título, descripción, ciudad, tipo de ayuda, ubicación aproximada, identificadores de foto, estado y fechas.
- Subcolección `offers` de cada caso: persona colaboradora, mensaje, estado y fecha. Subcolección `history`: transición, autor y fecha.
- SQLite `favorites`: usuario, identificador del caso y fecha en que se guardó. Los favoritos se consultan y eliminan desde el dispositivo.
- Cloudinary almacena el archivo. Las reglas de Firestore y el servicio de firma deben comprobar la identidad y los permisos antes de habilitar las escrituras.

### Entrega del sprint

La fecha final es el 07/12/2026. Se planificó el trabajo del 02 al 07 de diciembre y se agruparon la validación y la preparación de la entrega en el cierre. La entrega por Teams incluye repositorio, tablero, informe de hasta tres páginas con tres pruebas y aportes individuales, enlace al video y demostración en vivo.

Las integraciones de esta sección son parte del alcance final del sprint. La versión de la Tarea 1 abre la pantalla de inicio y prepara el proyecto para Android y web.
