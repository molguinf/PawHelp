import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawhelp/app/pawhelp_app.dart';
import 'package:pawhelp/features/auth/auth_repository.dart';

void main() {
  testWidgets('Muestra el inicio de PawHelp', (tester) async {
    await tester.pumpWidget(const PawHelpApp());

    expect(find.text('PawHelp'), findsOneWidget);
    expect(find.text('Pequeñas acciones, grandes huellas.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Abre Mi cuenta y valida el formulario', (tester) async {
    await tester.pumpWidget(PawHelpApp(auth: AuthRepository(_SignedOutAuth())));
    await tester.tap(find.byTooltip('Mi cuenta'));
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
