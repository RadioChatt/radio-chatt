import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/language_switcher.dart';
import 'admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;
  bool _error = false;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _submit() {
    final app = context.read<AppState>();
    if (app.loginAdmin(_user.text, _pass.text)) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) => const AdminDashboardScreen()));
    } else {
      setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('admin.login.title')),
        actions: const [LanguageSwitcher(compact: true), SizedBox(width: 12)],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 40),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _user,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                            labelText: context.t('admin.login.username'),
                            prefixIcon: const Icon(Icons.person_outline)),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pass,
                        obscureText: _hide,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: context.t('admin.login.password'),
                          prefixIcon: const Icon(Icons.key_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(_hide
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _hide = !_hide),
                          ),
                        ),
                      ),
                      if (_error) ...[
                        const SizedBox(height: 10),
                        Text(context.t('admin.login.error'),
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                      ],
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _submit,
                        child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(context.t('admin.login.submit'))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Panel(
                  color: const Color(0xFF10141D),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('admin.login.demoTitle'),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(context.t('admin.login.demoPrimary'),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                      Text(context.t('admin.login.demoSecondary'),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(context.t('admin.login.demoNote'),
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
