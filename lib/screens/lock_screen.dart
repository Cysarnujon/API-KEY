import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/vault_service.dart';
import '../theme/app_theme.dart';

/// Tela de bloqueio por PIN.
///
/// Na primeira vez o usuário define o PIN (com confirmação);
/// nas seguintes, digita o PIN para desbloquear.
class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.vault,
    required this.onUnlocked,
  });

  final VaultService vault;
  final VoidCallback onUnlocked;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  bool? _hasPin;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.vault.hasPin().then((value) {
      if (mounted) setState(() => _hasPin = value);
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _isSetup => _hasPin == false;

  Future<void> _submit() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4 || pin.length > 6) {
      setState(() => _error = 'Use um PIN de 4 a 6 dígitos.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_isSetup) {
        if (pin != _confirmController.text.trim()) {
          setState(() => _error = 'Os PINs não conferem. Tente de novo.');
          return;
        }
        await widget.vault.setPin(pin);
        widget.onUnlocked();
      } else {
        final ok = await widget.vault.verifyPin(pin);
        if (!mounted) return;
        if (ok) {
          widget.onUnlocked();
        } else {
          setState(() => _error = 'PIN incorreto.');
          _pinController.clear();
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.lock_outline,
                      size: 36,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'API Key Manager',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _hasPin == null
                        ? 'Carregando cofre…'
                        : _isSetup
                            ? 'Defina um PIN para proteger seu cofre local.'
                            : 'Digite seu PIN para desbloquear o cofre.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 28),
                  if (_hasPin != null) ...[
                    TextField(
                      controller: _pinController,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 6,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        letterSpacing: 8,
                      ),
                      decoration: InputDecoration(
                        hintText: _isSetup ? 'Novo PIN' : 'PIN',
                        counterText: '',
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    if (_isSetup) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _confirmController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 6,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          letterSpacing: 8,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Confirmar PIN',
                          counterText: '',
                        ),
                        onSubmitted: (_) => _submit(),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(
                          _busy
                              ? 'Aguarde…'
                              : _isSetup
                                  ? 'Criar cofre'
                                  : 'Desbloquear',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'O PIN fica guardado só como hash com salt, '
                      'no armazenamento seguro do aparelho.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
