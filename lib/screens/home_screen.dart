import 'package:material_ui/material_ui.dart';

import '../models/api_key_entry.dart';
import '../services/vault_service.dart';
import '../theme/app_theme.dart';
import '../widgets/key_card.dart';
import 'cloud_screen.dart';
import 'key_form_screen.dart';
import 'security_screen.dart';
import 'settings_screen.dart';

/// Tela principal com a barra inferior: Keys, Cloud, Security, Settings.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.vault,
    required this.onLock,
  });

  final VaultService vault;
  final VoidCallback onLock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  List<ApiKeyEntry> _entries = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final entries = await widget.vault.loadEntries();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  Future<void> _persist(List<ApiKeyEntry> entries) async {
    setState(() => _entries = entries);
    await widget.vault.saveEntries(entries);
  }

  Future<void> _addOrEdit([ApiKeyEntry? existing]) async {
    final result = await Navigator.of(context).push<ApiKeyEntry>(
      MaterialPageRoute(
        builder: (_) => KeyFormScreen(existing: existing),
      ),
    );
    if (result == null || !mounted) return;
    final updated = [..._entries];
    final index = updated.indexWhere((e) => e.id == result.id);
    if (index >= 0) {
      updated[index] = result;
    } else {
      updated.insert(0, result);
    }
    await _persist(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null ? 'Chave adicionada ao cofre.' : 'Chave atualizada.',
        ),
      ),
    );
  }

  Future<void> _delete(ApiKeyEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir chave?'),
        content: Text(
          'A chave de ${entry.provider}'
          '${entry.label.isEmpty ? '' : ' (${entry.label})'} '
          'será apagada deste aparelho. Isso não revoga a chave no provedor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _persist(_entries.where((e) => e.id != entry.id).toList());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chave excluída.')),
    );
  }

  Future<void> _wipeAll() async {
    await widget.vault.clearEntries();
    if (!mounted) return;
    setState(() => _entries = const []);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(
                index: _tab,
                children: [
                  _KeysTab(
                    entries: _entries,
                    onAdd: () => _addOrEdit(),
                    onEdit: _addOrEdit,
                    onDelete: _delete,
                  ),
                  const CloudScreen(),
                  SecurityScreen(
                    vault: widget.vault,
                    entriesCount: _entries.length,
                    onLock: widget.onLock,
                    onWipeAll: _wipeAll,
                  ),
                  const SettingsScreen(),
                ],
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.key_outlined),
            selectedIcon: Icon(Icons.key),
            label: 'Keys',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            selectedIcon: Icon(Icons.cloud),
            label: 'Cloud',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'Security',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _KeysTab extends StatefulWidget {
  const _KeysTab({
    required this.entries,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<ApiKeyEntry> entries;
  final VoidCallback onAdd;
  final ValueChanged<ApiKeyEntry> onEdit;
  final ValueChanged<ApiKeyEntry> onDelete;

  @override
  State<_KeysTab> createState() => _KeysTabState();
}

class _KeysTabState extends State<_KeysTab> {
  String _query = '';
  String? _categoryFilter;

  List<ApiKeyEntry> get _filtered {
    final query = _query.trim().toLowerCase();
    return widget.entries.where((entry) {
      if (_categoryFilter != null && entry.category != _categoryFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return entry.provider.toLowerCase().contains(query) ||
          entry.label.toLowerCase().contains(query) ||
          entry.category.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final categoriesPresent = <String>{
      for (final entry in widget.entries) entry.category,
    }.toList()
      ..sort();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Row(
          children: [
            Icon(Icons.lock_outline, color: AppColors.accent, size: 28),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'API Key Manager',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Secure Local Vault',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            hintText: 'Search providers...',
            prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.entries.length}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Keys Stored • Somente local',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: widget.onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add New Key'),
                ),
              ],
            ),
          ),
        ),
        if (categoriesPresent.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Todas'),
                selected: _categoryFilter == null,
                onSelected: (_) => setState(() => _categoryFilter = null),
              ),
              for (final category in categoriesPresent)
                ChoiceChip(
                  label: Text(category),
                  selected: _categoryFilter == category,
                  onSelected: (selected) => setState(
                    () => _categoryFilter = selected ? category : null,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        if (widget.entries.isEmpty)
          _EmptyState(onAdd: widget.onAdd)
        else if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(
                'Nenhuma chave encontrada para essa busca/filtro.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          for (final entry in filtered)
            KeyCard(
              entry: entry,
              onEdit: () => widget.onEdit(entry),
              onDelete: () => widget.onDelete(entry),
            ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(
              Icons.key_outlined,
              size: 48,
              color: AppColors.accent,
            ),
            const SizedBox(height: 16),
            const Text(
              'Seu cofre está vazio',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Adicione sua primeira chave de API. Ela fica guardada '
              'criptografada neste aparelho, protegida pelo seu PIN — '
              'nada é enviado para a nuvem.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar primeira chave'),
            ),
          ],
        ),
      ),
    );
  }
}
