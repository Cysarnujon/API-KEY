import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/api_key_entry.dart';
import '../models/provider_template.dart';
import '../theme/app_theme.dart';

/// Card de uma chave, no visual do mockup.
class KeyCard extends StatefulWidget {
  const KeyCard({
    super.key,
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final ApiKeyEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<KeyCard> createState() => _KeyCardState();
}

class _KeyCardState extends State<KeyCard> {
  bool _visible = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.entry.secret));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chave copiada.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final template = templateForProvider(entry.provider);
    final avatarColor = Color(template?.colorValue ?? 0xFF22D3EE);
    final letter =
        entry.provider.isEmpty ? '?' : entry.provider[0].toUpperCase();
    final status = entry.expiryStatus();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: avatarColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: TextStyle(
                      color: avatarColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.provider,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (entry.label.isNotEmpty)
                        Text(
                          entry.label,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ),
                _CategoryTag(category: entry.category),
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_horiz,
                    color: AppColors.textSecondary,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') widget.onEdit();
                    if (value == 'delete') widget.onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Editar')),
                    PopupMenuItem(value: 'delete', child: Text('Excluir')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    _visible ? entry.secret : entry.maskedSecret,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontFamily: 'monospace',
                      fontSize: 14,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Copiar chave',
                  onPressed: _copy,
                  icon: const Icon(
                    Icons.copy_outlined,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
                IconButton(
                  tooltip: _visible ? 'Ocultar chave' : 'Mostrar chave',
                  onPressed: () => setState(() => _visible = !_visible),
                  icon: Icon(
                    _visible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _statusText(entry, status),
                  style: TextStyle(
                    color: _statusColor(status),
                    fontSize: 12.5,
                  ),
                ),
                if (status == ExpiryStatus.expiringSoon ||
                    status == ExpiryStatus.expired)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status == ExpiryStatus.expired
                          ? 'Vencida'
                          : 'Warning / Expiring soon',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            if (entry.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                entry.notes,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _statusText(ApiKeyEntry entry, ExpiryStatus status) {
    final created = 'Criada em ${formatDate(entry.createdAt)}';
    return switch (status) {
      ExpiryStatus.expired =>
        'Status: Vencida em ${formatDate(entry.expiresAt!)} • $created',
      ExpiryStatus.expiringSoon =>
        'Status: Ativa • Expira em ${formatDate(entry.expiresAt!)} • $created',
      _ => 'Status: Ativa • $created',
    };
  }

  Color _statusColor(ExpiryStatus status) {
    return switch (status) {
      ExpiryStatus.expired => AppColors.danger,
      ExpiryStatus.expiringSoon => AppColors.warning,
      _ => AppColors.success,
    };
  }
}

class _CategoryTag extends StatelessWidget {
  const _CategoryTag({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        category,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
