import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/provider_template.dart';
import '../services/update_service.dart';
import '../theme/app_theme.dart';

/// Aba Settings: informações do app, atualizações e do cofre local.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checking = false;
  String _installedVersion = kAppVersion;

  @override
  void initState() {
    super.initState();
    _loadInstalledVersion();
  }

  Future<void> _loadInstalledVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted || info.version.isEmpty) return;
      setState(() => _installedVersion = info.version);
    } catch (_) {
      // Mantém a versão constante do código.
    }
  }

  Future<void> _checkForUpdate() async {
    setState(() => _checking = true);
    final result = await checkForUpdate();
    if (!mounted) return;
    setState(() => _checking = false);

    switch (result) {
      case UpToDate():
        _showMessage(
          'Você já está na versão mais recente (v$_installedVersion).',
        );
      case UpdateCheckError(:final message):
        _showMessage(message);
      case UpdateAvailable(:final info):
        await _showUpdateDialog(info);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _showUpdateDialog(UpdateInfo info) async {
    final download = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Atualização disponível'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Versão ${info.version} (você está na v$_installedVersion)',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (info.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                info.notes,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'O download abre no navegador. Depois é só abrir o '
              'arquivo baixado e instalar por cima — suas chaves '
              'continuam guardadas.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Agora não'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Baixar e instalar'),
          ),
        ],
      ),
    );
    if (download != true || !mounted) return;

    final uri = Uri.tryParse(info.apkUrl);
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!opened) {
      _showMessage(
        'Não consegui abrir o link de download. '
        'Baixe o APK mais recente em github.com/Cysarnujon/API-KEY.',
      );
    }
  }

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
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('API Key Manager'),
                subtitle: Text(
                  'Secure Local Vault • versão $_installedVersion',
                ),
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
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Atualizações',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Versão atual: $_installedVersion. '
                  'Verifique se há uma versão nova publicada e '
                  'baixe direto por aqui.',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _checking ? null : _checkForUpdate,
                  icon: _checking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.system_update_outlined),
                  label: Text(
                    _checking ? 'Verificando...' : 'Verificar atualização',
                  ),
                ),
              ],
            ),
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
