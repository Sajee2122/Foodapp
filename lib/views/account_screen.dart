import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../view_models/account_view_model.dart';

enum AccountMode { signIn, signUp, reset }

class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.account,
    this.onContinueAsGuest,
  });

  final AccountViewModel account;
  final VoidCallback? onContinueAsGuest;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  late final changes = widget.account.changes;
  AccountMode mode = AccountMode.signIn;
  bool busy = false;
  String? message;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void changeMode(AccountMode next) {
    form.currentState?.reset();
    password.clear();
    setState(() {
      mode = next;
      message = null;
    });
  }

  Future<void> run(Future<void> Function() action) async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => message = widget.account.errorMessage(error));
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    final address = email.text.trim();
    final secret = password.text;
    await run(() async {
      switch (mode) {
        case AccountMode.signIn:
          await widget.account.signIn(address, secret);
        case AccountMode.signUp:
          await widget.account.signUp(address, secret);
        case AccountMode.reset:
          await widget.account.resetPassword(address);
          if (mounted) {
            setState(
              () =>
                  message = 'If an account exists, a reset email will be sent.',
            );
          }
      }
      if (mounted) password.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (mode) {
      AccountMode.signIn => 'Sign in',
      AccountMode.signUp => 'Create account',
      AccountMode.reset => 'Send reset email',
    };

    return StreamBuilder<User?>(
      stream: changes,
      initialData: widget.account.user,
      builder: (context, snapshot) {
        final user = snapshot.data;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.onContinueAsGuest == null ? 'Your account' : 'Welcome',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            if (user != null) ...[
              Text(user.email ?? 'Signed in'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: busy
                    ? null
                    : () => run(() async {
                        await widget.account.signOut();
                        if (mounted) changeMode(AccountMode.signIn);
                      }),
                child: const Text('Sign out'),
              ),
            ] else ...[
              Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: email,
                      enabled: !busy,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) {
                        if (!RegExp(r'^\S+@[^\s@]+\.\S+$')
                            .hasMatch(value!.trim())) {
                          return 'Enter a valid email address.';
                        }
                        return null;
                      },
                    ),
                    if (mode != AccountMode.reset)
                      TextFormField(
                        controller: password,
                        enabled: !busy,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Enter your password.';
                          }
                          if (mode == AccountMode.signUp && value.length < 6) {
                            return 'Use at least 6 characters.';
                          }
                          return null;
                        },
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: Text(title),
                    ),
                    if (mode == AccountMode.signIn) ...[
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => changeMode(AccountMode.signUp),
                        child: const Text('Create an account'),
                      ),
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => changeMode(AccountMode.reset),
                        child: const Text('Forgot password?'),
                      ),
                    ] else
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => changeMode(AccountMode.signIn),
                        child: const Text('Back to sign in'),
                      ),
                  ],
                ),
              ),
            ],
            if (widget.onContinueAsGuest != null)
              OutlinedButton(
                onPressed: busy ? null : widget.onContinueAsGuest,
                child: const Text('Continue as guest'),
              ),
            if (busy) const LinearProgressIndicator(),
            if (message != null)
              Semantics(liveRegion: true, child: Text(message!)),
          ],
        );
      },
    );
  }
}
