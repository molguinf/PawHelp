import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/paw_mark.dart';
import 'auth_repository.dart';
import 'auth_view_model.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    required this.repository,
    this.accountLinks = const [],
    this.returnAfterSignIn = false,
  });

  final AuthRepository repository;
  final bool returnAfterSignIn;
  final List<(String, String)> accountLinks;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final _model = AuthViewModel(widget.repository);
  late final _session = widget.repository.session;
  AuthAction _action = AuthAction.signIn;
  bool _returnScheduled = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = switch (_action) {
      AuthAction.signIn => 'Iniciar sesión',
      AuthAction.register => 'Crear cuenta',
      _ => 'Recuperar contraseña',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Mi cuenta')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 488),
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: StreamBuilder<User?>(
                    stream: _session,
                    builder: (context, session) => ListenableBuilder(
                      listenable: _model,
                      builder: (context, _) {
                        if (session.hasError) {
                          return const Text('No pudimos comprobar tu sesión.');
                        }
                        if (session.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        final user = session.data;
                        if (user != null) {
                          final completeProfile =
                              !widget.returnAfterSignIn &&
                              _action == AuthAction.register &&
                              widget.accountLinks.any(
                                (item) => item.$2 == '/perfil',
                              );
                          if (!_returnScheduled &&
                              (widget.returnAfterSignIn || completeProfile)) {
                            _returnScheduled = true;
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (!mounted) return;
                              if (completeProfile) {
                                context.go('/perfil');
                              } else if (context.canPop()) {
                                context.pop();
                              }
                            });
                          }
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const PawMark(size: 52),
                              const SizedBox(height: 8),
                              Text(user.email ?? 'Sesión iniciada'),
                              const SizedBox(height: 12),
                              for (final (label, path) in widget.accountLinks)
                                ListTile(
                                  title: Text(label),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => context.push(path),
                                ),
                              const SizedBox(height: 16),
                              OutlinedButton(
                                onPressed: _model.busy
                                    ? null
                                    : () => _model.submit(
                                        AuthAction.signOut,
                                        '',
                                        '',
                                      ),
                                child: const Text('Cerrar sesión'),
                              ),
                              if (_model.feedback case final message?)
                                Text(message),
                            ],
                          );
                        }
                        return Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                label,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),

                              const SizedBox(height: 8),
                              Text(switch (_action) {
                                AuthAction.signIn => 'Accede para publicar casos y coordinar ayuda.',
                                AuthAction.register => 'Únete a tu comunidad para ayudar a los animales.',
                                _ => 'Te enviaremos un enlace a tu correo.',
                              }),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                decoration: const InputDecoration(
                                  labelText: 'Correo',
                                ),
                                validator: (value) =>
                                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                        .hasMatch(value?.trim() ?? '')
                                    ? null
                                    : 'Escribe un correo válido.',
                              ),
                              if (_action != AuthAction.resetPassword)
                                const SizedBox(height: 12),
                              if (_action != AuthAction.resetPassword)
                                TextFormField(
                                  controller: _password,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Contraseña',
                                  ),
                                  validator: (value) =>
                                      (value?.length ?? 0) >=
                                          (_action == AuthAction.register
                                              ? 6
                                              : 1)
                                      ? null
                                      : _action == AuthAction.register
                                      ? 'Usa al menos seis caracteres.'
                                      : 'Escribe tu contraseña.',
                                ),

                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: _model.busy
                                    ? null
                                    : () {
                                        if (_form.currentState!.validate()) {
                                          _model.submit(
                                            _action,
                                            _email.text.trim(),
                                            _password.text,
                                          );
                                        }
                                      },
                                child: Text(label),
                              ),
                              if (_model.busy) const LinearProgressIndicator(),
                              if (_model.feedback case final message?)
                                Semantics(
                                  liveRegion: true,
                                  child: Text(message),
                                ),
                              if (_action != AuthAction.signIn)
                                TextButton(
                                  onPressed: _mode(AuthAction.signIn),
                                  child: const Text('Volver a iniciar sesión'),
                                ),
                              if (_action == AuthAction.signIn) ...[
                                TextButton(
                                  onPressed: _mode(AuthAction.register),
                                  child: const Text('Crear cuenta'),
                                ),
                                TextButton(
                                  onPressed: _mode(AuthAction.resetPassword),
                                  child: const Text('Olvidé mi contraseña'),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  VoidCallback? _mode(AuthAction action) => _model.busy
      ? null
      : () {
          setState(() {
            _action = action;
            _password.clear();
            _model.feedback = null;
          });
        };
}
