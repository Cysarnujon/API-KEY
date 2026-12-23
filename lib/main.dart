import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/lock_screen.dart';
import 'services/vault_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ApiKeyManagerApp());
}

class ApiKeyManagerApp extends StatelessWidget {
  const ApiKeyManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'API Key Manager',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _VaultGate(),
    );
  }
}

/// Controla o bloqueio: começa bloqueado e só mostra o cofre
/// depois do PIN. "Bloquear agora" volta para a tela de PIN.
class _VaultGate extends StatefulWidget {
  const _VaultGate();

  @override
  State<_VaultGate> createState() => _VaultGateState();
}

class _VaultGateState extends State<_VaultGate> {
  final VaultService _vault = const VaultService();
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    if (!_unlocked) {
      return LockScreen(
        vault: _vault,
        onUnlocked: () => setState(() => _unlocked = true),
      );
    }
    return HomeScreen(
      vault: _vault,
      onLock: () => setState(() => _unlocked = false),
    );
  }
}
