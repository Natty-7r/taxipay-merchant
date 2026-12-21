import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand_shell.dart';
import '../../../core/widgets/common.dart';
import 'session_controller.dart';
import '../../../core/theme/app_icons.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    await runAction(context, () => ref.read(sessionProvider.notifier).login(_identifier.text, _password.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthScaffold(
      eyebrow: l10n.welcomeBack,
      title: l10n.loginHeadline.replaceAll('\n', ' '),
      subtitle: l10n.loginSubtitle,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.signIn, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 18),
                TextFormField(
                  key: const Key('login.identifier'),
                  controller: _identifier,
                  decoration: InputDecoration(labelText: l10n.phoneOrEmail, prefixIcon: const Icon(AppIcons.person)),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  validator: (v) => requiredValidator(context, v),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('login.password'),
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: l10n.password,
                    prefixIcon: const Icon(AppIcons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? AppIcons.visibility : AppIcons.visibilityOff),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  autofillHints: const [AutofillHints.password],
                  validator: (v) => requiredValidator(context, v),
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('login.submit'),
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [Text(l10n.signIn), const SizedBox(width: 8), const Icon(AppIcons.arrowForward, size: 18)],
                        ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        const SizedBox(height: 28),
        OutlinedButton(onPressed: () => context.push('/register'), child: Text(l10n.noAccount)),
      ],
    );
  }
}
