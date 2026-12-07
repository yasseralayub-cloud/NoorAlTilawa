
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adhkar_content.dart';
import 'adhkar_source.dart';

const adhkarManifestUrl =
    'https://raw.githubusercontent.com/yasseralayub-cloud/NoorAlTilawah/main/manifest.json';

const _adhkarId = 'noor-adhkar';
const _embeddedVersion = '1';
const _markerName = 'installed.json';
const _lastCheckKey = 'adhkar_last_update_check';
const _maxManifestBytes = 16 * 1024;
const _maxContentFileBytes = 2 * 1024 * 1024;

class AdhkarUpdateException implements Exception {
  const AdhkarUpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AdhkarRemoteFile {
  const AdhkarRemoteFile({
    required this.name,
    required this.url,
    required this.sha256,
    required this.bytes,
  });

  final String name;
  final Uri url;
  final String sha256;
  final int bytes;

  factory AdhkarRemoteFile.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final urlText = json['url'];
    final hash = json['sha256'];
    final bytes = json['bytes'];

    if (name is! String ||
        urlText is! String ||
        hash is! String ||
        bytes is! int) {
      throw const FormatException('Invalid file specification');
    }

    if (name != 'adhkar.json' && name != 'sources.json') {
      throw const FormatException('Unexpected content filename');
    }

    final uri = Uri.tryParse(urlText);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'raw.githubusercontent.com' ||
        uri.path != '/yasseralayub-cloud/NoorAlTilawah/main/$name') {
      throw const FormatException('Untrusted content URL');
    }

    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(hash) ||
        bytes <= 0 ||
        bytes > _maxContentFileBytes) {
      throw const FormatException('Invalid file checksum or size');
    }

    return AdhkarRemoteFile(
      name: name,
      url: uri,
      sha256: hash,
      bytes: bytes,
    );
  }
}

class AdhkarRemoteManifest {
  const AdhkarRemoteManifest({
    required this.version,
    required this.files,
  });

  final String version;
  final List<AdhkarRemoteFile> files;

  int get totalBytes => files.fold(0, (sum, file) => sum + file.bytes);

  AdhkarRemoteFile file(String name) =>
      files.firstWhere((file) => file.name == name);

  factory AdhkarRemoteManifest.fromJson(Map<String, dynamic> json) {
    if (json['id'] != _adhkarId) {
      throw const FormatException('Unknown content package');
    }

    final version = json['version'];
    final rawFiles = json['files'];

    if (version is! String ||
        !RegExp(r'^\d+(?:\.\d+)*$').hasMatch(version) ||
        rawFiles is! List ||
        rawFiles.length != 2) {
      throw const FormatException('Invalid content manifest');
    }

    final files = rawFiles.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid file entry');
      }
      return AdhkarRemoteFile.fromJson(item);
    }).toList();

    final names = files.map((file) => file.name).toSet();
    if (names.length != 2 ||
        !names.contains('adhkar.json') ||
        !names.contains('sources.json')) {
      throw const FormatException('Manifest must contain both content files');
    }

    return AdhkarRemoteManifest(version: version, files: files);
  }
}

class InstalledAdhkarContent {
  const InstalledAdhkarContent({
    required this.version,
    required this.directory,
  });

  final String version;
  final Directory directory;

  File file(String name) => File(p.join(directory.path, name));
}

enum AdhkarUpdateStatus {
  upToDate,
  updateAvailable,
  notChecked,
}

class AdhkarUpdateInfo {
  const AdhkarUpdateInfo({
    required this.status,
    required this.installedVersion,
    this.remoteVersion,
  });

  final AdhkarUpdateStatus status;
  final String? installedVersion;
  final String? remoteVersion;
}

class AdhkarUpdateService {
  AdhkarUpdateService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _client.close();
  }

  Future<Directory> get _root async {
    final base = await getApplicationSupportDirectory();
    return Directory(p.join(base.path, 'noor_adhkar'));
  }

  Future<Directory> _versionDirectory(String version) async {
    final root = await _root;
    return Directory(p.join(root.path, version));
  }

  Future<AdhkarRemoteManifest> fetchManifest() async {
    try {
      final response = await _client
          .get(Uri.parse(adhkarManifestUrl))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200 ||
          response.bodyBytes.length > _maxManifestBytes) {
        throw AdhkarUpdateException(
          'تعذر جلب بيان التحديث (${response.statusCode})',
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const AdhkarUpdateException('بيان التحديث غير صالح');
      }

      return AdhkarRemoteManifest.fromJson(decoded);
    } on AdhkarUpdateException {
      rethrow;
    } on FormatException catch (e) {
      throw AdhkarUpdateException('بيان التحديث غير صالح: ${e.message}');
    } catch (e) {
      throw AdhkarUpdateException('تعذر الاتصال بخادم التحديث: $e');
    }
  }

  Future<InstalledAdhkarContent?> installed() async {
    final root = await _root;
    if (!await root.exists()) return null;

    final versions = <Directory>[];
    await for (final entry in root.list()) {
      if (entry is Directory) versions.add(entry);
    }

    versions.sort((a, b) =>
        _compareVersions(p.basename(b.path), p.basename(a.path)));

    for (final directory in versions) {
      final result = await _readInstalled(directory);
      if (result != null) return result;
    }

    return null;
  }

  Future<InstalledAdhkarContent?> _readInstalled(
    Directory directory,
  ) async {
    try {
      final marker = File(p.join(directory.path, _markerName));
      if (!await marker.exists()) return null;

      final decoded = jsonDecode(await marker.readAsString());
      if (decoded is! Map<String, dynamic>) return null;

      final version = decoded['version'];
      final hashes = decoded['sha256'];

      if (version is! String ||
          version != p.basename(directory.path) ||
          hashes is! Map<String, dynamic>) {
        return null;
      }

      final adhkar = File(p.join(directory.path, 'adhkar.json'));
      final sources = File(p.join(directory.path, 'sources.json'));

      for (final entry in [
        ('adhkar.json', adhkar),
        ('sources.json', sources),
      ]) {
        final expectedHash = hashes[entry.$1];
        if (expectedHash is! String ||
            !await entry.$2.exists() ||
            await entry.$2.length() > _maxContentFileBytes) {
          return null;
        }

        final actualHash =
            await sha256.bind(entry.$2.openRead()).first;
        if (actualHash.toString() != expectedHash) return null;
      }

      await _validateFiles(adhkar, sources);

      return InstalledAdhkarContent(
        version: version,
        directory: directory,
      );
    } catch (_) {
      return null;
    }
  }

  Future<AdhkarUpdateInfo> checkForUpdate({
    bool force = false,
  }) async {
    final current = await installed();
    final preferences = await SharedPreferences.getInstance();

    if (!force) {
      final lastCheck = preferences.getInt(_lastCheckKey);
      if (lastCheck != null) {
        final elapsed =
            DateTime.now().difference(
              DateTime.fromMillisecondsSinceEpoch(lastCheck),
            );

        if (elapsed < const Duration(hours: 24)) {
          return AdhkarUpdateInfo(
            status: AdhkarUpdateStatus.notChecked,
            installedVersion: current?.version,
          );
        }
      }
    }

    final manifest = await fetchManifest();

    await preferences.setInt(
      _lastCheckKey,
      DateTime.now().millisecondsSinceEpoch,
    );

    final installedVersion = current?.version ?? _embeddedVersion;
final comparison = _compareVersions(
  manifest.version,
  installedVersion,
);

    return AdhkarUpdateInfo(
      status: comparison > 0
          ? AdhkarUpdateStatus.updateAvailable
          : AdhkarUpdateStatus.upToDate,
      installedVersion: current?.version,
      remoteVersion: manifest.version,
    );
  }

  Future<InstalledAdhkarContent> downloadAndInstall({
    void Function(int received, int total)? onProgress,
  }) async {
    final manifest = await fetchManifest();
    final current = await installed();

    final installedVersion = current?.version ?? _embeddedVersion;

if (_compareVersions(manifest.version, installedVersion) <= 0) {
  throw const AdhkarUpdateException('لا يوجد تحديث أحدث للتنزيل');
}

    final directory = await _versionDirectory(manifest.version);
    await directory.create(recursive: true);

    final hashes = <String, String>{};
    var received = 0;

    for (final spec in manifest.files) {
      final target = File(p.join(directory.path, spec.name));
      final response = await _client
          .get(spec.url)
          .timeout(const Duration(seconds: 45));

      if (response.statusCode != 200 ||
          response.bodyBytes.length != spec.bytes) {
        throw AdhkarUpdateException(
          'تعذر تنزيل الملف ${spec.name} بالحجم المتوقع',
        );
      }

      final digest = sha256.convert(response.bodyBytes).toString();
      if (digest != spec.sha256) {
        throw AdhkarUpdateException(
          'فشل التحقق من سلامة الملف ${spec.name}',
        );
      }

      await target.writeAsBytes(response.bodyBytes, flush: true);
      hashes[spec.name] = digest;
      received += spec.bytes;
      onProgress?.call(received, manifest.totalBytes);
    }

    final adhkar = File(p.join(directory.path, 'adhkar.json'));
    final sources = File(p.join(directory.path, 'sources.json'));

    await _validateFiles(adhkar, sources);

    final marker = File(p.join(directory.path, '$_markerName.tmp'));
    await marker.writeAsString(
      jsonEncode({
        'version': manifest.version,
        'sha256': hashes,
      }),
      flush: true,
    );

    await marker.rename(p.join(directory.path, _markerName));

    return InstalledAdhkarContent(
      version: manifest.version,
      directory: directory,
    );
  }

  Future<void> _validateFiles(File adhkar, File sources) async {
    final sourceCatalog = AdhkarSourceCatalog.parse(
      await sources.readAsString(),
    );

    final sourceTypes = {
      for (final source in sourceCatalog.sources)
        source.id: source.type,
    };

    AdhkarContent.parse(
      await adhkar.readAsString(),
      sources: sourceTypes,
    );
  }

  static int _compareVersions(String a, String b) {
    final left = a.split('.').map(int.parse).toList();
    final right = b.split('.').map(int.parse).toList();
    final length = left.length > right.length ? left.length : right.length;

    for (var i = 0; i < length; i++) {
      final x = i < left.length ? left[i] : 0;
      final y = i < right.length ? right[i] : 0;
      if (x != y) return x.compareTo(y);
    }

    return 0;
  }
}
