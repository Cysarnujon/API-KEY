/// Situação de expiração de uma chave.
enum ExpiryStatus { none, ok, expiringSoon, expired }

/// Uma chave de API guardada no cofre local.
class ApiKeyEntry {
  const ApiKeyEntry({
    required this.id,
    required this.provider,
    required this.label,
    required this.secret,
    required this.category,
    required this.createdAt,
    this.expiresAt,
    this.notes = '',
  });

  final String id;
  final String provider;
  final String label;
  final String secret;
  final String category;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final String notes;

  /// Versão mascarada da chave, ex.: `sk-proj-...8xR9`.
  String get maskedSecret {
    final value = secret.trim();
    if (value.length <= 8) return '••••••••';
    final parts = value.split('-');
    String prefix;
    if (parts.length >= 3 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      prefix = '${parts[0]}-${parts[1]}-';
    } else {
      prefix = value.substring(0, 4);
    }
    if (prefix.length + 4 >= value.length) {
      prefix = value.substring(0, 4);
    }
    return '$prefix...${value.substring(value.length - 4)}';
  }

  ExpiryStatus expiryStatus([DateTime? now]) {
    final expiry = expiresAt;
    if (expiry == null) return ExpiryStatus.none;
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
    if (expiryDay.isBefore(today)) return ExpiryStatus.expired;
    if (expiryDay.difference(today).inDays <= 30) {
      return ExpiryStatus.expiringSoon;
    }
    return ExpiryStatus.ok;
  }

  bool get isActive => expiryStatus() != ExpiryStatus.expired;

  ApiKeyEntry copyWith({
    String? provider,
    String? label,
    String? secret,
    String? category,
    DateTime? expiresAt,
    bool clearExpiresAt = false,
    String? notes,
  }) {
    return ApiKeyEntry(
      id: id,
      provider: provider ?? this.provider,
      label: label ?? this.label,
      secret: secret ?? this.secret,
      category: category ?? this.category,
      createdAt: createdAt,
      expiresAt: clearExpiresAt ? null : (expiresAt ?? this.expiresAt),
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'provider': provider,
        'label': label,
        'secret': secret,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
        'notes': notes,
      };

  factory ApiKeyEntry.fromJson(Map<String, dynamic> json) {
    return ApiKeyEntry(
      id: json['id'] as String,
      provider: json['provider'] as String? ?? '',
      label: json['label'] as String? ?? '',
      secret: json['secret'] as String? ?? '',
      category: json['category'] as String? ?? 'Outros',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
              DateTime.now(),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      notes: json['notes'] as String? ?? '',
    );
  }
}

/// Categorias disponíveis no app.
const List<String> kCategories = [
  'AI',
  'Cloud',
  'Dev',
  'Payments',
  'Outros',
];

String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
