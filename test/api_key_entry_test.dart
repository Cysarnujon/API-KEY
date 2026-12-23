import 'package:api_key_manager/models/api_key_entry.dart';
import 'package:api_key_manager/models/provider_template.dart';
import 'package:flutter_test/flutter_test.dart';

ApiKeyEntry entry({
  String secret = 'sk-proj-abcdefgh8xR9',
  DateTime? expiresAt,
}) {
  return ApiKeyEntry(
    id: '1',
    provider: 'OpenAI',
    label: 'GPT — produção',
    secret: secret,
    category: 'AI',
    createdAt: DateTime(2026, 12, 23),
    expiresAt: expiresAt,
  );
}

void main() {
  group('maskedSecret', () {
    test('mostra prefixo e últimos 4 caracteres', () {
      expect(entry().maskedSecret, 'sk-proj-...8xR9');
    });

    test('mascara chaves curtas por completo', () {
      expect(entry(secret: 'abc123').maskedSecret, '••••••••');
    });

    test('funciona sem hífens', () {
      expect(entry(secret: 'AIzaSy1234567mNp').maskedSecret, 'AIza...7mNp');
    });
  });

  group('expiryStatus', () {
    final now = DateTime(2026, 12, 23);

    test('sem data de expiração', () {
      expect(entry().expiryStatus(now), ExpiryStatus.none);
    });

    test('expirando em até 30 dias', () {
      final e = entry(expiresAt: DateTime(2027, 1, 10));
      expect(e.expiryStatus(now), ExpiryStatus.expiringSoon);
    });

    test('vencida', () {
      final e = entry(expiresAt: DateTime(2026, 12, 1));
      expect(e.expiryStatus(now), ExpiryStatus.expired);
      expect(e.isActive, isFalse);
    });

    test('longe de expirar', () {
      final e = entry(expiresAt: DateTime(2027, 12, 23));
      expect(e.expiryStatus(now), ExpiryStatus.ok);
    });
  });

  test('JSON roundtrip preserva os campos', () {
    final original = entry(expiresAt: DateTime(2027, 6, 1));
    final restored = ApiKeyEntry.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.provider, original.provider);
    expect(restored.secret, original.secret);
    expect(restored.category, original.category);
    expect(restored.expiresAt, original.expiresAt);
  });

  test('templates conhecidos têm prefixo esperado', () {
    final openAi = templateForProvider('openai');
    expect(openAi, isNotNull);
    expect(openAi!.secretMatchesPrefix('sk-proj-xyz'), isTrue);
    expect(openAi.secretMatchesPrefix('ghp_xyz'), isFalse);
    expect(templateForProvider('Desconhecido'), isNull);
  });
}
