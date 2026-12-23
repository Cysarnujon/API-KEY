import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/vault_service.dart';
import '../theme/app_theme.dart';

/// Aba Security: bloquear agora, trocar PIN e apagar todas as chaves.
class SecurityScreen extends StatelessWidget {
  const SecurityScreen({
    super.key,
    required this.vault,
    required this.entriesCount,
    required this.onLock,
    required this.onWipeAll,
  });

  final VaultService vault;
  final int entriesCount;
  final VoidCallback onLock;
  final Future<void> Function() onWipeAll;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Text(
          'Security',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Seu cofre vive só neste aparelho, protegido pelo Android '
          'Keystore e pelo seu PIN.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Bloquear agora'),
                subtitle: const Text('Exige o PIN para abrir de novo'),
                onTap: onLock,
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                leading: const Icon(Icons.pin_outlined),
                title: const Text('Trocar PIN'),
                subtitle: const Text('Confirme o PIN atual para trocar'),
                onTap: () => _changePin(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.delete_forever_outlined,
              color: AppColors.danger,
            ),
            title: const Text(
              'Apagar todas as chaves',
              style: TextStyle(color: AppColors.danger),
            ),
            subtitle: Text(
              entriesCount == 0
                  ? 'Nenhuma chave guardada no momento'
                  : '$entriesCount chave(s) serão apagadas deste aparelho. '
                      'Isso não revoga as chaves nos provedores.',
            ),
            onTap: entriesCount == 0 ? null : () => _wipeAll(context),
          ),
        ),
      ],
    );
  }

  Future<void> _changePin(BuildContext context) async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    Widget pinField(TextEditingController controller, String label) {
      return TextField(
        controller: controller,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 6,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: label, counterText: ''),
      );
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Trocar PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            pinField(currentController, 'PIN atual'),
            const SizedBox(height: 12),
            pinField(newController, 'Novo PIN (4 a 6 dígitos)'),
            const SizedBox(height: 12),
            pinField(confirmController, 'Confirmar novo PIN'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Trocar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final newPin = newController.text.trim();
    String message;
    if (newPin.length < 4 || newPin.length > 6) {
      message = 'O novo PIN precisa ter de 4 a 6 dígitos.';
    } else if (newPin != confirmController.text.trim()) {
      message = 'Os novos PINs não conferem.';
    } else {
      final ok = await vault.changePin(
        currentPin: currentController.text.trim(),
        newPin: newPin,
      );
      message = ok ? 'PIN trocado com sucesso.' : 'PIN atual incorreto.';
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _wipeAll(BuildContext context) async {
    final confirmController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Apagar todas as chaves?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Isso apaga $entriesCount chave(s) deste aparelho e não '
              'tem volta. As chaves continuam válidas nos provedores '
              'até você revogá-las por lá.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmController,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Digite APAGAR para confirmar',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (confirmController.text.trim() == 'APAGAR') {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Apagar tudo'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await onWipeAll();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Todas as chaves foram apagadas.')),
    );
  }
}
