import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Small file cache for successful GET responses so screens can show the last known data
/// while offline. Entries are partitioned per user and wiped on sign-out.
abstract class ResponseCache {
  Future<Object?> read(String userId, String key);
  Future<void> write(String userId, String key, Object? json);
  Future<void> clearUser(String userId);
}

class FileResponseCache implements ResponseCache {
  Directory? _root;

  Future<Directory> _dir(String userId) async {
    _root ??= Directory('${(await getApplicationSupportDirectory()).path}/api_cache');
    final safe = userId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final d = Directory('${_root!.path}/$safe');
    if (!d.existsSync()) await d.create(recursive: true);
    return d;
  }

  String _file(String key) => base64Url.encode(utf8.encode(key)).replaceAll('=', '');

  @override
  Future<Object?> read(String userId, String key) async {
    try {
      final f = File('${(await _dir(userId)).path}/${_file(key)}.json');
      if (!f.existsSync()) return null;
      return jsonDecode(await f.readAsString());
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String userId, String key, Object? json) async {
    try {
      final f = File('${(await _dir(userId)).path}/${_file(key)}.json');
      await f.writeAsString(jsonEncode(json), flush: false);
    } catch (_) {
      // Cache failures must never break a request.
    }
  }

  @override
  Future<void> clearUser(String userId) async {
    final d = await _dir(userId);
    if (d.existsSync()) await d.delete(recursive: true);
  }
}

class MemoryResponseCache implements ResponseCache {
  final Map<String, Object?> _m = {};
  @override
  Future<Object?> read(String userId, String key) async => _m['$userId|$key'];
  @override
  Future<void> write(String userId, String key, Object? json) async => _m['$userId|$key'] = json;
  @override
  Future<void> clearUser(String userId) async => _m.removeWhere((k, _) => k.startsWith('$userId|'));
}
