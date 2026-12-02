import 'package:material_ui/material_ui.dart';

import '../core/theme/pawhelp_theme.dart';
import '../features/home/home_page.dart';

class PawHelpApp extends StatelessWidget {
  const PawHelpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawHelp',
      debugShowCheckedModeBanner: false,
      theme: pawHelpTheme,
      home: const HomePage(),
    );
  }
}
