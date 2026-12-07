import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawhelp/app/pawhelp_app.dart';
import 'package:pawhelp/features/auth/auth_repository.dart';
import 'package:pawhelp/features/home/home_page.dart';

void main() {
  testWidgets('Muestra el inicio de PawHelp', (tester) async {
    await tester.pumpWidget(const PawHelpApp());

    expect(find.text('PawHelp'), findsOneWidget);
    expect(find.text('Pequeñas acciones, grandes huellas.'), findsOneWidget);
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
        ),
      ),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Explorar casos'));
    expect(explored, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Abre Mi cuenta y valida el formulario', (tester) async {
    await tester.pumpWidget(PawHelpApp(auth: AuthRepository(_SignedOutAuth())));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Mi cuenta'));
    await tester.pumpAndSettle();

    expect(find.text('Mi cuenta'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un correo válido.'), findsOneWidget);
    expect(find.text('Escribe tu contraseña.'), findsOneWidget);

    await tester.tap(find.text('Olvidé mi contraseña'));
    await tester.pumpAndSettle();
    expect(find.text('Contraseña'), findsNothing);
    expect(
      find.widgetWithText(FilledButton, 'Recuperar contraseña'),
      findsOneWidget,
    );
  });
}

class _SignedOutAuth extends Fake implements FirebaseAuth {
  @override
  Stream<User?> authStateChanges() => Stream.value(null);
}
