import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

Future<User?> showUserAuthDialog(BuildContext context) {
  return showDialog<User?>(
    context: context,
    builder: (_) => const _UserAuthDialog(),
  );
}

class _UserAuthDialog extends StatefulWidget {
  const _UserAuthDialog();

  @override
  State<_UserAuthDialog> createState() => _UserAuthDialogState();
}

class _UserAuthDialogState extends State<_UserAuthDialog> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _createAccount = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final email = _emailCtrl.text.trim();
      final password = _passwordCtrl.text;
      UserCredential cred;
      if (_createAccount) {
        cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        final name = _nameCtrl.text.trim();
        if (name.isNotEmpty) {
          await cred.user?.updateDisplayName(name);
        }
      } else {
        cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(cred.user);
    } catch (e) {
      setState(() => _error = 'Falha no login: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_createAccount ? 'Criar conta' : 'Entrar'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_createAccount) ...[
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'E-mail'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Senha'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              Checkbox(
                value: _createAccount,
                onChanged: (v) => setState(() => _createAccount = v ?? false),
              ),
              const Text('Criar conta'),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: Text(_createAccount ? 'Criar' : 'Entrar'),
        ),
      ],
    );
  }
}
