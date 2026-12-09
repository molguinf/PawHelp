import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/paw_mark.dart';
import '../../core/theme/pawhelp_theme.dart';
import 'auth_repository.dart';
import 'auth_view_model.dart';

/// Inicio de sesión, registro y recuperación de contraseña. Si la sesión ya
/// está iniciada muestra [signedIn] (el centro de la cuenta).
class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    required this.repository,
    this.accountLinks = const [],
    this.returnAfterSignIn = false,
    this.startWithRegister = false,
    this.signedIn,
  });

  final AuthRepository repository;
  final bool returnAfterSignIn, startWithRegister;
  final List<(String, String)> accountLinks;
  final Widget Function(User user)? signedIn;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final _model = AuthViewModel(widget.repository);
  late final _session = widget.repository.session;
  late AuthAction _action = widget.startWithRegister
      ? AuthAction.register
      : AuthAction.signIn;
  bool _returnScheduled = false;
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _model.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      _model.submit(_action, _email.text.trim(), _password.text);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: _session,
    builder: (context, session) => ListenableBuilder(
      listenable: _model,
      builder: (context, _) {
        if (session.hasError) {
          return const Scaffold(
            body: Center(child: Text('No pudimos comprobar tu sesión.')),
          );
        }
        if (session.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = session.data;
        if (user != null) return _signedIn(context, user);
        return Scaffold(
          body: LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 900;
              final form = Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 48 : 20,
                    vertical: wide ? 40 : 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: _formBody(context, wide),
                  ),
                ),
              );
              if (!wide) return ColoredBox(color: paper, child: form);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Expanded(flex: 5, child: _AuthShowcase()),
                  Expanded(
                    flex: 6,
                    child: ColoredBox(color: paper, child: form),
                  ),
                ],
              );
            },
          ),
        );
      },
    ),
  );

  Widget _signedIn(BuildContext context, User user) {
    final completeProfile =
        !widget.returnAfterSignIn &&
        _action == AuthAction.register &&
        widget.accountLinks.any((item) => item.$2 == '/perfil');
    if (!_returnScheduled && (widget.returnAfterSignIn || completeProfile)) {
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
    if (widget.signedIn case final hub?) return hub(user);
    return Scaffold(
      appBar: AppBar(title: const Text('Mi cuenta')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(user.email ?? 'Sesión iniciada'),
          for (final (label, path) in widget.accountLinks)
            ListTile(
              title: Text(label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(path),
            ),
          OutlinedButton(
            onPressed: _model.busy
                ? null
                : () => _model.submit(AuthAction.signOut, '', ''),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  Widget _formBody(BuildContext context, bool wide) {
    final register = _action == AuthAction.register;
    final reset = _action == AuthAction.resetPassword;
    final label = switch (_action) {
      AuthAction.signIn => 'Iniciar sesión',
      AuthAction.register => 'Crear cuenta',
      _ => 'Recuperar contraseña',
    };
    final title = switch (_action) {
      AuthAction.signIn => 'Te damos la bienvenida',
      AuthAction.register => 'Únete a PawHelp',
      _ => 'Recupera tu acceso',
    };
    final subtitle = switch (_action) {
      AuthAction.signIn =>
        'Ingresa para publicar casos, ofrecer ayuda y revisar tus mensajes.',
      AuthAction.register =>
        'Crea tu cuenta gratis y empieza a ayudar a los animales de tu ciudad.',
      _ =>
        'Escribe el correo de tu cuenta y te enviaremos un enlace para crear una contraseña nueva.',
    };
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!wide) ...[
              const Center(child: PawMark(size: 56)),
              const SizedBox(height: 18),
            ],
            if (!reset) ...[
              _ModeSwitch(
                register: register,
                onChanged: _model.busy
                    ? null
                    : (value) => _setMode(
                        value ? AuthAction.register : AuthAction.signIn,
                      ),
              ),
              const SizedBox(height: 28),
            ] else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _setMode(AuthAction.signIn),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Volver a iniciar sesión'),
                ),
              ),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(color: muted, height: 1.5)),
            const SizedBox(height: 26),
            const _FieldLabel('Correo electrónico'),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: reset
                  ? TextInputAction.done
                  : TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onFieldSubmitted: reset ? (_) => _submit() : null,
              decoration: const InputDecoration(
                hintText: 'nombre@correo.com',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (value) =>
                  RegExp(
                    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                  ).hasMatch(value?.trim() ?? '')
                  ? null
                  : 'Escribe un correo válido.',
            ),
            if (!reset) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: _FieldLabel('Contraseña')),
                  if (!register)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        onTap: _model.busy
                            ? null
                            : () => _setMode(AuthAction.resetPassword),
                        child: const Text(
                          'Olvidé mi contraseña',
                          style: TextStyle(
                            color: deepGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              TextFormField(
                controller: _password,
                obscureText: _hidden,
                textInputAction: register
                    ? TextInputAction.next
                    : TextInputAction.done,
                onFieldSubmitted: register ? null : (_) => _submit(),
                autofillHints: [
                  register ? AutofillHints.newPassword : AutofillHints.password,
                ],
                decoration: InputDecoration(
                  hintText: register ? 'Mínimo 6 caracteres' : 'Tu contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _hidden
                        ? 'Mostrar contraseña'
                        : 'Ocultar contraseña',
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) =>
                    (value?.length ?? 0) >= (register ? 6 : 1)
                    ? null
                    : register
                    ? 'Usa al menos seis caracteres.'
                    : 'Escribe tu contraseña.',
              ),
            ],
            if (register) ...[
              const SizedBox(height: 16),
              const _FieldLabel('Confirmar contraseña'),
              TextFormField(
                controller: _confirm,
                obscureText: _hidden,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  hintText: 'Repite tu contraseña',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (value) => value == _password.text
                    ? null
                    : 'Las contraseñas no coinciden.',
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              onPressed: _model.busy ? null : _submit,
              child: _model.busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Text(label),
            ),
            if (_model.feedback case final message?) ...[
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: reset ? sage : const Color(0xFFFBEAE0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        reset ? Icons.mark_email_read_outlined : Icons.info_outline,
                        size: 19,
                        color: reset ? deepGreen : terracottaDark,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(message)),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            if (register)
              const Text(
                'Al crear tu cuenta te comprometes a publicar información veraz y a tratar con respeto a la comunidad.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 12.5, height: 1.5),
              )
            else if (!reset)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('¿Aún no tienes cuenta?', style: TextStyle(color: muted)),
                  TextButton(
                    onPressed: _model.busy
                        ? null
                        : () => _setMode(AuthAction.register),
                    child: const Text('Regístrate'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _setMode(AuthAction action) => setState(() {
    _action = action;
    _password.clear();
    _confirm.clear();
    _model.feedback = null;
    _form.currentState?.reset();
  });
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13.5,
        color: forest,
      ),
    ),
  );
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.register, required this.onChanged});
  final bool register;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(String label, bool value) {
      final selected = register == value;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                          color: Color(0x1A303C34),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? forest : muted,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEBE1),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [option('Ingresar', false), option('Registrarme', true)],
      ),
    );
  }
}

/// Panel con foto que acompaña al formulario en pantallas anchas.
class _AuthShowcase extends StatelessWidget {
  const _AuthShowcase();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/images/auth-dog.jpg',
        fit: BoxFit.cover,
        alignment: const Alignment(.2, 0),
        excludeFromSemantics: true,
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [.3, 1],
            colors: [Color(0x00243029), Color(0xF2243029)],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text(
              'Cada caso publicado es una oportunidad de cambiar una historia.',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w900,
                fontSize: 30,
                height: 1.15,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 22),
            for (final (icon, text) in const [
              (Icons.campaign_outlined, 'Publica casos con foto y ubicación aproximada'),
              (Icons.forum_outlined, 'Coordina por chat sin compartir tu número'),
              (Icons.notifications_none, 'Recibe avisos cuando alguien quiera ayudar'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: const Color(0x33FFFFFF),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(icon, size: 18, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: Color(0xFFE6ECE4),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
