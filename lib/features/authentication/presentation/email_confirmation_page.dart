import 'package:flutter/material.dart';

/// Shown when Supabase requires email confirmation before issuing a session.
class EmailConfirmationPage extends StatefulWidget {
  const EmailConfirmationPage({
    super.key,
    required this.email,
    required this.onResendEmail,
    required this.onBackToLogin,
  });

  final String email;
  final Future<void> Function() onResendEmail;
  final VoidCallback onBackToLogin;

  @override
  State<EmailConfirmationPage> createState() => _EmailConfirmationPageState();
}

class _EmailConfirmationPageState extends State<EmailConfirmationPage> {
  bool _resending = false;
  String? _feedback;

  Future<void> _handleResend() async {
    if (_resending) return;
    setState(() {
      _resending = true;
      _feedback = null;
    });
    try {
      await widget.onResendEmail();
      if (!mounted) return;
      setState(() {
        _feedback = 'Te reenviamos el correo de confirmación.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _feedback = 'No pudimos reenviar el correo. Intentá de nuevo.';
      });
    } finally {
      if (mounted) {
        setState(() => _resending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Confirmá tu correo', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(
                'Enviamos un enlace de confirmación a ${widget.email}. Revisá tu bandeja de entrada para activar tu cuenta.',
                style: theme.textTheme.bodyLarge,
              ),
              if (_feedback != null) ...[
                const SizedBox(height: 16),
                Text(_feedback!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _resending ? null : _handleResend,
                child: Text(_resending ? 'Reenviando...' : 'Reenviar correo'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: widget.onBackToLogin,
                child: const Text('Volver a ingresar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
