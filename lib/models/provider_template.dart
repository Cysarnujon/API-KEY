/// Modelo de provedor conhecido, para facilitar o cadastro.
///
/// Contém apenas nome, categoria e prefixo esperado da chave —
/// nenhuma chave real ou de exemplo.
class ProviderTemplate {
  const ProviderTemplate({
    required this.name,
    required this.category,
    required this.expectedPrefix,
    required this.colorValue,
    required this.suggestedLabel,
  });

  final String name;
  final String category;

  /// Prefixo típico das chaves desse provedor (pode ser vazio).
  final String expectedPrefix;

  /// Cor do avatar (ARGB).
  final int colorValue;

  final String suggestedLabel;

  String get letter => name.isEmpty ? '?' : name[0].toUpperCase();

  bool secretMatchesPrefix(String secret) {
    if (expectedPrefix.isEmpty) return true;
    return secret.trim().startsWith(expectedPrefix);
  }
}

const List<ProviderTemplate> kProviderTemplates = [
  ProviderTemplate(
    name: 'OpenAI',
    category: 'AI',
    expectedPrefix: 'sk-',
    colorValue: 0xFF10A37F,
    suggestedLabel: 'GPT — produção',
  ),
  ProviderTemplate(
    name: 'Anthropic',
    category: 'AI',
    expectedPrefix: 'sk-ant-',
    colorValue: 0xFFD97757,
    suggestedLabel: 'Claude',
  ),
  ProviderTemplate(
    name: 'Google Cloud / Gemini',
    category: 'Cloud',
    expectedPrefix: 'AIza',
    colorValue: 0xFF4285F4,
    suggestedLabel: 'Gemini API',
  ),
  ProviderTemplate(
    name: 'AWS / Amazon',
    category: 'Cloud',
    expectedPrefix: 'AKIA',
    colorValue: 0xFFFF9900,
    suggestedLabel: 'Bedrock & S3',
  ),
  ProviderTemplate(
    name: 'GitHub',
    category: 'Dev',
    expectedPrefix: 'ghp_',
    colorValue: 0xFF6E7681,
    suggestedLabel: 'Personal Access Token',
  ),
  ProviderTemplate(
    name: 'Stripe',
    category: 'Payments',
    expectedPrefix: 'sk_',
    colorValue: 0xFF635BFF,
    suggestedLabel: 'Secret Key',
  ),
  ProviderTemplate(
    name: 'Groq',
    category: 'AI',
    expectedPrefix: 'gsk_',
    colorValue: 0xFFF55036,
    suggestedLabel: 'Groq API',
  ),
  ProviderTemplate(
    name: 'OpenRouter',
    category: 'AI',
    expectedPrefix: 'sk-or-',
    colorValue: 0xFF7C3AED,
    suggestedLabel: 'OpenRouter API',
  ),
  ProviderTemplate(
    name: 'xAI',
    category: 'AI',
    expectedPrefix: 'xai-',
    colorValue: 0xFF9CA3AF,
    suggestedLabel: 'Grok API',
  ),
  ProviderTemplate(
    name: 'Supabase',
    category: 'Cloud',
    expectedPrefix: 'sbp_',
    colorValue: 0xFF3ECF8E,
    suggestedLabel: 'Supabase',
  ),
  ProviderTemplate(
    name: 'Firebase',
    category: 'Cloud',
    expectedPrefix: 'AIza',
    colorValue: 0xFFFFCA28,
    suggestedLabel: 'Firebase',
  ),
  ProviderTemplate(
    name: 'Outro provedor',
    category: 'Outros',
    expectedPrefix: '',
    colorValue: 0xFF22D3EE,
    suggestedLabel: '',
  ),
];

/// Encontra o template pelo nome do provedor (sem diferenciar maiúsculas).
ProviderTemplate? templateForProvider(String provider) {
  final normalized = provider.trim().toLowerCase();
  for (final template in kProviderTemplates) {
    if (template.name.toLowerCase() == normalized) return template;
  }
  return null;
}
