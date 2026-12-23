import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Versão atual do app.
///
/// FONTE ÚNICA no código: estes valores espelham o `version:` do
/// `pubspec.yaml` (formato `versão+build`). Ao lançar uma versão nova,
/// atualize os três lugares juntos: `pubspec.yaml`, estas constantes e
/// o `version.json` na raiz do repositório. O CI ainda sobrescreve o
/// versionCode do APK com um número crescente derivado da execução,
/// para o Android sempre reconhecer o APK novo como atualização.
const String kAppVersion = '1.1.0';
const int kAppBuild = 2;

/// Manifesto de atualização publicado no repositório.
const String kUpdateManifestUrl =
    'https://raw.githubusercontent.com/Cysarnujon/API-KEY/main/version.json';

/// Dados de uma versão disponível, vindos do `version.json`.
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.build,
    required this.apkUrl,
    required this.notes,
  });

  final String version;
  final int build;
  final String apkUrl;
  final String notes;

  factory UpdateInfo.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    final build = json['build'];
    final apkUrl = json['apk_url'];
    final notes = json['notes'];
    if (version is! String || version.isEmpty) {
      throw const FormatException('version.json sem "version" válido');
    }
    if (apkUrl is! String || apkUrl.isEmpty) {
      throw const FormatException('version.json sem "apk_url" válido');
    }
    return UpdateInfo(
      version: version,
      build: build is int ? build : int.tryParse('$build') ?? 0,
      apkUrl: apkUrl,
      notes: notes is String ? notes : '',
    );
  }
}

/// Resultado tipado da verificação de atualização.
sealed class UpdateCheckResult {
  const UpdateCheckResult();
}

/// O app já está na versão mais recente publicada.
class UpToDate extends UpdateCheckResult {
  const UpToDate();
}

/// Há uma versão mais nova disponível para baixar.
class UpdateAvailable extends UpdateCheckResult {
  const UpdateAvailable(this.info);

  final UpdateInfo info;
}

/// Não foi possível verificar (rede, manifesto inválido etc.).
class UpdateCheckError extends UpdateCheckResult {
  const UpdateCheckError(this.message);

  final String message;
}

/// Compara duas versões no formato `x.y.z` (partes faltantes valem 0).
/// Retorna > 0 se [a] é mais nova que [b], < 0 se é mais antiga, 0 se iguais.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v
      .split('.')
      .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
      .toList();
  final pa = parts(a);
  final pb = parts(b);
  final length = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < length; i++) {
    final va = i < pa.length ? pa[i] : 0;
    final vb = i < pb.length ? pb[i] : 0;
    if (va != vb) return va.compareTo(vb);
  }
  return 0;
}

/// Decide se o manifesto indica uma versão mais nova que a instalada.
bool isUpdateAvailable(
  UpdateInfo info, {
  String currentVersion = kAppVersion,
  int currentBuild = kAppBuild,
}) {
  final byVersion = compareVersions(info.version, currentVersion);
  if (byVersion != 0) return byVersion > 0;
  return info.build > currentBuild;
}

/// Busca o `version.json` no GitHub e compara com a versão atual.
///
/// Nunca lança exceção: qualquer falha vira [UpdateCheckError] com uma
/// mensagem amigável, para a UI só exibir e seguir funcionando.
Future<UpdateCheckResult> checkForUpdate({
  String manifestUrl = kUpdateManifestUrl,
  Duration timeout = const Duration(seconds: 15),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final request = await client.getUrl(Uri.parse(manifestUrl));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(timeout);
    if (response.statusCode != HttpStatus.ok) {
      return UpdateCheckError(
        'O servidor respondeu ${response.statusCode}. '
        'Tente de novo mais tarde.',
      );
    }
    final body = await response.transform(utf8.decoder).join().timeout(
      timeout,
    );
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      return const UpdateCheckError(
        'A resposta de atualização veio em formato inesperado.',
      );
    }
    final info = UpdateInfo.fromJson(decoded);
    return isUpdateAvailable(info) ? UpdateAvailable(info) : const UpToDate();
  } on SocketException {
    return const UpdateCheckError(
      'Sem conexão com a internet. Verifique a rede e tente de novo.',
    );
  } on TimeoutException {
    return const UpdateCheckError(
      'A verificação demorou demais. Tente de novo.',
    );
  } on FormatException {
    return const UpdateCheckError(
      'Não consegui ler as informações de atualização.',
    );
  } catch (_) {
    return const UpdateCheckError(
      'Não foi possível verificar atualizações agora.',
    );
  } finally {
    client.close(force: true);
  }
}
