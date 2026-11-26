import 'dart:async';
import 'dart:io';

class TTConcertVideo {
  TTConcertVideo._(File file, this.length, this.mime)
    : _file = file,
      _source = null,
      _headers = const {},
      loop = true;
  TTConcertVideo._remote(this._source, this._headers, {required this.loop})
    : _file = null,
      length = 0,
      mime = 'video/mp4';
  final File? _file;
  final Uri? _source;
  final Map<String, String> _headers;
  final int length;
  final String mime;
  final bool loop;
  HttpClient? _client;
  bool _disposed = false;

  static bool _validRemote(Uri? source) =>
      source != null &&
      (source.scheme == 'https' || source.scheme == 'http') &&
      source.host.isNotEmpty &&
      source.userInfo.isEmpty &&
      !source.hasFragment;

  /// Only the native MV resolver can create a remote relay. The browser sees
  /// an opaque local media name, never an upstream URL or request headers.
  static TTConcertVideo? fromResolved(
    String url, {
    Map<String, String>? headers,
    bool loop = true,
  }) {
    final source = Uri.tryParse(url);
    if (!_validRemote(source)) return null;
    return TTConcertVideo._remote(
      source,
      Map.unmodifiable(headers ?? const <String, String>{}),
      loop: loop,
    );
  }

  void dispose() {
    _disposed = true;
    _client?.close(force: true);
    _client = null;
  }

  static const _types = {
    'mp4': 'video/mp4',
    'm4v': 'video/mp4',
    'webm': 'video/webm',
    'ogv': 'video/ogg',
    'mov': 'video/quicktime',
  };
  static Future<TTConcertVideo?> fromSong(Map<String, String>? song) async {
    if (song == null) return null;
    for (final key in ['localMvPath', 'mvPath', 'videoPath', 'mvUrl']) {
      final raw = song[key]?.trim();
      if (raw == null || raw.isEmpty) continue;
      try {
        final uri = Uri.tryParse(raw);
        if (uri?.scheme == 'file' && uri!.host.isNotEmpty) continue;
        final path = uri?.scheme == 'file' ? uri!.toFilePath() : raw;
        if (Platform.isWindows
            ? !RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(path)
            : !path.startsWith('/') || path.startsWith('//')) {
          continue;
        }
        final mime = _types[path.split('.').last.toLowerCase()];
        if (mime == null) continue;
        if (await FileSystemEntity.type(path, followLinks: false) !=
            FileSystemEntityType.file) {
          continue;
        }
        final file = File(path), length = await file.length();
        if (length > 0 && length <= 4 * 1024 * 1024 * 1024) {
          return TTConcertVideo._(file, length, mime);
        }
      } on FileSystemException {
        continue;
      } on ArgumentError {
        continue;
      } on UnsupportedError {
        continue;
      }
    }
    return null;
  }

  Future<void> serve(HttpRequest request) async {
    final response = request.response;
    if (_disposed) {
      response.statusCode = HttpStatus.gone;
      return;
    }
    if (request.method != 'GET' && request.method != 'HEAD') {
      response.statusCode = HttpStatus.methodNotAllowed;
      return;
    }
    if (_source != null) {
      await _serveRemote(request);
      return;
    }
    response.headers.set('content-type', mime);
    response.headers.set('accept-ranges', 'bytes');
    response.headers.set('cache-control', 'no-store');
    response.headers.set('x-content-type-options', 'nosniff');
    response.headers.set('cross-origin-resource-policy', 'same-origin');
    int start = 0, end = length - 1;
    final range = request.headers.value('range');
    if (range != null) {
      final match = RegExp(r'^bytes=(\d{0,12})-(\d{0,12})$').firstMatch(range);
      final first = int.tryParse(match?.group(1) ?? ''),
          last = int.tryParse(match?.group(2) ?? '');
      if (match == null ||
          (first == null && (last == null || last == 0)) ||
          (first != null &&
              (first >= length || (last != null && last < first)))) {
        response.statusCode = 416;
        response.headers.set('content-range', 'bytes */$length');
        return;
      }
      start = first ?? (length - last!).clamp(0, length - 1);
      end = first == null
          ? length - 1
          : (last ?? (length - 1)).clamp(start, length - 1);
      response.statusCode = 206;
      response.headers.set('content-range', 'bytes $start-$end/$length');
    }
    response.contentLength = end - start + 1;
    if (request.method != 'HEAD') {
      await response.addStream(_file!.openRead(start, end + 1));
    }
  }

  Future<void> _serveRemote(HttpRequest request) async {
    final downstream = request.response;
    final range = request.headers.value('range');
    if (range != null &&
        !RegExp(r'^bytes=(?:\d{1,12}-\d{0,12}|-\d{1,12})$').hasMatch(range)) {
      downstream.statusCode = HttpStatus.requestedRangeNotSatisfiable;
      return;
    }
    HttpClientRequest? pending;
    var committed = false, disconnected = false;
    unawaited(
      downstream.done.then<void>(
        (_) {
          disconnected = true;
          pending?.abort();
        },
        onError: (Object _) {
          disconnected = true;
          pending?.abort();
        },
      ),
    );
    try {
      final client = _client ??= (HttpClient()
        ..connectionTimeout = const Duration(seconds: 10)
        ..idleTimeout = const Duration(seconds: 12)
        ..autoUncompress = false);
      final original = _source!;
      var source = original;
      HttpClientResponse? upstream;
      for (var hop = 0; hop < 4; hop++) {
        if (_disposed || disconnected) return;
        pending = await client
            .openUrl(request.method, source)
            .timeout(const Duration(seconds: 10));
        pending.followRedirects = false;
        pending.headers.set('accept-encoding', 'identity');
        if (range != null) pending.headers.set('range', range);
        for (final entry in _headers.entries) {
          final name = entry.key.toLowerCase();
          if (const {
            'host',
            'range',
            'content-length',
            'accept-encoding',
          }.contains(name)) {
            continue;
          }
          if (source.host != original.host &&
              const {'authorization', 'cookie'}.contains(name)) {
            continue;
          }
          pending.headers.set(entry.key, entry.value);
        }
        upstream = await pending.close().timeout(const Duration(seconds: 12));
        if (!upstream.isRedirect) break;
        final location = upstream.headers.value('location');
        final next = location == null ? null : source.resolve(location);
        pending.abort();
        if (!_validRemote(next) || hop == 3) {
          downstream.statusCode = HttpStatus.badGateway;
          return;
        }
        source = next!;
      }
      if (_disposed || disconnected || upstream == null) return;
      if (upstream.statusCode != 200 && upstream.statusCode != 206) {
        downstream.statusCode = upstream.statusCode == 416 ? 416 : 502;
        final contentRange = upstream.headers.value('content-range');
        if (upstream.statusCode == 416 &&
            contentRange != null &&
            RegExp(r'^bytes \*/\d+$').hasMatch(contentRange)) {
          downstream.headers.set('content-range', contentRange);
        }
        pending?.abort();
        return;
      }
      final type = upstream.headers.contentType?.mimeType.toLowerCase();
      if (type != null &&
          !type.startsWith('video/') &&
          type != 'application/octet-stream' &&
          type != 'binary/octet-stream') {
        downstream.statusCode = HttpStatus.unsupportedMediaType;
        pending?.abort();
        return;
      }
      if (upstream.contentLength > 4 * 1024 * 1024 * 1024) {
        downstream.statusCode = HttpStatus.requestEntityTooLarge;
        pending?.abort();
        return;
      }
      downstream.statusCode = upstream.statusCode;
      downstream.headers.set(
        'content-type',
        type?.startsWith('video/') == true ? type! : mime,
      );
      downstream.headers.set('cache-control', 'no-store');
      downstream.headers.set('x-content-type-options', 'nosniff');
      downstream.headers.set('cross-origin-resource-policy', 'same-origin');
      downstream.headers.set('accept-ranges', 'bytes');
      final contentRange = upstream.headers.value('content-range');
      if (upstream.statusCode == 206) {
        if (contentRange == null ||
            !RegExp(r'^bytes \d+-\d+/\d+$').hasMatch(contentRange)) {
          downstream.statusCode = HttpStatus.badGateway;
          pending?.abort();
          return;
        }
        downstream.headers.set('content-range', contentRange);
      }
      if (upstream.contentLength >= 0) {
        downstream.contentLength = upstream.contentLength;
      }
      if (request.method == 'HEAD') {
        pending?.abort();
        return;
      }
      committed = true;
      // addStream provides backpressure; no entire-video buffer is retained.
      await downstream.addStream(upstream.timeout(const Duration(seconds: 15)));
    } catch (_) {
      pending?.abort();
      if (!committed && !disconnected) {
        downstream.statusCode = HttpStatus.badGateway;
      }
    }
  }
}
