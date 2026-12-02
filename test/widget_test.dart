import 'package:flutter_test/flutter_test.dart';
import 'package:pawhelp/app/pawhelp_app.dart';

void main() {
  testWidgets('Muestra el inicio de PawHelp', (tester) async {
    await tester.pumpWidget(const PawHelpApp());

    expect(find.text('PawHelp'), findsOneWidget);
    expect(find.text('Pequeñas acciones, grandes huellas.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
