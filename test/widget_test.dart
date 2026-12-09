import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawhelp/app/pawhelp_app.dart';
import 'package:pawhelp/features/auth/auth_repository.dart';
import 'package:pawhelp/features/home/home_page.dart';

void main() {
  testWidgets('Muestra el inicio de PawHelp', (tester) async {
    await tester.pumpWidget(const PawHelpApp());

    expect(find.text('PawHelp'), findsWidgets);
    expect(find.text('Ayuda animal\ncerca de ti'), findsOneWidget);
    expect(find.text('PEQUEÑAS ACCIONES, GRANDES HUELLAS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('La portada móvil muestra las acciones sin desbordar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var explored = false;
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          onAccount: () {},
          onExplore: () => explored = true,
          onMap: () {},
          onPublish: () {},
          showFooter: false,
        ),
      ),
    );
    final explore = find.widgetWithText(FilledButton, 'Explorar casos');
    await tester.ensureVisible(explore);
    await tester.pumpAndSettle();
    await tester.tap(explore);
    expect(explored, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Abre Mi cuenta y valida el formulario', (tester) async {
    await tester.pumpWidget(PawHelpApp(auth: AuthRepository(_SignedOutAuth())));
    await tester.tap(find.byTooltip('Mi cuenta'));
    await tester.pumpAndSettle();

    expect(find.text('Te damos la bienvenida'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un correo válido.'), findsOneWidget);
    expect(find.text('Escribe tu contraseña.'), findsOneWidget);

    await tester.tap(find.text('Olvidé mi contraseña'));
    await tester.pumpAndSettle();
    expect(find.text('Contraseña'), findsNothing);
    expect(find.text('Recupera tu acceso'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Recuperar contraseña'),
      findsOneWidget,
    );
  });

  testWidgets('El registro pide confirmar la contraseña', (tester) async {
    await tester.pumpWidget(PawHelpApp(auth: AuthRepository(_SignedOutAuth())));
    await tester.tap(find.byTooltip('Mi cuenta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrarme'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'ana@correo.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secreto1');
    await tester.enterText(find.byType(TextFormField).at(2), 'otra-clave');
    final create = find.widgetWithText(FilledButton, 'Crear cuenta');
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
  });
}

class _SignedOutAuth extends Fake implements FirebaseAuth {
  @override
  Stream<User?> authStateChanges() => Stream.value(null);
}
