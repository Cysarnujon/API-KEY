import 'package:material_ui/material_ui.dart';

import '../models/api_key_entry.dart';
import '../models/provider_template.dart';
import '../theme/app_theme.dart';

/// Formulário de adicionar/editar uma chave.
///
/// Retorna a [ApiKeyEntry] salva via Navigator.pop, ou null se cancelar.
class KeyFormScreen extends StatefulWidget {
  const KeyFormScreen({super.key, this.existing});

  final ApiKeyEntry? existing;

  @override
  State<KeyFormScreen> createState() => _KeyFormScreenState();
}

class _KeyFormScreenState extends State<KeyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _providerController;
  late final TextEditingController _labelController;
  late final TextEditingController _secretController;
  late final TextEditingController _notesController;
  late String _category;
  DateTime? _expiresAt;
  bool _secretVisible = false;
  ProviderTemplate? _template;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _providerController =
        TextEditingController(text: existing?.provider ?? '');
    _labelController = TextEditingController(text: existing?.label ?? '');
    _secretController = TextEditingController(text: existing?.secret ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _category = existing?.category ?? 'AI';
    _expiresAt = existing?.expiresAt;
    if (existing != null) {
      _template = templateForProvider(existing.provider);
    }
  }

  @override
  void dispose() {
    _providerController.dispose();
    _labelController.dispose();
    _secretController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _applyTemplate(ProviderTemplate? template) {
    setState(() {
      _template = template;
      if (template == null) return;
      _providerController.text =
          template.name == 'Outro provedor' ? '' : template.name;
      _category = template.category;
      if (_labelController.text.isEmpty) {
        _labelController.text = template.suggestedLabel;
      }
    });
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiresAt ?? now.add(const Duration(days: 90)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 20),
    );
    if (picked != null && mounted) {
      setState(() => _expiresAt = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.existing;
    final entry = ApiKeyEntry(
      id: existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      provider: _providerController.text.trim(),
      label: _labelController.text.trim(),
      secret: _secretController.text.trim(),
      category: _category,
      createdAt: existing?.createdAt ?? DateTime.now(),
      expiresAt: _expiresAt,
      notes: _notesController.text.trim(),
    );
    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    final template = _template;
    final secret = _secretController.text.trim();
    final prefixWarning = template != null &&
        secret.isNotEmpty &&
        !template.secretMatchesPrefix(secret);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar chave' : 'Nova chave'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownButtonFormField<ProviderTemplate>(
                key: ValueKey<ProviderTemplate?>(_template),
                initialValue: _template,
                decoration: const InputDecoration(
                  labelText: 'Modelo de provedor (opcional)',
                ),
                dropdownColor: AppColors.surfaceVariant,
                items: kProviderTemplates
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.name),
                      ),
                    )
                    .toList(),
                onChanged: _applyTemplate,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _providerController,
                decoration: const InputDecoration(
                  labelText: 'Provedor *',
                  hintText: 'Ex.: OpenAI',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Informe o provedor.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _labelController,
                decoration: const InputDecoration(
                  labelText: 'Rótulo / descrição',
                  hintText: 'Ex.: GPT — produção',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _secretController,
                obscureText: !_secretVisible,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Chave de API *',
                  hintText: template == null || template.expectedPrefix.isEmpty
                      ? 'Cole a chave aqui'
                      : 'Começa com ${template.expectedPrefix}…',
                  helperText: prefixWarning
                      ? 'Atenção: essa chave não começa com '
                          '"${template.expectedPrefix}", o prefixo típico '
                          'de ${template.name}. Confira antes de salvar.'
                      : 'Guardada só no cofre local deste aparelho.',
                  helperStyle: TextStyle(
                    color: prefixWarning
                        ? AppColors.warning
                        : AppColors.textSecondary,
                  ),
                  suffixIcon: IconButton(
                    tooltip:
                        _secretVisible ? 'Ocultar chave' : 'Mostrar chave',
                    onPressed: () =>
                        setState(() => _secretVisible = !_secretVisible),
                    icon: Icon(
                      _secretVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Informe a chave.'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey<String>(_category),
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Categoria'),
                dropdownColor: AppColors.surfaceVariant,
                items: kCategories
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Data de expiração (opcional)'),
                subtitle: Text(
                  _expiresAt == null
                      ? 'Sem expiração definida'
                      : formatDate(_expiresAt!),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_expiresAt != null)
                      IconButton(
                        tooltip: 'Limpar data',
                        onPressed: () => setState(() => _expiresAt = null),
                        icon: const Icon(Icons.clear),
                      ),
                    IconButton(
                      tooltip: 'Escolher data',
                      onPressed: _pickExpiry,
                      icon: const Icon(Icons.calendar_month_outlined),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notas (opcional)',
                  hintText: 'Ex.: conta pessoal, projeto X, limite mensal…',
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(
                    _isEditing ? 'Salvar alterações' : 'Adicionar chave',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
