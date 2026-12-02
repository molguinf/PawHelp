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
