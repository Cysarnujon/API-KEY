import 'package:material_ui/material_ui.dart';

import '../models/provider_template.dart';
import '../theme/app_theme.dart';

/// Aba Settings: informações do app e do cofre local.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text('API Key Manager'),
                subtitle: Text('Secure Local Vault • versão 1.0.0'),
              ),
              const Divider(height: 1, color: AppColors.border),
              const ListTile(
                leading: Icon(Icons.dark_mode_outlined),
                title: Text('Tema'),
                subtitle: Text('Escuro (fixo nesta versão)'),
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                leading: const Icon(Icons.key_outlined),
                title: const Text('Modelos de provedores'),
                subtitle: Text(
                  '${kProviderTemplates.length} modelos para facilitar '
                  'o cadastro (sem nenhuma chave de exemplo)',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sobre o cofre local',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Suas chaves são guardadas no armazenamento seguro '
                  'do Android (Keystore), criptografadas pelo '
                  'sistema, e o app pede seu PIN para abrir. O PIN '
                  'é guardado apenas como hash com salt.\n\n'
                  'Nenhuma chave é enviada para a internet, para o '
                  'GitHub ou para qualquer servidor. Se você apagar '
                  'o app ou os dados dele, o cofre é apagado junto '
                  '— guarde uma cópia das chaves importantes em '
                  'outro local seguro.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
