import 'package:api_key_manager/services/update_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('compareVersions', () {
    test('versões iguais', () {
      expect(compareVersions('1.1.0', '1.1.0'), 0);
    });

    test('versão mais nova e mais antiga', () {
      expect(compareVersions('1.2.0', '1.1.9'), greaterThan(0));
      expect(compareVersions('1.0.9', '1.1.0'), lessThan(0));
      expect(compareVersions('2.0.0', '1.9.9'), greaterThan(0));
    });

    test('partes faltantes valem zero', () {
      expect(compareVersions('1.1', '1.1.0'), 0);
      expect(compareVersions('1.1.1', '1.1'), greaterThan(0));
    });
  });

  group('isUpdateAvailable', () {
    UpdateInfo info(String version, int build) => UpdateInfo(
      version: version,
      build: build,
      apkUrl: 'https://example.com/app-release.apk',
      notes: '',
    );

    test('mesma versão e build: sem atualização', () {
      expect(
        isUpdateAvailable(
          info(kAppVersion, kAppBuild),
        ),
        isFalse,
      );
    });

    test('versão maior: atualização disponível', () {
      expect(isUpdateAvailable(info('9.9.9', 1)), isTrue);
    });

    test('mesma versão, build maior: atualização disponível', () {
      expect(
        isUpdateAvailable(info(kAppVersion, kAppBuild + 1)),
        isTrue,
      );
    });

    test('versão menor: sem atualização', () {
      expect(isUpdateAvailable(info('0.0.1', 999)), isFalse);
    });
  });

  group('UpdateInfo.fromJson', () {
    test('lê o manifesto completo', () {
      final info = UpdateInfo.fromJson({
        'version': '1.2.0',
        'build': 3,
        'apk_url': 'https://example.com/app-release.apk',
        'notes': 'Novidades',
      });
      expect(info.version, '1.2.0');
      expect(info.build, 3);
      expect(info.notes, 'Novidades');
    });

    test('manifesto inválido lança FormatException', () {
      expect(
        () => UpdateInfo.fromJson({'build': 3}),
        throwsFormatException,
      );
    });
  });
}
