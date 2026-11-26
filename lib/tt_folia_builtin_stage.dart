import 'dart:async';
import 'tt_silent_recovery.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';
import 'cover_cache_manager.dart';
import 'tt_audio_spectrum.dart';
import 'tt_concert_acoustics.dart';
import 'tt_concert_palette.dart';
import 'tt_app_typography.dart';
import 'tt_mv_lyric_artwork.dart';
import 'tt_mv_artwork_source.dart';
import 'tt_mv_display_preferences.dart';
import 'tt_concert_video.dart';
import 'tt_folia_stage_assets.dart';
import 'tt_folia_evidence.dart';
import 'tt_folia_images.dart';
import 'tt_folia_control_style.dart';
import 'tt_playback_theme.dart';
import 'tt_player.dart'
    show LyricLine, LyricWord, TTPlayer, ttCleanLyricAuxiliaryText;
import 'tt_word_synced_lyrics.dart';
import 'tt_concert_mode_integration.dart';

double _seconds(Duration time) => time.inMicroseconds / 1e6;

List<Map<String, Object?>> ttFoliaStageDocument(List<LyricLine> lines) {
  List<Map<String, Object>> words(List<LyricWord> source, Duration end) => [
    for (final (index, word) in source.indexed)
      {
        'text': word.text,
        'startTime': _seconds(word.time),
        'endTime': math.max(
          _seconds(word.time) + .001,
          _seconds(
            word.explicitEnd ??
                (index + 1 < source.length ? source[index + 1].time : end),
          ),
        ),
      },
  ];
  return [
    for (final (index, line) in lines.indexed)
      (() {
        final end =
            line.end ??
            (index + 1 < lines.length
                ? lines[index + 1].time
                : line.time + const Duration(seconds: 3));
        final voices = [
          for (final voice in line.backgroundVoices)
            {
              'text': voice.text,
              'startTime': _seconds(voice.time),
              'endTime': _seconds(voice.end ?? end),
              'words': words(voice.words, voice.end ?? end),
              'agentId': voice.agentId,
              'translation': ttCleanLyricAuxiliaryText(voice.translation),
              'romanization': ttCleanLyricAuxiliaryText(voice.romanization),
            },
        ];
        return <String, Object?>{
          'id': 'line-$index',
          'startTime': _seconds(line.time),
          'endTime': math.max(_seconds(line.time) + .001, _seconds(end)),
          'fullText': TTWordSyncedLyrics.cleanText(line.text),
          'words': words(line.words, end),
          'translation': ttCleanLyricAuxiliaryText(line.translation),
          'romanization': ttCleanLyricAuxiliaryText(line.romanization),
          'agentId': line.agentId,
          if (voices.isNotEmpty) 'backgroundVocal': voices.first,
          if (voices.isNotEmpty) 'backgroundVocals': voices,
        };
      })(),
  ];
}

class TTFoliaBuiltinStage extends StatefulWidget {
  const TTFoliaBuiltinStage({
    super.key,
    required this.theme,
    required this.clock,
    required this.lines,
    required this.index,
    required this.title,
    required this.artist,
    required this.trackKey,
    required this.cover,
    required this.offset,
    required this.fontScale,
    required this.translation,
    required this.playing,
    required this.animate,
    required this.sample,
    this.concertHudTop = 0,
    this.audition = false,
    required this.fallback,
    this.bands,
    this.seek,
    this.onTuning,
    this.album = '',
    this.duration = Duration.zero,
    this.songData,
    this.artworkSeed,
  });
  final TTPlaybackTheme theme;
  final ValueListenable<Duration> clock;
  final List<LyricLine> lines;
  final int index, offset;
  final String title, artist, trackKey, cover;
  final String album;
  final Duration duration;
  final Map<String, String>? songData;
  final Color? artworkSeed;
  final double fontScale;
  final bool translation, playing, animate, sample;
  final double concertHudTop;
  final bool audition;
  final List<double>? bands;
  final ValueChanged<int>? seek;
  final Widget fallback;
  final ValueChanged<Map<String, Object?>>? onTuning;
  @override
  State<TTFoliaBuiltinStage> createState() => _BuiltinState();
}

class _BuiltinState extends State<TTFoliaBuiltinStage>
    with WidgetsBindingObserver, WindowListener {
  static Future<WebViewEnvironment>? _environment;
  static bool _stadiumEntered = false;

  // 演唱会模式集成
  late TTConcertModeIntegration _concertIntegration;
  Timer? _concertUpdateTimer;
  static Future<WebViewEnvironment> _openEnvironment() async {
    if ((await WebViewEnvironment.getAvailableVersion())?.isNotEmpty != true) {
      throw StateError('WebView2 unavailable');
    }
    final folder = await getApplicationSupportDirectory();
    return WebViewEnvironment.create(
      settings: WebViewEnvironmentSettings(
        userDataFolder: '${folder.path}/folia_lyrics_webview',
        additionalBrowserArguments: '--autoplay-policy=no-user-gesture-required',
      ),
    );
  }

  TTFoliaStageAssets? assets;
  WebViewEnvironment? environment;
  InAppWebViewController? controller;
  TTAudioSpectrumController? spectrum;
  Timer? timeout;
  TTFoliaEvidence? evidence;
  String? requested;
  late String trackToken = ttFoliaTrackToken(widget.trackKey);
  final stopwatch = Stopwatch()..start();
  int generation = 0,
      coverGeneration = 0,
      lastSent = -100000,
      lastPosition = -100000;
  bool foreground = true, minimized = false, windowShown = true;
  int windowRevision = 0;
  bool ready = false, failed = false, sending = false, scheduled = false;
  bool sendDoc = true, sendSettings = true, sendCover = true, sendClock = true;
  String? coverData;
  String? videoName;
  bool videoLoop = false;
  bool? sessionVideoDemand;
  int? pendingVideoRevision;
  int videoRevision = 0;
  bool ownsConcertAudio = false;
  int listenerEpoch = 0;
  final concertOwner = Object();
  TTMvLyricArtwork? concertArtwork;
  ValueListenable<double>? concertVolume;

  void _initConcertMode() {
    _concertIntegration = TTConcertModeIntegration();

    // 定期更新演唱会模式的播放状态（从 widget 参数读取）
    _concertUpdateTimer = Timer.periodic(Duration(milliseconds: 100), (_) {
      if (_concertIntegration.enabled) {
        _concertIntegration.updatePlaybackState(
          currentTime: widget.clock.value,
          duration: widget.duration,
          isPlaying: widget.playing,
        );

        // 更新主题配色
        if (widget.artworkSeed != null) {
          _concertIntegration.updateThemeColor(widget.artworkSeed!);
        }
      }
    });
  }

  void _disposeConcertMode() {
    _concertUpdateTimer?.cancel();
    _concertIntegration.dispose();
  }

  void bindConcertVolume() {
    final next = widget.theme.preset.stadiumLive && acceptsListener
        ? TTPlayer.instanceIfCreated?.volume
        : null;
    if (identical(next, concertVolume)) return;
    concertVolume?.removeListener(concertVolumeChanged);
    concertVolume = next;
    next?.addListener(concertVolumeChanged);
    sendSettings = true;
  }

  void concertVolumeChanged() {
    sendSettings = true;
    schedule();
  }

  void paletteChanged() {
    sendSettings = true;
    schedule();
  }

  void syncConcertPalette() {
    if (!widget.theme.preset.concertStage) {
      concertArtwork?.dispose();
      concertArtwork = null;
      return;
    }
    concertArtwork ??= TTMvLyricArtwork()..addListener(paletteChanged);
    concertArtwork!.sync(
      playingSong: widget.theme.tint != null || widget.artworkSeed != null
          ? null
          : {
              ...?widget.songData,
              if (widget.cover.isNotEmpty) 'coverUrl': widget.cover,
            },
    );
  }

  bool get isLiveConcert =>
      widget.theme.preset.concertStage &&
      !widget.sample &&
      widget.songData != null;

  bool get acceptsListener =>
      isLiveConcert ||
      (widget.audition &&
          widget.sample &&
          widget.onTuning != null &&
          widget.theme.preset.stadiumLive);

  void releaseConcertAudio() {
    if (!ownsConcertAudio) return;
    listenerEpoch++;
    ownsConcertAudio = false;
    unawaited(TTPlayer.instance.setConcertListener(concertOwner, null));
  }

  void unbindVideo() {
    videoRevision++;
    pendingVideoRevision = null;
    assets?.unbindVideo(videoName);
    videoName = null;
    videoLoop = false;
  }

  static bool configuredVideo(TTFoliaBuiltinStage stage) {
    if (!stage.theme.preset.concertStage) return false;
    final tuning = stage.theme.tuning;
    final venue = tuning['venue'] ?? stage.theme.preset.initialConcertVenue;
    if (venue == 'msgSphere') return tuning['screen'] != 'lyrics';
    if (venue == 'hangzhouLotus' && tuning['lotusSports'] == true) return false;
    return tuning['screen'] == 'mv' || tuning['sideScreen'] == 'mv';
  }

  bool get wantsVideo => widget.theme.preset.concertStage &&
      (sessionVideoDemand ?? configuredVideo(widget));

  Future<void> refreshVideo() async {
    unbindVideo();
    final current = assets, revision = videoRevision;
    sendSettings = true;
    schedule();
    if (current == null || !wantsVideo || !active) return;
    pendingVideoRevision = revision;
    final local = widget.theme.preset.stadiumLive
        ? widget.theme.tuning['localMvFile']
        : null;
    final song = widget.songData == null
        ? null
        : Map<String, String>.from(widget.songData!);
    final title = widget.title,
        artist = widget.artist,
        durationMs = widget.duration.inMilliseconds;
    TTConcertVideo? video;
    try {
      video = local is String
          ? await TTConcertVideo.fromSong({'localMvPath': local})
          : isLiveConcert
          ? await TTConcertVideo.fromSong(song)
          : null;
      if (video == null && local is! String && isLiveConcert) {
        final source = await ttResolveMvArtwork(
          title: title,
          artist: artist,
          durationMs: durationMs,
          song: song,
        ).timeout(const Duration(seconds: 18));
        if (source != null) {
          video = TTConcertVideo.fromResolved(
            source.url,
            headers: source.httpHeaders,
            loop: true,
          );
        }
      }
    } catch (_) {
      video?.dispose();
      video = null;
    }
    if (pendingVideoRevision == revision) pendingVideoRevision = null;
    if (!mounted ||
        revision != videoRevision ||
        !identical(current, assets) ||
        video == null ||
        !active) {
      video?.dispose();
      return;
    }
    videoLoop = video.loop;
    videoName = current.bindVideo(video);
    sendSettings = true;
    schedule();
  }

  bool get accessibleMotion =>
      widget.animate &&
      widget.theme.motion &&
      !MediaQuery.disableAnimationsOf(context);
  bool get active =>
      foreground &&
      windowShown &&
      !minimized &&
      TickerMode.valuesOf(context).enabled;
  static bool stageVisible(AppLifecycleState? state) =>
      state == null ||
      state == AppLifecycleState.resumed ||
      state == AppLifecycleState.inactive;
  bool get run => active && accessibleMotion && widget.playing;
  int get position => widget.clock.value.inMilliseconds - widget.offset;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    foreground = stageVisible(lifecycle);
    if (Platform.isWindows) {
      windowManager.addListener(this);
      unawaited(readWindowVisibility());
    }
    widget.clock.addListener(tick);
    bindConcertVolume();
    TTAppTypography.family.addListener(fontChanged);
    TTMvDisplayPreferences.instance.addListener(videoDisplayChanged);
    if (widget.theme.preset.concertStage) {
      unawaited(
        TTMvDisplayPreferences.instance.load().catchError((Object _) {}),
      );
    }
    syncConcertPalette();
    unawaited(open());
    if (_usesCover(widget.theme.preset)) unawaited(loadCover());

    // 🎭 演唱会模式集成 - 初始化
    if (widget.theme.preset.concertStage) {
      _initConcertMode();
    }
  }

  void fontChanged() {
    if (widget.theme.preset.concertStage) paletteChanged();
  }

  void videoDisplayChanged() {
    if (widget.theme.preset.concertStage) {
      sendSettings = true;
      schedule();
    }
  }

  Future<void> open() async {
    final ticket = ++generation;
    try {
      if (!Platform.isWindows) throw UnsupportedError('Windows stage');
      final env = await (_environment ??= _openEnvironment().onError<Object>((
        error,
        stack,
      ) {
        _environment = null;
        Error.throwWithStackTrace(error, stack);
      }));
      if (!mounted || ticket != generation) return;
      final bundle = await TTFoliaStageAssets.acquire();
      if (!mounted || ticket != generation) {
        bundle.release();
        return;
      }
      setState(() {
        environment = env;
        assets = bundle;
      });
      if (isLiveConcert || widget.theme.tuning['localMvFile'] is String) {
        unawaited(refreshVideo());
      }
      timeout = Timer(const Duration(seconds: 20), () {
        if (!ready) fail();
      });
    } catch (_) {
      if (mounted && ticket == generation) fail();
    }
  }

  static bool _usesCover(TTThemePreset preset) =>
      !preset.concertStage || preset.stadiumLive;

  Future<void> loadCover() async {
    final ticket = ++coverGeneration;
    coverData = null;
    sendCover = true;
    schedule();
    final source = widget.cover;
    if (source.isEmpty) return;
    ui.Codec? codec;
    ui.Image? image;
    try {
      final uri = Uri.tryParse(source);
      final File file;
      if (uri?.scheme == 'http' || uri?.scheme == 'https') {
        file = await CoverCacheManager.instance
            .getSingleFile(
              source,
              key: CoverCacheManager.stableCoverKeyFromUrl(source),
              headers: CoverCacheManager.httpHeadersForCoverUrl(source),
            )
            .timeout(const Duration(seconds: 8));
      } else {
        file = File(uri?.scheme == 'file' ? uri!.toFilePath() : source);
      }
      if (!mounted ||
          ticket != coverGeneration ||
          await file.length() > 24 * 1024 * 1024) {
        return;
      }
      codec = await ui.instantiateImageCodec(
        await file.readAsBytes(),
        targetWidth: widget.theme.preset.stadiumLive ? 960 : 480,
        allowUpscaling: false,
      );
      image = (await codec.getNextFrame()).image;
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      if (!mounted ||
          ticket != coverGeneration ||
          png == null ||
          png.lengthInBytes > 3 * 1024 * 1024) {
        return;
      }
      coverData =
          'data:image/png;base64,${base64Encode(png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes))}';
      sendCover = true;
      schedule();
    } catch (_) {
      return;
    } finally {
      image?.dispose();
      codec?.dispose();
    }
  }

  void fail() {
    if (!mounted || failed) return;
    timeout?.cancel();
    ready = false;
    releaseConcertAudio();
    unbindVideo();
    stopEvidence();
    controller = null;
    spectrum?.setActive(false);
    assets?.release();
    assets = null;
    setState(() => failed = true);
  }

  void stopEvidence() {
    evidence?.cancel();
    evidence = null;
    requested = null;
  }

  void requestEvidence(InAppWebViewController host, List args) {
    if (!mounted ||
        !ready ||
        !identical(controller, host) ||
        args.length != 1 ||
        args.first is! Map) {
      return;
    }
    final data = args.first as Map;
    if (data['track'] != trackToken || data['kinds'] is! List) return;
    final kinds = [
      'beats',
      'stems',
    ].where((data['kinds'] as List).contains).toList();
    final mode = data['mode'];
    final song = widget.songData;
    if (song == null ||
        kinds.isEmpty ||
        widget.sample ||
        !active ||
        !accessibleMotion ||
        (mode != 'on' && mode != 'cached')) {
      stopEvidence();
      return;
    }
    final key = '$trackToken|$mode|${kinds.join(',')}';
    if (key == requested) return;
    stopEvidence();
    requested = key;
    final task = evidence = TTFoliaEvidence(), token = trackToken;
    unawaited(
      task.run(
        song: Map.of(song),
        mode: mode,
        kinds: kinds,
        duration: widget.duration,
        onData: (kind, value) async {
          if (!mounted ||
              !ready ||
              !identical(evidence, task) ||
              !identical(controller, host)) {
            return;
          }
          final message = jsonEncode([token, kind, value]);
          await host
              .evaluateJavascript(
                source: 'window.ttFolia.evidence(...$message)',
              )
              .timeout(const Duration(seconds: 6));
        },
      ),
    );
  }

  void tick() {
    final now = stopwatch.elapsedMilliseconds;
    if (!ready || (!active && !sendClock)) return;
    final interval = widget.theme.preset == TTThemePreset.folium52hz && run
        ? 32
        : 120;
    if (now - lastSent < interval && (position - lastPosition).abs() < 400) {
      return;
    }
    sendClock = true;
    schedule();
  }

  void schedule() {
    if (!ready || scheduled || sending) return;
    scheduled = true;
    scheduleMicrotask(() {
      scheduled = false;
      if (mounted && ready) unawaited(flush());
    });
  }

  void syncSpectrum() {
    final need =
        ready &&
        run &&
        !widget.sample &&
        widget.bands == null &&
        widget.theme.usesSpectrum;
    if (need) {
      (spectrum ??= TTAudioSpectrumController()).setActive(true);
    } else {
      spectrum?.setActive(false);
    }
  }

  Future<void> flush() async {
    final host = controller;
    if (!mounted || !ready || sending || host == null) return;
    sending = true;
    try {
      final commands = <String>[];
      void command(String name, List<Object?> args) =>
          commands.add('window.ttFolia.$name(...${jsonEncode(args)});');
      if (sendDoc) {
        sendDoc = false;
        command('document', [
          {
            'lines': ttFoliaStageDocument(widget.lines),
            'title': widget.title,
            'artist': widget.artist,
            'seed': trackToken,
            'album': widget.album,
            'duration': widget.duration > Duration.zero
                ? _seconds(widget.duration)
                : widget.lines.isEmpty
                ? 0
                : _seconds(widget.lines.last.end ?? widget.lines.last.time),
          },
        ]);
      }
      if (sendSettings) {
        sendSettings = false;
        String hex(Color color) =>
            '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
        command('settings', [
          {
            'mode': widget.theme.preset.name,
            'background': widget.theme.background.name,
            'color': hex(widget.theme.accent),
            'base': hex(widget.theme.base),
            'font': widget.fontScale,
            'translation': widget.translation,
            'reduced': !accessibleMotion,
            'k3': widget.theme.sonnet,
            'rings': widget.theme.rings.toJson(),
            'editable': widget.onTuning != null,
            'preview': widget.theme.preset.concertStage
                ? !acceptsListener
                : widget.sample || widget.songData == null,
            'enabled': active,
            if (widget.theme.preset.stadiumLive)
              'concertHudTop': widget.concertHudTop,
            if (widget.theme.preset.stadiumLive)
              'concertEntrance':
                  !_stadiumEntered && !widget.sample && widget.onTuning == null,
            if (widget.theme.preset.stadiumLive) 'listenerEpoch': listenerEpoch,
            if (widget.theme.preset.stadiumLive)
              'concertVolume': concertVolume?.value ?? 0.0,
            'tuning': widget.theme.preset.stadiumLive
                ? ({...widget.theme.tuning}..remove('localMvFile'))
                : widget.theme.tuning,
            if (videoName != null && widget.theme.preset.concertStage)
              'video': videoName,
            if (widget.theme.preset.concertStage) ...{
              'videoLoop': videoLoop,
              'videoFit': TTMvDisplayPreferences.instance.largeCover
                  ? 'cover'
                  : 'contain',
            },
            if (widget.theme.preset.concertStage)
              'wall': ttConcertPalette(
                widget.artworkSeed ?? concertArtwork?.value,
                customTint: widget.theme.tint == null ? null : widget.theme.accent,
              ),
            if (widget.onTuning != null)
              'controls': ttFoliaControlStyle(context),
          },
        ]);
      }
      if (sendCover) {
        sendCover = false;
        command('cover', [coverData]);
      }
      if (sendClock) {
        sendClock = false;
        lastSent = stopwatch.elapsedMilliseconds;
        lastPosition = position;
        command('clock', [
          position / 1000,
          widget.index,
          run,
          widget.offset / 1000,
        ]);
        final levels = widget.bands ?? spectrum?.bands;
        if (run && levels != null && levels.isNotEmpty) {
          command('bands', [levels]);
        }
      }
      if (commands.isNotEmpty) {
        await host
            .evaluateJavascript(source: commands.join())
            .timeout(const Duration(seconds: 6));
      }
    } catch (_) {
      if (mounted && identical(host, controller)) fail();
    } finally {
      sending = false;
      if (mounted && (sendDoc || sendSettings || sendCover || sendClock)) {
        schedule();
      }
    }
  }

  void connected() {
    if (!mounted || ready || failed || controller == null) return;
    timeout?.cancel();
    setState(() => ready = true);
    syncSpectrum();
    schedule();
  }

  @override
  void didUpdateWidget(TTFoliaBuiltinStage old) {
    super.didUpdateWidget(old);
    final wantedBefore = old.theme.preset.concertStage &&
        (sessionVideoDemand ?? configuredVideo(old));
    if (old.theme.preset != widget.theme.preset ||
        old.theme.tuning['venue'] != widget.theme.tuning['venue'] ||
        old.theme.tuning['screen'] != widget.theme.tuning['screen'] ||
        old.theme.tuning['lotusSports'] != widget.theme.tuning['lotusSports'] ||
        old.theme.tuning['sideScreen'] != widget.theme.tuning['sideScreen']) {
      sessionVideoDemand = null;
    }
    bindConcertVolume();
    if (old.audition != widget.audition) listenerEpoch++;
    if (!acceptsListener) releaseConcertAudio();
    if (old.theme != widget.theme ||
        old.trackKey != widget.trackKey ||
        old.cover != widget.cover ||
        old.artworkSeed != widget.artworkSeed ||
        !identical(old.songData, widget.songData)) {
      syncConcertPalette();
    }
    if (old.artworkSeed != widget.artworkSeed) paletteChanged();
    if (old.trackKey != widget.trackKey ||
        old.theme.preset.concertStage != widget.theme.preset.concertStage ||
        old.sample != widget.sample ||
        wantedBefore != wantsVideo ||
        (widget.theme.preset.stadiumLive &&
            old.theme.tuning['localMvFile'] !=
                widget.theme.tuning['localMvFile']) ||
        (isLiveConcert &&
            const [
              'mvPath',
              'mvUrl',
              'videoPath',
              'localMvPath',
            ].any((key) => old.songData?[key] != widget.songData?[key]))) {
      if (old.theme.preset != widget.theme.preset ||
          old.sample != widget.sample) {
        releaseConcertAudio();
      }
      if (widget.theme.preset.concertStage ||
          videoName != null ||
          old.theme.preset.concertStage) {
        unawaited(refreshVideo());
      }
    }
    if (old.trackKey != widget.trackKey) {
      trackToken = ttFoliaTrackToken(widget.trackKey);
      listenerEpoch++;
      sendSettings = true;
      stopEvidence();
    }
    if (old.clock != widget.clock) {
      old.clock.removeListener(tick);
      widget.clock.addListener(tick);
    }
    if (!identical(old.lines, widget.lines) ||
        old.trackKey != widget.trackKey ||
        old.title != widget.title ||
        old.artist != widget.artist ||
        old.album != widget.album ||
        old.duration != widget.duration) {
      sendDoc = true;
    }
    if (_usesCover(widget.theme.preset) &&
        (old.cover != widget.cover || !_usesCover(old.theme.preset))) {
      unawaited(loadCover());
    }
    if (old.concertHudTop != widget.concertHudTop ||
        old.audition != widget.audition ||
        (old.onTuning == null) != (widget.onTuning == null) ||
        old.theme != widget.theme ||
        old.fontScale != widget.fontScale ||
        old.translation != widget.translation ||
        old.animate != widget.animate ||
        old.sample != widget.sample ||
        (old.songData == null) != (widget.songData == null)) {
      sendSettings = true;
    }
    sendClock = true;
    syncSpectrum();
    schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!active) {
      releaseConcertAudio();
      unbindVideo();
    } else if (videoName == null && pendingVideoRevision == null && wantsVideo) {
      unawaited(refreshVideo());
    }
    sendSettings = true;
    sendClock = true;
    syncSpectrum();
    schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final visible = stageVisible(state);
    if (foreground == visible) return;
    foreground = visible;
    visibilityChanged();
  }

  Future<void> readWindowVisibility() async {
    final revision = windowRevision;
    try {
      final state = await Future.wait([
        windowManager.isVisible(),
        windowManager.isMinimized(),
      ]);
      if (!mounted ||
          revision != windowRevision ||
          windowShown == state.first && minimized == state.last) {
        return;
      }
      windowShown = state.first;
      minimized = state.last;
      visibilityChanged();
    } catch (_) {
      return;
    }
  }

  @override
  void onWindowEvent(String eventName) {
    final previous = windowShown && !minimized;
    switch (eventName) {
      case 'hide':
        windowShown = false;
      case 'show':
        windowShown = true;
      case 'minimize':
        minimized = true;
      case 'restore' || 'maximize' || 'unmaximize':
        minimized = false;
      default:
        return;
    }
    windowRevision++;
    if (previous != (windowShown && !minimized)) visibilityChanged();
  }

  void visibilityChanged() {
    if (!active) {
      releaseConcertAudio();
      unbindVideo();
    } else if (videoName == null && pendingVideoRevision == null && wantsVideo) {
      unawaited(refreshVideo());
    }
    sendSettings = true;
    sendClock = true;
    syncSpectrum();
    schedule();
  }

  @override
  void dispose() {
    // 🎭 演唱会模式集成 - 清理
    if (widget.theme.preset.concertStage) {
      _disposeConcertMode();
    }

    generation++;
    coverGeneration++;
    timeout?.cancel();
    ready = false;
    releaseConcertAudio();
    unbindVideo();
    stopEvidence();
    controller = null;
    widget.clock.removeListener(tick);
    concertVolume?.removeListener(concertVolumeChanged);
    TTAppTypography.family.removeListener(fontChanged);
    TTMvDisplayPreferences.instance.removeListener(videoDisplayChanged);
    concertArtwork?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    if (Platform.isWindows) windowManager.removeListener(this);
    spectrum?.dispose();
    assets?.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = assets?.page;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!ready)
          KeyedSubtree(
            key: const ValueKey('tt-folia-stage-fallback'),
            child: widget.fallback,
          ),
        if (failed)
          TTSilentRecovery(operation: ('folia-stage', runtimeType), recover: () async {
            setState(() => failed = false);
            sendDoc = sendSettings = sendCover = sendClock = true;
            await open();
          },
          ),
        if (page != null)
          Opacity(
            opacity: ready ? 1 : 0,
            child: InAppWebView(
              key: ValueKey(page),
              webViewEnvironment: environment,
              initialUrlRequest: URLRequest(url: WebUri(page.toString())),
              initialSettings: InAppWebViewSettings(
                useShouldOverrideUrlLoading: true,
                disableContextMenu: true,
                supportMultipleWindows: false,
                javaScriptCanOpenWindowsAutomatically: false,
                isInspectable: false,
              ),
              shouldOverrideUrlLoading: (_, action) async =>
                  action.request.url?.toString() == page.toString()
                  ? NavigationActionPolicy.ALLOW
                  : NavigationActionPolicy.CANCEL,
              onCreateWindow: (_, _) async => false,
              onWebViewCreated: (view) {
                if (!mounted || assets?.page != page || failed) return;
                controller = view;
                view.addJavaScriptHandler(
                  handlerName: 'ttConcertVideoDemand',
                  callback: (args) {
                    if (!mounted || !ready || !identical(controller, view) ||
                        !widget.theme.preset.concertStage || args.length != 1 ||
                        args.first is! Map) {
                      return;
                    }
                    final data = args.first as Map;
                    if (data['track'] != trackToken || data['mode'] != widget.theme.preset.name ||
                        data['wanted'] is! bool) {
                      return;
                    }
                    final previous = wantsVideo;
                    sessionVideoDemand = data['wanted'] as bool;
                    if (previous != wantsVideo) unawaited(refreshVideo());
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttConcertEntered',
                  callback: (_) {
                    if (mounted &&
                        identical(controller, view) &&
                        active &&
                        widget.theme.preset.stadiumLive &&
                        !widget.sample &&
                        widget.onTuning == null) {
                      _stadiumEntered = true;
                    }
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttConcertListener',
                  callback: (args) async {
                    if (!mounted ||
                        !ready ||
                        !identical(controller, view) ||
                        !acceptsListener ||
                        !active ||
                        args.length != 1 ||
                        args.first is! Map) {
                      return 'dry';
                    }
                    final data = args.first as Map;
                    if (widget.theme.preset.stadiumLive &&
                        data['epoch'] != listenerEpoch) {
                      return 'waiting';
                    }
                    if (data['track'] != trackToken ||
                        !data.containsKey('pose')) {
                      return 'dry';
                    }
                    final pose = TTConcertAcoustics.fromPose(data['pose']);
                    if (data['pose'] != null && pose == null) return 'dry';
                    if (pose == null && !ownsConcertAudio) return 'dry';
                    final player = TTPlayer.instanceIfCreated;
                    if (player == null) return 'waiting';
                    ownsConcertAudio = pose != null;
                    return player.setConcertListener(concertOwner, pose);
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttFoliaImageRead',
                  callback: (args) async {
                    if (!mounted ||
                        !ready ||
                        !identical(controller, view) ||
                        args.length != 1 ||
                        args.first is! String) {
                      return null;
                    }
                    return TTFoliaImages.instance.read(args.first as String);
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttFoliaImageWrite',
                  callback: (args) async {
                    if (!mounted ||
                        !ready ||
                        !identical(controller, view) ||
                        widget.onTuning == null ||
                        args.length != 1 ||
                        args.first is! String) {
                      return null;
                    }
                    return TTFoliaImages.instance.store(args.first as String);
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttFoliaEvidence',
                  callback: (args) {
                    requestEvidence(view, args);
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttFoliaTuning',
                  callback: (args) {
                    if (!mounted ||
                        !ready ||
                        args.length != 1 ||
                        args.first is! Map) {
                      return;
                    }
                    final data = args.first as Map;
                    if (data['mode'] == widget.theme.preset.name) {
                      widget.onTuning?.call({
                        ...({...TTPlaybackTheme.decodeTuning(data['values'])}..remove('localMvFile')),
                        if (widget.theme.preset.stadiumLive &&
                            widget.theme.tuning['localMvFile'] is String)
                          'localMvFile': widget.theme.tuning['localMvFile'],
                      });
                    }
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttFoliaReady',
                  callback: (_) {
                    if (identical(controller, view)) connected();
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttFoliaFailure',
                  callback: (_) {
                    if (identical(controller, view)) fail();
                  },
                );
                view.addJavaScriptHandler(
                  handlerName: 'ttFoliaSeek',
                  callback: (args) {
                    if (!mounted ||
                        !ready ||
                        args.length != 1 ||
                        args.first is! num) {
                      return;
                    }
                    final seconds = (args.first as num).toDouble();
                    if (!seconds.isFinite) return;
                    final index = widget.lines.indexWhere(
                      (line) => (_seconds(line.time) - seconds).abs() < .001,
                    );
                    if (index >= 0) widget.seek?.call(index);
                  },
                );
              },
              onLoadStop: (view, _) async {
                try {
                  if (await view.evaluateJavascript(
                            source: 'typeof window.ttFolia === "object"',
                          ) ==
                          true &&
                      identical(controller, view)) {
                    connected();
                  }
                } catch (_) {
                  if (mounted && identical(controller, view)) fail();
                }
              },
              onReceivedError: (view, request, _) {
                if (request.isForMainFrame == true &&
                    identical(controller, view)) {
                  fail();
                }
              },
            ),
          ),
      ],
    );
  }
}
