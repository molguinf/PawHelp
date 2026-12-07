# PawHelp

Aplicación Flutter para coordinar ayuda comunitaria a animales en situación de vulnerabilidad en Bolivia. **Pequeñas acciones, grandes huellas.**

Integrante única: Mariana Olguin. Entrega final: 07/12/2026.

- [Repositorio](https://github.com/molguinf/PawHelp)
- [Tablero de trabajo](https://trello.com/b/YFjWw6Ru/pawhelp)

## Ejecutar en Windows

```powershell
flutter doctor -v
flutter pub get
flutter run -d chrome
flutter devices
flutter run -d ID_DEL_TELEFONO
```

El SDK requiere Dart 3.14 y Flutter 3.50. Para Android, usa un teléfono con depuración USB. Gradle puede rechazar rutas con tildes en Windows. En ese caso, compila una copia del commit en una carpeta de la misma unidad con ruta ASCII. Usa el NDK que indique Flutter. La compilación de este sprint requiere NDK 28.2.13676358.

## Recorrido de demostración

1. En Mi cuenta, inicia sesión y completa tu perfil.
2. Publica un caso con ciudad, categoría y ubicación aproximada en el mapa. El borrador sin foto puede guardarse localmente.
3. Busca el caso por ciudad y categoría, abre su detalle desde otra cuenta.
4. Desde la segunda cuenta, contacta a la persona responsable u ofrece ayuda. Comprueba el chat privado y el aviso en la primera cuenta.
5. Desde la primera cuenta, acepta la oferta, confirma la ayuda y cambia el estado del caso. Revisa el historial.
6. Desde la segunda cuenta, registra una denuncia de prueba solo en el emulador. La revisión de denuncias se realiza desde Firebase con acceso administrativo.

PawHelp facilita la coordinación. La ayuda se concreta fuera de la aplicación. Las notificaciones se muestran dentro de PawHelp.

## Componentes

| Componente | Implementación |
| --- | --- |
| Navegación y arquitectura | GoRouter, vistas por módulo, ViewModel de autenticación y repositorios de datos |
| Cuenta y nube | Firebase Authentication, perfil privado y Firestore con reglas de acceso por propietario o participante |
| Publicaciones | Alta, consulta, edición, eliminación, búsqueda, filtros, estados e historial |
| Mapa | OpenStreetMap con `flutter_map`, ubicación aproximada, marcador y detalle |
| Persistencia local | SQLite con Drift, base nativa en Android y WebAssembly con worker en web |
| Coordinación | Interés, ofrecimiento, aceptación, rechazo, confirmación, chat e historial de avisos |
| Fotos | Subida directa a Cloudinary con el preset sin firma `pawhelp`. Firestore guarda la URL HTTPS. |

El proyecto Firebase es `pawhelp-45219`. Las reglas se despliegan con `firebase.cmd deploy --only firestore:rules --project pawhelp-45219`. El navegador debe servir `sqlite3.wasm` con el tipo MIME `application/wasm`. El WASM y el worker provienen de la versión 2.35.4 de Drift.

## Datos de PawHelp

| Ubicación | Contenido |
| --- | --- |
| Firebase Authentication | Cuentas de acceso y UID. |
| `profiles/{uid}` | Nombre, ciudad y teléfono opcional. Solo la cuenta propietaria lee o actualiza su perfil. |
| `cases/{caseId}` | Datos públicos de la publicación, URL de foto y, si el autor lo ingresa, teléfono público de contacto. |
| `offers/{offerId}` | Una colaboración por caso y persona que ayuda. Guarda participantes, estado y referencias al caso. |
| `offers/{offerId}/messages/{messageId}` | Mensajes privados para las dos personas de la colaboración. |
| `inbox/{uid}/events/{eventId}` | Avisos privados de interés, ofrecimientos, estados y mensajes. Al abrir un aviso se registra su lectura. |

El teléfono privado del perfil nunca se copia al caso. Si el autor borra el contacto al editar la publicación, Firestore retira ese campo.

## Fotos de los casos

PawHelp envía las imágenes directamente a Cloudinary con el preset sin firma `pawhelp` de la cuenta `dlh6pnnd9`. Firestore guarda la URL HTTPS devuelta por Cloudinary en `photoUrl`. Los casos también admiten publicaciones sin foto.

## Validar

```powershell
flutter analyze
flutter test
firebase.cmd emulators:exec --only auth,firestore --project demo-pawhelp "node test/rules_smoke.mjs"
node.exe scripts/verify-firebase.mjs
flutter build web --no-wasm-dry-run
flutter build apk --debug
```

La validación de producción crea dos cuentas y un caso temporal en Firebase y los elimina automáticamente. Las pruebas del emulador comprueban acceso de dos participantes, bloqueo de terceros, historial, mensajes, avisos y denuncias. La prueba SQLite comprueba que las cuentas conserven su propio borrador después de reabrir la base.

## Entrega

El historial de Git registra los cambios por funcionalidad y Trello enlaza pruebas y commits. La entrega por Teams requiere el enlace al repositorio, el tablero, el informe breve, el video y la demostración en vivo.
