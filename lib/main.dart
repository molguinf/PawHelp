import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app/pawhelp_app.dart';
import 'features/auth/auth_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(options: firebaseOptions);
  } on Exception {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'No se pudo iniciar PawHelp. Cierra la app y vuelve a abrirla.',
            ),
          ),
        ),
      ),
    );
    return;
  }

  runApp(
    PawHelpApp(
      auth: AuthRepository(FirebaseAuth.instance),
      database: FirebaseFirestore.instance,
    ),
  );
}
