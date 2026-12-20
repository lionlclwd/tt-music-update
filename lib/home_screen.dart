import 'tt_scroll_physics.dart';
import 'tt_scroll_quiet_gate.dart';
import 'tt_home_stable_sliver.dart';
import 'tt_playlist_popover.dart';
import 'tt_icons.dart';
import 'tt_panel_width_viewport.dart';
import 'tt_desktop_split_motion.dart';
import 'tt_home_panel_divider.dart';
import 'tt_deferred_tab_page.dart';
import 'tt_collection_play_button.dart';
import 'tt_account_loading.dart';
import 'tt_page_bottom_space.dart';
import 'tt_desktop_panel_clip.dart';
import 'tt_page_loading.dart';
import 'tt_page_load_failure.dart';
import 'tt_batch_action_panel.dart';
import 'tt_playlist_loading_view.dart';
import 'tt_tooltip.dart';
import 'library_sync_policy.dart';
import 'package:flutter/material.dart';
import 'tt_silent_recovery.dart';
import 'tt_control_feedback.dart' show kTTControlFeedbackDuration;
import 'tt_official_release_date.dart' show ttOfficialReleaseDay;
import 'tt_top_bar_button.dart';
import 'artist_cached_image.dart';
import 'package:file_picker/file_picker.dart';
import 'tt_playlist_transfer_dialog.dart';
import 'tt_library_import_prompt.dart';
import 'package:flutter/rendering.dart'
    show ScrollDirection, RenderProxyBox, PaintingContext;
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'tt_pill_button.dart';
import 'models/nas_song.dart';
import 'models/nas_song_sync_buffer.dart';
import 'syno_sync_engine.dart';

import 'exit_confirm_wrapper.dart';
import 'tv_components.dart';
import 'music_api.dart';
import 'tt_platform_session.dart';
import 'tt_music_platform.dart';
import 'tt_spoken_pages.dart';
import 'tt_home_category_bar.dart';
import 'tt_home_category_view.dart';
import 'tt_platform_discover_view.dart';
import 'package:url_launcher/url_launcher.dart' as official_links;
import 'tt_home_content_filter.dart';
import 'tt_home_following_page.dart';
import 'music_memory_scope.dart';
import 'artist_avatar_service.dart';
import 'syno_api.dart';
import 'syno_library_probe.dart';
import 'emby_api.dart';
import 'tt_server_recent_albums.dart';
import 'navidrome_api.dart';

import 'artist_screen.dart';
import 'artist_navigation.dart';
import 'tt_artist_credits.dart';
import 'tt_player.dart';
import 'tt_favorite_state.dart';
import 'tt_debug_probe.dart';
import 'app_logger.dart';
import 'ui_helpers.dart';
import 'tt_artwork_placeholder.dart';
import 'tt_liked_playlist_cover.dart';
import 'tt_card_gate_refresh.dart';
import 'ui_assets.dart';
import 'interactive_cover_play_button.dart';
import 'tt_album_playback_identity.dart';

import 'tt_library_management_page.dart';
import 'tt_library_facets.dart';
import 'tt_playlist_create_dialog.dart';
import 'playlist_action_helper.dart';
import 'tt_home_recently_played.dart';
import 'tt_recent_playback.dart';
import 'tt_song_artwork.dart';

import 'global_search.dart';
import 'tt_music_collection_search.dart';
import 'library_detail_screen.dart';
import 'settings_screen.dart';
import 'tt_desktop_lyrics_host.dart';
import 'tt_desktop_lyrics_settings_screen.dart';
import 'login_screen.dart';
import 'tt_root_stage_shell.dart';
import 'tt_theme_background.dart';
import 'tt_boot_background_guard.dart';
import 'tt_service_bootstrap.dart';
import 'tt_home_loading_chrome.dart';
import 'tt_home_section_header.dart';
import 'tt_home_library_snapshot.dart';
import 'tt_home_scroll_reset.dart';
import 'tt_blob_store.dart';
import 'tt_immersive_route_controller.dart';

import 'global_state.dart';
import 'song_tag_optimistic_bridge.dart';
import 'all_songs_screen.dart';
import 'all_albums_screen.dart';

import 'mv_drawer.dart';
import 'mv_lyric_card.dart';
import 'mv_player_screen.dart';
import 'tt_mv_card.dart';
import 'lyric_screen.dart';
import 'tt_mv_lyrics_route.dart';
import 'tt_ai_chat_page.dart';
import 'tt_ai_workspace.dart';
import 'tt_ai_workbench.dart';
import 'tt_flat_interaction.dart';
import 'tt_ai_player_access.dart';
import 'tt_ai_mcp_host.dart';
import 'tt_ai_app_access.dart' show TTAiAppAccess;
import 'tt_settings_destination.dart';
import 'tt_desktop_player_host.dart';
import 'tt_desktop_player_model.dart';
import 'tt_playback_theme_gallery.dart';
import 'tt_network_music_download.dart' show showTTNetworkMusicDownloadDialog;
import 'tt_share_helper.dart';
import 'song_detail_editor.dart' show SongDetailEditor;
import 'storage_settings_screen.dart';
import 'main.dart' show NowPlayingScreen;
import 'package:window_manager/window_manager.dart' show windowManager;
import 'tt_ai_config.dart' show TTAiException;
import 'history_drawer.dart';
import 'global_mini_player.dart';
import 'unified_progress_bar.dart'
    show globalMiniPlayerLayoutMode, kMiniPlayerLayoutAppleWaveform;
import 'tt_global_queue_panel.dart';
import 'daily_random_logic.dart';
import 'cover_cache_manager.dart';
import 'tt_audio_station_album_merge.dart';
import 'artist_updates_screen.dart';
import 'streaming_platform_manager.dart';
import 'linked_playlist_service.dart';
import 'tt_home_playlist_projection.dart';
import 'tt_playlist_creator.dart';
import 'tt_network_playlist_library.dart';
import 'tt_network_playlist_save_button.dart';
import 'tt_network_playlist_card.dart';
import 'tt_network_playlist_artwork.dart';
import 'tt_playlist_session_snapshot.dart';
import 'netease_playlist_service.dart';
import 'tt_netease_featured_controller.dart';
import 'tt_queue_fm_session.dart';
import 'tt_netease_featured_widgets.dart';
import 'tt_netease_featured_page.dart';
import 'search_api_services.dart';
import 'tt_external_media_identity.dart';
import 'tt_home_chart_hub.dart';
import 'tt_chart_song_metadata.dart';
import 'tt_unified_top_bar.dart';
import 'tt_profile_collapse_chrome.dart';
import 'user_profile_module.dart';
import 'tt_downloads_screen.dart';
import 'tt_frame_performance.dart';
import 'tt_sliver_network_refresh.dart';
import 'tt_local_file_open_coordinator.dart';
import 'tt_local_library_controller.dart';
import 'tt_global_artwork_theme.dart';
import 'tt_artwork_color_scope.dart';
import 'tt_horizontal_rail.dart';
import 'tt_home_media_card.dart';
import 'tt_home_playlist_card.dart';
import 'tt_home_recent_card.dart';
import 'tt_home_most_played.dart';
import 'tt_daily_mix.dart';
import 'tt_daily_mix_save.dart';
import 'tt_daily_mix_banners.dart';
import 'tt_daily_mix_widgets.dart';
import 'tt_home_card_drag.dart';
import 'tt_home_release_recommendations.dart';
import 'tt_home_browse_page.dart';
import 'tt_home_charts_browse_page.dart';
import 'tt_home_greeting.dart';
import 'tt_home_for_you_mv_section.dart';
import 'tt_home_for_you_card.dart';
import 'tt_pinned_shortcuts.dart';
import 'tt_corner_radius.dart';
import 'tt_module_layout.dart';
import 'tt_page_route.dart';
import 'tt_navigation_history.dart';
import 'syno_recent_album_fetch.dart';

part 'home_screen_parts/home_loading_skeleton.dart';
part 'home_screen_parts/home_media_url.dart';
part 'home_screen_parts/home_state_policy.dart';
part 'home_screen_parts/home_favorite_songs.dart';
part 'home_screen_parts/home_browse.dart';
part 'home_screen_parts/home_recent_playback.dart';
part 'home_screen_parts/home_network_playlists.dart';
part 'home_screen_parts/home_platform_sections.dart';
part 'home_screen_parts/home_spoken.dart';
part 'home_screen_parts/home_featured_release.dart';
part 'home_screen_parts/home_daily_mixes.dart';
part 'home_screen_parts/home_netease_featured.dart';

// ============================================================================
// 顶层导航与稳定内嵌 Navigator 宿主
// ============================================================================
/// Spotify/Apple Music 风格的稳定内嵌导航宿主。
///
/// 三个顶层 Navigator 永久挂载，切换标签页时只改变 Offstage、TickerMode、
/// Semantics 与输入状态，不把带 GlobalKey/Overlay 的 Navigator 放进
/// AnimatedSwitcher。这样每个标签页都保留独立返回栈，并彻底避免 OverlayPortal
/// 在 LayoutBuilder 布局期间被重新挂载。
class _TTStableNestedNavigatorHost extends StatelessWidget {
  final int activeIndex;
  final List<Widget> navigators;

  const _TTStableNestedNavigatorHost({
    required this.activeIndex,
    required this.navigators,
  });

  @override
  Widget build(BuildContext context) {
    assert(navigators.isNotEmpty);
    final int safeIndex = activeIndex < 0
        ? 0
        : (activeIndex >= navigators.length
              ? navigators.length - 1
              : activeIndex);

    return Stack(
      fit: StackFit.expand,
      children: List<Widget>.generate(navigators.length, (int index) {
        final bool active = index == safeIndex;
        return Positioned.fill(
          child: Offstage(
            offstage: !active,
            child: TickerMode(
              enabled: active,
              child: ExcludeFocus(
                excluding: !active,
                child: ExcludeSemantics(
                  excluding: !active,
                  child: IgnorePointer(
                    ignoring: !active,
                    // 每个嵌套 Navigator 必须待在自己的 FocusScope 里。否则它的
                    // enclosingScope 就是承载统一顶栏搜索框的 route scope，任何
                    // 一次嵌套路由栈变化都会把主焦点从搜索框抢走，中文输入法的
                    // 候选组合随之被 Windows 取消。详见
                    // TTNestedNavigatorFocusBoundary 的文档。
                    // ExcludeFocus 建的是普通 Focus 节点，不是 FocusScopeNode，
                    // 因此挡不住这条路径。
                    child: TTNestedNavigatorFocusBoundary(
                      child: navigators[index],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }, growable: false),
    );
  }
}

// A direct Navigator.pop from the embedded page should go back in the main
// history, just like the top bar. The tab's only route owns all live chats.
class _AiTabRoute extends TTPageRoute<dynamic> {
  _AiTabRoute({required this.onBack, required super.pageBuilder})
    : super(settings: const RouteSettings(name: TTAiChatPage.routeName));

  final VoidCallback onBack;

  @override
  bool didPop(dynamic result) {
    if (willHandlePopInternally) return super.didPop(result);
    scheduleMicrotask(onBack);
    return false;
  }
}

// ============================================================================
// 主页专辑歌曲快照缓存
// ----------------------------------------------------------------------------
// 专辑卡片在滚动过程中会反复 build。旧版每次都会把 album['songs'] 重新转换成
// List<Map<String, String>>，热门专辑 30~40 张时会持续制造短命 Map/List，触发 GC。
// Expando 以专辑 Map 实例为弱引用键：专辑快照被替换后旧缓存可自动回收，不形成
// 全局强引用，也不改变任何播放、详情页或三端服务逻辑。
// ============================================================================
class _TTHomeAlbumSongsCacheEntry {
  final Object? rawSongsIdentity;
  final int rawLength;
  final List<Map<String, String>> songs;

  const _TTHomeAlbumSongsCacheEntry({
    required this.rawSongsIdentity,
    required this.rawLength,
    required this.songs,
  });
}

// ============================================================================
// 外接歌单封面标准化
// ----------------------------------------------------------------------------
// 外部平台历史缓存可能使用 cover / coverImgUrl / imageUrl 等不同字段。
// 主页统一在这里解析，避免服务层已经拿到封面但卡片仍只读取 coverUrl。
// ============================================================================
String _ttResolveLinkedPlaylistCoverUrl(Map<String, String> playlist) {
  const List<String> keys = <String>[
    'coverUrl',
    'coverImgUrl',
    'cover',
    'imageUrl',
    'picUrl',
    'artworkUrl',
    'albumCoverUrl',
  ];
  String raw = '';
  for (final String key in keys) {
    final String value = (playlist[key] ?? '').trim();
    if (value.isEmpty || value.toLowerCase() == 'null') continue;
    raw = value;
    break;
  }

  if (raw.isEmpty) return '';
  final String source = (playlist['source'] ?? '').trim().toLowerCase();
  if (source == 'netease') {
    return NeteasePlaylistService.normalizeImageUrl(raw, size: 600);
  }
  return raw;
}

// ============================================================================
// 主页局部卡片门禁
// ----------------------------------------------------------------------------
// 只遮挡正在等待远端数据的单个卡片，不再把整个主页切回全屏缓冲状态。
// 每个卡片拥有独立 ValueNotifier，单项状态变化只重建对应卡片，避免触发主页
// 大列表、动态背景和播放器区域的无效重绘。
// ============================================================================

/// Spotify 式面板卡片规格（仅深色大屏生效）。
/// - [kTTPanelRadius]：所有面板统一圆角，四块卡片弧度完全一致的唯一真源。
/// - [kTTPanelGutter]：面板到窗口边缘 / 顶栏的外侧留白。
/// - [kTTPanelSeam]：相邻面板之间的黑缝总宽，两侧各贡献一半。取值等于
///   [kTTPanelGutter]，因此面板中缝与窗口外侧留白宽度完全一致，全局间隙统一。
const double kTTPanelRadius = TTCornerRadius.small;
const double kTTPanelGutter = TTModuleLayout.panelGap;
const double kTTPanelSeam = TTModuleLayout.panelGap;

/// Shared desktop frame so loading and ready content have identical bounds.
class TTHomeContentPanel extends StatelessWidget {
  const TTHomeContentPanel({
    super.key,
    required this.hasLeftPanel,
    required this.hasRightPanel,
    this.loading = false,
    required this.child,
  });

  final bool hasLeftPanel;
  final bool hasRightPanel;
  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        hasLeftPanel ? kTTPanelSeam / 2 : kTTPanelGutter,
        kTTPanelGutter,
        hasRightPanel ? kTTPanelSeam / 2 : kTTPanelGutter,
        kTTPanelGutter,
      ),
      child: TTPanelPixelSnap(
        child: _TTHomePanelClip(
          loading: loading,
          child: ColoredBox(color: kTTDarkBackgroundColor, child: child),
        ),
      ),
    ),
  );
}

class _TTHomePanelClip extends StatelessWidget {
  const _TTHomePanelClip({required this.loading, required this.child});

  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      TTPlayer.instance.currentSongSignal,
      globalMiniPlayerLayoutMode,
    ]),
    child: child,
    builder: (context, child) => TTDesktopPanelClip(
      bottomObstruction: TTPageBottomSpace.forShell(
        context,
        desktop: true,
        visibleMiniPlayer:
            loading ||
            (TTPlayer.instance.currentSongSignal.value != null &&
                TTPlayer.instance.playlist.isNotEmpty),
        appleWaveform:
            globalMiniPlayerLayoutMode.value == kMiniPlayerLayoutAppleWaveform,
      ),
      child: child!,
    ),
  );
}

/// 把子树的布局尺寸与绘制原点都吸附到整数物理像素网格。
///
/// 面板左右两侧留白不对称（内侧 seam/2=4px，外侧 gutter=8px），在 Windows 分数
/// 缩放（125%/150%/175%）下，两个顶角落在不同的亚像素相位上，ClipRRect 的抗锯齿
/// 会把两角栅格化成肉眼可辨的不同弧度——这正是"顶部左右倒角不一致"的根因。
/// 把裁剪盒的尺寸和原点都对齐到物理像素网格后，两角共享同一亚像素相位，弧度一致。
class TTPanelPixelSnap extends SingleChildRenderObjectWidget {
  const TTPanelPixelSnap({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTTPanelPixelSnap(MediaQuery.of(context).devicePixelRatio);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTTPanelPixelSnap renderObject,
  ) => renderObject.devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
}

class _RenderTTPanelPixelSnap extends RenderProxyBox {
  _RenderTTPanelPixelSnap(this._dpr);

  double _dpr;
  set devicePixelRatio(double value) {
    if (value == _dpr) return;
    _dpr = value;
    markNeedsLayout();
  }

  double _snap(double v) => _dpr <= 0 ? v : (v * _dpr).round() / _dpr;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    // 有界约束才吸附；无界（如可滚动内部）保持原样，避免破坏布局。
    final double w = constraints.hasBoundedWidth
        ? _snap(constraints.maxWidth)
        : constraints.maxWidth;
    final double h = constraints.hasBoundedHeight
        ? _snap(constraints.maxHeight)
        : constraints.maxHeight;
    child.layout(BoxConstraints.tight(Size(w, h)), parentUsesSize: true);
    size = constraints.constrain(Size(w, h));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, Offset(_snap(offset.dx), _snap(offset.dy)));
  }
}

class HomeScreen extends StatefulWidget {
  /// 手动登录已经在 LoginScreen 完成真实网络鉴权时设为 true。
  /// 冷启动默认 false，主页读取保存的凭证后静默恢复会话。
  final bool sessionAlreadyAuthenticated;
  final TTPlatformSession? platformAccount;

  /// 独立本地播放模式。
  ///
  /// 开启后仍然使用当前 HomeScreen 的完整 UI、布局、动画、顶栏、三标签
  /// Navigator、历史抽屉、MV 抽屉和 GlobalMiniPlayer；仅把账号鉴权、服务端
  /// 同步与外部平台数据源替换成本机文件资料库。
  final bool localPlaybackMode;

  /// 系统双击媒体文件或命令行唤起时传入的首批本地文件。
  final List<String> initialLocalFiles;

  const HomeScreen({
    Key? key,
    this.sessionAlreadyAuthenticated = false,
    this.platformAccount,
    this.localPlaybackMode = false,
    this.initialLocalFiles = const <String>[],
  }) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver, RouteAware {
  bool get _isLocalPlaybackMode => widget.localPlaybackMode;

  // Only route-dependent chrome listens here. Repeated notifications for the
  // same navigation transaction are coalesced by record equality.
  final _lyricsContentExpanded = ValueNotifier<bool>(false);
  final _mvLyricsPreviewKey = GlobalKey(debugLabel: 'mv-lyrics-preview');
  TTMvLyricsRoute<dynamic>? _mvLyricsRoute;
  final _navigationChrome = ValueNotifier<(int, bool, bool, String?, bool)>((
    0,
    false,
    false,
    null,
    true,
  ));

  final ScrollController _homePopularPlaylistsRailController =
      ScrollController();
  final ScrollController _homeNetworkPlaylistsRailController =
      ScrollController();
  final ScrollController _homeRecentAlbumsRailController = ScrollController();
  final ScrollController _homeHotArtistsRailController = ScrollController();
  final ScrollController _homeLocalSongsRailController = ScrollController();
  final ScrollController _homeChartsRailController = ScrollController();
  final ScrollController _homePopularAlbumsRailController = ScrollController();

  final TTLocalLibraryController _localLibrary =
      TTLocalLibraryController.instance;
  StreamSubscription<List<String>>? _localFileOpenSubscription;
  bool _localLibraryMutationBusy = false;
  int _localSnapshotBuildRevision = 0;

  static const String _ttGlobalLikedPlaylistId = ttGlobalLikedPlaylistId;
  static const String _ttGlobalLikedPlaylistName = '已收藏歌曲';

  // 会话级门禁快照：Android 返回沉浸式页时，部分厂商系统会回收并重建主页
  // State。门禁状态不能只保存在 State 内，否则会误判成首次启动并重新展示缓冲页。
  static bool _sessionLibraryGateOpened = false;

  // 账号会话级的权威曲库结论。门禁只能在以下两种情况下打开：
  // 1. 当前账号本地数据库已经恢复出可渲染歌曲；
  // 2. 当前账号的服务端首轮 Song.list 已明确确认曲库为 0 首。
  // 仅凭“数据库已打开”或超时绝不能放行，否则首次登录会出现 0 艺术家、
  // 0 专辑、0 歌曲的空主页，随后再突然填充内容。
  static bool _sessionLibraryAuthoritativeEmpty = false;
  static int _sessionLibraryAuthoritativeSongCount = -1;

  static DateTime _sessionLastLibrarySyncAt =
      DateTime.fromMillisecondsSinceEpoch(0);
  static String _sessionLibraryIdentity = '';

  // 商业播放器常用的“会话仓库快照”：
  // 路由页可以被系统回收，但账号会话仍然有效时，主页歌单必须从会话仓库恢复，
  // 不能只依赖 HomeScreen State。否则沉浸式播放页返回后，新建的 State 会拿到
  // 已打开的曲库门禁，却拿不到 nasPlaylists / playlistCoverCache。
  static final _playlistSessionSnapshot = TTPlaylistSessionSnapshot();
  static bool get _sessionPlaylistSnapshotReady =>
      _playlistSessionSnapshot.isReady;
  static List<Map<String, String>> get _sessionPlaylistSnapshot =>
      _playlistSessionSnapshot.playlists;
  static Map<String, List<String>> get _sessionPlaylistCoverSnapshot =>
      _playlistSessionSnapshot.covers;

  // Audio Station “最近添加”是账号会话级专辑顺序。主页 State 被系统回收后，
  // 先从会话快照恢复，再由账号级磁盘快照与服务器 time DESC 顺序对账。
  static List<Map<String, String>> _sessionServerRecentAlbumOrder =
      <Map<String, String>>[];
  static bool _sessionServerRecentAlbumOrderResolved = false;
  static bool _sessionServerRecentAlbumOrderCoversFullLibrary = false;

  bool _appInForeground = true;

  // 桌面端在移动 / 缩放窗口时会发送瞬态 inactive。主页后台任务只应在
  // hidden / paused / detached 等真实后台状态下暂停，不能因为拖动窗口而反复
  // 取消头像预取、暂停同步并在 resumed 时重新读取 Isar。
  bool _desktopTransientInactivePending = false;
  AppLifecycleState _lastMeaningfulLifecycleState = AppLifecycleState.resumed;

  bool get _usesDesktopLifecyclePolicy =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  bool _isMeaningfulForegroundState(AppLifecycleState state) =>
      state == AppLifecycleState.resumed;

  bool _immersiveRouteActive = false;
  DateTime _lastImmersiveRouteExitAt = DateTime.fromMillisecondsSinceEpoch(0);

  static const String _homeTabPreferenceKey = 'tt_home_last_tab_v1';
  int _currentTabIndex = 0;
  static const _aiTab = 2;
  final _aiAccountRevision = ValueNotifier(0);
  TTPlatformSession? _publicSpokenSession;
  final _homeCategory = ValueNotifier(
    const TTHomeSelection(TTHomeCategory.all),
  );
  bool _homeTabRestored = false;
  late TTHomeChromeSnapshot _startupChrome;
  bool _startupChromePending = true;

  bool get _loadingChromeLocked =>
      _isHomeInteractionLocked || _startupChromePending;

  // 桌面端全局队列使用主页 Stack 内的独立右侧面板，不创建新路由。
  // 队列仅临时占用 MV 的右侧舞台，但不销毁 MV 的可见状态；关闭队列后，
  // 如果 MV 在打开队列前处于开启状态，会自动恢复显示。
  bool _showGlobalQueuePanel = false;
  bool _narrowHistoryExpanded = false;
  bool _historyOverlayVisible = false;
  final _batchPanel = TTBatchPanelController();

  void _onBatchPanelVisibilityChanged() {
    if (mounted) setState(() {});
  }

  Widget _buildRightActionPanel(bool isLight, {double? maxWidth}) {
    if (!_batchPanel.visible.value) {
      return _withPageBottomSpace(
        TTGlobalQueuePanel(
        isLight: isLight,
        active: true,
        maxWidth: maxWidth,
          onHome: () {
            _closeGlobalQueuePanelOnly();
            _selectTopLevelTab(0);
          },
        onClose: _closeGlobalQueuePanelOnly,
        ),
        true,
      );
    }
    return ListenableBuilder(
      listenable: _batchPanel,
      builder: (context, _) {
        final data = _batchPanel.data;
        return data == null
            ? const SizedBox.shrink()
            : TTBatchActionPanel(
                key: ObjectKey(_batchPanel.owner),
                data: data,
                isLight: isLight,
              );
      },
    );
  }

  // 历史抽屉是 HomeScreen 级临时 UI，不允许直接继承 GlobalHistoryManager
  // 单例中上一个页面实例的展开状态。owner 用于拦截旧页面迟到的 dispose、
  // post-frame 回调以及桌面焦点层/手势层重复点击。
  final Object _historyDrawerHostOwner = Object();
  bool _historyDrawerBootSuppressed = true;
  bool _historyDrawerAnimationsEnabled = false;

  // 主页卡片拖拽入库：是否为承接落区而临时揭示了音乐库侧栏，以及本次拖拽是否
  // 已成功落下（决定拖拽结束后收回还是保留侧栏）。
  bool _homeCardDragAutoRevealedHistory = false;
  Widget? _aiWorkspaceRail;
  Route<dynamic>? _aiWorkspaceVisit;
  bool _expandAiRail() {
    if (!mounted ||
        _activeNestedRouteName != TTAiChatPage.routeName ||
        MediaQuery.sizeOf(context).width < 800) {
      return false;
    }
    _toggleHistoryScale(true);
    return true;
  }

  void _setAiWorkspaceRail(Widget? rail) {
    final history = GlobalHistoryManager.instance;
    if (!mounted ||
        _activeNestedRouteName != TTAiChatPage.routeName ||
        !history.isCurrentDrawerHost(_historyDrawerHostOwner))
      return;
    setState(() => _aiWorkspaceRail = rail);
    history.setShowHistoryDrawer(rail != null);
  }

  TTAiWorkbench? _aiDesk;
  final _aiDesks = <TTAiWorkbench>{};
  bool? _deskPreferredOpen;
  bool _deskFull = false;
  int _deskIntentRevision = 0;

  void _showAiDesk(TTAiWorkbench desk) {
    if (!mounted ||
        !desk.live ||
        _activeNestedRouteName != TTAiChatPage.routeName)
      return;
    desk.expanded = true;
    _selectAiDesk(desk);
  }

  void _selectAiDesk(TTAiWorkbench? desk) {
    if (!mounted || _activeNestedRouteName != TTAiChatPage.routeName) return;
    ++_deskIntentRevision;
    if (desk != null && desk.live && _aiDesks.add(desk)) {
      desk.runtime.lifetime.whenCancelled.then((_) {
        if (!mounted || !_aiDesks.remove(desk)) return;
        setState(() {
          if (identical(_aiDesk, desk)) {
            _aiDesk = null;
            _deskPreferredOpen = false;
            _deskFull = false;
          }
        });
      });
    }
    setState(() {
      _aiDesk = desk?.live == true ? desk : null;
      _deskPreferredOpen = _aiDesk?.expanded ?? false;
      _deskFull = _aiDesk?.fullscreen ?? false;
    });
  }

  void _collapseAiDesk() {
    if (!mounted || _activeNestedRouteName != TTAiChatPage.routeName) return;
    ++_deskIntentRevision;
    if (_deskPreferredOpen != false)
      setState(() {
        _aiDesk?.expanded = false;
        _aiDesk?.fullscreen = false;
        _deskPreferredOpen = false;
        _deskFull = false;
      });
  }

  bool _homeCardDragDidAccept = false;
  DateTime _lastHistoryToggleAt = DateTime.fromMillisecondsSinceEpoch(0);

  final GlobalKey<NavigatorState> _homeNavKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _searchNavKey = GlobalKey<NavigatorState>();
  final _aiNavKey = GlobalKey<NavigatorState>();
  late final TTNavigationObserver _aiNavObserver;
  late final TTNavigationObserver _homeNavObserver;
  late final TTHomeReturnScrollObserver _homeReturnScrollObserver;
  PageRoute<dynamic>? _homeRootRoute;
  late final TTNavigationObserver _searchNavObserver;

  // 三个顶层 Navigator 在整个 HomeScreen 生命周期内只创建一次。
  // 旧版每次 HomeScreen.setState 都重新创建一整套 Navigator Widget、RouteScope 和
  // onGenerateRoute 闭包；虽然 GlobalKey 能保住 State，但仍会产生大量 Element 更新、
  // 闭包和临时 List。稳定实例可显著降低后台同步/抽屉状态变化对滚动帧的干扰。
  late final List<Widget> _stableTopLevelNavigators;

  // 每个内嵌 Navigator 必须拥有自己的 RouteObserver。
  // 根 MaterialApp 的 TTDebugProbe.routeObserver 无法观察嵌套 Navigator，旧逻辑会
  // 导致父歌单打开专辑子页后仍保持 routeVisible=true，并与子页同时重建。
  final TTNestedRouteObserver _homeDetailRouteObserver =
      TTNestedRouteObserver();
  final TTNestedRouteObserver _searchDetailRouteObserver =
      TTNestedRouteObserver();
  final _aiDetailRouteObserver = TTNestedRouteObserver();

  // ==========================================================================
  // 商业级页面刷新隔离
  // --------------------------------------------------------------------------
  // 旧版使用一个 _dataUpdateTrigger 同时刷新主页、搜索和资料库。歌单封面、
  // 艺人头像等纯主页视觉变化也会让隐藏的搜索页和资料库页重建。这里拆成
  // 三个独立 revision；真正的曲库结构变化仍通过 _notifyAllDataChanged()
  // 同步发布，主页视觉变化只通知当前主页路由。
  // ==========================================================================
  final ValueNotifier<int> _homeDataUpdateTrigger = ValueNotifier<int>(0);
  final ValueNotifier<int> _recentAlbumUpdateTrigger = ValueNotifier<int>(0);
  final _recentAlbumProjection = SynologyRecentAlbumProjection();
  bool _recentAlbumProjectionDirty = true;
  String _recentAlbumProjectionIdentity = '';
  final ValueNotifier<int> _searchDataUpdateTrigger = ValueNotifier<int>(0);
  late final Listenable _musicCollectionSearchChanges = Listenable.merge([
    _libraryDataUpdateTrigger,
    _homeInteractionLockedSignal,
    TTPlayer.instance.favoriteUpdateTrigger,
    if (widget.platformAccount != null) widget.platformAccount!.homeSections,
  ]);
  final ValueNotifier<int> _libraryDataUpdateTrigger = ValueNotifier<int>(0);
  final Map<String, ScrollController> _platformSectionScrolls = {};

  // 艺人头像只刷新“当红艺人”区块，不能再通过 setState 重建主页根 Stack、
  // 三个 Navigator、动态背景、抽屉、播放器和全部 Sliver。
  final ValueNotifier<int> _homeArtistArtworkUpdateTrigger = ValueNotifier<int>(
    0,
  );
  bool _homeArtistArtworkPending = false;

  // Chart hub snapshots replace their maps on refresh. Cache per snapshot so
  // painting a card does not repeatedly normalize up to 80 songs.
  final Expando<List<Map<String, String>>> _homeChartSongsCache =
      Expando<List<Map<String, String>>>('home-chart-songs');

  // Track hover ownership so a stale exit event cannot clear a newer card's
  // artwork source from the shared top-gradient controller.
  String _homeHoveredArtworkSource = '';

  // ==========================================================================
  // 桌面端首帧交互锁信号
  // --------------------------------------------------------------------------
  // Home 页实际内容挂载在带 GlobalKey 的内嵌 Navigator 首个 Route 中。
  // Navigator 会永久保留首个 Route 的 Widget 子树，因此仅对 HomeScreen 调用
  // setState 并不会重新执行该 Route 的 onGenerateRoute。旧版在首帧门禁关闭后，
  // 外层门禁已经消失，但 Route 内首次构建出的 AbsorbPointer 仍保持 absorbing=true；
  // 只有窗口缩放触发 MediaQuery 更新后，内层页面才被动重建并恢复点击/滚动。
  //
  // 独立 ValueNotifier 只发布“交互锁是否开启”，精准重建内嵌主页的手势层，
  // 不重建三个 Navigator、不清空返回栈，也不触发大列表和图片的额外刷新。
  late final ValueNotifier<bool> _homeInteractionLockedSignal;

  // 主页派生数据缓存。窗口缩放、背景动画、抽屉移动只会触发布局，不再重复
  // 扫描数万首歌曲、重新排序艺人和专辑。
  int _homeDataRevision = 0;
  int _homeDerivedCacheRevision = -1;
  int _homeDerivedFavoriteRevision = -1;
  String _homeDerivedServiceKey = '';
  final TTFavoriteSongCache _homeFavoriteCache = TTFavoriteSongCache();
  final TTHomeMostPlayedCache _mostPlayedCache = TTHomeMostPlayedCache();
  int _dailyMixSongIndexRevision = -1;
  String _dailyMixSongIndexScope = '';
  Map<String, Map<String, String>> _dailyMixSongIndex = const {};
  TTDailyMixBanners? _dailyMixBanners;
  List<TTDailyMix>? _dailyMixBannerSnapshot;
  String _dailyMixBannerScope = '';
  int _dailyMixBannerRevision = -1;
  late final Listenable _mostPlayedChanges = Listenable.merge([
    _homeDataUpdateTrigger,
    TTPlayer.instance.playFrequency,
    TTPlayer.instance.serverPlayRevision,
  ]);
  List<Map<String, dynamic>> _homeCoalescedAlbums = const [];
  final Map<String, String> _homeAlbumIdentityBySong = {};
  final Map<Map<String, dynamic>, String> _homeAlbumIdentities = Map.identity();
  List<Map<String, String>> _cachedLikedSongs = const <Map<String, String>>[];
  List<String> _cachedHomeArtists = const <String>[];
  Map<String, String> _cachedArtistCovers = const <String, String>{};
  int _cachedArtistCount = 0;
  List<Map<String, dynamic>> _cachedRecentlyAddedAlbums =
      const <Map<String, dynamic>>[];
  Map<String, List<Map<String, String>>> _cachedHomeArtistSongs =
      const <String, List<Map<String, String>>>{};
  List<Map<String, dynamic>> _cachedRecommendedAlbums =
      const <Map<String, dynamic>>[];
  final TTHomeReleaseRecommendations _homeReleaseRecommendations =
      TTHomeReleaseRecommendations();
  int _homeRecommendationGeneration = 0;

  // 桌面抽屉宽度以 Global*Manager 的 ValueNotifier 为唯一实时真相。
  // Flutter 的 setState 本身会在同一帧内自动合并多次脏标记，因此不再额外做
  // 32ms 定时节流，也不冻结中间内容区宽度。这样拖动历史记录右边缘时：
  // 1. 抽屉宽度与主页 left inset 在同一帧提交；
  // 2. 主页不会“松手后才追上”；
  // 3. 配合物理像素对齐避免歌词/文本因亚像素宽度反复抖动。

  final TextEditingController _globalSearchController = TextEditingController();
  final FocusNode _globalSearchFocusNode = FocusNode();

  int _searchNavigationRevision = 0;
  bool _isOpeningLibraryDetailPage = false;

  late final TTNavigationHistory _navigationHistory;

  late Isar isar;
  bool isDbReady = false;

  List<Map<String, String>> nasSongs = [];

  // 🚀 核心秒开优化：曲库 O(1) 极速哈希索引表，彻底消除跳转时的数千万次 O(N^2) 循环计算
  Map<String, Map<String, String>> _nasSongIndex = {};

  List<Map<String, String>> nasPlaylists = [];
  List<Map<String, dynamic>> nasAlbums = [];
  Map<String, List<String>> playlistCoverCache = {};

  // 只保存 Audio Station Album API 返回的权威顺序元数据；专辑正文、歌曲与封面
  // 仍使用本地完整曲库，避免远端轻量列表覆盖现有功能字段。
  List<Map<String, String>> _serverRecentAlbumOrder = <Map<String, String>>[];

  /// resolved=true 表示服务器已经给出可信答案，即使答案为空也必须显示为空，
  /// 不能再退回本地时间猜测，否则已删除专辑会被旧 Isar/会话缓存重新注入。
  bool _serverRecentAlbumOrderResolved = false;

  /// Synology Album.list 与 Navidrome newest 全分页覆盖完整专辑成员集合；Emby
  /// Latest 默认只取有限窗口，因此只有前两者可删除服务端未返回的本地旧专辑。
  bool _serverRecentAlbumOrderCoversFullLibrary = false;

  /// 记录上一版外部歌单 ID，用于数据源注销后精确清理封面缓存。
  Set<String> _knownLinkedPlaylistIds = <String>{};

  /// 网易云歌单封面修复状态。
  ///
  /// - repairing：阻止同一歌单并发请求详情；
  /// - attempted：缺图场景只自动补全一次；
  /// - failures：CDN 候选地址全部失败后，最多再向详情接口回源两次。
  final Set<String> _linkedPlaylistCoverRepairing = <String>{};
  final Set<String> _linkedPlaylistCoverRepairAttempted = <String>{};
  final Map<String, int> _linkedPlaylistCoverFailures = <String, int>{};

  final TTArtistAvatarService _artistAvatarService =
      TTArtistAvatarService.instance;
  final Map<String, String> _artistAvatarUrlCache = {};
  final Map<String, String> _artistAvatarSourceCache = {};
  final Set<String> _artistAvatarLoadingKeys = {};
  Timer? _artistAvatarPrefetchDebounce;

  // HomeScreen 第一帧始终由全局门禁接管。会话静态标记只能说明上一 State
  // 已完成过权威同步，不能证明当前 State 已经恢复出歌曲快照。
  bool isLoading = true;
  bool _isNasSyncing = false;

  // ==========================================================================
  // 商业级全局刷新协调器
  // --------------------------------------------------------------------------
  // 刷新按钮/下拉刷新只等待一个很短的“可见反馈窗口”，深度曲库对账继续在
  // 后台运行。旧数据始终可播放、可滚动，不把顶部刷新 UI 的生命周期
  // 绑定到 2 万首曲库、逐歌单封面和外接平台同步的总耗时。
  // ==========================================================================
  final TTSliverNetworkRefreshController _homePageRefreshController =
      TTSliverNetworkRefreshController(pageKey: 'home');

  Future<void>? _activeHomeRefreshTask;
  Future<void>? _activeSilentSyncFuture;
  bool _queuedSilentSync = false;
  bool _queuedSilentSyncAllowDestructiveEmpty = false;
  bool _queuedSilentSyncShowSectionGates = false;
  bool _queuedHomeRefresh = false;
  int _homeRefreshSequence = 0;
  DateTime _lastHomeRefreshRequestedAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastHomeRefreshStartedAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastHomeRefreshCompletedAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _lastHomeRefreshHadError = false;
  String _lastHomeRefreshSourceSignature = '';

  // 商业播放器式刷新节流：顶部下拉刷新只负责“请求一次最新状态”。
  // 如果上一轮深度网络对账刚刚完成，同一账号、同一服务端、同一曲库数量下，
  // 再次下拉只展示原生反馈，不再重复执行 nativeLogin + Song.list + 搜索索引重建。
  // 这能直接消除日志中 19:27:59、19:28:25、19:28:33 连续三轮全量刷新的卡顿。
  static const Duration _homeRefreshDeepSyncCooldown = Duration(seconds: 32);
  static const Duration _homeRefreshActiveCoalesceWindow = Duration(
    seconds: 90,
  );

  // 约 2.5～3 圈旋转后开始回收，既让用户清晰感知刷新，又不把 UI
  // 生命周期绑定到后台深度同步。
  static const Duration _homeRefreshFeedbackMinVisible = Duration(
    milliseconds: 1100,
  );
  static const Duration _homeRefreshFeedbackBudget = Duration(
    milliseconds: 1280,
  );
  static const Duration _homeRefreshLinkedPlaylistStagger = Duration(
    milliseconds: 680,
  );

  // 同一份本地/非 Emby 曲库快照没有任何主页可见变化时，不重复 setState、
  // 重建搜索索引和重新计算主页派生数据。鉴权指纹变化时仍会重新提交 URL。
  String _lastAppliedLocalPresentationSignature = '';
  String _lastAppliedLocalAuthFingerprint = '';

  Set<String> _loadingPlaylists = {};
  final TTCardGateController _localCardGates = TTCardGateController();
  final Map<String, Timer> _localGateReleaseTimers = <String, Timer>{};
  final Map<String, DateTime> _localGateStartedAt = <String, DateTime>{};

  // 商业级门禁互斥：主页只允许“全局内容门禁”和“行级局部门禁”二选一。
  // 首启阶段全局门禁负责整个内容区；它退出后的短暂过渡期仍禁止行级门禁，
  // 避免出现“全局扫光刚淡出，热门歌单/最近添加又扫光一次”的双门禁观感。
  static const Duration _homeLocalGateAfterGlobalQuietWindow = Duration(
    milliseconds: 1200,
  );
  DateTime _homeLocalGateBlockedUntil = DateTime.fromMillisecondsSinceEpoch(0);

  static const String _homePlaylistRowGateKey =
      'home-section:popular-playlists';
  static const String _homeRecentAddedRowGateKey = 'home-section:recent-added';

  int _homePlayTicket = 0;
  final AudioSourceDispatcher _homeLinkedPlaylistDispatcher =
      AudioSourceDispatcher();
  bool _homePlayCommandBusy = false;
  DateTime _lastHomePlayRequestAt = DateTime.fromMillisecondsSinceEpoch(0);
  String _lastHomePlayIdentity = '';

  // 大型主页播放作用域缓存。相同 List 快照只在第一次点击时做浅挂载，
  // 后续点击同一曲库中的任意歌曲直接复用，避免每次复制两三万项。
  Object? _homePlaybackQueueSourceIdentity;
  int _homePlaybackQueueSourceLength = -1;
  String _homePlaybackQueueService = '';
  String _homePlaybackQueueEdgeSignature = '';
  List<Map<String, String>> _homePlaybackQueueCache = <Map<String, String>>[];
  TTMusicMemoryScope? _homePlaybackMemoryScope;
  Future<TTMusicMemoryScope>? _homePlaybackMemoryScopeFuture;

  // ==========================================================================
  // 主页曲库门禁：
  // - 返回账号：账号级 Isar 已恢复出稳定歌曲快照后立即开放，远端只做后台校验；
  // - 首次账号：本地数据库为空时继续覆盖主页，直到首轮远端曲库完整提交；
  // - 真正空库：只有服务端权威确认 0 首后才展示空状态。
  // 这样既保留 Audio Station 的缓存秒开，也彻底杜绝“尚未同步却显示全 0”。
  // ==========================================================================
  bool _libraryGateOpen = false;
  bool _libraryGateHasOpenedOnce = false;
  bool _localLibraryPassFinished = false;

  // 首轮远端同步必须区分“请求结束”和“服务端权威结果已成功提交”。
  // 网络失败、SID 失效、路由切换取消都不能伪装成 finished，更不能打开空主页。
  bool _initialRemoteSyncFinished = _sessionLibraryGateOpened;
  bool _initialRemoteSyncRunning = false;
  bool _initialRemoteSnapshotAuthoritative = _sessionLibraryGateOpened;
  bool _initialRemoteConfirmedEmpty = _sessionLibraryAuthoritativeEmpty;
  int _initialRemoteReportedSongCount = _sessionLibraryAuthoritativeSongCount;
  int _initialGateRecoveryAttempt = 0;

  // 首屏门禁不仅要等曲库快照，还要等热门歌单首轮请求得到明确结果。
  // 有缓存时立即视为就绪；无缓存时等远端返回（包括明确失败），避免解锁后
  // 先出现空歌单行、随后再发生一次列表加载。
  bool _initialHomePlaylistsReady = false;

  String _libraryGateTitle = '资料库';
  String _libraryGateSubtitle = '同步中';
  String _libraryGateBadge = '准备中';
  String _lastLibraryBootError = '';

  Timer? _silentSyncTimer;
  Timer? _watchdogTimer;
  final LibraryWatchdog _libraryWatchdog = LibraryWatchdog();
  LibraryChangeToken? _lastNavidromeLibraryProbe;
  bool _navidromeLibraryReconcilePending = false;
  bool _embyLibraryProbeRunning = false;
  bool _embyLibraryReconcilePending = false;
  DateTime _lastEmbyLibraryProbeAt = DateTime.fromMillisecondsSinceEpoch(0);
  LibraryChangeToken? _lastEmbyLibraryProbe;
  Timer? _synologyRecentAlbumRealtimeTimer;
  Timer? _linkedPlaylistBridgeInitTimer;
  Timer? _initialGateSafetyTimer;
  Timer? _songTagOptimisticSyncTimer;
  Timer? _songTagOptimisticVerifyTimer;
  Timer? _playlistRemoteRefreshDebounce;

  // Audio Station 风格本地曲库提交器：Isar 分片写入期间不重复全库读取。
  // watchLazy 只记录“数据库有变化”，同步完成或空闲窗口到来后再合并刷新一次。
  StreamSubscription<void>? _isarSongsSubscription;
  Timer? _isarReloadDebounce;
  Future<void>? _isarReloadFuture;
  bool _isarReloadPending = false;
  bool _suppressIsarReloadDuringSync = false;

  bool _homeStaticAssetsPrecached = false;
  bool _playlistRemoteRefreshRunning = false;
  bool _playlistRemoteRefreshPending = false;
  bool _synologyRecentAlbumRealtimeRunning = false;
  bool _openingRemoteRecentAlbum = false;
  bool _synologyLibraryProbeRunning = false;
  SynologyLibraryProbe? _lastSynologyLibraryProbe;
  DateTime _lastSynologyLibraryProbeAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastSynologyFullSyncAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastSynologyMetadataAuditAttemptAt =
      DateTime.fromMillisecondsSinceEpoch(0);
  bool _synologyFullReconcilePending = false;
  int? _lastRemoteCount;

  String _remoteCountBaselineKey(MusicAPI api) =>
      '${_accountScopedCachePrefix(api)}_synology_remote_song_count_v1';

  Future<void> _restoreRemoteCountBaseline() async {
    final MusicAPI api = currentAPI;
    if (api is! SynologyAPI) return;
    try {
      final String key = _remoteCountBaselineKey(api);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (currentAPI is SynologyAPI &&
          _remoteCountBaselineKey(currentAPI) == key) {
        _lastRemoteCount = prefs.getInt(key);
      }
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/restoreRemoteCountBaseline.nonFatal',
        fatal: false,
      );
    }
  }

  Future<void> _commitRemoteCountBaseline(
    SynologyAPI api,
    int count, {
    SynologyLibraryProbe? probe,
  }) async {
    final String key = _remoteCountBaselineKey(api);
    if (currentAPI is SynologyAPI &&
        _remoteCountBaselineKey(currentAPI) == key) {
      _lastRemoteCount = count;
      _lastSynologyLibraryProbe = probe;
    }
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setInt(key, count);
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/commitRemoteCountBaseline.nonFatal',
        fatal: false,
      );
    }
  }

  Future<void> _handleRemoteCountObservation(
    SynologyAPI api,
    int currentRemoteCount,
  ) async {
    final int? committedBaseline = _lastRemoteCount;
    final bool localCountMismatch =
        _localLibraryPassFinished && nasSongs.length != currentRemoteCount;
    if (committedBaseline == null) {
      // 没有已成功提交的基线时不能把一次轻量探测直接当作“已同步”。触发完整
      // 对账；只有 Song.list 枚举、写库和删除核对全部成功后才持久化该值。
      if (!_isNasSyncing) unawaited(_silentSyncNAS());
      return;
    }
    if ((currentRemoteCount == committedBaseline && !localCountMismatch) ||
        _isNasSyncing) {
      return;
    }

    // 发现变化时不能提前覆盖基线。只有完整 Song.list 枚举、写库及残留清理
    // 全部成功后，_performSilentSyncNAS 才提交新值；失败会保留旧基线，下一次
    // 探测可继续重试。
    unawaited(_silentSyncNAS());
  }

  // 所有主页远端同步都绑定到启动时的工作代次。进入沉浸式/重型详情页时递增，
  // 已经在网络中的旧请求即使随后返回，也只能被丢弃，不能再改写被遮挡的主页。
  int _backgroundWorkEpoch = 0;
  int _heavyDetailRouteDepth = 0;
  int _heavyDetailPlaylistRevisionAtEntry = 0;
  bool _playlistCoverRefreshPending = false;
  Timer? _heavyDetailResumeTimer;
  Timer? _immersiveReturnResumeTimer;

  MusicAPI? _api;
  bool _isApiReadyForNetwork = false;
  int _authSessionRevision = 0;
  bool _startupAuthenticationResolved = false;

  // Emby 的“本地 Token 候选”和“服务端已验证登录”严格分离。
  // 网络不可达但存在完整快照时允许只读进入，并明确显示离线状态。
  bool _embyOfflineCacheMode = false;
  int _lastAppliedEmbyMediaRevision = -1;
  String _lastAppliedEmbyPresentationSignature = '';
  String _lastAppliedEmbyCollectionSignature = '';

  MusicAPI get currentAPI => widget.platformAccount ?? _api ?? SynologyAPI();

  String _accountScopedCachePrefix(MusicAPI api) {
    // V2 作用域必须同时包含服务类型、服务器地址和账号。
    // 这样同一台 NAS 的不同账号、不同 NAS 上的同名账号都不会共享主页缓存。
    return MusicAccountScope.fromApi(api).storagePrefix;
  }

  final ScrollController _homeScrollController = ScrollController(
    keepScrollOffset: false,
  );
  late final TTHomeScrollToTopAnimation _homeScrollToTopAnimation =
      TTHomeScrollToTopAnimation(_homeScrollController);
  final ValueNotifier<double> _homeProfileCollapseProgress =
      ValueNotifier<double>(0.0);

  // 只在垂直滚动开始/结束时切换一次，不跟随每个像素 setState。
  // 用于滚动期间暂停 RGB 等持续动画，避免内容位移、图片解码与背景动画争抢 GPU。
  final ValueNotifier<bool> _homeVerticalScrollActive = ValueNotifier<bool>(
    false,
  );
  Timer? _homeScrollIdleTimer;
  Timer? _platformHomeRefreshTimer;
  int _platformFavoriteRevision = 0;
  bool _platformFavoriteRefreshPending = false;
  static const _likedRoute = 'AllSongsScreen_TT_Liked';
  ({int revision, int epoch, Future<void> read})? _likedRefresh;

  // 专辑歌曲只标准化一次，避免热门专辑卡片滚动时反复复制 Map/List。
  final Expando<_TTHomeAlbumSongsCacheEntry> _homeAlbumSongsCache =
      Expando<_TTHomeAlbumSongsCacheEntry>('tt_home_album_songs_cache');

  void _clearHomeLocalGateTimers() {
    for (final Timer timer in _localGateReleaseTimers.values) {
      timer.cancel();
    }
    _localGateReleaseTimers.clear();
    _localGateStartedAt.clear();
  }

  void _suppressHomeLocalGates({
    required String reason,
    Duration quietWindow = Duration.zero,
  }) {
    _clearHomeLocalGateTimers();
    _localCardGates.completeAll();

    if (quietWindow > Duration.zero) {
      final DateTime nextAllowed = DateTime.now().add(quietWindow);
      if (nextAllowed.isAfter(_homeLocalGateBlockedUntil)) {
        _homeLocalGateBlockedUntil = nextAllowed;
      }
    }

    TTDebugProbe.mark(
      'HOME/LOCAL_GATE_SUPPRESSED',
      data: <String, dynamic>{
        'reason': reason,
        'quietMs': quietWindow.inMilliseconds,
        'libraryGateOpen': _libraryGateOpen,
        'libraryGateHasOpenedOnce': _libraryGateHasOpenedOnce,
        'initialRemoteSyncRunning': _initialRemoteSyncRunning,
        'initialRemoteSyncFinished': _initialRemoteSyncFinished,
      },
    );
  }

  bool get _canPresentHomeLocalSectionGate {
    if (!mounted) return false;
    if (!_libraryGateOpen || !_libraryGateHasOpenedOnce) return false;

    // 顶部全局刷新采用 stale-while-revalidate。现有内容持续可用时，任何并发
    // 的歌单/曲库回调都不能再用行级骨架遮挡用户正在浏览的区域。
    if (_activeHomeRefreshTask != null) return false;

    // 首轮远端同步仍属于首启门禁域：本地快照已经上墙时全局门禁会释放，
    // 但后台 Song.list / Playlist / Cover 对账不能再触发行级骨架，否则用户会
    // 看到“全局门禁 + 局部门禁”的串联动画。首轮结束后，手动刷新和真实后台
    // 增量才允许使用局部门禁。
    if (_initialRemoteSyncRunning && !_initialRemoteSyncFinished) return false;

    final DateTime now = DateTime.now();
    if (now.isBefore(_homeLocalGateBlockedUntil)) return false;
    return true;
  }

  void _beginHomeLocalGate(String key, {String label = '更新中'}) {
    final String safeKey = key.trim();
    if (safeKey.isEmpty) return;

    // Synology reconciles each album independently. A background change in
    // one folder must never put an interaction-blocking gate over this row.
    final synologyRecentRow =
        safeKey == _homeRecentAddedRowGateKey &&
        !_isLocalPlaybackMode &&
        currentAPI is SynologyAPI;
    if (synologyRecentRow ||
        !this._canBeginHomeLocalGate ||
        !_canPresentHomeLocalSectionGate) {
      // 如果业务 Future 在全局门禁期间迟到，必须主动清掉旧行级状态，
      // 不能让它排队到全局门禁淡出后再补一次骨架动画。
      _localGateReleaseTimers.remove(safeKey)?.cancel();
      _localGateStartedAt.remove(safeKey);
      _localCardGates.complete(safeKey);
      return;
    }

    _localGateReleaseTimers.remove(safeKey)?.cancel();
    _localGateStartedAt[safeKey] = DateTime.now();
    _localCardGates.begin(safeKey, label: label);
  }

  void _completeHomeLocalGate(
    String key, {
    Duration minVisible = const Duration(milliseconds: 620),
  }) {
    final String safeKey = key.trim();
    if (safeKey.isEmpty || !_localCardGates.isActive(safeKey)) return;

    final DateTime startedAt = _localGateStartedAt[safeKey] ?? DateTime.now();
    final Duration elapsed = DateTime.now().difference(startedAt);
    final Duration remaining = elapsed >= minVisible
        ? Duration.zero
        : minVisible - elapsed;

    void release() {
      _localGateReleaseTimers.remove(safeKey)?.cancel();
      _localGateStartedAt.remove(safeKey);
      _localCardGates.complete(safeKey);
    }

    _localGateReleaseTimers.remove(safeKey)?.cancel();
    if (remaining == Duration.zero || !mounted) {
      release();
    } else {
      _localGateReleaseTimers[safeKey] = Timer(remaining, release);
    }
  }

  void _pulseHomeLocalGate(
    String key, {
    String label = '更新中',
    Duration visible = const Duration(milliseconds: 760),
  }) {
    _beginHomeLocalGate(key, label: label);
    _completeHomeLocalGate(key, minVisible: visible);
  }

  String _playlistListSignature(List<Map<String, String>> playlists) {
    return playlists
        .map((item) {
          final String id = (item['id'] ?? '').trim();
          final String name = (item['name'] ?? item['title'] ?? '').trim();
          final String source = (item['source'] ?? '').trim();
          return '$source::$id::$name';
        })
        .join('␟');
  }

  bool _playlistListChanged(List<Map<String, String>> nextPlaylists) {
    return _playlistListSignature(nasPlaylists) !=
        _playlistListSignature(nextPlaylists);
  }

  String _playlistSnapshotSignature(List<Map<String, String>> playlists) {
    return playlists
        .map((Map<String, String> item) {
          return <String>[
            item['source'] ?? '',
            item['id'] ?? '',
            item['name'] ?? item['title'] ?? '',
            item['coverUrl'] ?? '',
            item['songCount'] ?? item['count'] ?? '',
            item['updatedAt'] ?? item['modifiedAt'] ?? '',
          ].map((String value) => value.trim()).join('::');
        })
        .join('␟');
  }

  bool _playlistSnapshotChanged(List<Map<String, String>> nextPlaylists) {
    return _playlistSnapshotSignature(nasPlaylists) !=
        _playlistSnapshotSignature(nextPlaylists);
  }

  String _songCollectionSignature(List<Map<String, String>> songs) {
    // 与 isolate 内的签名算法保持一致：不排序、不拼接 2 万多首歌曲 ID，
    // 避免同步完成时在 UI isolate 制造巨型临时 List/String 和 GC 峰值。
    return _ttSongCollectionSignatureInIsolate(songs);
  }

  bool _songCollectionChanged(List<Map<String, String>> nextSongs) {
    return _songCollectionSignature(nasSongs) !=
        _songCollectionSignature(nextSongs);
  }

  /// 不拼接整库巨型字符串，而是使用双累计哈希比较 Emby 主页可见元数据。
  /// 歌曲 ID 不变但专辑封面 Tag、收藏状态或标题发生变化时，也会触发局部提交。

  void _invalidateHomeDerivedData() {
    _recentAlbumProjectionDirty = true;
    _homeDataRevision++;
  }

  void _notifyHomeVisualChanged({bool invalidateDerived = false}) {
    if (!mounted) return;
    if (invalidateDerived) _invalidateHomeDerivedData();
    _homeDataUpdateTrigger.value = _homeDataUpdateTrigger.value + 1;
  }

  void _notifyHomeArtistArtworkChanged() {
    if (!mounted) return;
    if (_homeVerticalScrollActive.value) {
      _homeArtistArtworkPending = true;
      return;
    }
    _homeArtistArtworkPending = false;
    _homeArtistArtworkUpdateTrigger.value =
        _homeArtistArtworkUpdateTrigger.value + 1;
  }

  void _setHomeScrollActive(bool active) {
    _homeVerticalScrollActive.value = active;
    if (!active && _homeArtistArtworkPending) {
      _notifyHomeArtistArtworkChanged();
    }
  }

  void _publishHomeInteractionLock({required String reason}) {
    final bool nextLocked = _isHomeInteractionLocked;
    if (!nextLocked) _restoreStartupChromeWhenReady();
    if (_homeInteractionLockedSignal.value == nextLocked) return;

    _homeInteractionLockedSignal.value = nextLocked;
    TTDebugProbe.mark(
      'HOME/INTERACTION_LOCK_CHANGED',
      data: <String, dynamic>{
        'locked': nextLocked,
        'reason': reason,
        'libraryGateOpen': _libraryGateOpen,
        'libraryGateHasOpenedOnce': _libraryGateHasOpenedOnce,
        'dbReady': isDbReady,
        'localLibraryPassFinished': _localLibraryPassFinished,
      },
    );
  }

  void _notifyPlaylistDataChanged() {
    if (!mounted) return;
    // 歌单名称、排序和封面不会改变歌曲搜索索引，也不会改变主页的
    // 收藏/艺人/专辑派生缓存。只刷新主页与资料库。
    _homeDataUpdateTrigger.value = _homeDataUpdateTrigger.value + 1;
    _libraryDataUpdateTrigger.value = _libraryDataUpdateTrigger.value + 1;
  }

  void _notifyAllDataChanged() {
    if (!mounted) return;
    // 曲库歌曲/专辑真实变化时才让三个页面和派生缓存一起失效。
    _invalidateHomeDerivedData();
    _homeDataUpdateTrigger.value = _homeDataUpdateTrigger.value + 1;
    _searchDataUpdateTrigger.value = _searchDataUpdateTrigger.value + 1;
    _libraryDataUpdateTrigger.value = _libraryDataUpdateTrigger.value + 1;
  }

  void _publishNetworkLibrary(
    LegacyData data,
    TTHomeLibrarySnapshot prepared,
    String authFingerprint,
  ) {
    nasSongs = prepared.songs;
    nasAlbums = data.albums;
    TTPlayer.instance.globalSongs = nasSongs;
    _nasSongIndex = prepared.index;
    _localLibraryPassFinished = true;
    _lastAppliedLocalPresentationSignature = data.orderedPresentationSignature;
    _lastAppliedLocalAuthFingerprint = authFingerprint;
    _libraryGateBadge = '${nasSongs.length} 首';
    _notifyAllDataChanged();
  }

  /// 商业级主页状态提交。
  ///
  /// 曲库、专辑和歌单已经由三个独立 ValueNotifier 驱动内嵌页面，不需要每次
  /// 刷新都让 HomeScreen 根 Stack、三个 Navigator、动态背景、抽屉和播放器
  /// 一起 setState。只有首启门禁/交互锁真实发生变化时才重建根壳层。
  void _commitHomeState(
    VoidCallback mutation, {
    required bool rebuildRoot,
    required String reason,
  }) {
    if (!mounted) return;
    if (rebuildRoot) {
      setState(mutation);
    } else {
      mutation();
    }
    TTDebugProbe.mark(
      'HOME/STATE_COMMIT',
      data: <String, dynamic>{
        'reason': reason,
        'rootRebuild': rebuildRoot,
        'songs': nasSongs.length,
        'playlists': nasPlaylists.length,
        'albums': nasAlbums.length,
      },
    );
  }

  void _ensureHomeDerivedData() {
    final int favoriteRevision = TTPlayer.instance.favoriteUpdateTrigger.value;
    final String serviceKey = _isLocalPlaybackMode
        ? 'local|device'
        : MusicAccountScope.fromApi(currentAPI).canonicalIdentity;

    if (_homeDerivedCacheRevision == _homeDataRevision &&
        _homeDerivedFavoriteRevision == favoriteRevision &&
        _homeDerivedServiceKey == serviceKey) {
      return;
    }

    final List<Map<String, String>> liked = this
        ._computeCurrentServiceLikedSongs();

    final bool libraryChanged =
        _homeDerivedCacheRevision != _homeDataRevision ||
        _homeDerivedServiceKey != serviceKey;
    if (libraryChanged) {
      final Map<String, int> artistCounts = <String, int>{};
      final Map<String, String> artistCovers = <String, String>{};
      final Map<String, List<Map<String, String>>> artistSongs =
          <String, List<Map<String, String>>>{};
      for (final Map<String, String> song in nasSongs) {
        final String rawArtist = TTAudioStationAlbumMerge.trackArtistOf(song);
        final artists = widget.platformAccount == null
            ? TTAudioStationAlbumMerge.artistNamesOf(rawArtist, includeCombined: false)
            : TTArtistCredits.forSong(song, fallback: rawArtist)
                .map((credit) => credit.name).toSet();

        for (final String artist in artists) {
          final String normalized =
              TTAudioStationAlbumMerge.normalizeArtistText(artist);
          if (normalized.isEmpty || normalized == 'various artists') continue;
          artistCounts[artist] = (artistCounts[artist] ?? 0) + 1;
          (artistSongs[artist] ??= <Map<String, String>>[]).add(song);
        }
        final cover = TTSongArtwork.resolveUrl(song);
        if (cover.isNotEmpty) {
          for (final artist in TTAudioStationAlbumMerge.artistsForSongCover(
            song,
          )) {
            artistCovers.putIfAbsent(artist, () => cover);
          }
        }
      }
      final List<String> sortedArtists =
          artistCounts.keys.toList(growable: false)..sort((String a, String b) {
            final int countCompare = (artistCounts[b] ?? 0).compareTo(
              artistCounts[a] ?? 0,
            );
            return countCompare != 0 ? countCompare : a.compareTo(b);
          });

      _cachedArtistCount = artistCounts.length;
      _cachedArtistCovers = Map<String, String>.unmodifiable(artistCovers);
      _cachedHomeArtists = List<String>.unmodifiable(sortedArtists);
      _cachedHomeArtistSongs =
          Map<String, List<Map<String, String>>>.unmodifiable(
            <String, List<Map<String, String>>>{
              for (final String artist in _cachedHomeArtists)
                artist: List<Map<String, String>>.unmodifiable(
                  artistSongs[artist] ?? const <Map<String, String>>[],
                ),
            },
          );
      _homeAlbumIdentityBySong.clear();
      _homeAlbumIdentities.clear();
      final service = _isLocalPlaybackMode ? 'local' : currentAPI.serviceName;
      for (final song in nasSongs) {
        _homeAlbumIdentityBySong[(song['id'] ?? '')
            .trim()] = TTAudioStationAlbumMerge.albumOrderIdentity(
          song,
          serviceFallback: service,
        );
      }
      final albums = TTAudioStationAlbumMerge.coalesceAlbumCards(
        nasAlbums.reversed.toList(growable: false),
        serviceFallback: service,
      );
      _homeCoalescedAlbums = _isLocalPlaybackMode
          ? albums
          : albums
                .where(
                  (album) => const {'album', 'single', 'ep'}.contains(
                    TTAudioStationAlbumMerge.albumReleaseKindOf(album),
                  ),
                )
                .toList(growable: false);
      for (final album in _homeCoalescedAlbums) {
        _homeAlbumIdentities[album] =
            TTAudioStationAlbumMerge.albumOrderIdentity(
              album,
              serviceFallback: service,
            );
      }
    }

    final likedAlbumIdentities = <String>{
      for (final song in liked)
        if ((_homeAlbumIdentityBySong[(song['id'] ?? '').trim()] ?? '')
            .isNotEmpty)
          _homeAlbumIdentityBySong[(song['id'] ?? '').trim()]!,
    };
    final favoriteAlbums = <Map<String, dynamic>>[];
    final otherAlbums = <Map<String, dynamic>>[];
    for (final album in _homeCoalescedAlbums) {
      (likedAlbumIdentities.contains(_homeAlbumIdentities[album])
              ? favoriteAlbums
              : otherAlbums)
          .add(album);
    }
    _cachedLikedSongs = liked;
    _cachedRecommendedAlbums = List<Map<String, dynamic>>.unmodifiable([
      ...favoriteAlbums,
      ...otherAlbums,
    ]);

    _homeDerivedCacheRevision = _homeDataRevision;
    _homeDerivedFavoriteRevision = favoriteRevision;
    _homeDerivedServiceKey = serviceKey;
  }

  bool _sideDrawerLayoutUpdateScheduled = false;

  bool get _sidePanelsNeedCompaction {
    final width = MediaQuery.sizeOf(context).width;
    return TTHomeSidePanelLayout.needsCompactHistory(
      viewportWidth: width,
      historyWidth: _resolveHistoryDrawerLayoutWidth(width),
      rightWidth: _resolveMvDrawerLayoutWidth(
        width,
        GlobalMvManager.instance.drawerWidth.value,
      ),
    );
  }

  void _onMvDrawerVisibilityChanged() {
    if (!mounted) return;
    if (GlobalMvManager.instance.showMvDrawer.value) {
      _narrowHistoryExpanded = false;
    }
    _onSideDrawerLayoutChanged();
  }

  void _onHistoryDrawerLayoutChanged() {
    if (!mounted) return;
    final history = GlobalHistoryManager.instance;
    if (!_loadingChromeLocked &&
        history.isCurrentDrawerHost(_historyDrawerHostOwner) &&
        history.showHistoryDrawer.value &&
        history.sidebarScale.value == TTCollectionSidebarScale.expanded &&
        _sidePanelsNeedCompaction) {
      // Close through the media owner so hidden MV work cannot resume later.
      if (_activeNestedRouteName == TTAiChatPage.routeName) {
        _collapseAiDesk();
      }
      GlobalMvManager.instance.setShowMvDrawer(false);
    }
    _onSideDrawerLayoutChanged();
  }

  void _toggleHistoryScale(bool expand) {
    if (!_ensureHomeInteractive()) return;
    _narrowHistoryExpanded =
        expand && (_showGlobalQueuePanel || _batchPanel.visible.value);
    GlobalHistoryManager.instance.setSidebarScale(
      expand
          ? TTCollectionSidebarScale.expanded
          : TTCollectionSidebarScale.compact,
    );
    // An automatically collapsed rail can still have an expanded preference.
    _onHistoryDrawerLayoutChanged();
  }

  void _onSideDrawerLayoutChanged() {
    if (!mounted || _sideDrawerLayoutUpdateScheduled) return;

    // 拖拽事件可能在一个 vsync 内多次到达。把布局刷新收敛到下一帧，
    // 让主页、历史和 MV 三个边界最多各消费一次最新宽度，避免重复走整棵布局树。
    _sideDrawerLayoutUpdateScheduled = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      _sideDrawerLayoutUpdateScheduled = false;
      if (mounted) setState(() {});
    });
  }

  Future<void> _repairMissingLinkedPlaylistCovers(
    List<Map<String, String>> playlists,
  ) async {
    final List<Map<String, String>> missing = playlists
        .where((Map<String, String> playlist) {
          final String source = (playlist['source'] ?? '').trim().toLowerCase();
          final String id = (playlist['id'] ?? '').trim();
          return source == 'netease' &&
              id.isNotEmpty &&
              _ttResolveLinkedPlaylistCoverUrl(playlist).isEmpty &&
              !_linkedPlaylistCoverRepairAttempted.contains(id);
        })
        .toList(growable: false);

    // 网易账号可能有大量歌单。采用小批量并发，既能快速补图，又避免主页
    // 首屏瞬间创建几十个详情请求。
    const int maxParallel = 4;
    for (int offset = 0; offset < missing.length; offset += maxParallel) {
      if (!mounted) return;
      final List<Map<String, String>> batch = missing
          .skip(offset)
          .take(maxParallel)
          .toList(growable: false);
      await Future.wait<void>(
        batch.map(
          (Map<String, String> playlist) =>
              _repairLinkedPlaylistCover(playlist),
        ),
        eagerError: false,
      );
    }
  }

  Future<void> _repairLinkedPlaylistCover(
    Map<String, String> playlist, {
    bool forceTrackFallback = false,
  }) async {
    final String source = (playlist['source'] ?? '').trim().toLowerCase();
    final String id = (playlist['id'] ?? '').trim();
    final String remoteId = (playlist['remotePlaylistId'] ?? id).trim();
    if (source != 'netease' || id.isEmpty || remoteId.isEmpty) return;
    if (!_linkedPlaylistCoverRepairing.add(id)) return;
    _linkedPlaylistCoverRepairAttempted.add(id);

    try {
      final String cachedFallback =
          ((playlistCoverCache[id]?.isNotEmpty ?? false)
                  ? playlistCoverCache[id]!.first
                  : '')
              .trim();
      final String modelFallback = _ttResolveLinkedPlaylistCoverUrl(playlist);
      final String resolved = await NeteasePlaylistService.instance
          .resolvePlaylistCoverUrl(
            remoteId,
            fallback: modelFallback.isNotEmpty ? modelFallback : cachedFallback,
            preferTrackFallback: forceTrackFallback,
          );
      if (!mounted || resolved.isEmpty) return;

      final List<String> nextCover = List<String>.unmodifiable(
        _withFreshCoverSid(<String>[resolved]),
      );
      if (listEquals(playlistCoverCache[id], nextCover)) return;

      playlistCoverCache[id] = nextCover;
      _notifyHomeVisualChanged();
      _publishPlaylistSessionSnapshot(reason: 'netease-cover-repair');
      unawaited(_persistPlaylistCoverCache());

      AppLogger.log(
        '网易云歌单封面已补全',
        tag: 'NETEASE-COVER',
        details: <String, Object?>{
          'playlistId': remoteId,
          'fallbackToTrack': forceTrackFallback,
        },
        showInUi: false,
      );
    } catch (error, stackTrace) {
      AppLogger.warning(
        '网易云歌单封面回源失败',
        tag: 'NETEASE-COVER',
        details: <String, Object?>{
          'playlistId': remoteId,
          'error': '$error',
          'stackTrace': '$stackTrace',
        },
      );
    } finally {
      _linkedPlaylistCoverRepairing.remove(id);
    }
  }

  void _onNeteasePlaylistCoverFailed(
    Map<String, String> playlist,
    String failedUrl,
    Object error,
  ) {
    final String id = (playlist['id'] ?? '').trim();
    if (id.isEmpty) return;

    final int failures = (_linkedPlaylistCoverFailures[id] ?? 0) + 1;
    _linkedPlaylistCoverFailures[id] = failures;
    if (failures > 2 || _linkedPlaylistCoverRepairing.contains(id)) return;

    AppLogger.warning(
      '网易云歌单封面 CDN 候选均加载失败，正在回源修复',
      tag: 'NETEASE-COVER',
      details: <String, Object?>{
        'playlistId': playlist['remotePlaylistId'] ?? id,
        'attempt': failures,
        'failedUrl': CoverCacheManager.safeLogUrl(failedUrl),
        'error': '$error',
      },
    );

    // CDN 地址有效但当前节点不可达时，改用歌单首曲专辑封面。该路径与
    // 歌单封面 CDN 独立，能够覆盖运营商 DNS/节点异常。
    unawaited(_repairLinkedPlaylistCover(playlist, forceTrackFallback: true));
  }

  void _onLinkedPlaylistsChanged() {
    if (!mounted) return;

    final List<Map<String, String>> playlists =
        LinkedPlaylistService.instance.playlistsNotifier.value;
    final Set<String> nextIds = playlists
        .map((Map<String, String> item) => (item['id'] ?? '').trim())
        .where((String id) => id.isNotEmpty)
        .toSet();

    bool coverCacheChanged = false;
    for (final String removedId in _knownLinkedPlaylistIds.difference(
      nextIds,
    )) {
      if (playlistCoverCache.remove(removedId) != null) {
        coverCacheChanged = true;
      }
      _linkedPlaylistCoverRepairing.remove(removedId);
      _linkedPlaylistCoverRepairAttempted.remove(removedId);
      _linkedPlaylistCoverFailures.remove(removedId);
    }

    for (final Map<String, String> playlist in playlists) {
      final String id = (playlist['id'] ?? '').trim();
      final String coverUrl = _ttResolveLinkedPlaylistCoverUrl(playlist);
      if (id.isEmpty) continue;

      if (coverUrl.isNotEmpty) {
        final List<String> nextCover = List<String>.unmodifiable(
          _withFreshCoverSid(<String>[coverUrl]),
        );
        if (!listEquals(playlistCoverCache[id], nextCover)) {
          playlistCoverCache[id] = nextCover;
          coverCacheChanged = true;
        }
      } else if (playlistCoverCache.remove(id) != null) {
        coverCacheChanged = true;
      }
    }
    _knownLinkedPlaylistIds = nextIds;
    _notifyHomeVisualChanged();

    _publishPlaylistSessionSnapshot(reason: 'linked-playlists');
    unawaited(_repairMissingLinkedPlaylistCovers(playlists));

    if (coverCacheChanged) {
      unawaited(_persistPlaylistCoverCache());
    }

    TTDebugProbe.mark(
      'HOME/LINKED_PLAYLISTS_COMMITTED',
      data: <String, dynamic>{
        'count': playlists.length,
        'coverCacheChanged': coverCacheChanged,
        'syncRevision':
            PlatformManager.instance.linkedPlaylistSyncNotifier.value.revision,
      },
    );
  }

  void _onLinkedPlaylistSyncChanged() {
    if (!mounted) return;
    final TTLinkedPlaylistSyncSnapshot snapshot =
        PlatformManager.instance.linkedPlaylistSyncNotifier.value;

    TTDebugProbe.mark(
      'HOME/LINKED_PLAYLIST_SYNC_STATE',
      data: <String, dynamic>{
        'phase': snapshot.phase.name,
        'revision': snapshot.revision,
        'sources': snapshot.sources.join(','),
        'reason': snapshot.reason,
        'count': snapshot.playlistCount,
        'errors': snapshot.sourceErrors.keys.join(','),
      },
    );
  }

  @override
  void initState() {
    super.initState();
    unawaited(TTAiAppNavigation.mcp.value?.stop());
    TTAiAppNavigation.owner = this;
    TTAiAppNavigation.localMode = _isLocalPlaybackMode;
    TTAiAppNavigation.open = _openAiApplicationPage;
    TTAiAppNavigation.openPlaylist = (playlist, cancellation) async {
      final session = _buildCurrentSessionIdentity();
      await _focusAiDestination();
      cancellation.check();
      if (!mounted || session != _buildCurrentSessionIdentity()) {
        throw const TTAiException('账号或服务已切换，未打开歌单。');
      }
      await _openHomePlaylist(context, playlist);
    };
    TTAiAppNavigation.availablePages = _aiAvailablePages;
    TTAiAppNavigation.createPlaylist = (name) async {
      if (!mounted ||
          _creatingSidebarPlaylist ||
          _isLocalPlaybackMode ||
          !_ensureHomeInteractive(toast: false))
        return false;
      final api = currentAPI;
      if (!api.capabilities.canCreatePlaylist) return false;
      _creatingSidebarPlaylist = true;
      try {
        return await _submitSidebarPlaylist(
              api,
              _buildCurrentSessionIdentity(),
              TTPlaylistDraft(name: name),
            ) ==
            null;
      } finally {
        _creatingSidebarPlaylist = false;
      }
    };
    TTAiAppNavigation.songWorkflow = _openAiSongWorkflow;
    TTAiAppNavigation.addToPlaylist = (song, playlist) async {
      if (!mounted || !_ensureHomeInteractive(toast: false)) return false;
      return PlaylistActionHelper.addToPlaylist(
        context,
        song: song,
        playlist: playlist,
      );
    };
    _batchPanel.visible.addListener(_onBatchPanelVisibilityChanged);
    TTDesktopLyricsHost.instance.settingsRequests.addListener(
      _openDesktopLyricsSettingsFromSatellite,
    );
    _startupChrome = TTHomeChromeSnapshot.read(
      TTServiceBootstrap.cachedPreferences,
      local: _isLocalPlaybackMode,
    );
    unawaited(_restoreHomeLayoutPreference());
    if (_isLocalPlaybackMode) {
      // 在线主页与本地主页共享同一 HomeScreen 类，但门禁状态必须完全隔离。
      // 本地模式不能继承上一个账号会话的静态门禁，也不能在退出后把本地门禁
      // 写回在线会话快照。
      _libraryGateOpen = false;
      _libraryGateHasOpenedOnce = false;
      _localLibraryPassFinished = false;
      _initialRemoteSyncFinished = false;
      _initialHomePlaylistsReady = true;
      isLoading = true;
    }
    _homeInteractionLockedSignal = ValueNotifier<bool>(
      _isHomeInteractionLocked,
    );
    GlobalMvManager.instance.showMvDrawer.addListener(_persistChromeVisibility);
    GlobalHistoryManager.instance.showHistoryDrawer.addListener(
      _persistChromeVisibility,
    );

    // 首帧先接管历史数据作用域；加载时的打开状态来自独立的布局偏好。
    GlobalHistoryManager.instance.attachDrawerHost(
      _historyDrawerHostOwner,
      resetClosed: true,
      localPlaybackMode: _isLocalPlaybackMode,
    );
    // 「我的锁定」的打开器只能由当前挂载的主页提供：它同时持有服务端曲库
    // 与嵌套路由。作用域随历史模块同步，这里只补一次对齐，重复调用无副作用。
    TTPinnedShortcuts.instance.registerOpener(_openPinnedShortcut);
    GlobalHistoryManager.instance.syncPinnedShortcutScope();
    TTHomeCardDragController.instance.active.addListener(
      _onHomeCardDragActiveChanged,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final GlobalHistoryManager manager = GlobalHistoryManager.instance;
      if (!manager.isCurrentDrawerHost(_historyDrawerHostOwner)) return;

      // 重置旧宿主命令，但保留加载层使用的布局快照。资料库就绪后再交还
      // 可见状态，避免在 initState / 路由 build 期间通知旧页面。
      manager.closeHistoryDrawerForHost(_historyDrawerHostOwner);
      setState(() {
        _historyDrawerBootSuppressed = false;
        _historyDrawerAnimationsEnabled = true;
      });
      if (!_isHomeInteractionLocked) _restoreStartupChromeWhenReady();
    });

    WidgetsBinding.instance.addObserver(this);
    final initialLifecycle =
        WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
    // An unfocused desktop window is still visible. Apply the same transient
    // inactive policy at mount as in didChangeAppLifecycleState, otherwise the
    // first remote sync never starts and an empty local cache stays covered.
    _desktopTransientInactivePending =
        _usesDesktopLifecyclePolicy &&
        initialLifecycle == AppLifecycleState.inactive;
    _lastMeaningfulLifecycleState = _desktopTransientInactivePending
        ? AppLifecycleState.resumed
        : initialLifecycle;
    _appInForeground = _isMeaningfulForegroundState(
      _lastMeaningfulLifecycleState,
    );
    _immersiveRouteActive = TTImmersiveRouteController.active.value;
    TTImmersiveRouteController.active.addListener(
      _onImmersiveRouteActivityChanged,
    );
    unawaited(AppLogger.ensureInitialized());
    unawaited(_homePageRefreshController.restore());
    // 在线作用域预热必须延后到 _loadGlobalSettings + 真实鉴权完成之后。
    // 冷启动阶段 currentAPI 仍可能指向默认/上一服务，提前 resolve 会让 Emby
    // 作用域短暂进入群晖主页。绑定逻辑统一收口到 _bindAuthenticatedHistorySession。
    AppLogger.log(
      _isLocalPlaybackMode ? '本地主页初始化' : '主页初始化',
      tag: _isLocalPlaybackMode ? 'LOCAL_PLAYER' : 'HOME',
      showInUi: false,
    );
    _navigationHistory = TTNavigationHistory(
      onChanged: _notifyTopBarNavigationChanged,
      onSelectTab: (index) => _switchTopLevelTab(index, recordHistory: false),
      onReplay: _onHistoryRouteReplay,
    );
    _homeNavObserver = _navigationHistory.observerFor(0);
    _searchNavObserver = _navigationHistory.observerFor(1);
    _aiNavObserver = _navigationHistory.observerFor(_aiTab);
    _homeReturnScrollObserver = TTHomeReturnScrollObserver(
      onReturnToHome: _scrollHomeToTop,
      onLeaveHome: _homeScrollToTopAnimation.cancel,
    );
    _stableTopLevelNavigators = _buildStableTopLevelNavigators();
    unawaited(_installDebugProbe());
    if (_isLocalPlaybackMode) {
      _libraryGateTitle = '欢迎回来';
      _libraryGateSubtitle = '正在载入本地资料库';
      _libraryGateBadge = '本地播放器';
    } else if (!widget.sessionAlreadyAuthenticated) {
      _libraryGateTitle = '欢迎回来';
      _libraryGateSubtitle = '正在恢复登录状态';
      _libraryGateBadge = '自动登录';
    } else {
      _libraryGateTitle = '欢迎回来';
      _libraryGateSubtitle = '正在准备资料库';
      _libraryGateBadge = '登录成功';
    }
    AppLogger.log(
      _isLocalPlaybackMode ? '主页接收本地模式启动交接' : '主页接收登录启动交接',
      tag: _isLocalPlaybackMode ? 'LOCAL_PLAYER' : 'HOME',
      details: <String, Object?>{
        'localPlaybackMode': _isLocalPlaybackMode,
        'initialLocalFiles': widget.initialLocalFiles.length,
        'sessionAlreadyAuthenticated': widget.sessionAlreadyAuthenticated,
        'isarAlreadyOpen': Isar.getInstance() != null,
      },
      showInUi: false,
    );

    // 外接平台/API 桥接属于全局网络扩展能力，不属于 Synology / Emby /
    // Navidrome 账号曲库。无论进入在线主页还是本地主页，都建立同一套监听与
    // 串行同步桥；本地模式仍只把本机歌曲写入 nasSongs/globalSongs。
    if (widget.platformAccount == null) {
    LinkedPlaylistService.instance.playlistsNotifier.addListener(
      _onLinkedPlaylistsChanged,
    );
    _onLinkedPlaylistsChanged();
    PlatformManager.instance.linkedPlaylistSyncNotifier.addListener(
      _onLinkedPlaylistSyncChanged,
    );
    _onLinkedPlaylistSyncChanged();
    // 外接歌单属于主页增强能力，不是首屏曲库的硬依赖。监听先注册以保留
    // 已有快照；桥接本身包含配置恢复与首次网络同步，必须等真实首帧和登录
    // 过渡完成后再启动，避免与 Isar 快照恢复、首屏布局争抢主线程/网络资源。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _linkedPlaylistBridgeInitTimer?.cancel();
      _linkedPlaylistBridgeInitTimer = Timer(
        const Duration(milliseconds: 520),
        () {
          _linkedPlaylistBridgeInitTimer = null;
          if (!mounted) return;
          unawaited(
            PlatformManager.instance
                .initializeLinkedPlaylistBridge()
                .catchError((Object error, StackTrace stackTrace) {
                  AppLogger.warning(
                    '外接歌单桥接后台初始化失败',
                    tag: 'SOURCE-PLAYLIST',
                    details: <String, Object?>{
                      'error': '$error',
                      'stackTrace': '$stackTrace',
                    },
                  );
                }),
          );
        },
      );
    });
    } else {
      if (widget.platformAccount!.platform.isSpokenOnlyHome) {
        _homeCategory.value = const TTHomeSelection(TTHomeCategory.podcast);
      }
      _platformFavoriteRevision = widget.platformAccount!.favoriteRevision;
      widget.platformAccount!.libraryRevision.addListener(
        _onPlatformLibraryChanged,
      );
      unawaited(
        widget.platformAccount!.refreshDiscovery().catchError((Object _) {}),
      );
      if (widget.platformAccount != null) {
        _platformHomeRefreshTimer = Timer.periodic(
          const Duration(minutes: 30),
          (_) {
            if (mounted && _appInForeground) {
              unawaited(
                widget.platformAccount!
                    .refreshNativeHome(onlyIfStale: true)
                    .catchError((Object _) {}),
              );
            }
          },
        );
      }
    }
    if (_isLocalPlaybackMode) {
      TTLocalFileOpenCoordinator.instance.setLocalModeConsumerActive(true);
      _localFileOpenSubscription = TTLocalFileOpenCoordinator
          .instance
          .filesOpened
          .listen((List<String> files) {
            if (!mounted || files.isEmpty) return;
            unawaited(
              _addLocalFiles(files, autoPlayFirst: true, source: '系统打开'),
            );
          });
      unawaited(_initializeLocalMode());
    } else {
      unawaited(_initializeApp());

      globalPlaylistCreated.addListener(_onGlobalPlaylistCreated);
      globalPlaylistUpdated.addListener(_onGlobalPlaylistUpdated);
      globalPlaylistRemoteRefreshTrigger.addListener(
        _onGlobalPlaylistRemoteRefreshTrigger,
      );
      globalSongTagUpdated.addListener(_onGlobalSongTagUpdated);
      globalRefreshTrigger.addListener(_onGlobalRefreshTrigger);
    }
    GlobalMvManager.instance.drawerWidth.addListener(
      _onSideDrawerLayoutChanged,
    );
    GlobalMvManager.instance.showMvDrawer.addListener(
      _onMvDrawerVisibilityChanged,
    );
    GlobalMvManager.instance.isDrawerResizing.addListener(
      _onSideDrawerLayoutChanged,
    );
    // 音乐库侧边栏同时支持档位切换与连续宽度拖拽，布局需要监听两类状态。
    GlobalHistoryManager.instance.sidebarScale.addListener(
      _onHistoryDrawerLayoutChanged,
    );
    GlobalHistoryManager.instance.sidebarWidth.addListener(
      _onHistoryDrawerLayoutChanged,
    );
    GlobalHistoryManager.instance.isSidebarResizing.addListener(
      _onSideDrawerLayoutChanged,
    );
  }

  Future<void> _restoreHomeLayoutPreference() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (!mounted || _homeTabRestored) return;
      final int saved = prefs.getInt(_homeTabPreferenceKey) == 1 ? 1 : 0;
      if (saved != _currentTabIndex) {
        setState(() => _currentTabIndex = saved);
        _navigationHistory.resetInitialTab(saved);
      }
      _homeTabRestored = true;
    } catch (_) {
      _homeTabRestored = true;
    }
  }

  void _restoreStartupChromeWhenReady() {
    if (!_startupChromePending) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_startupChromePending || _isHomeInteractionLocked)
        return;
      if (!GlobalHistoryManager.instance.isCurrentDrawerHost(
        _historyDrawerHostOwner,
      ))
        return;
      GlobalMvManager.instance.setShowMvDrawer(
        _startupChrome.showMv && globalEnableMvDrawer.value,
      );
      GlobalHistoryManager.instance.setShowHistoryDrawer(
        _startupChrome.showHistory,
      );
      setState(() => _startupChromePending = false);
    });
  }

  void _persistChromeVisibility() {
    // Login and account switching deliberately reset managers. Those temporary
    // resets must not replace the last user-visible panel arrangement.
    if (!mounted ||
        _loadingChromeLocked ||
        LoginScreen.logoutPersistenceGeneration != _mountLogoutGeneration ||
        !GlobalHistoryManager.instance.isCurrentDrawerHost(
          _historyDrawerHostOwner,
        ))
      return;
    final next = TTHomeChromeSnapshot(
      showMv: GlobalMvManager.instance.showMvDrawer.value,
      showHistory: GlobalHistoryManager.instance.showHistoryDrawer.value,
    );
    if (next.showMv == _startupChrome.showMv &&
        next.showHistory == _startupChrome.showHistory)
      return;
    _startupChrome = next;
    unawaited(
      next.save(
        local: _isLocalPlaybackMode,
        preferences: TTServiceBootstrap.cachedPreferences,
      ),
    );
  }

  void _persistHomeTabPreference(int index) {
    unawaited(
      SharedPreferences.getInstance()
          .then((SharedPreferences prefs) {
            return prefs.setInt(_homeTabPreferenceKey, index.clamp(0, 2));
          })
          .catchError((_) => false),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _homeRootRoute) {
      TTDebugProbe.routeObserver.unsubscribe(this);
      _homeRootRoute = route is PageRoute<dynamic> ? route : null;
      if (_homeRootRoute != null) {
        TTDebugProbe.routeObserver.subscribe(this, _homeRootRoute!);
      }
    }
    if (_homeStaticAssetsPrecached) return;
    _homeStaticAssetsPrecached = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final List<String> assets = <String>[
        UiAssets.homeArtistBg,
        UiAssets.homeAlbumBg,
        UiAssets.homeSongBg,
        UiAssets.homeDailyRandomBg,
      ].where((String path) => path.trim().isNotEmpty).toSet().toList();

      for (final String asset in assets) {
        unawaited(
          precacheImage(AssetImage(asset), context).catchError((Object error) {
            debugPrint('【主页静态卡片】资源预解码失败 asset=$asset error=$error');
          }),
        );
      }
    });
  }

  bool get _isImmersiveReturnCooldown {
    if (_lastImmersiveRouteExitAt.millisecondsSinceEpoch == 0) return false;
    return DateTime.now().difference(_lastImmersiveRouteExitAt) <
        const Duration(milliseconds: 1800);
  }

  bool get _isProtectedRouteReturnCooldown => _isImmersiveReturnCooldown;

  bool get _shouldSuspendBackgroundWork =>
      !_appInForeground || _immersiveRouteActive || _heavyDetailRouteDepth > 0;

  void _onImmersiveRouteActivityChanged() {
    final bool next = TTImmersiveRouteController.active.value;
    if (_immersiveRouteActive == next) return;
    final bool wasActive = _immersiveRouteActive;
    _immersiveRouteActive = next;
    if (next) {
      ++_backgroundWorkEpoch;
      _immersiveReturnResumeTimer?.cancel();
    }
    if (wasActive && !next) {
      _lastImmersiveRouteExitAt = DateTime.now();

      // NavigatorObserver.didPop 会在反向路由动画开始时就发布 active=false。
      // 旧版此处立刻恢复 deferred Isar reload，可能与“桌面 -> 手机”首次可见
      // 布局和 Liquid Glass 恢复同帧竞争。商业级策略是先复用内存快照上墙，
      // 把数据库后台恢复推迟到 route reverse transition + 首个稳定帧之后。
      _immersiveReturnResumeTimer?.cancel();
      _immersiveReturnResumeTimer = Timer(
        const Duration(milliseconds: 380),
        () {
          if (!mounted || _immersiveRouteActive) return;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _immersiveRouteActive) return;
            _resumeDeferredIsarReloadIfNeeded();
            _resumePendingPlaylistCoverRefresh();
            _resumePlatformFavoriteRefresh();
          });
        },
      );

      TTDebugProbe.mark(
        'HOME/IMMERSIVE_RETURN_REUSE_SNAPSHOT',
        data: <String, dynamic>{
          'gateOpened': _libraryGateHasOpenedOnce,
          'songs': nasSongs.length,
          'deferredIsarResumeMs': 380,
        },
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_usesDesktopLifecyclePolicy) {
      // Windows 原生移动 / 缩放循环会短暂发送 inactive，但主页仍然可见。
      // 直接忽略可避免同步、头像预取和 Isar 重载在拖动窗口时被反复打断。
      if (state == AppLifecycleState.inactive) {
        _desktopTransientInactivePending = true;
        return;
      }

      // resumed 只是在结束本次原生窗口交互，且此前没有提交真实后台状态。
      if (state == AppLifecycleState.resumed &&
          _desktopTransientInactivePending &&
          _lastMeaningfulLifecycleState == AppLifecycleState.resumed) {
        _desktopTransientInactivePending = false;
        return;
      }

      _desktopTransientInactivePending = false;
    }

    if (state == _lastMeaningfulLifecycleState) return;
    _lastMeaningfulLifecycleState = state;

    _appInForeground = _isMeaningfulForegroundState(state);
    if (_appInForeground && widget.platformAccount != null) {
      unawaited(
        widget.platformAccount!
            .refreshNativeHome(onlyIfStale: true)
            .catchError((Object _) {}),
      );
    }
    if (!_appInForeground) unawaited(TTPlayer.instance.playFrequency.flush());
    if (_isLocalPlaybackMode) {
      if (_appInForeground) {
        unawaited(
          Future<void>.delayed(const Duration(milliseconds: 320), () async {
            if (!mounted || _localLibraryMutationBusy) return;
            try {
              await _localLibrary.refreshWatchedFolders(source: '恢复前台刷新本地资料库');
              if (mounted) {
                await _applyLocalLibrarySnapshot(reason: 'foreground-resume');
              }
            } catch (_) {}
          }),
        );
      }
      return;
    }
    if (!_appInForeground) {
      // Invalidate in-flight background enumerations as well as future ticks.
      ++_backgroundWorkEpoch;
      _artistAvatarPrefetchDebounce?.cancel();
      _synologyRecentAlbumRealtimeTimer?.cancel();
      _synologyRecentAlbumRealtimeTimer = null;
      return;
    }

    _startSynologyRecentAlbumRealtimeRefresh();

    // 只有从 hidden / paused / detached 等真实后台状态恢复时才继续延迟任务。
    _resumeDeferredIsarReloadIfNeeded();

    // 用户可能在应用后台通过 DSM / Audio Station 删除歌曲。恢复前台后立即探测。
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 450), () async {
        if (!mounted || !this._canRunRouteSafeBackgroundWork) return;
        _resumePlatformFavoriteRefresh();
        await _checkLibraryChanges();
        await _refreshSynologyRecentlyAddedRealtime(
          reason: 'foreground-resume',
        );
      }),
    );
  }

  Future<void> _waitForHomeRefreshFeedback(Future<void> task) async {
    final Stopwatch visibleWatch = Stopwatch()..start();
    await Future.any<void>(<Future<void>>[
      task,
      Future<void>.delayed(_homeRefreshFeedbackBudget),
    ]);

    final Duration remaining =
        _homeRefreshFeedbackMinVisible - visibleWatch.elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
  }

  /// 等待顶部刷新控件完全收回，并避开用户滚动帧后再提交大快照。
  ///
  /// homeDetached 策略已经把业务启动放到动画之后；这里是第二层保险，覆盖
  /// Isar watch、前台恢复和服务端轻量顺序回调等并非由下拉动作直接触发的提交。
  Future<void> _waitForHomeRefreshCommitWindow({required String reason}) async {
    if (!mounted) return;
    final Stopwatch watch = Stopwatch()..start();
    int loops = 0;
    while (mounted &&
        (_homePageRefreshController.isVisibleRefreshing ||
            _homeIsActivelyScrolling) &&
        loops < 24) {
      await Future<void>.delayed(const Duration(milliseconds: 32));
      loops++;
    }
    try {
      await SchedulerBinding.instance.endOfFrame.timeout(
        const Duration(milliseconds: 120),
      );
    } catch (_) {}
    await Future<void>.delayed(const Duration(milliseconds: 12));
    TTDebugProbe.mark(
      'HOME/REFRESH_COMMIT_WINDOW_READY',
      data: <String, dynamic>{
        'reason': reason,
        'waitMs': watch.elapsedMilliseconds,
        'loops': loops,
        'visibleRefresh': _homePageRefreshController.isVisibleRefreshing,
        'scrolling': _homeIsActivelyScrolling,
      },
    );
  }

  Future<void> _performCommercialHomeRefresh({
    required int sequence,
    required String reason,
    required bool forceLinkedPlaylists,
    required bool allowDestructivePlaylistEmpty,
  }) async {
    final Stopwatch watch = Stopwatch()..start();
    String errorText = '';

    try {
      // 第一阶段只刷新当前服务端的官方曲库/歌单。旧版把外接平台同步并发
      // 启动，会与 login、Song.list、Isar 写入、JSON 解析同时抢占连接池和主线程。
      await _silentSyncNAS(
        allowDestructivePlaylistEmpty: allowDestructivePlaylistEmpty,
        showSectionGates: false,
      );

      // 第二阶段在核心曲库完成并经过安全帧后再同步外接平台。外接歌单属于
      // 低优先级内容，不允许拖慢主页刷新动画或阻塞当前服务端数据上墙。
      if (forceLinkedPlaylists && this._canRunRouteSafeBackgroundWork) {
        await Future<void>.delayed(_homeRefreshLinkedPlaylistStagger);
        await _waitForHomeRefreshCommitWindow(
          reason: 'linked-playlist-stage-$reason',
        );
        if (this._canRunRouteSafeBackgroundWork) {
          await PlatformManager.instance.requestLinkedPlaylistSync(
            reason: reason,
            force: true,
          );
        }
      }
    } catch (error, stackTrace) {
      errorText = error.toString();
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/commercialHomeRefresh.nonFatal',
        fatal: false,
        extra: <String, dynamic>{
          'sequence': sequence,
          'reason': reason,
          'forceLinkedPlaylists': forceLinkedPlaylists,
        },
      );
    } finally {
      _lastHomeRefreshCompletedAt = DateTime.now();
      _lastHomeRefreshHadError = errorText.trim().isNotEmpty;
      _lastHomeRefreshSourceSignature = _homeRefreshSourceSignature();
      TTDebugProbe.mark(
        'HOME/COMMERCIAL_REFRESH_COMPLETED',
        data: <String, dynamic>{
          'sequence': sequence,
          'reason': reason,
          'costMs': watch.elapsedMilliseconds,
          'error': errorText,
          'hadError': _lastHomeRefreshHadError,
          'songs': nasSongs.length,
          'playlists': nasPlaylists.length,
          'albums': nasAlbums.length,
          'cooldownMs': _homeRefreshDeepSyncCooldown.inMilliseconds,
        },
      );
    }
  }

  String _homeRefreshSourceSignature() {
    final MusicAPI api = currentAPI;
    return <String>[
      api.serviceName.trim().toLowerCase(),
      api.account.trim().toLowerCase(),
      nasSongs.length.toString(),
      nasPlaylists.length.toString(),
      nasAlbums.length.toString(),
    ].join('|');
  }

  bool _shouldSkipDeepHomeRefreshByCooldown(String reason) {
    if (_lastHomeRefreshHadError) return false;
    if (nasSongs.isEmpty && nasPlaylists.isEmpty && nasAlbums.isEmpty) {
      return false;
    }

    final DateTime now = DateTime.now();
    final Duration sinceCompleted = now.difference(_lastHomeRefreshCompletedAt);
    if (sinceCompleted < Duration.zero ||
        sinceCompleted > _homeRefreshDeepSyncCooldown) {
      return false;
    }

    final String currentSignature = _homeRefreshSourceSignature();
    if (_lastHomeRefreshSourceSignature.isNotEmpty &&
        _lastHomeRefreshSourceSignature != currentSignature) {
      return false;
    }

    TTDebugProbe.mark(
      'HOME/COMMERCIAL_REFRESH_SKIPPED_COOLDOWN',
      data: <String, dynamic>{
        'reason': reason,
        'cooldownMs': _homeRefreshDeepSyncCooldown.inMilliseconds,
        'sinceCompletedMs': sinceCompleted.inMilliseconds,
        'signature': currentSignature,
        'songs': nasSongs.length,
        'playlists': nasPlaylists.length,
        'albums': nasAlbums.length,
      },
    );
    return true;
  }

  Future<void> _enqueueCommercialHomeRefresh({
    required String reason,
    bool forceLinkedPlaylists = false,
    bool allowDestructivePlaylistEmpty = false,
  }) {
    final Future<void>? running = _activeHomeRefreshTask;
    if (running != null) {
      final Duration runningAge = DateTime.now().difference(
        _lastHomeRefreshStartedAt,
      );

      // 用户顶部下拉、全局广播和页面恢复可能在同一轮刷新未结束时连续到达。
      // 商业播放器的处理是“复用当前飞行任务 + 顶部短反馈”，绝不排队全量重跑。
      // 旧逻辑会因为 forceLinkedPlaylists / allowDestructivePlaylistEmpty 设置尾随
      // 任务，上一轮结束后马上再执行 nativeLogin + getSongListFresh，造成日志中
      // 多轮 home-manual-refresh 串联和刷新动画丢帧。
      TTDebugProbe.mark(
        'HOME/COMMERCIAL_REFRESH_COALESCED_ACTIVE',
        data: <String, dynamic>{
          'reason': reason,
          'runningAgeMs': runningAge.inMilliseconds,
          'activeCoalesceWindowMs':
              _homeRefreshActiveCoalesceWindow.inMilliseconds,
          'forceLinkedPlaylists': forceLinkedPlaylists,
          'allowDestructivePlaylistEmpty': allowDestructivePlaylistEmpty,
          'queuedTailRun': false,
        },
      );
      return running;
    }

    if (_shouldSkipDeepHomeRefreshByCooldown(reason)) {
      // 让 TTSliverNetworkRefreshControl 仍能完成 2.5～3 圈原生动画，
      // 但不再碰网络、索引和 setState。这里返回轻量 Future 即可。
      return Future<void>.delayed(const Duration(milliseconds: 48));
    }

    final int sequence = ++_homeRefreshSequence;
    _lastHomeRefreshRequestedAt = DateTime.now();
    _lastHomeRefreshStartedAt = _lastHomeRefreshRequestedAt;
    _lastHomeRefreshSourceSignature = _homeRefreshSourceSignature();
    late final Future<void> task;
    task = _performCommercialHomeRefresh(
      sequence: sequence,
      reason: reason,
      forceLinkedPlaylists: forceLinkedPlaylists,
      allowDestructivePlaylistEmpty: allowDestructivePlaylistEmpty,
    );
    _activeHomeRefreshTask = task;

    unawaited(
      task.whenComplete(() {
        if (identical(_activeHomeRefreshTask, task)) {
          _activeHomeRefreshTask = null;
        }

        // 旧版会在这里消费 _queuedHomeRefresh 并立即启动尾随全量刷新。
        // 现在顶部刷新进入严格单飞模式：重复请求只合并，不排队。
        _queuedHomeRefresh = false;
      }),
    );
    return task;
  }

  Future<void> _requestHomeRefresh() async {
    if (_isLocalPlaybackMode) {
      await _localLibrary.refreshWatchedFolders(source: '本地主页后台刷新');
      if (mounted) {
        await _applyLocalLibrarySnapshot(reason: 'background-refresh');
      }
      return;
    }
    if (!this._canRunRouteSafeBackgroundWork) {
      TTDebugProbe.mark(
        'HOME/REFRESH_SKIPPED_ROUTE_TRANSITION',
        data: <String, dynamic>{
          'immersive': _immersiveRouteActive,
          'foreground': _appInForeground,
          'returnCooldown': _isProtectedRouteReturnCooldown,
        },
      );
      return;
    }

    final Future<void> task = _enqueueCommercialHomeRefresh(
      reason: 'home-global-refresh',
    );
    await _waitForHomeRefreshFeedback(task);
  }

  Map<String, dynamic> _debugSnapshot() {
    Map<String, dynamic> songLite(Map<String, String>? song) {
      if (song == null) return const <String, dynamic>{};
      return <String, dynamic>{
        'id': song['id'] ?? '',
        'title': song['title'] ?? '',
        'artist': song['artist'] ?? '',
        'album': song['album'] ?? '',
        'service': song['service'] ?? '',
        'hasStreamUrl': (song['streamUrl'] ?? '').trim().isNotEmpty,
        'hasCoverUrl': (song['coverUrl'] ?? '').trim().isNotEmpty,
      };
    }

    final player = TTPlayer.instance;
    return <String, dynamic>{
      'screen': 'HomeScreen',
      'tabIndex': _currentTabIndex,
      'dbReady': isDbReady,
      'libraryGateOpen': _libraryGateOpen,
      'libraryGateHasOpenedOnce': _libraryGateHasOpenedOnce,
      'localLibraryPassFinished': _localLibraryPassFinished,
      'initialRemoteSyncFinished': _initialRemoteSyncFinished,
      'initialRemoteSyncRunning': _initialRemoteSyncRunning,
      'initialRemoteSnapshotAuthoritative': _initialRemoteSnapshotAuthoritative,
      'initialRemoteConfirmedEmpty': _initialRemoteConfirmedEmpty,
      'initialRemoteReportedSongCount': _initialRemoteReportedSongCount,
      'canOpenLibraryGate': _canOpenLibraryGate,
      'hasRenderableLibrarySnapshot': _hasRenderableLibrarySnapshot,
      'isNasSyncing': _isNasSyncing,
      'homeRefreshRunning': _activeHomeRefreshTask != null,
      'silentSyncRunning': _activeSilentSyncFuture != null,
      'queuedHomeRefresh': _queuedHomeRefresh,
      'queuedSilentSync': _queuedSilentSync,
      'homeRefreshSequence': _homeRefreshSequence,
      'lastHomeRefreshRequestedAt': _lastHomeRefreshRequestedAt
          .toIso8601String(),
      'lastHomeRefreshCompletedAt': _lastHomeRefreshCompletedAt
          .toIso8601String(),
      'immersiveRouteActive': _immersiveRouteActive,
      'backgroundWorkEpoch': _backgroundWorkEpoch,
      'songs': nasSongs.length,
      'playlists': nasPlaylists.length,
      'albums': nasAlbums.length,
      'api': currentAPI.serviceName,
      'apiReadyForNetwork': _isApiReadyForNetwork,
      'authSessionRevision': _authSessionRevision,
      'embyOfflineCacheMode': _embyOfflineCacheMode,
      if (currentAPI is EmbyAPI) ...<String, dynamic>{
        'embySessionStage': (currentAPI as EmbyAPI).sessionStage.value.name,
        'embyVerified': (currentAPI as EmbyAPI).hasVerifiedSession,
        'embyMediaRevision':
            (currentAPI as EmbyAPI).currentMediaSessionRevision,
      },
      'playerPlaylist': player.playlist.length,
      'playerIndex': player.currentIndex.value,
      'playerPlaying': player.isPlaying.value,
      'playerBuffering': player.isBuffering.value,
      'playerAudioOpenBusy': player.isAudioOpenBusy.value,
      'playerDjMode': player.isDjMixMode.value,
      'currentSong': songLite(player.currentSongSignal.value),
      'miniLayout': 'snapshot_disabled',
      'bgMode': globalBgMode.value,
      'lightMode': globalLightMode.value,
    };
  }

  Future<void> _installDebugProbe() async {
    await TTDebugProbe.install(appName: 'TT MUSIC', snapshot: _debugSnapshot);
    TTDebugProbe.mark('HOME_PROBE_ATTACHED', data: _debugSnapshot());
  }

  Future<bool> _tryEnterEmbyOfflineLibrary({
    required EmbyAPI api,
    required String loginError,
    required String reason,
  }) async {
    bool hasSnapshot = false;
    try {
      hasSnapshot = await api.hasUsableOfflineLibrarySnapshot().timeout(
        const Duration(seconds: 4),
        onTimeout: () => false,
      );
    } catch (_) {
      hasSnapshot = false;
    }
    if (!hasSnapshot || !mounted) return false;

    _startupAuthenticationResolved = true;
    _isApiReadyForNetwork = true;
    _embyOfflineCacheMode = true;
    _updateLibraryGateText(
      title: '离线资料库',
      subtitle: 'Emby 暂不可达，正在使用最后一次完整快照',
      badge: '只读模式',
      error: loginError,
    );
    AppLogger.log(
      'Emby 在线鉴权失败，已明确进入离线资料库',
      tag: 'AUTH',
      level: 'WARNING',
      details: <String, Object?>{
        'reason': reason,
        'account': api.account,
        'stage': api.sessionStage.value.name,
        'error': loginError,
      },
      showInUi: false,
    );
    return true;
  }

  Future<bool> _resolveStartupAuthentication() async {
    if (_startupAuthenticationResolved) return true;

    if (!_isApiReadyForNetwork) {
      await _returnToLoginFromStartupAuthentication(
        notice: '自动登录信息不完整，请重新输入账号和密码。',
        reason: 'saved-login-incomplete',
      );
      return false;
    }

    // LoginScreen 传入 sessionAlreadyAuthenticated 只能表示“登录流程声称成功”。
    // 对 Emby 仍需在主页入口做一次快速服务端校验，防止旧 Token / 路由竞态
    // 把磁盘快照误包装成在线登录成功。
    if (widget.sessionAlreadyAuthenticated && currentAPI is! EmbyAPI) {
      _startupAuthenticationResolved = true;
      _isApiReadyForNetwork = true;
      _updateLibraryGateText(title: '资料库', subtitle: '正在载入', badge: '登录成功');
      return true;
    }

    _updateLibraryGateText(
      title: widget.sessionAlreadyAuthenticated ? '正在确认 Emby 会话' : '欢迎回来',
      subtitle: '正在验证服务器身份',
      badge: currentAPI.serviceName,
    );

    String loginResult = '登录失败';
    try {
      loginResult = await currentAPI.login().timeout(
        const Duration(seconds: 18),
        onTimeout: () => '登录超时，请检查网络连接。',
      );
    } catch (error, stackTrace) {
      loginResult = '自动登录失败，请检查服务器和网络。';
      AppLogger.error(
        '主页静默自动登录异常',
        tag: 'AUTH',
        error: error,
        stackTrace: stackTrace,
        details: <String, Object?>{
          'service': currentAPI.serviceName,
          'account': currentAPI.account,
        },
      );
    }

    if (!mounted) return false;
    if (loginResult != 'success') {
      final MusicAPI api = currentAPI;
      if (api is EmbyAPI &&
          await _tryEnterEmbyOfflineLibrary(
            api: api,
            loginError: loginResult,
            reason: widget.sessionAlreadyAuthenticated
                ? 'manual-login-claim-not-verified'
                : 'home-silent-auto-login-failed',
          )) {
        return true;
      }
      await _returnToLoginFromStartupAuthentication(
        notice: loginResult,
        reason: widget.sessionAlreadyAuthenticated
            ? 'manual-login-claim-not-verified'
            : 'home-silent-auto-login-failed',
      );
      return false;
    }

    if (currentAPI is EmbyAPI && !(currentAPI as EmbyAPI).hasVerifiedSession) {
      final EmbyAPI api = currentAPI as EmbyAPI;
      const String verificationError = 'Emby 会话未获得服务端确认';
      if (await _tryEnterEmbyOfflineLibrary(
        api: api,
        loginError: verificationError,
        reason: 'login-returned-success-without-verification',
      )) {
        return true;
      }
      await _returnToLoginFromStartupAuthentication(
        notice: verificationError,
        reason: 'login-returned-success-without-verification',
      );
      return false;
    }

    _startupAuthenticationResolved = true;
    _isApiReadyForNetwork = true;
    _embyOfflineCacheMode = false;
    _lastLibraryBootError = '';
    _updateLibraryGateText(
      title: '资料库',
      subtitle: '正在载入',
      badge: '登录成功',
      error: '',
    );
    AppLogger.log(
      '主页真实在线登录完成',
      tag: 'AUTH',
      details: <String, Object?>{
        'service': currentAPI.serviceName,
        'account': currentAPI.account,
        if (currentAPI is EmbyAPI)
          'embyStage': (currentAPI as EmbyAPI).sessionStage.value.name,
      },
      showInUi: false,
    );
    return true;
  }

  Future<void> _returnToLoginFromStartupAuthentication({
    String notice = '',
    required String reason,
  }) async {
    if (!mounted) return;
    LoginScreen.skipAutoLoginOnce = true;

    AppLogger.log(
      '主页静默自动登录返回登录页',
      tag: 'AUTH',
      details: <String, Object?>{
        'reason': reason,
        'hasNotice': notice.trim().isNotEmpty,
      },
    );

    // 交给根级状态机：主页同帧卸载，登录页在稳定底色上直接接替，
    // 避免账号失效后旧主页继续响应通知或发起请求。
    TTRootStageController.instance.goLogin(
      notice: notice,
      reason: 'startup-authentication-failed:$reason',
    );
  }

  Future<void> _initializeLocalMode() async {
    TTDebugProbe.mark('LOCAL_HOME_INITIALIZE_START');
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('tt_last_root_mode', 'local');
      await _loadGlobalSettings();
      if (!mounted) return;

      await TTPlayer.instance.prepareForLocalPlaybackSession(
        reason: 'home-screen-original-ui-local-enter',
      );
      if (!mounted) return;

      final int restoredIndex = await _localLibrary.restore();
      if (!mounted) return;

      final List<String> launchFiles = <String>[
        ...widget.initialLocalFiles,
        ...TTLocalFileOpenCoordinator.instance.takePendingFiles(),
      ];
      if (launchFiles.isNotEmpty) {
        await _localLibrary.addPaths(launchFiles, source: '系统文件唤起');
      }
      if (!mounted) return;

      await _applyLocalLibrarySnapshot(reason: 'local-initialize');
      // 本地快照提交会重建封面缓存；随后重新合入已缓存/刚同步完成的外接歌单
      // 封面，保证本地主页首屏即可显示并播放网络歌单。
      _onLinkedPlaylistsChanged();
      final List<Map<String, String>> songs = nasSongs;
      if (songs.isNotEmpty) {
        final int safeIndex = restoredIndex.clamp(0, songs.length - 1).toInt();
        TTPlayer.instance.setPlaylist(songs, safeIndex);

        if (launchFiles.isNotEmpty) {
          final Set<String> launchIdentities = launchFiles
              .map(_localPathIdentity)
              .toSet();
          int launchIndex = songs.indexWhere((Map<String, String> song) {
            final String path = (song['localPath'] ?? song['path'] ?? '')
                .trim();
            return path.isNotEmpty &&
                launchIdentities.contains(_localPathIdentity(path));
          });
          if (launchIndex < 0) launchIndex = safeIndex;
          unawaited(
            TTPlayer.instance.play(
              launchIndex,
              newPlaylist: List<Map<String, String>>.from(songs),
            ),
          );
        }
      }

      if (!mounted) return;
      unawaited(TTAiMcpHost.autoStart(this, TTAiMcpHost.approval(context)));
      TTDebugProbe.mark(
        'LOCAL_HOME_INITIALIZE_END',
        data: <String, dynamic>{
          'songs': nasSongs.length,
          'albums': nasAlbums.length,
          'playlists': nasPlaylists.length,
          'launchFiles': launchFiles.length,
        },
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        '本地主页初始化失败',
        tag: 'LOCAL_PLAYER',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() {
        isDbReady = true;
        _localLibraryPassFinished = true;
        _initialRemoteSyncFinished = true;
        _initialRemoteSyncRunning = false;
        _libraryGateOpen = true;
        _libraryGateHasOpenedOnce = true;
        isLoading = false;
        _lastLibraryBootError = '$error';
        _libraryGateTitle = '本地资料库';
        _libraryGateSubtitle = '部分内容载入失败';
        _libraryGateBadge = '可继续使用';
      });
      _publishHomeInteractionLock(reason: 'local-initialize-failed-open');
    }
  }

  String _localPathIdentity(String raw) {
    String value = raw.trim().replaceAll('\\', '/');
    if (Platform.isWindows) value = value.toLowerCase();
    return value;
  }

  String _localVisualFilePath(String raw) {
    final String value = raw.trim();
    if (!value.toLowerCase().startsWith('file://')) return value;
    try {
      return Uri.parse(value).toFilePath(windows: Platform.isWindows);
    } catch (_) {
      return value;
    }
  }

  /// 图片来源必须按 URI/路径本身判断，不能按“当前是否为本地播放模式”判断。
  ///
  /// 本地模式的艺术家头像仍然来自 TheAudioDB、网易云、QQ 音乐等远程服务；
  /// 旧代码只要进入本地模式就无条件使用 Image.file，最终把 https URL 当作
  /// Windows 文件路径读取，所有已刮削头像都会落入无图占位。这里统一识别
  /// http/https，后续主页头像、歌手页预热和本地专辑封面都可安全复用。
  bool _isRemoteArtworkSource(String raw) {
    final Uri? uri = Uri.tryParse(raw.trim());
    if (uri == null) return false;
    final String scheme = uri.scheme.toLowerCase();
    return scheme == 'http' || scheme == 'https';
  }

  String _homeArtworkFromSong(Map<String, String>? song) {
    if (song == null) return '';
    for (final String key in <String>[
      'embeddedArtworkPath',
      'coverPath',
      'coverUrl',
      'albumCoverUrl',
      'artworkUrl',
      'imageUrl',
      'thumbnailUrl',
      'thumbUrl',
    ]) {
      final String source = (song[key] ?? '').trim();
      if (source.isNotEmpty) return source;
    }
    return '';
  }

  String _homeAlbumArtworkSource(Map<String, dynamic> album) {
    return _resolveHomeAlbumVisualCover(album);
  }

  String _resolveHomeAlbumVisualCover(Map<String, dynamic> album) {
    final bool removed =
        (album['artworkRemoved'] ?? '').toString().trim().toLowerCase() ==
        'true';
    final String optimistic = (album['optimisticArtworkUrl'] ?? '')
        .toString()
        .trim();
    final String revision = (album['coverRevision'] ?? '').toString().trim();
    final bool pending =
        (album['artworkPending'] ?? '').toString().trim().toLowerCase() ==
        'true';
    if (removed && optimistic.isEmpty) {
      return '';
    }
    if (pending && optimistic.isNotEmpty) {
      return TTSongTagOptimisticPatch.withArtworkRevision(
        optimistic,
        revision,
      );
    }
    final String direct =
        <String>[
              optimistic,
              album['albumCoverUrl']?.toString() ?? '',
              album['coverUrl']?.toString() ?? '',
              album['coverPath']?.toString() ?? '',
              album['artworkUrl']?.toString() ?? '',
              album['imageUrl']?.toString() ?? '',
            ]
            .firstWhere(
              (String value) => value.trim().isNotEmpty,
              orElse: () => '',
            )
            .trim();
    if (direct.isNotEmpty) {
      return TTSongTagOptimisticPatch.withArtworkRevision(direct, revision);
    }
    for (final Map<String, String> song in _homeAlbumSongs(album)) {
      final String visual = TTSongTagOptimisticPatch.visualCoverOf(song);
      if (visual.isNotEmpty) return visual;
      final String fallback =
          <String>[
                song['embeddedArtworkPath'] ?? '',
                song['albumCoverUrl'] ?? '',
                song['coverUrl'] ?? '',
                song['coverPath'] ?? '',
                song['artworkUrl'] ?? '',
                song['imageUrl'] ?? '',
                song['thumbnailUrl'] ?? '',
                song['thumbUrl'] ?? '',
              ]
              .firstWhere(
                (String value) => value.trim().isNotEmpty,
                orElse: () => '',
              )
              .trim();
      if (fallback.isNotEmpty) return fallback;
    }
    return '';
  }

  void _handleHomeArtworkHover(String rawSource, bool hovered) {
    final String source = rawSource.trim();
    if (hovered) {
      _homeHoveredArtworkSource = source;
      TTGlobalArtworkThemeController.instance.setHoverSource(source);
      return;
    }

    if (_homeHoveredArtworkSource != source) return;
    _homeHoveredArtworkSource = '';
    TTGlobalArtworkThemeController.instance.clearHoverSource(source);
  }

  Future<List<Map<String, dynamic>>> _buildLocalAlbumsAsync(
    List<Map<String, String>> songs, {
    required int generation,
  }) async {
    final List<Map<String, String>> canonicalSongs = <Map<String, String>>[];
    for (int index = 0; index < songs.length; index++) {
      if (generation != _localSnapshotBuildRevision) {
        return const <Map<String, dynamic>>[];
      }
      final Map<String, String> normalized = _ttCanonicalizeHomeSongMap(
        songs[index],
      );
      normalized['service'] = 'local';
      normalized['sourceService'] = 'local';
      if (TTAudioStationAlbumMerge.normalizeText(normalized['album']).isEmpty) {
        normalized['album'] = '本地音乐';
        normalized['albumName'] = '本地音乐';
      }
      canonicalSongs.add(normalized);
      if (index > 0 && index % 720 == 0) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    final List<Map<String, dynamic>> albums;
    if (canonicalSongs.length >= 900) {
      albums = await compute<Map<String, dynamic>, List<Map<String, dynamic>>>(
        _ttBuildHomeAlbumsInIsolate,
        <String, dynamic>{'songs': canonicalSongs, 'serviceFallback': 'local'},
      );
    } else {
      albums = TTAudioStationAlbumMerge.buildAlbumsFromSongs(
        canonicalSongs,
        serviceFallback: 'local',
      );
    }
    if (generation != _localSnapshotBuildRevision) {
      return const <Map<String, dynamic>>[];
    }

    for (int albumIndex = 0; albumIndex < albums.length; albumIndex++) {
      final Map<String, dynamic> album = albums[albumIndex];
      final List<Map<String, String>> albumSongs = _normalizeSongList(
        album['songs'],
      );
      String cover = '';
      DateTime modified = DateTime.fromMillisecondsSinceEpoch(0);
      for (final Map<String, String> song in albumSongs) {
        if (cover.isEmpty) {
          cover =
              (song['coverPath'] ??
                      song['albumCoverUrl'] ??
                      song['coverUrl'] ??
                      '')
                  .trim();
        }
        for (final String key in const <String>[
          'dateModified',
          'modifiedAt',
          'addedAt',
          'createdAt',
        ]) {
          final DateTime? candidate = DateTime.tryParse(
            (song[key] ?? '').trim(),
          );
          if (candidate != null && candidate.isAfter(modified)) {
            modified = candidate;
          }
        }
      }
      final String modifiedText = modified.millisecondsSinceEpoch == 0
          ? ''
          : modified.toIso8601String();
      if (cover.isNotEmpty) {
        album['coverUrl'] = cover;
        album['albumCoverUrl'] = cover;
        album['coverPath'] = cover;
      }
      album['dateModified'] = modifiedText;
      if ((album['dateCreated'] ?? '').toString().trim().isEmpty) {
        album['dateCreated'] = modifiedText;
      }
      if ((album['addedAt'] ?? '').toString().trim().isEmpty) {
        album['addedAt'] = modifiedText;
      }
      album['artist'] = TTAudioStationAlbumMerge.albumDisplayArtistOf(album);
      album['displayArtist'] = album['artist'];
      album['service'] = 'local';
      album['sourceService'] = 'local';
      album['songs'] = List<Map<String, String>>.unmodifiable(albumSongs);

      if (albumIndex > 0 && albumIndex % 48 == 0) {
        await Future<void>.delayed(Duration.zero);
        if (generation != _localSnapshotBuildRevision) {
          return const <Map<String, dynamic>>[];
        }
      }
    }

    albums.sort((Map<String, dynamic> a, Map<String, dynamic> b) {
      final DateTime timeA =
          DateTime.tryParse('${a['dateModified'] ?? ''}') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime timeB =
          DateTime.tryParse('${b['dateModified'] ?? ''}') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final int timeCompare = timeB.compareTo(timeA);
      if (timeCompare != 0) return timeCompare;
      final int nameCompare = TTAudioStationAlbumMerge.normalizeText(
        a['albumName'],
      ).compareTo(TTAudioStationAlbumMerge.normalizeText(b['albumName']));
      if (nameCompare != 0) return nameCompare;
      return TTAudioStationAlbumMerge.albumClassificationArtistIdentityOf(
        a,
      ).compareTo(
        TTAudioStationAlbumMerge.albumClassificationArtistIdentityOf(b),
      );
    });
    return albums;
  }

  List<String> _firstLocalCovers(
    Iterable<Map<String, String>> source, {
    int limit = 4,
  }) {
    final LinkedHashSet<String> covers = LinkedHashSet<String>();
    for (final Map<String, String> song in source) {
      final String cover = (song['coverPath'] ?? song['coverUrl'] ?? '').trim();
      if (cover.isEmpty) continue;
      covers.add(cover);
      if (covers.length >= limit) break;
    }
    return covers.toList(growable: false);
  }

  Future<void> _applyLocalFolderAliasOnly({required String reason}) async {
    if (!mounted) return;
    final Stopwatch stopwatch = Stopwatch()..start();
    TTDebugProbe.markStage(
      'LOCAL_HOME/ALIAS_APPLY_START',
      data: <String, dynamic>{
        'reason': reason,
        'playlists': nasPlaylists.length,
      },
      flushMainLog: true,
    );
    final List<Map<String, String>> nextPlaylists = nasPlaylists
        .map((Map<String, String> playlist) {
          final String folder = (playlist['localFolderPath'] ?? '').trim();
          if (folder.isEmpty) return playlist;
          final String displayName = _localLibrary.folderDisplayName(folder);
          if ((playlist['name'] ?? '') == displayName &&
              (playlist['title'] ?? '') == displayName) {
            return playlist;
          }
          return <String, String>{
            ...playlist,
            'name': displayName,
            'title': displayName,
          };
        })
        .toList(growable: false);
    if (!mounted) return;
    setState(() {
      nasPlaylists = List<Map<String, String>>.unmodifiable(nextPlaylists);
    });
    _notifyAllDataChanged();
    stopwatch.stop();
    AppLogger.log(
      '本地文件夹显示名称已轻量同步到主页',
      tag: 'LOCAL_PLAYER_SNAPSHOT',
      details: <String, Object?>{
        'reason': reason,
        'elapsedMs': stopwatch.elapsedMilliseconds,
        'playlists': nextPlaylists.length,
      },
      showInUi: false,
    );
    TTDebugProbe.markStage(
      'LOCAL_HOME/ALIAS_APPLY_END',
      data: <String, dynamic>{
        'reason': reason,
        'elapsedMs': stopwatch.elapsedMilliseconds,
      },
      flushMainLog: true,
    );
  }

  Future<void> _applyLocalLibrarySnapshot({required String reason}) async {
    if (!mounted) return;
    final int generation = ++_localSnapshotBuildRevision;
    final Stopwatch stopwatch = Stopwatch()..start();
    final List<Map<String, String>> songs =
        List<Map<String, String>>.unmodifiable(_localLibrary.snapshot);

    AppLogger.log(
      '开始构建本地主页派生快照',
      tag: 'LOCAL_PLAYER_SNAPSHOT',
      details: <String, Object?>{
        'reason': reason,
        'generation': generation,
        'songs': songs.length,
        'folders': _localLibrary.watchedFolders.value.length,
      },
      showInUi: false,
    );
    TTDebugProbe.markCritical(
      'LOCAL_HOME/SNAPSHOT_START',
      data: <String, dynamic>{
        'reason': reason,
        'generation': generation,
        'songs': songs.length,
        'folders': _localLibrary.watchedFolders.value.length,
      },
    );

    final Map<String, Map<String, String>> songIndex =
        <String, Map<String, String>>{};
    for (int index = 0; index < songs.length; index++) {
      if (generation != _localSnapshotBuildRevision || !mounted) return;
      final Map<String, String> song = songs[index];
      final String id = (song['id'] ?? '').trim();
      if (id.isNotEmpty) songIndex[id] = song;
      if (index > 0 && index % 640 == 0) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    TTDebugProbe.markStage(
      'LOCAL_HOME/SONG_INDEX_READY',
      data: <String, dynamic>{
        'generation': generation,
        'entries': songIndex.length,
        'elapsedMs': stopwatch.elapsedMilliseconds,
      },
    );

    final List<Map<String, dynamic>> albums = await _buildLocalAlbumsAsync(
      songs,
      generation: generation,
    );
    if (generation != _localSnapshotBuildRevision || !mounted) return;
    TTDebugProbe.markStage(
      'LOCAL_HOME/ALBUMS_READY',
      data: <String, dynamic>{
        'generation': generation,
        'albums': albums.length,
        'elapsedMs': stopwatch.elapsedMilliseconds,
      },
    );

    final Map<String, List<Map<String, String>>> folderSongsByPath =
        await _localLibrary.songsByWatchedFolderSnapshotCooperative(
          shouldCancel: () =>
              generation != _localSnapshotBuildRevision || !mounted,
        );
    if (generation != _localSnapshotBuildRevision || !mounted) return;
    final List<Map<String, String>> playlists = <Map<String, String>>[];
    final Map<String, List<String>> covers = <String, List<String>>{};

    final List<String> allCovers = _firstLocalCovers(songs);
    playlists.add(<String, String>{
      'id': '__tt_local_all_songs__',
      'name': '全部本地音乐',
      'title': '全部本地音乐',
      'type': 'tt_local_all_songs',
      'source': 'local',
      'service': 'local',
      'songCount': songs.length.toString(),
      if (allCovers.isNotEmpty) 'coverUrl': allCovers.first,
    });
    if (allCovers.isNotEmpty) {
      covers['__tt_local_all_songs__'] = allCovers;
    }

    final List<String> folders = _localLibrary.watchedFolders.value;
    for (int index = 0; index < folders.length; index++) {
      if (generation != _localSnapshotBuildRevision || !mounted) return;
      final String folder = folders[index];
      final List<Map<String, String>> folderSongs =
          folderSongsByPath[folder] ?? const <Map<String, String>>[];
      if (folderSongs.isEmpty) continue;
      final String folderName = _localLibrary.folderDisplayName(folder);
      final String id = 'local_folder_${folder.hashCode.abs()}';
      final List<String> folderCovers = _firstLocalCovers(folderSongs);
      playlists.add(<String, String>{
        'id': id,
        'name': folderName,
        'title': folderName,
        'type': 'tt_local_folder',
        'source': 'local',
        'service': 'local',
        'localFolderPath': folder,
        'songCount': folderSongs.length.toString(),
        if (folderCovers.isNotEmpty) 'coverUrl': folderCovers.first,
      });
      if (folderCovers.isNotEmpty) covers[id] = folderCovers;
      if (index > 0 && index % 24 == 0) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    TTDebugProbe.markStage(
      'LOCAL_HOME/PLAYLISTS_READY',
      data: <String, dynamic>{
        'generation': generation,
        'playlists': playlists.length,
        'elapsedMs': stopwatch.elapsedMilliseconds,
      },
    );

    final List<Map<String, String>> recentAlbumOrder = <Map<String, String>>[];
    for (int index = 0; index < albums.length; index++) {
      final Map<String, dynamic> album = albums[index];
      recentAlbumOrder.add(
        album.map<String, String>(
          (String key, dynamic value) =>
              MapEntry<String, String>(key, value is String ? value : '$value'),
        ),
      );
      if (index > 0 && index % 64 == 0) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    if (generation != _localSnapshotBuildRevision || !mounted) return;

    await _waitForHomeRefreshCommitWindow(reason: 'local-library-$reason');
    if (generation != _localSnapshotBuildRevision || !mounted) return;

    TTDebugProbe.markCritical(
      'LOCAL_HOME/BEFORE_SET_STATE',
      data: <String, dynamic>{
        'reason': reason,
        'generation': generation,
        'songs': songs.length,
        'albums': albums.length,
        'playlists': playlists.length,
        'elapsedMs': stopwatch.elapsedMilliseconds,
      },
    );
    final bool rebuildRoot =
        !_libraryGateHasOpenedOnce ||
        !_libraryGateOpen ||
        !isDbReady ||
        isLoading;
    _commitHomeState(
      () {
        nasSongs = songs;
        _nasSongIndex = songIndex;
        nasAlbums = List<Map<String, dynamic>>.unmodifiable(albums);
        nasPlaylists = List<Map<String, String>>.unmodifiable(playlists);
        // 外接歌单同步与封面回源需要增量写入；保持列表值不可变，但容器必须
        // 可变，避免本地模式收到平台同步回调时触发 Unsupported operation。
        playlistCoverCache = covers.map(
          (String key, List<String> value) => MapEntry<String, List<String>>(
            key,
            List<String>.unmodifiable(value),
          ),
        );
        _serverRecentAlbumOrder = recentAlbumOrder;
        _serverRecentAlbumOrderResolved = true;
        _serverRecentAlbumOrderCoversFullLibrary = true;
        _localLibraryPassFinished = true;
        _initialRemoteSyncFinished = true;
        _initialRemoteSyncRunning = false;
        isDbReady = true;
        _libraryGateOpen = true;
        _libraryGateHasOpenedOnce = true;
        isLoading = false;
        _lastLibraryBootError = '';
        _libraryGateTitle = '资料库';
        _libraryGateSubtitle = '就绪';
        _libraryGateBadge = '${songs.length} 首';
        TTPlayer.instance.globalSongs = songs;
      },
      rebuildRoot: rebuildRoot,
      reason: 'local-library-$reason',
    );
    TTDebugProbe.markStage(
      'LOCAL_HOME/AFTER_SET_STATE',
      data: <String, dynamic>{
        'generation': generation,
        'elapsedMs': stopwatch.elapsedMilliseconds,
      },
      flushMainLog: true,
    );
    _notifyAllDataChanged();
    _publishHomeInteractionLock(reason: 'local-library-$reason');
    _localCardGates.completeAll();

    stopwatch.stop();
    AppLogger.log(
      '本地资料库快照已应用到原主页 UI',
      tag: 'LOCAL_PLAYER_SNAPSHOT',
      details: <String, Object?>{
        'reason': reason,
        'generation': generation,
        'songs': songs.length,
        'albums': albums.length,
        'playlists': playlists.length,
        'elapsedMs': stopwatch.elapsedMilliseconds,
        'buildMode': 'cooperative-chunked-single-pass-folder-index',
      },
      showInUi: false,
    );
    TTDebugProbe.markStage(
      'LOCAL_HOME/SNAPSHOT_END',
      data: <String, dynamic>{
        'reason': reason,
        'generation': generation,
        'elapsedMs': stopwatch.elapsedMilliseconds,
      },
      flushMainLog: true,
    );
  }

  Future<void> _addLocalFiles(
    Iterable<String> paths, {
    required bool autoPlayFirst,
    required String source,
  }) async {
    if (!_isLocalPlaybackMode || _localLibraryMutationBusy) return;
    final List<String> candidates = paths
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toList(growable: false);
    if (candidates.isEmpty) return;

    _localLibraryMutationBusy = true;
    _beginHomeLocalGate(_homeRecentAddedRowGateKey, label: '载入本地音乐');
    try {
      await _localLibrary.addPaths(candidates, source: source);
      if (!mounted) return;
      await _applyLocalLibrarySnapshot(reason: source);
      if (nasSongs.isEmpty) return;

      int index = 0;
      final Set<String> identities = candidates.map(_localPathIdentity).toSet();
      final int matched = nasSongs.indexWhere((Map<String, String> song) {
        final String path = (song['localPath'] ?? song['path'] ?? '').trim();
        return path.isNotEmpty && identities.contains(_localPathIdentity(path));
      });
      if (matched >= 0) index = matched;
      TTPlayer.instance.setPlaylist(nasSongs, index);
      if (autoPlayFirst) {
        await TTPlayer.instance.play(
          index,
          newPlaylist: List<Map<String, String>>.from(nasSongs),
        );
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        '添加本地音乐失败',
        tag: 'LOCAL_PLAYER',
        error: error,
        stackTrace: stackTrace,
        details: <String, Object?>{'source': source},
      );
      if (mounted) _showHomeLibraryToast('本地音乐添加失败');
    } finally {
      _localLibraryMutationBusy = false;
      _completeHomeLocalGate(_homeRecentAddedRowGateKey);
    }
  }

  Future<void> _pickLocalFiles() async {
    if (!_isLocalPlaybackMode || _localLibraryMutationBusy) return;
    final List<String> extensions = TTLocalFileOpenCoordinator
        .supportedMediaExtensions
        .map((String extension) => extension.replaceFirst('.', ''))
        .toList(growable: false);
    final FilePickerResult? result = await FilePicker.pickFiles(
      dialogTitle: '选择本地音乐或视频',
      type: FileType.custom,
      allowedExtensions: extensions,
      allowMultiple: true,
    );
    final List<String> paths =
        result?.paths
            .whereType<String>()
            .where((String value) => value.trim().isNotEmpty)
            .toList(growable: false) ??
        const <String>[];
    await _addLocalFiles(paths, autoPlayFirst: true, source: '打开本地文件');
  }

  Future<void> _pickLocalFolder() async {
    if (!_isLocalPlaybackMode || _localLibraryMutationBusy) return;
    final String? folder = await FilePicker.getDirectoryPath(
      dialogTitle: '选择本地音乐文件夹',
    );
    if (folder == null || folder.trim().isEmpty) return;
    _localLibraryMutationBusy = true;
    _beginHomeLocalGate(_homePlaylistRowGateKey, label: '扫描音乐文件夹');
    try {
      await _localLibrary.addDirectory(folder, source: '添加本地文件夹');
      if (!mounted) return;
      await _applyLocalLibrarySnapshot(reason: 'add-folder');
      if (nasSongs.isNotEmpty && TTPlayer.instance.playlist.isEmpty) {
        TTPlayer.instance.setPlaylist(nasSongs, 0);
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        '本地文件夹扫描失败',
        tag: 'LOCAL_PLAYER',
        error: error,
        stackTrace: stackTrace,
        details: <String, Object?>{'folder': folder},
      );
      if (mounted) _showHomeLibraryToast('文件夹扫描失败');
    } finally {
      _localLibraryMutationBusy = false;
      _completeHomeLocalGate(_homePlaylistRowGateKey);
    }
  }

  Future<void> _reconcileLocalPlayerAfterLibraryMutation(
    TTLocalLibraryChangeKind kind,
  ) async {
    if (!_isLocalPlaybackMode || !mounted) return;
    final Stopwatch stopwatch = Stopwatch()..start();
    AppLogger.log(
      '开始同步本地资料库操作结果',
      tag: 'LOCAL_PLAYER_SNAPSHOT',
      details: <String, Object?>{
        'kind': kind.name,
        'controller': _localLibrary.debugSnapshot(),
      },
      showInUi: false,
    );
    TTDebugProbe.markCritical(
      'LOCAL_HOME/RECONCILE_START',
      data: <String, dynamic>{
        'kind': kind.name,
        'controller': _localLibrary.debugSnapshot(),
      },
    );

    if (kind == TTLocalLibraryChangeKind.folderAliasOnly) {
      await _applyLocalFolderAliasOnly(reason: 'folder-alias-only');
      stopwatch.stop();
      TTDebugProbe.markStage(
        'LOCAL_HOME/RECONCILE_END',
        data: <String, dynamic>{
          'kind': kind.name,
          'elapsedMs': stopwatch.elapsedMilliseconds,
          'playerQueueRebuilt': false,
        },
        flushMainLog: true,
      );
      return;
    }

    _localLibraryMutationBusy = true;
    try {
      final TTPlayer player = TTPlayer.instance;
      final Map<String, String>? current = player.currentSongSignal.value;
      final String currentPath =
          (current?['localPath'] ?? current?['path'] ?? '').trim();
      final int previousIndex = player.currentIndex.value;
      final bool wasPlaying = player.isPlaying.value;

      await _applyLocalLibrarySnapshot(reason: 'local-manager-${kind.name}');
      if (!mounted) return;
      final List<Map<String, String>> next = List<Map<String, String>>.from(
        nasSongs,
      );

      try {
        await SchedulerBinding.instance.endOfFrame.timeout(
          const Duration(milliseconds: 180),
        );
      } catch (_) {}

      TTDebugProbe.markCritical(
        'LOCAL_HOME/PLAYER_QUEUE_BEFORE_RECONCILE',
        data: <String, dynamic>{
          'kind': kind.name,
          'nextSongs': next.length,
          'previousIndex': previousIndex,
          'wasPlaying': wasPlaying,
          'currentPathPresent': currentPath.isNotEmpty,
        },
      );

      if (next.isEmpty) {
        player.setPlaylist(const <Map<String, String>>[], 0);
        await player.stop();
        TTDebugProbe.markStage(
          'LOCAL_HOME/PLAYER_QUEUE_EMPTY',
          data: <String, dynamic>{'kind': kind.name},
          flushMainLog: true,
        );
        return;
      }

      int matchedIndex = -1;
      if (currentPath.isNotEmpty) {
        final String identity = _localPathIdentity(currentPath);
        for (int index = 0; index < next.length; index++) {
          final Map<String, String> song = next[index];
          final String path = (song['localPath'] ?? song['path'] ?? '').trim();
          if (path.isNotEmpty && _localPathIdentity(path) == identity) {
            matchedIndex = index;
            break;
          }
          if (index > 0 && index % 720 == 0) {
            await Future<void>.delayed(Duration.zero);
          }
        }
      }

      if (matchedIndex >= 0) {
        player.setPlaylist(next, matchedIndex);
        player.currentSongSignal.value = Map<String, String>.from(
          next[matchedIndex],
        );
        player.nowPlayingRevision.value = player.nowPlayingRevision.value + 1;
        player.ensureProgressTimelineActive(reason: 'local-library-manager');
      } else {
        final int fallbackIndex = previousIndex
            .clamp(0, next.length - 1)
            .toInt();
        player.setPlaylist(next, fallbackIndex);
        if (wasPlaying) {
          unawaited(player.play(fallbackIndex, newPlaylist: next));
        }
      }

      TTDebugProbe.markStage(
        'LOCAL_HOME/PLAYER_QUEUE_AFTER_RECONCILE',
        data: <String, dynamic>{
          'kind': kind.name,
          'nextSongs': next.length,
          'matchedIndex': matchedIndex,
          'elapsedMs': stopwatch.elapsedMilliseconds,
        },
        flushMainLog: true,
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        '同步本地资料库操作结果失败',
        tag: 'LOCAL_PLAYER_SNAPSHOT',
        error: error,
        stackTrace: stackTrace,
        details: <String, Object?>{
          'kind': kind.name,
          'elapsedMs': stopwatch.elapsedMilliseconds,
          'controller': _localLibrary.debugSnapshot(),
        },
      );
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'LOCAL_HOME/RECONCILE/${kind.name}',
        extra: <String, dynamic>{
          'elapsedMs': stopwatch.elapsedMilliseconds,
          'controller': _localLibrary.debugSnapshot(),
        },
      );
      rethrow;
    } finally {
      _localLibraryMutationBusy = false;
      stopwatch.stop();
      AppLogger.log(
        '本地资料库操作结果同步结束',
        tag: 'LOCAL_PLAYER_SNAPSHOT',
        details: <String, Object?>{
          'kind': kind.name,
          'elapsedMs': stopwatch.elapsedMilliseconds,
        },
        showInUi: false,
      );
      TTDebugProbe.markStage(
        'LOCAL_HOME/RECONCILE_END',
        data: <String, dynamic>{
          'kind': kind.name,
          'elapsedMs': stopwatch.elapsedMilliseconds,
        },
        flushMainLog: true,
      );
    }
  }

  Future<void> _exitLocalPlaybackMode() async {
    if (!_isLocalPlaybackMode || !mounted) return;
    // 本地文件消费者在这里就注销，不等 dispose：切页那一帧之前系统递来的媒体
    // 文件不应该再被一个即将退场的页面接手播放。
    TTLocalFileOpenCoordinator.instance.setLocalModeConsumerActive(false);
    unawaited(_localFileOpenSubscription?.cancel() ?? Future<void>.value());
    _localFileOpenSubscription = null;
    LoginScreen.skipAutoLoginOnce = true;

    // 先切页。写盘、mpv 会话重建和播放历史回读都不参与跳转，否则用户点完
    // “退出本地模式”要等几百毫秒才看到反应。
    TTRootStageController.instance.goLogin(reason: 'local-playback-mode-exit');

    unawaited(
      SharedPreferences.getInstance().then(
        (SharedPreferences prefs) =>
            prefs.setString('tt_last_root_mode', 'login'),
      ),
    );
    TTRootStageController.instance.runAfterHandoff(() {
      unawaited(_restorePlayerSessionAfterLocalExit());
    });
  }

  Future<void> _restorePlayerSessionAfterLocalExit() async {
    try {
      await TTPlayer.instance.prepareForLocalPlaybackSession(
        reason: 'home-screen-original-ui-local-exit',
      );
      await TTPlayer.instance.restorePersistedPlayHistory();
    } catch (error, stackTrace) {
      AppLogger.error(
        '退出本地播放模式后播放器会话恢复失败',
        tag: 'LOCAL_PLAYER',
        error: error,
        stackTrace: stackTrace,
        showInUi: false,
      );
    }
  }

  void _resetHomePlaybackScopeCaches() {
    _homePlaybackMemoryScope = null;
    _homePlaybackMemoryScopeFuture = null;
    _homePlaybackQueueSourceIdentity = null;
    _homePlaybackQueueSourceLength = -1;
    _homePlaybackQueueService = '';
    _homePlaybackQueueEdgeSignature = '';
    _homePlaybackQueueCache = <Map<String, String>>[];
  }

  /// 将历史记录、播放器历史和主页播放作用域绑定到“已经真实鉴权”的身份。
  /// 顺序非常重要：播放器先在历史管理器仍冻结时恢复持久化快照，避免 ValueNotifier
  /// 的恢复通知被当成一条新播放记录；随后历史管理器再按当前 service/account/server
  /// 加载自己的最近访问分区，最后才预热主页播放作用域。
  Future<void> _bindAuthenticatedHistorySession() async {
    _resetHomePlaybackScopeCaches();

    final String bindingReason =
        'home-authenticated:${currentAPI.serviceName}:${currentAPI.account}:$_authSessionRevision';

    // 商业级双端预提交屏障：即使登录页某次切端清理因为路由时序没有执行，
    // HomeScreen 在绑定新服务前也必须同步清空上一服务的内存历史与异步 generation。
    // 这样 Emby 的迟到 playHistory 通知绝不可能在 Synology 会话已经激活后落库。
    GlobalHistoryManager.instance.suspendOnlineSession(
      reason: '$bindingReason-preflight',
    );
    TTPlayer.instance.suspendOnlinePlayHistorySession(
      reason: '$bindingReason-preflight',
    );

    await TTPlayer.instance.bindAuthenticatedOnlineSession(
      api: currentAPI,
      reason: bindingReason,
    );
    if (!mounted) return;

    await GlobalHistoryManager.instance.activateAuthenticatedOnlineSession(
      api: currentAPI,
      // v4 strict 开发阶段完全不迁移旧在线历史。旧记录可能已经被旧版本误签，
      // 新服务只读取本次身份对应的全新 strict namespace。
      migrateLegacy: false,
      reason: bindingReason,
    );
    if (!mounted) return;

    await _primeHomePlaybackMemoryScope();

    AppLogger.log(
      '主页历史作用域已绑定到真实鉴权会话',
      tag: 'AUTH',
      details: <String, Object?>{
        'service': currentAPI.serviceName,
        'account': currentAPI.account,
        'authSessionRevision': _authSessionRevision,
        'historyScope': GlobalHistoryManager.instance.currentScopeKey,
        'playerHistoryReady': TTPlayer.instance.onlinePlayHistorySessionReady,
      },
      showInUi: false,
    );
  }

  Future<void> _initializeApp() async {
    TTDebugProbe.mark('HOME_INITIALIZE_START');
    await TTDebugProbe.traceAsync<void>(
      'HomeScreen.loadGlobalSettings',
      () => _loadGlobalSettings(),
      slowThreshold: const Duration(milliseconds: 900),
    );
    if (!mounted) return;
    _synchronizeSessionGateIdentity();

    final bool authenticationReady = await _resolveStartupAuthentication();
    if (!authenticationReady || !mounted) return;

    await _restoreRemoteCountBaseline();
    if (!mounted) return;

    await TTDebugProbe.traceAsync<void>(
      'HomeScreen.bindAuthenticatedHistorySession',
      _bindAuthenticatedHistorySession,
      data: <String, dynamic>{
        'service': currentAPI.serviceName,
        'account': currentAPI.account,
        'authSessionRevision': _authSessionRevision,
      },
      slowThreshold: const Duration(milliseconds: 900),
    );
    if (!mounted) return;

    // 最近添加顺序是独立的账号级轻量仓库。Synology 使用 Album.list，
    // Navidrome 使用 getAlbumList2(type=newest)，Emby 登录后使用 Items/Latest。
    // 先恢复账号快照，再加载大曲库，可避免首屏先错排后发生二次跳动。
    await _restoreServerRecentlyAddedAlbumOrder();
    if (!mounted) return;

    // 头像 URL 索引只影响后续封面增强，不是主页首帧的硬依赖。改为
    // stale-while-revalidate：先显示账号快照，索引在首帧后后台完成，避免
    // 登录路由动画与文件扫描争用主线程。
    unawaited(
      CoverCacheManager.warmPersistentIndexes()
          .timeout(const Duration(seconds: 3))
          .catchError((Object error) {
            debugPrint('【主页启动】艺人头像索引后台预热失败: $error');
          }),
    );

    // HomeScreen 可能因系统内存回收、根路由共享元素动画或窗口尺寸切换而重建。
    // 不论曲库门禁是否已经打开，都必须先恢复当前账号的歌单仓库快照。
    final bool restoredFromSession = _restorePlaylistSessionSnapshot();
    if (!restoredFromSession) {
      await _restoreAccountScopedPlaylistCache();
      if (!mounted) return;
    }

    final dir = await TTDebugProbe.traceAsync(
      'HomeScreen.getApplicationDocumentsDirectory',
      () => getApplicationDocumentsDirectory(),
      slowThreshold: const Duration(milliseconds: 700),
    );
    final MusicAccountScope databaseScope = _isLocalPlaybackMode
        ? MusicAccountScope.fromValues(
            serviceName: 'local',
            server: 'device-filesystem',
            account: 'local-user',
          )
        : MusicAccountScope.fromApi(currentAPI);
    final String isarInstanceName = databaseScope.isarName;
    final Isar? existingAccountDatabase = Isar.getInstance(isarInstanceName);
    if (existingAccountDatabase != null) {
      isar = existingAccountDatabase;
      TTDebugProbe.mark(
        'HOME_ISAR_REUSE',
        data: <String, Object?>{
          'directory': dir.path,
          'instance': isarInstanceName,
          'scopeHash': databaseScope.stableHash,
        },
      );
    } else {
      isar = await TTDebugProbe.traceAsync<Isar>(
        'HomeScreen.isarOpen',
        () => Isar.open(
          [NasSongSchema, NasSongSyncBufferSchema],
          directory: dir.path,
          name: isarInstanceName,
        ),
        data: <String, dynamic>{
          'instance': isarInstanceName,
          'scopeHash': databaseScope.stableHash,
        },
        slowThreshold: const Duration(milliseconds: 900),
      );
    }
    TTPlayer.instance.attachIsar(isar);

    setState(() {
      isDbReady = true;
      if (_sessionLibraryGateOpened) {
        _initialRemoteSyncFinished = true;
        _initialRemoteSnapshotAuthoritative = true;
        _initialRemoteConfirmedEmpty = _sessionLibraryAuthoritativeEmpty;
        _initialRemoteReportedSongCount = _sessionLibraryAuthoritativeSongCount;
      }
      // 即使同一账号上一 State 已完成同步，也必须等当前 State 从账号级 Isar
      // 恢复出歌曲快照后再撤掉门禁，避免路由重建时短暂显示全 0 主页。
      isLoading = true;
      _libraryGateOpen = false;
      _libraryGateHasOpenedOnce = false;
    });
    _publishHomeInteractionLock(reason: 'database-ready');
    TTDebugProbe.mark('HOME_DB_READY', data: _debugSnapshot());

    await TTDebugProbe.traceAsync<void>(
      'HomeScreen.listenToIsar',
      _listenToIsar,
      data: <String, dynamic>{'songsBeforeListen': nasSongs.length},
      slowThreshold: const Duration(milliseconds: 1200),
    );
    if (!mounted) return;
    unawaited(TTAiMcpHost.autoStart(this, TTAiMcpHost.approval(context)));
    _scheduleInitialGateSafetyRelease();

    // 本地缓存已经完整上墙。至少让真实首帧和一次手势命中测试完成后，
    // 再启动远端枚举，避免网络回调/Isar 写事务与首屏布局争抢同一时间片。
    try {
      await SchedulerBinding.instance.endOfFrame.timeout(
        const Duration(milliseconds: 180),
      );
    } catch (_) {}

    // 商业播放器采用 stale-while-revalidate：本地资料库与热门歌单首轮结果
    // 一起交付后开放主页；后续曲库、封面和外接平台同步继续在后台更新。
    // 封面 Token 预热仍然异步执行，不会再次遮挡已交付的歌单列表。
    if (!_initialRemoteSyncFinished) {
      unawaited(
        _ensureFreshSessionForCoverUrls()
            .timeout(const Duration(seconds: 6))
            .catchError((e) {
              debugPrint('【主页启动容灾】封面 Token 预热失败，已跳过首屏阻塞: $e');
            }),
      );
    }
    if (_initialRemoteSyncFinished) {
      final Duration sinceLastSync = DateTime.now().difference(
        _sessionLastLibrarySyncAt,
      );
      if (sinceLastSync >= const Duration(minutes: 5)) {
        unawaited(
          Future<void>.delayed(
            const Duration(milliseconds: 900),
            _requestHomeRefresh,
          ),
        );
      }
    } else {
      unawaited(
        Future<void>.delayed(
          _hasRenderableLibrarySnapshot
              ? const Duration(milliseconds: 650)
              : Duration.zero,
          _backgroundSyncCheck,
        ),
      );
    }

    _silentSyncTimer = Timer.periodic(const Duration(hours: 1), (_) {
      if (_homeVerticalScrollActive.value ||
          _shouldSuspendBackgroundWork ||
          _synologyPlaybackNeedsNetwork) {
        return;
      }
      if (DateTime.now().difference(_sessionLastLibrarySyncAt) <
          const Duration(hours: 1))
        return;
      unawaited(_requestHomeRefresh());
    });
    // Background probes are deliberately slow while the app is idle.  These
    // requests are only change detection; they must not compete with playback
    // or repeatedly wake a NAS just because the home screen is visible.
    const watchdogInterval = Duration(minutes: 1);
    _watchdogTimer = Timer.periodic(watchdogInterval, (_) {
      if ((currentAPI is! SynologyAPI &&
              currentAPI is! EmbyAPI &&
              currentAPI is! NavidromeAPI) ||
          _homeVerticalScrollActive.value ||
          _shouldSuspendBackgroundWork) {
        return;
      }
      unawaited(_checkLibraryChanges());
    });
    _startSynologyRecentAlbumRealtimeRefresh();
    TTDebugProbe.mark('HOME_INITIALIZE_END', data: _debugSnapshot());
  }

  void _scheduleInitialGateSafetyRelease() {
    _initialGateSafetyTimer?.cancel();
    if (_canOpenLibraryGate || _libraryGateHasOpenedOnce) return;

    // 旧版 2.2 秒 Safety Release 会无条件把空数据库当成可用资料库，正是
    // 首次登录出现“主页全为 0”的直接原因。现在它只承担恢复与重试职责，
    // 永远没有越权打开门禁的资格。
    final int attempt = _initialGateRecoveryAttempt++;
    final int delaySeconds = math.min(15, 3 + attempt * 2);
    _initialGateSafetyTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!mounted || _canOpenLibraryGate || _libraryGateHasOpenedOnce) return;

      TTDebugProbe.markCritical(
        'HOME/GATE_RECOVERY_WATCHDOG',
        data: <String, dynamic>{
          'attempt': attempt + 1,
          'dbReady': isDbReady,
          'localPassFinished': _localLibraryPassFinished,
          'remoteSyncRunning': _initialRemoteSyncRunning,
          'remoteAuthoritative': _initialRemoteSnapshotAuthoritative,
          'remoteConfirmedEmpty': _initialRemoteConfirmedEmpty,
          'remoteReportedSongCount': _initialRemoteReportedSongCount,
          'songs': nasSongs.length,
          'lastError': _lastLibraryBootError,
        },
      );

      _updateLibraryGateText(
        title: '资料库',
        subtitle: _initialRemoteSyncRunning
            ? '正在同步完整资料库'
            : '正在连接 Audio Station',
        badge: nasSongs.isNotEmpty
            ? '${nasSongs.length} 首'
            : (_initialRemoteReportedSongCount > 0
                  ? '正在写入 ${_initialRemoteReportedSongCount} 首'
                  : '首次同步中'),
      );

      // 无本地快照时持续以低频重试首轮权威同步；有缓存的账号不会走到这里。
      if (!_initialRemoteSyncRunning && !_isNasSyncing) {
        unawaited(_backgroundSyncCheck());
      }
      _scheduleInitialGateSafetyRelease();
    });
  }

  String _buildCurrentSessionIdentity() {
    if (_isLocalPlaybackMode) return 'local|device|filesystem|1';
    final MusicAccountScope scope = MusicAccountScope.fromApi(currentAPI);
    return '${scope.canonicalIdentity}|$_authSessionRevision';
  }

  void _synchronizeSessionGateIdentity() {
    final String identity = _buildCurrentSessionIdentity();
    if (_sessionLibraryIdentity.isNotEmpty &&
        identity != _sessionLibraryIdentity) {
      _synologyAlbumActions.clear();
      _playlistImport?.dispose();
      _playlistImport = null;
      _navigationHistory.resetSession();
      _aiAccountRevision.value++;
      _aiWorkspaceRail = null;
      _aiDesk = null;
      _deskPreferredOpen = null;
      _deskFull = false;
      ++_backgroundWorkEpoch;
      _initialGateSafetyTimer?.cancel();
      _suppressHomeLocalGates(
        reason: 'session-identity-changed',
        quietWindow: _homeLocalGateAfterGlobalQuietWindow,
      );
      _sessionLibraryGateOpened = false;
      _sessionLibraryAuthoritativeEmpty = false;
      _sessionLibraryAuthoritativeSongCount = -1;
      _sessionLastLibrarySyncAt = DateTime.fromMillisecondsSinceEpoch(0);
      _playlistSessionSnapshot.clear();
      _playlistCoverRefreshPending = false;
      _sessionServerRecentAlbumOrder = <Map<String, String>>[];
      _sessionServerRecentAlbumOrderResolved = false;
      _sessionServerRecentAlbumOrderCoversFullLibrary = false;
      _embyOfflineCacheMode = false;
      _lastAppliedEmbyMediaRevision = -1;
      _lastAppliedEmbyPresentationSignature = '';
      _lastAppliedEmbyCollectionSignature = '';
      _lastAppliedLocalPresentationSignature = '';
      _lastAppliedLocalAuthFingerprint = '';
      // 账号/服务器切换时旧账号的远端计数不能参与新账号判断。先清空内存基线，
      // 再异步恢复新 scope 的已成功提交值；恢复前的探测会安全地触发一次完整对账。
      _lastRemoteCount = null;
      _lastSynologyLibraryProbe = null;
      _lastSynologyFullSyncAt = DateTime.fromMillisecondsSinceEpoch(0);
      _lastSynologyMetadataAuditAttemptAt = DateTime.fromMillisecondsSinceEpoch(
        0,
      );
      _synologyFullReconcilePending = false;
      _lastEmbyLibraryProbe = null;
      _lastNavidromeLibraryProbe = null;
      _navidromeLibraryReconcilePending = false;
      _embyLibraryReconcilePending = false;
      _lastEmbyLibraryProbeAt = DateTime.fromMillisecondsSinceEpoch(0);
      _lastSynologyLibraryProbeAt = DateTime.fromMillisecondsSinceEpoch(0);
      unawaited(_restoreRemoteCountBaseline());
      _queuedSilentSync = false;
      _queuedSilentSyncAllowDestructiveEmpty = false;
      _queuedSilentSyncShowSectionGates = false;
      _queuedHomeRefresh = false;
      setState(() {
        isLoading = true;
        _libraryGateOpen = false;
        _libraryGateHasOpenedOnce = false;
        _initialRemoteSyncFinished = false;
        _initialRemoteSyncRunning = false;
        _initialRemoteSnapshotAuthoritative = false;
        _initialRemoteConfirmedEmpty = false;
        _initialRemoteReportedSongCount = -1;
        _initialGateRecoveryAttempt = 0;
        nasSongs = <Map<String, String>>[];
        nasAlbums = <Map<String, dynamic>>[];
        _nasSongIndex.clear();
        TTPlayer.instance.globalSongs = <Map<String, String>>[];
        nasPlaylists = <Map<String, String>>[];
        playlistCoverCache = <String, List<String>>{};
        _initialHomePlaylistsReady = false;
        _serverRecentAlbumOrder = <Map<String, String>>[];
        _serverRecentAlbumOrderResolved = false;
        _serverRecentAlbumOrderCoversFullLibrary = false;
      });
      _publishHomeInteractionLock(reason: 'session-identity-changed');
    }
    _sessionLibraryIdentity = identity;
  }

  String _recentAlbumOrderIdentity(Map<String, String> item) {
    if (currentAPI is EmbyAPI) {
      return 'emby:${item['albumId']?.isNotEmpty == true ? item['albumId'] : item['id']}';
    }
    if (currentAPI is NavidromeAPI) return 'navidrome:${item['albumId']}';
    return TTAudioStationAlbumMerge.albumOrderIdentity(
      item,
      serviceFallback: currentAPI.serviceName,
    );
  }

  String _recentAlbumOrderPresentationSignature(Map<String, String> item) {
    final String cover = <String>[
      item['albumCoverUrl'] ?? '',
      item['coverUrl'] ?? '',
    ].firstWhere((String value) => value.trim().isNotEmpty, orElse: () => '');
    final String artworkIdentity =
        CoverCacheManager.stableCoverIdentityKeyFromUrl(cover);
    return <String>[
      _recentAlbumOrderIdentity(item),
      item['albumName'] ?? '',
      item['artist'] ?? '',
      item['albumArtist'] ?? '',
      item['songCount'] ?? item['recentChildCount'] ?? '',
      artworkIdentity,
      CoverCacheManager.stableCoverIdentityKeyFromUrl(
        item['coverFallbackUrl'] ?? '',
      ),
      (item['coverArtId'] ?? '').trim(),
      (item['albumImageSourceId'] ?? '').trim(),
      (item['albumPrimaryImageTag'] ?? '').trim(),
      (item['albumCoverStableKey'] ?? '').trim(),
      (item['coverAuthority'] ?? '').trim(),
      (item['coverPolicy'] ?? '').trim(),
      (item['service'] ?? item['sourceService'] ?? '').trim().toLowerCase(),
      (item['dateCreated'] ?? item['createdAt'] ?? '').trim(),
      (item['addedTime'] ?? item['time'] ?? item['uploadTime'] ?? '').trim(),
      (item['recentOrderEpochMs'] ?? '').trim(),
      (item['recentOrderRank'] ?? '').trim(),
      (item['recentOrderDirection'] ?? '').trim(),
      (item['recentOrderSortKey'] ?? '').trim(),
      (item['recentAvailability'] ?? '').trim(),
    ].join('|');
  }

  List<Map<String, String>> _stabilizeServerRecentAlbumSource(
    List<Map<String, String>> source,
  ) {
    final List<MapEntry<int, Map<String, String>>> indexed = source
        .asMap()
        .entries
        .map(
          (MapEntry<int, Map<String, String>> entry) =>
              MapEntry<int, Map<String, String>>(
                entry.key,
                Map<String, String>.from(entry.value),
              ),
        )
        .toList(growable: false);

    if (currentAPI is! SynologyAPI || indexed.length < 2) {
      return indexed.map((entry) => entry.value).toList(growable: false);
    }

    final bool allHaveRank = indexed.every(
      (entry) =>
          int.tryParse((entry.value['recentOrderRank'] ?? '').trim()) != null,
    );
    if (allHaveRank) {
      indexed.sort((a, b) {
        final int rankA = int.parse(a.value['recentOrderRank']!.trim());
        final int rankB = int.parse(b.value['recentOrderRank']!.trim());
        final int rankCompare = rankA.compareTo(rankB);
        return rankCompare != 0 ? rankCompare : a.key.compareTo(b.key);
      });
      return indexed.map((entry) => entry.value).toList(growable: false);
    }

    final bool allHaveTime = indexed.every(
      (entry) =>
          _coerceRecentAlbumEpochMillis(
            entry.value['recentOrderEpochMs'] ??
                entry.value['addedTime'] ??
                entry.value['time'] ??
                entry.value['uploadTime'],
          ) >
          0,
    );
    if (allHaveTime) {
      indexed.sort((a, b) {
        final int timeA = _coerceRecentAlbumEpochMillis(
          a.value['recentOrderEpochMs'] ??
              a.value['addedTime'] ??
              a.value['time'] ??
              a.value['uploadTime'],
        );
        final int timeB = _coerceRecentAlbumEpochMillis(
          b.value['recentOrderEpochMs'] ??
              b.value['addedTime'] ??
              b.value['time'] ??
              b.value['uploadTime'],
        );
        final int timeCompare = timeB.compareTo(timeA);
        return timeCompare != 0 ? timeCompare : a.key.compareTo(b.key);
      });
    }

    return indexed.map((entry) => entry.value).toList(growable: false);
  }

  // “最近添加”定向解析：本地曲库尚未同步到的新专辑，按 album(+album_artist)
  // 单独拉取歌曲以取得稳定 getsongcover 封面，避免首屏出现无封面的 pending 卡。
  // 键为“归一化专辑名|分类演出者身份”，与 _computeRecentlyAddedAlbums 的匹配键一致。
  final Map<String, List<Map<String, String>>> _recentAlbumTargetedSongs =
      <String, List<Map<String, String>>>{};
  final Set<String> _recentAlbumTargetedResolving = <String>{};
  final SynologyAlbumResolutionRetry _recentAlbumTargetedRetry =
      SynologyAlbumResolutionRetry();
  final SynologyAlbumResolutionBatch _recentAlbumTargetedBatch =
      SynologyAlbumResolutionBatch();
  final SynologyAlbumActions _synologyAlbumActions = SynologyAlbumActions();
  final SynologyAlbumMembershipChecks _recentAlbumMembershipChecks =
      SynologyAlbumMembershipChecks();
  int _recentAlbumTargetedGeneration = 0;
  String _recentAlbumTargetedIdentity = '';
  Timer? _recentAlbumTargetedResolveTimer;

  bool _recentAlbumOrderChanged(
    List<Map<String, String>> next, {
    required bool coversFullLibrary,
  }) {
    if (!_serverRecentAlbumOrderResolved) return true;
    if (_serverRecentAlbumOrderCoversFullLibrary != coversFullLibrary) {
      return true;
    }
    if (_serverRecentAlbumOrder.length != next.length) return true;
    for (var i = 0; i < next.length; i++) {
      if (_recentAlbumOrderPresentationSignature(_serverRecentAlbumOrder[i]) !=
          _recentAlbumOrderPresentationSignature(next[i])) {
        return true;
      }
    }
    return false;
  }

  bool _applyServerRecentlyAddedAlbumOrder(
    List<Map<String, String>> source, {
    bool notify = true,
    bool? coversFullLibrary,
  }) {
    final List<Map<String, String>> orderedSource =
        _stabilizeServerRecentAlbumSource(source);
    final normalized = <Map<String, String>>[];
    final seen = <String>{};
    for (final raw in orderedSource) {
      final item = Map<String, String>.from(raw);
      final albumName =
          (item['albumName'] ?? item['name'] ?? item['album'] ?? '').trim();
      if (albumName.isEmpty) continue;
      item['albumName'] = albumName;
      item['name'] = albumName;
      item['album'] = albumName;
      final identity = _recentAlbumOrderIdentity(item);
      if (identity.trim().isEmpty || !seen.add(identity)) continue;
      normalized.add(item);
    }

    final bool resolvedCoversFullLibrary =
        coversFullLibrary ??
        (orderedSource.any(
              (Map<String, String> item) =>
                  (item['recentOrderScope'] ?? '').trim() == 'full_library' &&
                  (item['recentOrderComplete'] ?? '').trim().toLowerCase() ==
                      'true',
            ) ||
            (orderedSource.isEmpty && currentAPI is SynologyAPI) ||
            currentAPI is NavidromeAPI);

    if (!_recentAlbumOrderChanged(
      normalized,
      coversFullLibrary: resolvedCoversFullLibrary,
    )) {
      _serverRecentAlbumOrder = normalized;
      _serverRecentAlbumOrderResolved = true;
      _serverRecentAlbumOrderCoversFullLibrary = resolvedCoversFullLibrary;
      _sessionServerRecentAlbumOrder = normalized
          .map((item) => Map<String, String>.from(item))
          .toList(growable: false);
      _sessionServerRecentAlbumOrderResolved = true;
      _sessionServerRecentAlbumOrderCoversFullLibrary =
          resolvedCoversFullLibrary;
      return false;
    }

    _serverRecentAlbumOrder = normalized;
    _serverRecentAlbumOrderResolved = true;
    _serverRecentAlbumOrderCoversFullLibrary = resolvedCoversFullLibrary;
    _sessionServerRecentAlbumOrder = normalized
        .map((item) => Map<String, String>.from(item))
        .toList(growable: false);
    _sessionServerRecentAlbumOrderResolved = true;
    _sessionServerRecentAlbumOrderCoversFullLibrary = resolvedCoversFullLibrary;

    // 最近添加顺序只影响主页专辑行。冷启动恢复只失效派生缓存，不触发额外
    // 可见刷新；网络对账完成后再发布一次局部 revision。
    if (_recentAlbumTargetedIdentity != _buildCurrentSessionIdentity()) {
      _clearRecentAlbumTargetedResolveCache();
    } else {
      // One changed/deleted album must not discard healthy siblings' covers
      // and resolved songs while the full library catches up.
      final visibleKeys = normalized
          .where((a) => a['recentAvailability'] != 'missing')
          .map(_recentAlbumTargetedKey)
          .toSet();
      _recentAlbumTargetedSongs.removeWhere(
        (key, _) => !visibleKeys.contains(key),
      );
    }
    _recentAlbumProjectionDirty = true;
    // 新顺序可能引入本地尚未同步的新专辑（pending 卡）。为其做定向封面解析，
    // 避免最新专辑以无封面占位出现在首屏。
    _scheduleRecentAlbumTargetedResolve();
    if (notify) {
      _recentAlbumUpdateTrigger.value++;
    }
    return true;
  }

  Future<void> _restoreServerRecentlyAddedAlbumOrder() async {
    final MusicAPI api = currentAPI;
    final bool supportsPersistentRecentAlbums =
        api is SynologyAPI || api is NavidromeAPI || api is EmbyAPI;
    if (!supportsPersistentRecentAlbums) {
      _serverRecentAlbumOrder = <Map<String, String>>[];
      _serverRecentAlbumOrderResolved = false;
      _serverRecentAlbumOrderCoversFullLibrary = false;
      return;
    }

    if (_sessionServerRecentAlbumOrderResolved) {
      _applyServerRecentlyAddedAlbumOrder(
        _sessionServerRecentAlbumOrder,
        notify: false,
        coversFullLibrary: _sessionServerRecentAlbumOrderCoversFullLibrary,
      );
      return;
    }

    final String expectedIdentity = _buildCurrentSessionIdentity();
    try {
      final List<Map<String, String>>? cached = api is SynologyAPI
          ? await api.getCachedRecentlyAddedAlbums()
          : api is NavidromeAPI
          ? await api.getCachedRecentlyAddedAlbums()
          : api is EmbyAPI
          ? await api.getCachedRecentlyAddedAlbums()
          : null;
      if (!_isSessionContextCurrent(expectedIdentity) ||
          _serverRecentAlbumOrderResolved) {
        return;
      }
      if (cached != null) {
        _applyServerRecentlyAddedAlbumOrder(
          cached,
          notify: false,
          coversFullLibrary:
              api is NavidromeAPI ||
              (api is SynologyAPI &&
                  cached.every(
                    (album) => album['recentOrderComplete'] == 'true',
                  )),
        );
      }
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/restoreServerRecentlyAdded.nonFatal',
        fatal: false,
      );
    }
  }

  // “最近添加”pending 卡的定向解析键：与 _computeRecentlyAddedAlbums 的
  // “专辑名 + 分类演出者身份”匹配键完全一致，保证解析结果能命中同一张卡。
  String _recentAlbumTargetedKey(Map<String, dynamic> album) {
    return synologyRecentAlbumKey(album);
  }

  String _firstSongCoverUrl(List<Map<String, String>> songs) {
    for (final Map<String, String> song in songs) {
      final String cover =
          <String>[
                song['albumCoverUrl'] ?? '',
                song['coverUrl'] ?? '',
                song['coverPath'] ?? '',
              ]
              .firstWhere(
                (String value) => value.trim().isNotEmpty,
                orElse: () => '',
              )
              .trim();
      if (cover.isNotEmpty) return cover;
    }
    return '';
  }

  void _setRecentAlbumAvailability(
    Map<String, dynamic> album, {
    required bool available,
  }) {
    final api = currentAPI;
    if (api is! SynologyAPI) return;
    final key = _recentAlbumTargetedKey(album);
    if (key.isEmpty) return;
    final next = updateSynologyRecentAlbumAvailability(
      _serverRecentAlbumOrder,
      key,
      available: available,
    );
    if (!identical(next, _serverRecentAlbumOrder)) {
      _serverRecentAlbumOrder = next;
      _sessionServerRecentAlbumOrder = _serverRecentAlbumOrder;
      _recentAlbumProjectionDirty = true;
      _recentAlbumUpdateTrigger.value++;
    }
    unawaited(api.setRecentlyAddedAlbumAvailable(album, available: available));
  }

  void _publishRecentAlbumSongs(String key, List<Map<String, String>> songs) {
    // Structural changes (sync, deletion, account switch) still rebuild through
    // the full authoritative projection. A verified card update keeps its rank.
    if (!_recentAlbumProjectionDirty &&
        _recentAlbumProjectionIdentity == _buildCurrentSessionIdentity()) {
      _cachedRecentlyAddedAlbums = _recentAlbumProjection.resolveSongs(
        key,
        songs,
      );
    }
    _recentAlbumUpdateTrigger.value++;
  }

  void _scheduleRecentAlbumTargetedResolve() {
    if (currentAPI is! SynologyAPI) return;
    _recentAlbumTargetedResolveTimer?.cancel();
    _recentAlbumTargetedResolveTimer = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_resolvePendingRecentAlbums()),
    );
  }

  void _clearRecentAlbumTargetedResolveCache() {
    if (_recentAlbumTargetedIdentity != _buildCurrentSessionIdentity()) {
      _synologyAlbumActions.clear();
    }
    _recentAlbumTargetedResolveTimer?.cancel();
    _recentAlbumTargetedSongs.clear();
    _recentAlbumTargetedResolving.clear();
    _recentAlbumTargetedRetry.clear();
    _recentAlbumMembershipChecks.clear();
    _recentAlbumTargetedGeneration++;
    _recentAlbumTargetedIdentity = _buildCurrentSessionIdentity();
    _recentAlbumProjectionDirty = true;
  }

  Future<void> _resolvePendingRecentAlbums() async {
    if (!mounted || currentAPI is! SynologyAPI || !_appInForeground) return;
    if (_recentAlbumTargetedBatch.isRunning) return;
    // 不与正在进行的整库同步争抢网络；首轮失败后仍可恢复单张专辑。
    if (_initialRemoteSyncRunning || _isNasSyncing) return;
    if (!this._canRunRouteSafeBackgroundWork) return;
    if (_homeVerticalScrollActive.value) {
      _scheduleRecentAlbumTargetedResolve();
      return;
    }

    final SynologyAPI api = currentAPI as SynologyAPI;
    final String identity = _buildCurrentSessionIdentity();
    // 账号/会话切换后，旧封面 URL（携带旧 baseUrl/sid）必须作废，避免串号丢图。
    if (_recentAlbumTargetedIdentity != identity) {
      _synologyAlbumActions.clear();
      _recentAlbumTargetedIdentity = identity;
      _recentAlbumTargetedSongs.clear();
      _recentAlbumTargetedResolving.clear();
      _recentAlbumTargetedRetry.clear();
      _recentAlbumMembershipChecks.clear();
      _recentAlbumTargetedGeneration++;
    }

    // Validate visible cards even with cached songs: Album.list can lag behind
    // a deletion. Hidden missing cards are retried for legitimate recreation.
    final List<Map<String, String>> targets = <Map<String, String>>[];
    for (final Map<String, dynamic> album in <Map<String, dynamic>>[
      ..._getRecentlyAddedAlbums().take(15),
      ..._serverRecentAlbumOrder.where(
        (a) => a['recentAvailability'] == 'missing',
      ),
    ]) {
      final String albumName =
          (album['albumName'] ?? album['name'] ?? album['album'] ?? '')
              .toString()
              .trim();
      if (albumName.isEmpty) continue;
      final String key = _recentAlbumTargetedKey(album);
      if (key.isEmpty ||
          !_recentAlbumMembershipChecks.isDue(key) ||
          _synologyAlbumActions.isActive(key) ||
          _recentAlbumTargetedResolving.contains(key) ||
          !_recentAlbumTargetedRetry.canAttempt(key)) {
        continue;
      }
      targets.add(<String, String>{
        // Preserve the resolved classification without copying/stringifying
        // the album's entire song list on each foreground audit.
        'artist': TTAudioStationAlbumMerge.albumDisplayArtistOf(album),
        'key': key,
        'albumName': albumName,
        'albumArtist': (album['albumArtist'] ?? album['album_artist'] ?? '')
            .toString()
            .trim(),
      });
      if (targets.length >= 6) break;
    }
    if (targets.isEmpty) return;

    final generation = _recentAlbumTargetedGeneration;
    final workEpoch = _backgroundWorkEpoch;
    bool current() =>
        mounted &&
        currentAPI == api &&
        _appInForeground &&
        workEpoch == _backgroundWorkEpoch &&
        !_isNasSyncing &&
        generation == _recentAlbumTargetedGeneration &&
        _isSessionContextCurrent(identity) &&
        _canRunRouteSafeBackgroundWork;
    Future<void> resolve(Map<String, String> target) async {
      if (!current()) return;
      final String key = target['key']!;
      final actionRevision = _synologyAlbumActions.revision(key);
      bool targetCurrent() =>
          current() &&
          actionRevision == _synologyAlbumActions.revision(key) &&
          !_synologyAlbumActions.isActive(key) &&
          _serverRecentAlbumOrder.any(
            (album) => _recentAlbumTargetedKey(album) == key,
          );
      _recentAlbumTargetedResolving.add(key);
      final budget = Stopwatch()..start();
      bool requestCurrent() =>
          targetCurrent() && budget.elapsed < const Duration(seconds: 25);
      try {
        final List<Map<String, String>>? songs = await api
            .fetchAlbumSongs(
              albumName: target['albumName']!,
              albumArtist: target['albumArtist']!,
              maxSongs: 10000,
              requireComplete: true,
              shouldContinue: requestCurrent,
            )
            .timeout(const Duration(seconds: 25), onTimeout: () => null);
        if (!targetCurrent()) return;
        if (songs != null && songs.isNotEmpty) {
          final List<Map<String, String>> effectiveSongs =
              TTSongTagOptimisticRegistry.applyKnownToList(songs);
          final localSongs = nasAlbums
              .where((album) => _recentAlbumTargetedKey(album) == key)
              .expand(
                (album) =>
                    (album['songs'] as List?)
                        ?.whereType<Map<String, String>>() ??
                    const <Map<String, String>>[],
              );
          final bool albumSongsChanged = synologyAlbumSongsDiffer(
            localSongs,
            effectiveSongs,
          );
          _recentAlbumTargetedSongs[key] = effectiveSongs;
          _recentAlbumTargetedRetry.succeed(key);
          _setRecentAlbumAvailability(target, available: true);
          // 逐张就地刷新：可见卡尽快替换为真封面，无需等整批解析结束。
          _publishRecentAlbumSongs(key, effectiveSongs);
          if (albumSongsChanged && current() && !_isNasSyncing) {
            unawaited(_checkSynologyLibraryChanges(force: true));
          }
        } else {
          _recentAlbumTargetedRetry.fail(key, confirmedMissing: songs != null);
          if (songs != null) {
            _recentAlbumTargetedSongs.remove(key);
            _setRecentAlbumAvailability(target, available: false);
            _synologyFullReconcilePending = true;
          }
          _recentAlbumProjectionDirty = true;
          _recentAlbumUpdateTrigger.value++;
        }
      } catch (_) {
        if (targetCurrent()) {
          _recentAlbumTargetedRetry.fail(key);
          _recentAlbumProjectionDirty = true;
          _recentAlbumUpdateTrigger.value++;
        }
      } finally {
        if (generation == _recentAlbumTargetedGeneration) {
          _recentAlbumTargetedResolving.remove(key);
          _recentAlbumMembershipChecks.completed(key);
        }
      }
    }

    await _recentAlbumTargetedBatch.run(
      targets,
      resolve: resolve,
      isCurrent: current,
    );
    // Drain the remaining visible cards in bounded batches. Recently checked
    // cards stop here; the regular foreground timer begins the next audit.
    if (current()) _scheduleRecentAlbumTargetedResolve();
  }

  void _publishPlaylistSessionSnapshot({
    String reason = '',
    bool allowEmpty = false,
  }) {
    final String identity = _buildCurrentSessionIdentity();
    if (identity.isEmpty || identity != _sessionLibraryIdentity) return;

    // 路由重建和异步 dispose 期间，临时 State 可能尚未恢复歌单。
    // 这种空列表不是业务上的“用户删除了全部歌单”，绝不能覆盖已有稳定快照。
    if (!allowEmpty &&
        nasPlaylists.isEmpty &&
        _sessionPlaylistSnapshot.isNotEmpty) {
      TTDebugProbe.mark(
        'HOME/PLAYLIST_EMPTY_SNAPSHOT_WRITE_REJECTED',
        data: <String, dynamic>{
          'reason': reason,
          'stablePlaylists': _sessionPlaylistSnapshot.length,
          'identityHash': identity.hashCode,
        },
      );
      return;
    }

    if (!_playlistSessionSnapshot.publish(
      libraryReady: _initialHomePlaylistsReady,
      playlists: nasPlaylists,
      covers: playlistCoverCache,
      allowEmpty: allowEmpty,
    )) {
      return;
    }

    TTDebugProbe.mark(
      'HOME/PLAYLIST_SESSION_SNAPSHOT_PUBLISHED',
      data: <String, dynamic>{
        'reason': reason,
        'playlists': _sessionPlaylistSnapshot.length,
        'covers': _sessionPlaylistCoverSnapshot.length,
        'identityHash': identity.hashCode,
      },
    );
  }

  Future<void> _persistStablePlaylistSnapshotToDisk({
    String reason = '',
  }) async {
    final String identity = _buildCurrentSessionIdentity();
    if (identity.isEmpty || identity != _sessionLibraryIdentity) return;

    final List<Map<String, String>> stablePlaylists = nasPlaylists.isNotEmpty
        ? nasPlaylists
              .map((item) => Map<String, String>.from(item))
              .toList(growable: false)
        : _sessionPlaylistSnapshot
              .map((item) => Map<String, String>.from(item))
              .toList(growable: false);
    final Map<String, List<String>> stableCovers = playlistCoverCache.isNotEmpty
        ? playlistCoverCache.map(
            (key, value) => MapEntry<String, List<String>>(
              key,
              List<String>.from(value, growable: false),
            ),
          )
        : _sessionPlaylistCoverSnapshot.map(
            (key, value) => MapEntry<String, List<String>>(
              key,
              List<String>.from(value, growable: false),
            ),
          );

    if (stablePlaylists.isEmpty) return;

    try {
      if (identity != _buildCurrentSessionIdentity() ||
          identity != _sessionLibraryIdentity) {
        return;
      }
      final String cachePrefix = _accountScopedCachePrefix(currentAPI);
      await Future.wait<void>(<Future<void>>[
        TTBlobStore.writeJson(
          '${cachePrefix}_cache_nas_playlists',
          stablePlaylists,
        ),
        TTBlobStore.writeJson(
          '${cachePrefix}_cache_playlist_covers',
          stableCovers,
        ),
      ]).timeout(const Duration(seconds: 2));

      TTDebugProbe.mark(
        'HOME/PLAYLIST_STABLE_SNAPSHOT_PERSISTED',
        data: <String, dynamic>{
          'reason': reason,
          'playlists': stablePlaylists.length,
          'covers': stableCovers.length,
          'identityHash': identity.hashCode,
        },
      );
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/persistStablePlaylistSnapshot.nonFatal',
        fatal: false,
        extra: <String, dynamic>{'reason': reason},
      );
    }
  }

  bool _restorePlaylistSessionSnapshot() {
    final String identity = _buildCurrentSessionIdentity();
    if (!_sessionPlaylistSnapshotReady || identity != _sessionLibraryIdentity) {
      return false;
    }

    setState(() {
      nasPlaylists = _sessionPlaylistSnapshot
          .map((item) => Map<String, String>.from(item))
          .toList(growable: true);
      playlistCoverCache = _sessionPlaylistCoverSnapshot.map(
        (key, value) => MapEntry<String, List<String>>(
          key,
          List<String>.from(value, growable: false),
        ),
      );
      _notifyPlaylistDataChanged();
    });
    _initialHomePlaylistsReady = true;

    TTDebugProbe.mark(
      'HOME/PLAYLIST_SESSION_SNAPSHOT_RESTORED',
      data: <String, dynamic>{
        'playlists': nasPlaylists.length,
        'covers': playlistCoverCache.length,
        'identityHash': identity.hashCode,
      },
    );
    return true;
  }

  Future<bool> _restoreAccountScopedPlaylistCache() async {
    final String restoreIdentity = _buildCurrentSessionIdentity();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String cachePrefix = _accountScopedCachePrefix(currentAPI);
      final String? cachedPlaylistsStr =
          await TTBlobStore.readStringMigratingFromPrefs(
            '${cachePrefix}_cache_nas_playlists',
            prefs,
          );
      final String? cachedCoversStr =
          await TTBlobStore.readStringMigratingFromPrefs(
            '${cachePrefix}_cache_playlist_covers',
            prefs,
          );

      if ((cachedPlaylistsStr == null || cachedPlaylistsStr.isEmpty) &&
          (cachedCoversStr == null || cachedCoversStr.isEmpty)) {
        return false;
      }

      final List<Map<String, String>> restoredPlaylists =
          <Map<String, String>>[];
      final Map<String, List<String>> restoredCovers = <String, List<String>>{};

      if (cachedPlaylistsStr != null && cachedPlaylistsStr.isNotEmpty) {
        final dynamic decoded = jsonDecode(cachedPlaylistsStr);
        if (decoded is List) {
          for (final dynamic item in decoded) {
            if (item is Map) {
              if (widget.platformAccount?.platform == TTMusicPlatform.qishui &&
                  (item['id'] == 'recent-played' || item['remotePlaylistId'] == 'recent-played')) {
                continue;
              }
              restoredPlaylists.add(
                item.map(
                  (dynamic key, dynamic value) => MapEntry<String, String>(
                    key.toString(),
                    value?.toString() ?? '',
                  ),
                ),
              );
            }
          }
        }
      }

      if (cachedCoversStr != null && cachedCoversStr.isNotEmpty) {
        final dynamic decoded = jsonDecode(cachedCoversStr);
        if (decoded is Map) {
          decoded.forEach((dynamic key, dynamic value) {
            if (value is! List) return;
            restoredCovers[key.toString()] = _withFreshCoverSid(
              value
                  .map((dynamic item) => item?.toString() ?? '')
                  .where((String item) => item.trim().isNotEmpty)
                  .toList(growable: false),
            );
          });
        }
      }

      if (!mounted ||
          restoreIdentity != _buildCurrentSessionIdentity() ||
          restoreIdentity != _sessionLibraryIdentity) {
        return false;
      }

      setState(() {
        nasPlaylists = restoredPlaylists;
        playlistCoverCache = restoredCovers;
        _notifyPlaylistDataChanged();
      });
      _initialHomePlaylistsReady = true;
      _publishPlaylistSessionSnapshot(reason: 'account-scoped-cache');

      TTDebugProbe.mark(
        'HOME/PLAYLIST_ACCOUNT_CACHE_RESTORED',
        data: <String, dynamic>{
          'playlists': nasPlaylists.length,
          'covers': playlistCoverCache.length,
          'identityHash': restoreIdentity.hashCode,
        },
      );
      return true;
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/restoreAccountScopedPlaylistCache.nonFatal',
        fatal: false,
      );
      return false;
    }
  }

  Future<void> _loadGlobalSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final platform = widget.platformAccount;
    if (platform != null) {
      _api = platform;
      _isApiReadyForNetwork = identical(platform, MusicAPI.platformAccount);
      await TTBootBackgroundGuard.loadAndRepair(prefs: prefs);
      globalQuadCoverMode.value = prefs.getBool('setting_quad_cover') ?? false;
      return;
    }
    final int serviceIndex = prefs.getInt('selectedService') ?? 0;
    _authSessionRevision = prefs.getInt('tt_auth_session_revision') ?? 0;
    _api = TTServiceBootstrap.createApiForIndex(serviceIndex);

    final snapshot = await TTServiceBootstrap.hydrateApiFromSavedLogin(
      targetApi: _api,
      prefs: prefs,
      reason: 'HomeScreen._loadGlobalSettings',
    );
    _isApiReadyForNetwork = snapshot != null;
    if (currentAPI is SynologyAPI) {
      SynologyAPI.isRelayMode =
          prefs.getBool('audioStation_isQuickConnectRelay') ?? false;
      if (prefs.getBool('audioStation_isQuickConnectRelay') !=
          SynologyAPI.isRelayMode) {
        await prefs.setBool(
          'audioStation_isQuickConnectRelay',
          SynologyAPI.isRelayMode,
        );
      }
    }

    // 🚑 主页首帧背景容灾：坏路径自动回退，避免 HomeScreen build 阶段卡死。
    await TTBootBackgroundGuard.loadAndRepair(prefs: prefs);
    globalQuadCoverMode.value = prefs.getBool('setting_quad_cover') ?? false;
  }

  Future<bool> _ensureApiReadyForNetwork(String reason) async {
    if (widget.platformAccount != null)
      return identical(widget.platformAccount, MusicAPI.platformAccount);
    if (_isApiReadyForNetwork) return true;
    final snapshot = await TTServiceBootstrap.hydrateApiFromSavedLogin(
      targetApi: currentAPI,
      reason: reason,
    );
    _isApiReadyForNetwork = snapshot != null;
    if (!_isApiReadyForNetwork) {
      debugPrint('【主页鉴权保护】跳过网络任务 reason=$reason：本地凭证不完整或 API 未注入');
    }
    return _isApiReadyForNetwork;
  }

  bool get _isHomeInteractionLocked =>
      !_libraryGateOpen && !_libraryGateHasOpenedOnce;

  bool get _hasRenderableLibrarySnapshot =>
      nasSongs.isNotEmpty || nasAlbums.isNotEmpty;

  bool get _hasAuthoritativeEmptyLibrary =>
      _initialRemoteSyncFinished &&
      _initialRemoteSnapshotAuthoritative &&
      _initialRemoteConfirmedEmpty &&
      _initialRemoteReportedSongCount == 0;

  bool get _canOpenLibraryGate {
    if (!isDbReady || !_localLibraryPassFinished) return false;

    // Audio Station 风格：有账号级本地快照就快速开放，远端只做后台校验；
    // 没有本地快照时，必须等服务端首轮列表成功提交。真正的 0 首曲库也必须
    // 由服务端确认，不能把“尚未同步”误判成“用户没有歌曲”。
    return _hasRenderableLibrarySnapshot || _hasAuthoritativeEmptyLibrary;
  }

  String get _libraryGateEffectiveBadge {
    if (_lastLibraryBootError.trim().isNotEmpty) {
      return _hasRenderableLibrarySnapshot ? '离线资料库' : '正在重试';
    }
    if (nasSongs.isNotEmpty) return '${nasSongs.length} 首';
    return _libraryGateBadge;
  }

  void _updateLibraryGateText({
    String? title,
    String? subtitle,
    String? badge,
    String? error,
  }) {
    if (!mounted) return;
    setState(() {
      if (title != null) _libraryGateTitle = title;
      if (subtitle != null) _libraryGateSubtitle = subtitle;
      if (badge != null) _libraryGateBadge = badge;
      if (error != null) _lastLibraryBootError = error;
    });
  }

  void _refreshLibraryGateState({
    String? title,
    String? subtitle,
    String? badge,
    String? error,
    bool force = false,
  }) {
    if (!mounted) return;
    final bool shouldOpen = _canOpenLibraryGate;
    final bool wasLockedBeforeRefresh = _isHomeInteractionLocked;
    bool openedFromGlobalGate = false;
    bool globalGateStillVisible = false;

    final bool rootVisibilityMayChange =
        !_libraryGateHasOpenedOnce ||
        !_libraryGateOpen ||
        isLoading ||
        (!shouldOpen && !force && !_libraryGateHasOpenedOnce);

    void mutation() {
      if (title != null) _libraryGateTitle = title;
      if (subtitle != null) _libraryGateSubtitle = subtitle;
      if (badge != null) _libraryGateBadge = badge;
      if (error != null) _lastLibraryBootError = error;

      if (shouldOpen) {
        _initialGateSafetyTimer?.cancel();
        _initialGateRecoveryAttempt = 0;
        _libraryGateOpen = true;
        _libraryGateHasOpenedOnce = true;
        _sessionLibraryGateOpened = true;
        _sessionLibraryAuthoritativeEmpty = _hasAuthoritativeEmptyLibrary;
        _sessionLibraryAuthoritativeSongCount = _hasAuthoritativeEmptyLibrary
            ? 0
            : nasSongs.length;
        isLoading = false;
        _libraryGateTitle = '资料库';
        _libraryGateSubtitle = _lastLibraryBootError.trim().isEmpty
            ? '就绪'
            : '离线可用';
        if (nasSongs.isNotEmpty) {
          _libraryGateBadge = '${nasSongs.length} 首';
        } else if (_hasAuthoritativeEmptyLibrary) {
          _libraryGateBadge = '0 首';
        }
        openedFromGlobalGate = wasLockedBeforeRefresh;
      } else {
        _libraryGateOpen = false;
        isLoading = true;
        globalGateStillVisible = true;
      }
    }

    _commitHomeState(
      mutation,
      rebuildRoot: rootVisibilityMayChange,
      reason: 'library-gate-refresh',
    );
    _notifyHomeVisualChanged();
    _publishHomeInteractionLock(reason: 'library-gate-refresh');

    if (openedFromGlobalGate) {
      _suppressHomeLocalGates(
        reason: 'global-gate-opened-to-content',
        quietWindow: _homeLocalGateAfterGlobalQuietWindow,
      );
    } else if (globalGateStillVisible) {
      _suppressHomeLocalGates(
        reason: 'global-gate-visible',
        quietWindow: _homeLocalGateAfterGlobalQuietWindow,
      );
    }
  }

  bool _ensureHomeInteractive({bool toast = true}) {
    if (!_isHomeInteractionLocked) return true;
    if (toast) _showHomeLibraryToast('资料库同步中');
    HapticFeedback.selectionClick();
    return false;
  }

  void _finishInitialRemoteSync({
    String badge = '',
    String error = '',
    bool authoritative = false,
    bool confirmedEmpty = false,
    int remoteSongCount = -1,
  }) {
    if (!mounted) return;

    final String normalizedError = error.trim();
    final bool acceptedAuthoritativeResult =
        normalizedError.isEmpty && authoritative;

    // 路由切换可能发生在歌单请求开始前。取消态必须保留歌单门禁，等待主页
    // 恢复后重试；鉴权/网络失败则视为明确不可用，允许使用现有快照继续进入。
    if (normalizedError != 'sync_cancelled_route_transition') {
      _initialHomePlaylistsReady = true;
    }

    _initialRemoteSyncRunning = false;
    _initialRemoteSyncFinished = acceptedAuthoritativeResult;
    _initialRemoteSnapshotAuthoritative = acceptedAuthoritativeResult;
    _initialRemoteConfirmedEmpty =
        acceptedAuthoritativeResult && confirmedEmpty;
    _initialRemoteReportedSongCount = remoteSongCount;

    if (acceptedAuthoritativeResult) {
      _sessionLibraryAuthoritativeEmpty = _initialRemoteConfirmedEmpty;
      _sessionLibraryAuthoritativeSongCount = remoteSongCount;
      _initialGateRecoveryAttempt = 0;
    }

    final bool offlineCacheUsable = _hasRenderableLibrarySnapshot;
    _refreshLibraryGateState(
      title: '资料库',
      subtitle: acceptedAuthoritativeResult
          ? '就绪'
          : (offlineCacheUsable ? '离线资料库' : '连接失败，正在重试'),
      badge: badge.isNotEmpty
          ? badge
          : (offlineCacheUsable
                ? '${nasSongs.length} 首'
                : (_initialRemoteReportedSongCount > 0
                      ? '正在写入 ${_initialRemoteReportedSongCount} 首'
                      : '首次同步中')),
      error: normalizedError,
    );
    // 没有任何可渲染缓存且首轮网络未形成权威结果时，门禁继续保持并自动恢复。
    if (!_canOpenLibraryGate) {
      _scheduleInitialGateSafetyRelease();
    }
  }

  /// 本页挂载时的注销世代号。
  ///
  /// dispose 里的会话快照发布不能依赖 `logoutCleanupInProgress` 的清除时机 ——
  /// 那个标记什么时候被清掉取决于交接动画和后台清理的相对快慢。这里在挂载时锁定
  /// 一次世代号，dispose 只比较世代号：世代号变了就说明本页是被注销 / 换账号
  /// retire 的，绝不能再把旧账号的歌单快照写回会话层。
  final int _mountLogoutGeneration = LoginScreen.logoutPersistenceGeneration;

  @override
  void dispose() {
    _publicSpokenSession?.close();
    _playlistImport?.dispose();
    _homeCategory.dispose();
    TTAiAppNavigation.detach(this);
    _synologyAlbumActions.clear();
    _batchPanel.visible.removeListener(_onBatchPanelVisibilityChanged);
    TTDesktopLyricsHost.instance.settingsRequests.removeListener(
      _openDesktopLyricsSettingsFromSatellite,
    );
    _batchPanel.dispose();
    TTDebugProbe.routeObserver.unsubscribe(this);
    _navigationHistory.dispose();
    _aiAccountRevision.dispose();
    _navigationChrome.dispose();
    _lyricsContentExpanded.dispose();
    // 路由销毁不等于账号退出。先把当前账号的歌单仓库原子保存到会话层，
    // 新 HomeScreen State 可以立即恢复，不等待网络，也不会出现“歌曲在、歌单空”。
    if (!_isLocalPlaybackMode &&
        !LoginScreen.logoutCleanupInProgress.value &&
        LoginScreen.logoutPersistenceGeneration == _mountLogoutGeneration) {
      _publishPlaylistSessionSnapshot(reason: 'home-dispose');
    }
    if (_isLocalPlaybackMode) {
      TTLocalFileOpenCoordinator.instance.setLocalModeConsumerActive(false);
      unawaited(_localFileOpenSubscription?.cancel() ?? Future<void>.value());
      _localFileOpenSubscription = null;
    }
    TTPinnedShortcuts.instance.unregisterOpener(_openPinnedShortcut);
    TTHomeCardDragController.instance.active.removeListener(
      _onHomeCardDragActiveChanged,
    );

    AppLogger.log(
      _isLocalPlaybackMode ? '本地主页开始销毁' : '主页开始销毁',
      tag: _isLocalPlaybackMode ? 'LOCAL_PLAYER' : 'HOME',
      details: <String, Object?>{
        'songs': nasSongs.length,
        'playlists': nasPlaylists.length,
        'isNasSyncing': _isNasSyncing,
        'initialRemoteSyncRunning': _initialRemoteSyncRunning,
      },
      showInUi: false,
    );
    _silentSyncTimer?.cancel();
    _watchdogTimer?.cancel();
    _synologyRecentAlbumRealtimeTimer?.cancel();
    _recentAlbumTargetedResolveTimer?.cancel();
    _linkedPlaylistBridgeInitTimer?.cancel();
    _linkedPlaylistBridgeInitTimer = null;
    _initialGateSafetyTimer?.cancel();
    _songTagOptimisticSyncTimer?.cancel();
    _songTagOptimisticVerifyTimer?.cancel();
    _playlistRemoteRefreshDebounce?.cancel();
    _isarReloadDebounce?.cancel();
    unawaited(_isarSongsSubscription?.cancel() ?? Future<void>.value());
    _artistAvatarPrefetchDebounce?.cancel();
    _homeScrollIdleTimer?.cancel();
    _platformHomeRefreshTimer?.cancel();
    _heavyDetailResumeTimer?.cancel();
    _immersiveReturnResumeTimer?.cancel();
    for (final Timer timer in _localGateReleaseTimers.values) {
      timer.cancel();
    }
    _localGateReleaseTimers.clear();
    _localGateStartedAt.clear();
    WidgetsBinding.instance.removeObserver(this);
    GlobalMvManager.instance.showMvDrawer.removeListener(
      _persistChromeVisibility,
    );
    GlobalHistoryManager.instance.showHistoryDrawer.removeListener(
      _persistChromeVisibility,
    );
    TTImmersiveRouteController.active.removeListener(
      _onImmersiveRouteActivityChanged,
    );

    _homeProfileCollapseProgress.dispose();
    _homeScrollController.dispose();
    _homePopularPlaylistsRailController.dispose();
    _homeNetworkPlaylistsRailController.dispose();
    for (final controller in _platformSectionScrolls.values) {
      controller.dispose();
    }
    _homeRecentAlbumsRailController.dispose();
    _homeHotArtistsRailController.dispose();
    _homeLocalSongsRailController.dispose();
    _homeChartsRailController.dispose();
    _homePopularAlbumsRailController.dispose();
    _homePageRefreshController.dispose();

    LinkedPlaylistService.instance.playlistsNotifier.removeListener(
      _onLinkedPlaylistsChanged,
    );
    widget.platformAccount?.libraryRevision.removeListener(
      _onPlatformLibraryChanged,
    );
    PlatformManager.instance.linkedPlaylistSyncNotifier.removeListener(
      _onLinkedPlaylistSyncChanged,
    );
    globalPlaylistCreated.removeListener(_onGlobalPlaylistCreated);
    globalPlaylistUpdated.removeListener(_onGlobalPlaylistUpdated);
    globalPlaylistRemoteRefreshTrigger.removeListener(
      _onGlobalPlaylistRemoteRefreshTrigger,
    );
    globalSongTagUpdated.removeListener(_onGlobalSongTagUpdated);
    globalRefreshTrigger.removeListener(_onGlobalRefreshTrigger);
    GlobalMvManager.instance.drawerWidth.removeListener(
      _onSideDrawerLayoutChanged,
    );
    GlobalMvManager.instance.showMvDrawer.removeListener(
      _onMvDrawerVisibilityChanged,
    );
    GlobalMvManager.instance.isDrawerResizing.removeListener(
      _onSideDrawerLayoutChanged,
    );
    GlobalHistoryManager.instance.sidebarScale.removeListener(
      _onHistoryDrawerLayoutChanged,
    );
    GlobalHistoryManager.instance.sidebarWidth.removeListener(
      _onHistoryDrawerLayoutChanged,
    );
    GlobalHistoryManager.instance.isSidebarResizing.removeListener(
      _onSideDrawerLayoutChanged,
    );
    GlobalHistoryManager.instance.detachDrawerHost(_historyDrawerHostOwner);

    _localCardGates.dispose();
    _homeDataUpdateTrigger.dispose();
    _recentAlbumUpdateTrigger.dispose();
    _searchDataUpdateTrigger.dispose();
    _libraryDataUpdateTrigger.dispose();
    _homeArtistArtworkUpdateTrigger.dispose();
    _homeVerticalScrollActive.dispose();
    _homeInteractionLockedSignal.dispose();
    _globalSearchController.dispose();
    _globalSearchFocusNode.dispose();
    AppLogger.log(
      _isLocalPlaybackMode ? '本地主页销毁完成' : '主页销毁完成',
      tag: _isLocalPlaybackMode ? 'LOCAL_PLAYER' : 'HOME',
      showInUi: false,
    );
    unawaited(AppLogger.flush());
    super.dispose();
  }

  void _startSynologyRecentAlbumRealtimeRefresh() {
    _synologyRecentAlbumRealtimeTimer?.cancel();
    _synologyRecentAlbumRealtimeTimer = null;
    if (!mounted || currentAPI is! SynologyAPI) return;

    // Album order and song validity are independent observations.
    const interval = Duration(seconds: 30);

    _synologyRecentAlbumRealtimeTimer = Timer.periodic(interval, (_) {
      _scheduleRecentAlbumTargetedResolve();
      unawaited(_refreshSynologyRecentlyAddedRealtime(reason: 'periodic'));
    });

    // 首次进入主页 / 路由重建后尽快和官方顺序对齐，但延后一帧避免抢首屏。
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 900), () async {
        if (!mounted) return;
        await _refreshSynologyRecentlyAddedRealtime(reason: 'startup-prime');
      }),
    );
  }

  bool get _synologyPlaybackNeedsNetwork =>
      TTPlayer.instance.isAudioOpenBusy.value ||
      TTPlayer.instance.isBuffering.value ||
      TTPlayer.instance.networkRecoveryState.value.active;

  final LibraryWatchdog _synologyRecentAlbumPoll = LibraryWatchdog();

  Future<void> _refreshSynologyRecentlyAddedRealtime({
    required String reason,
  }) async {
    if (!mounted || currentAPI is! SynologyAPI) return;
    if (_synologyPlaybackNeedsNetwork) return;
    if (_homeVerticalScrollActive.value) return;
    if (!_appInForeground || _synologyRecentAlbumRealtimeRunning) return;
    if (_isNasSyncing || !this._canRunRouteSafeBackgroundWork) return;
    final SynologyAPI api = currentAPI as SynologyAPI;
    final String expectedIdentity = _buildCurrentSessionIdentity();
    _synologyRecentAlbumRealtimeRunning = true;
    final workEpoch = _backgroundWorkEpoch;
    bool current() =>
        mounted &&
        workEpoch == _backgroundWorkEpoch &&
        _appInForeground &&
        currentAPI == api &&
        _isSessionContextCurrent(expectedIdentity) &&
        _canRunRouteSafeBackgroundWork;

    // Preserve the entire official order; a probe never replaces it with a
    // truncated head or marks the unobserved tail as deleted.
    try {
      if (!await _ensureApiReadyForNetwork('synology.recentAlbum.$reason') ||
          !this._isSessionContextCurrent(expectedIdentity) ||
          currentAPI != api) {
        return;
      }
      List<Map<String, String>>? remoteRecentAlbums;
      await _synologyRecentAlbumPoll.run(
        identity: expectedIdentity,
        interval: const Duration(seconds: 30),
        cooldownAfterCompletion: true,
        check: () async {
          remoteRecentAlbums = await api.refreshRecentlyAddedAlbumsFromNetwork(
            maxAlbums: 10000,
            reuseRecent: true,
            probeUnchanged: true,
            shouldContinue: current,
          );
          return remoteRecentAlbums != null;
        },
      );
      if (!current()) {
        return;
      }

      final albums = remoteRecentAlbums;
      bool orderChanged = false;
      if (albums != null) {
        final bool fullWindow =
            albums.isEmpty ||
            albums.every((album) => album['recentOrderComplete'] == 'true');
        orderChanged = _applyServerRecentlyAddedAlbumOrder(
          albums,
          notify: true,
          coversFullLibrary: fullWindow,
        );
      }
      if (current()) {
        final bool probeHandled = await _checkSynologyLibraryChanges(
          force: orderChanged,
        );
        if (orderChanged &&
            !probeHandled &&
            current() &&
            _initialRemoteSyncFinished &&
            _localLibraryPassFinished &&
            !_isNasSyncing) {
          _synologyFullReconcilePending = true;
          unawaited(_silentSyncNAS(showSectionGates: false));
        }
      }
      _scheduleRecentAlbumTargetedResolve();
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/synologyRecentAlbumRealtime.nonFatal',
        fatal: false,
      );
    } finally {
      _synologyRecentAlbumRealtimeRunning = false;
    }
  }

  Future<bool> _tryApplySynologyIncrementalProbe({
    required SynologyAPI api,
    required SynologyLibraryProbe previous,
    required SynologyLibraryProbe current,
    required String expectedIdentity,
  }) async {
    final workEpoch = _backgroundWorkEpoch;
    bool incrementalContextCurrent() =>
        mounted &&
        workEpoch == _backgroundWorkEpoch &&
        expectedIdentity == _buildCurrentSessionIdentity() &&
        currentAPI == api;
    if (!incrementalContextCurrent()) return false;
    final SynologyLibraryChangePlan plan = current.planAgainst(
      previous: previous,
      localSongIds: nasSongs
          .map((Map<String, String> song) => (song['id'] ?? '').trim())
          .where((String id) => id.isNotEmpty)
          .toSet(),
    );
    return _executeSynologyIncrementalPlan(
      api: api,
      current: current,
      plan: plan,
      expectedIdentity: expectedIdentity,
      incrementalContextCurrent: incrementalContextCurrent,
    );
  }

  Future<bool> _tryApplySynologyColdStartIncrementalProbe({
    required SynologyAPI api,
    required SynologyLibraryProbe current,
    required String expectedIdentity,
  }) async {
    final workEpoch = _backgroundWorkEpoch;
    bool incrementalContextCurrent() =>
        mounted &&
        workEpoch == _backgroundWorkEpoch &&
        expectedIdentity == _buildCurrentSessionIdentity() &&
        currentAPI == api;
    if (!incrementalContextCurrent() || !_localLibraryPassFinished) {
      return false;
    }
    final SynologyLibraryChangePlan plan = current.planColdStartIncremental(
      localSongIds: nasSongs
          .map((Map<String, String> song) => (song['id'] ?? '').trim())
          .where((String id) => id.isNotEmpty)
          .toSet(),
    );
    return _executeSynologyIncrementalPlan(
      api: api,
      current: current,
      plan: plan,
      expectedIdentity: expectedIdentity,
      incrementalContextCurrent: incrementalContextCurrent,
    );
  }

  Future<bool> _executeSynologyIncrementalPlan({
    required SynologyAPI api,
    required SynologyLibraryProbe current,
    required SynologyLibraryChangePlan plan,
    required String expectedIdentity,
    required bool Function() incrementalContextCurrent,
  }) async {
    if (plan.kind == SynologyLibraryChangeKind.fullSync) return false;
    if (plan.kind == SynologyLibraryChangeKind.none) {
      if (!mounted ||
          expectedIdentity != _buildCurrentSessionIdentity() ||
          currentAPI != api) {
        return false;
      }
      _lastSynologyLibraryProbe = current;
      TTDebugProbe.mark(
        'HOME/SYNO_LIBRARY_PROBE_NOOP',
        data: <String, dynamic>{'total': current.total},
      );
      return true;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final SynoSyncEngine engine = SynoSyncEngine(
      isar: isar,
      cleanBaseUrl: api.activeBaseUrl,
      sid: api.sid,
      serviceName: api.serviceName,
      isRelayMode: SynologyAPI.isRelayMode,
      streamQuality: prefs.getString('setting_stream_quality') ?? 'hires',
      coverCacheEpoch: api.coverCacheEpoch,
      coverApiPath: api.coverApiPath,
      songApiPath: api.songApiPath,
      songApiVersion: api.songApiVersion,
      streamApiPath: api.streamApiPath,
      streamApiVersion: api.streamApiVersion,
    );

    bool applied = false;
    _suppressIsarReloadDuringSync = true;
    _isarReloadPending = false;
    try {
      final List<NasSong>? upsertedSongs = await engine
          .syncSongsByIdReturningSongs(
        plan.upsertIds,
        cacheRevision: api.coverCacheEpoch,
        shouldContinue: incrementalContextCurrent,
      );
      if (upsertedSongs == null) return false;

      if (plan.removeIds.isNotEmpty) {
        final int removed = await engine.removeSongsById(
          plan.removeIds,
          shouldContinue: incrementalContextCurrent,
        );
        if (removed != plan.removeIds.length) return false;
      }
      if (!mounted ||
          expectedIdentity != _buildCurrentSessionIdentity() ||
          currentAPI != api) {
        return false;
      }

      _isarReloadPending = false;
      final bool patchedInMemory = _applySynologyIncrementalSongsInMemory(
        api: api,
        upsertedSongs: upsertedSongs,
        removedIds: plan.removeIds,
        expectedIdentity: expectedIdentity,
        reason: 'synology-incremental-sync',
      );
      if (!patchedInMemory) {
        await _reloadLocalLibraryFromIsar(
          reason: 'synology-incremental-sync',
          force: true,
          showSectionGate: false,
        );
      }
      if (!mounted ||
          expectedIdentity != _buildCurrentSessionIdentity() ||
          currentAPI != api) {
        return false;
      }
      await _commitRemoteCountBaseline(api, current.total, probe: current);
      applied = true;
      TTDebugProbe.mark(
        'HOME/SYNO_INCREMENTAL_SYNC_APPLIED',
        data: <String, dynamic>{
          'upserted': plan.upsertIds.length,
          'removed': plan.removeIds.length,
          'total': current.total,
          'inMemoryPatch': patchedInMemory,
        },
      );
      return true;
    } finally {
      _suppressIsarReloadDuringSync = false;
      if (!applied) _isarReloadPending = false;
    }
  }

  bool _applySynologyIncrementalSongsInMemory({
    required SynologyAPI api,
    required List<NasSong> upsertedSongs,
    required Set<String> removedIds,
    required String expectedIdentity,
    required String reason,
  }) {
    if (!mounted ||
        !_localLibraryPassFinished ||
        !_isSessionContextCurrent(expectedIdentity) ||
        currentAPI != api) {
      return false;
    }
    if (upsertedSongs.isEmpty && removedIds.isEmpty) {
      return true;
    }

    final Map<String, Map<String, String>> upsertedById =
        <String, Map<String, String>>{};
    if (upsertedSongs.isNotEmpty) {
      final LegacyData delta = _processDataInIsolate(<String, dynamic>{
        'songs': upsertedSongs,
        'sid': api.sid,
        'embyToken': '',
        'embyBaseUrl': '',
        'embyMediaRevision': -1,
      });
      for (final Map<String, String> song in delta.songs) {
        final Map<String, String> effective =
            TTSongTagOptimisticRegistry.applyKnown(song);
        final String id = (effective['id'] ?? '').trim();
        if (id.isNotEmpty) upsertedById[id] = effective;
      }
    }

    final Set<String> normalizedRemoveIds = removedIds
        .map((String id) => id.trim())
        .where((String id) => id.isNotEmpty)
        .toSet();
    final Set<String> affectedAlbumKeys = <String>{};
    final Set<String> replacedIds = <String>{};
    final List<Map<String, String>> retainedSongs = <Map<String, String>>[];

    for (final Map<String, String> existing in nasSongs) {
      final String id = (existing['id'] ?? '').trim();
      if (id.isNotEmpty && normalizedRemoveIds.contains(id)) {
        final String oldKey = TTAudioStationAlbumMerge.songAlbumIdentity(
          existing,
          serviceFallback: api.serviceName,
        );
        if (oldKey.isNotEmpty) affectedAlbumKeys.add(oldKey);
        continue;
      }
      final Map<String, String>? replacement = id.isEmpty
          ? null
          : upsertedById[id];
      if (replacement != null) {
        final String oldKey = TTAudioStationAlbumMerge.songAlbumIdentity(
          existing,
          serviceFallback: api.serviceName,
        );
        final String newKey = TTAudioStationAlbumMerge.songAlbumIdentity(
          replacement,
          serviceFallback: api.serviceName,
        );
        if (oldKey.isNotEmpty) affectedAlbumKeys.add(oldKey);
        if (newKey.isNotEmpty) affectedAlbumKeys.add(newKey);
        replacedIds.add(id);
        retainedSongs.add(replacement);
      } else {
        retainedSongs.add(existing);
      }
    }

    final List<Map<String, String>> brandNewSongs = <Map<String, String>>[];
    for (final MapEntry<String, Map<String, String>> entry
        in upsertedById.entries) {
      if (replacedIds.contains(entry.key)) continue;
      final String newKey = TTAudioStationAlbumMerge.songAlbumIdentity(
        entry.value,
        serviceFallback: api.serviceName,
      );
      if (newKey.isNotEmpty) affectedAlbumKeys.add(newKey);
      brandNewSongs.add(entry.value);
    }

    final List<Map<String, String>> nextSongs = brandNewSongs.isEmpty
        ? retainedSongs
        : <Map<String, String>>[...brandNewSongs, ...retainedSongs];
    final Map<String, Map<String, String>> nextIndex =
        <String, Map<String, String>>{..._nasSongIndex};
    for (final String id in normalizedRemoveIds) {
      nextIndex.remove(id);
    }
    for (final MapEntry<String, Map<String, String>> entry
        in upsertedById.entries) {
      nextIndex[entry.key] = entry.value;
    }
    final List<Map<String, dynamic>> nextAlbums = _patchAlbumsIncrementally(
      currentAlbums: nasAlbums,
      allSongs: nextSongs,
      affectedAlbumKeys: affectedAlbumKeys,
      serviceFallback: api.serviceName,
    );

    if (_recentAlbumTargetedSongs.isNotEmpty &&
        (upsertedById.isNotEmpty || normalizedRemoveIds.isNotEmpty)) {
      final Map<String, List<Map<String, String>>> updatedTargeted =
          <String, List<Map<String, String>>>{};
      _recentAlbumTargetedSongs.forEach((
        String key,
        List<Map<String, String>> songs,
      ) {
        var changed = false;
        final nextList = <Map<String, String>>[];
        for (final Map<String, String> song in songs) {
          final String id = (song['id'] ?? '').trim();
          if (id.isNotEmpty && normalizedRemoveIds.contains(id)) {
            changed = true;
            continue;
          }
          final Map<String, String>? replacement = id.isEmpty
              ? null
              : upsertedById[id];
          if (replacement != null) {
            changed = true;
            nextList.add(replacement);
          } else {
            nextList.add(song);
          }
        }
        if (changed && nextList.isNotEmpty) {
          updatedTargeted[key] = nextList;
        }
      });
      updatedTargeted.forEach((String key, List<Map<String, String>> list) {
        _recentAlbumTargetedSongs[key] = list;
      });
    }

    _commitHomeState(
      () {
        nasSongs = nextSongs;
        nasAlbums = nextAlbums;
        _nasSongIndex = nextIndex;
        TTPlayer.instance.globalSongs = nasSongs;
        _lastAppliedLocalPresentationSignature = '';
        _libraryGateBadge = '${nasSongs.length} 首';
        _notifyAllDataChanged();
        _recentAlbumUpdateTrigger.value++;
      },
      rebuildRoot: false,
      reason: reason,
    );
    return true;
  }

  List<Map<String, dynamic>> _patchAlbumsIncrementally({
    required List<Map<String, dynamic>> currentAlbums,
    required List<Map<String, String>> allSongs,
    required Set<String> affectedAlbumKeys,
    required String serviceFallback,
  }) {
    if (affectedAlbumKeys.isEmpty) return currentAlbums;
    final List<Map<String, String>> affectedSongs = <Map<String, String>>[];
    for (final Map<String, String> song in allSongs) {
      final String key = TTAudioStationAlbumMerge.songAlbumIdentity(
        song,
        serviceFallback: serviceFallback,
      );
      if (affectedAlbumKeys.contains(key)) {
        affectedSongs.add(song);
      }
    }
    final List<Map<String, dynamic>> rebuiltAffected = affectedSongs.isEmpty
        ? const <Map<String, dynamic>>[]
        : TTAudioStationAlbumMerge.buildAlbumsFromSongs(
            affectedSongs,
            serviceFallback: serviceFallback,
          );
    final Map<String, Map<String, dynamic>> rebuiltByKey =
        <String, Map<String, dynamic>>{};
    for (final Map<String, dynamic> album in rebuiltAffected) {
      final String key = TTAudioStationAlbumMerge.albumCardIdentity(
        album,
        serviceFallback: serviceFallback,
      );
      if (key.isNotEmpty) rebuiltByKey[key] = album;
    }
    final Set<String> placedKeys = <String>{};
    final List<Map<String, dynamic>> merged = <Map<String, dynamic>>[];
    for (final Map<String, dynamic> album in currentAlbums) {
      final String key = TTAudioStationAlbumMerge.albumCardIdentity(
        album,
        serviceFallback: serviceFallback,
      );
      if (!affectedAlbumKeys.contains(key)) {
        merged.add(album);
        continue;
      }
      final Map<String, dynamic>? updated = rebuiltByKey[key];
      if (updated != null && placedKeys.add(key)) {
        merged.add(updated);
      }
    }
    final List<Map<String, dynamic>> newlyCreated = <Map<String, dynamic>>[];
    for (final Map<String, dynamic> album in rebuiltAffected) {
      final String key = TTAudioStationAlbumMerge.albumCardIdentity(
        album,
        serviceFallback: serviceFallback,
      );
      if (placedKeys.add(key)) {
        newlyCreated.add(album);
      }
    }
    return newlyCreated.isEmpty
        ? merged
        : <Map<String, dynamic>>[...newlyCreated, ...merged];
  }

  Future<void> _checkLibraryChanges() async {
    if (!mounted ||
        !_appInForeground ||
        _synologyPlaybackNeedsNetwork ||
        _isNasSyncing ||
        _homeVerticalScrollActive.value ||
        !_canRunRouteSafeBackgroundWork)
      return;
    final identity = _buildCurrentSessionIdentity();
    try {
      await _libraryWatchdog.run(
        identity: identity,
        interval: const Duration(minutes: 1),
        check: () async {
          if (currentAPI is EmbyAPI) return _checkEmbyLibraryChanges();
          if (currentAPI is NavidromeAPI)
            return _checkNavidromeLibraryChanges();
          return _checkSynologyLibraryChanges();
        },
      );
    } catch (error) {
      // Timer callbacks must never leak asynchronous network exceptions.
      debugPrint('【曲库看门狗】本轮失败，保留快照并退避: ${error.runtimeType}');
    }
  }

  Future<bool> _checkNavidromeLibraryChanges() async {
    if (!_initialRemoteSyncFinished || currentAPI is! NavidromeAPI)
      return false;
    final api = currentAPI as NavidromeAPI;
    final identity = _buildCurrentSessionIdentity();
    bool current() =>
        mounted &&
        currentAPI == api &&
        _appInForeground &&
        _isSessionContextCurrent(identity) &&
        _canRunRouteSafeBackgroundWork;
    const windowSize = 15;
    final window = await api.probeNewestAlbumWindow(size: windowSize);
    if (!current()) return false;
    var orderVerified = window != null;
    if (window != null) {
      final previous = _serverRecentAlbumOrder.take(windowSize);
      final changed =
          !_serverRecentAlbumOrderResolved ||
          !listEquals(
            previous.map(_recentAlbumOrderPresentationSignature).toList(),
            window.map(_recentAlbumOrderPresentationSignature).toList(),
          );
      if (changed) {
        final order = await api.refreshRecentlyAddedAlbumsFromNetwork(
          maxAlbums: 10000,
          forceRefresh: true,
        );
        if (!current()) return false;
        orderVerified = order != null;
        if (order != null) {
          _navidromeLibraryReconcilePending |=
              _applyServerRecentlyAddedAlbumOrder(order);
        }
      }
    }
    final probe = await api.probeLibraryChangeToken();
    if (!current()) return false;
    final knownProbe = probe != null && !probe.isUnknown;
    final previousProbe = _lastNavidromeLibraryProbe;
    final recentlySynchronized =
        DateTime.now().difference(_sessionLastLibrarySyncAt) <
        const Duration(minutes: 1);
    if (knownProbe) {
    _navidromeLibraryReconcilePending |=
        (probe.totalCount >= 0 && probe.totalCount != nasSongs.length) ||
          ((previousProbe != null || !recentlySynchronized) &&
              probe.indicatesChangeFrom(previousProbe));
    }
    if (_navidromeLibraryReconcilePending) {
      final lastSuccess = _sessionLastLibrarySyncAt;
      await _silentSyncNAS(showSectionGates: false);
      if (!current() || _sessionLastLibrarySyncAt == lastSuccess) return false;
      _navidromeLibraryReconcilePending = false;
    }
    if (knownProbe) _lastNavidromeLibraryProbe = probe;
    return knownProbe && orderVerified;
  }

  Future<bool> _checkSynologyLibraryChanges({bool force = false}) async {
    if (currentAPI is! SynologyAPI ||
        _synologyPlaybackNeedsNetwork ||
        _isNasSyncing ||
        _synologyLibraryProbeRunning ||
        !this._canRunRouteSafeBackgroundWork) {
      return false;
    }
    if (!force &&
        DateTime.now().difference(_lastSynologyLibraryProbeAt) <
        const Duration(seconds: 4)) {
      return false;
    }
    _synologyLibraryProbeRunning = true;
    final String expectedIdentity = _buildCurrentSessionIdentity();
    try {
      if (!await _ensureApiReadyForNetwork('watchdog.libraryProbe'))
        return false;
      final api = currentAPI;
      if (api is! SynologyAPI) return false;

      final probe = await api.getLibraryChangeProbe();
      if (!mounted ||
          !this._isSessionContextCurrent(expectedIdentity) ||
          _isNasSyncing) {
        return false;
      }
      final count = probe?.total ?? await api.getTotalSongCount();
      if (count == null ||
          !mounted ||
          !this._isSessionContextCurrent(expectedIdentity)) {
        return false;
      }
      final SynologyLibraryProbe? previousProbe = _lastSynologyLibraryProbe;
      // A head-only probe cannot prove the tail's paths/tags are unchanged.
      // Audit media metadata on a fixed deadline; failed audits stay pending.
      final now = DateTime.now();
      if (_localLibraryPassFinished &&
          now.difference(_lastSynologyFullSyncAt) >=
              const Duration(minutes: 30) &&
          now.difference(_lastSynologyMetadataAuditAttemptAt) >=
              const Duration(minutes: 5)) {
        _lastSynologyMetadataAuditAttemptAt = now;
        _synologyFullReconcilePending = true;
      }
      if (_synologyFullReconcilePending) {
        await _silentSyncNAS(showSectionGates: false);
        return !_synologyFullReconcilePending;
      }
      if (probe != null && previousProbe != null) {
        bool incrementalHandled = false;
        _isNasSyncing = true;
        try {
          incrementalHandled = await _tryApplySynologyIncrementalProbe(
            api: api,
            previous: previousProbe,
            current: probe,
            expectedIdentity: expectedIdentity,
          );
        } finally {
          _isNasSyncing = false;
          _resumeDeferredIsarReloadIfNeeded();
        }
        if (incrementalHandled) return true;
      } else if (probe != null &&
          previousProbe == null &&
          _localLibraryPassFinished) {
        bool coldStartHandled = false;
        _isNasSyncing = true;
        try {
          coldStartHandled = await _tryApplySynologyColdStartIncrementalProbe(
            api: api,
            current: probe,
            expectedIdentity: expectedIdentity,
          );
        } finally {
          _isNasSyncing = false;
          _resumeDeferredIsarReloadIfNeeded();
        }
        if (coldStartHandled) return true;
      }

      await _handleRemoteCountObservation(api, count);
      if (_lastRemoteCount != count ||
          (_localLibraryPassFinished && nasSongs.length != count) ||
          _isNasSyncing) {
        return false;
      }
      if (probe != null) {
        final previous = _lastSynologyLibraryProbe;
        if (previous != null && probe.differsFrom(previous)) {
          _synologyFullReconcilePending = true;
          unawaited(_silentSyncNAS(showSectionGates: false));
          return false;
        }
        if (previous == null && _localLibraryPassFinished) {
          final localIds = nasSongs.map((song) => song['id']).toSet();
          if (!localIds.containsAll(probe.songIds)) {
            _synologyFullReconcilePending = true;
            unawaited(_silentSyncNAS(showSectionGates: false));
            return false;
          }
        }
        _lastSynologyLibraryProbe = probe;
      }

      return probe != null;
    } finally {
      if (mounted && this._isSessionContextCurrent(expectedIdentity)) {
        _lastSynologyLibraryProbeAt = DateTime.now();
      }
      _synologyLibraryProbeRunning = false;
    }
  }

  void _onGlobalPlaylistCreated() {
    final newNode = globalPlaylistCreated.value;
    if (newNode != null && mounted) {
      if (nasPlaylists.any((p) => p['id'] == newNode['id'])) return;
      _beginHomeLocalGate(_homePlaylistRowGateKey, label: '更新歌单');
      setState(() {
        nasPlaylists = [newNode, ...nasPlaylists];
        _notifyPlaylistDataChanged();
      });
      _publishPlaylistSessionSnapshot(reason: 'playlist-created');
      _completeHomeLocalGate(_homePlaylistRowGateKey);
    }
  }

  String _playlistUpdateString(
    Map<String, dynamic> payload,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = payload[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  List<String> _normalizeStringList(dynamic raw) {
    if (raw is! List) return <String>[];
    final seen = <String>{};
    final result = <String>[];
    for (final item in raw) {
      final value = item?.toString().trim() ?? '';
      if (value.isEmpty || seen.contains(value)) continue;
      seen.add(value);
      result.add(value);
    }
    return result;
  }

  String _playlistCoverVisualSignature(List<String>? urls) {
    if (urls == null || urls.isEmpty) return 'empty';
    return urls.map((e) => e.trim()).where((e) => e.isNotEmpty).join('␟');
  }

  List<String> _collectCanonicalPlaylistCoverUrls(
    Iterable<Map<String, String>> songs, {
    int limit = 4,
    bool allowRawCoverFallbackWhenCanonicalEmpty = false,
  }) {
    final covers = <String>[];
    final seen = <String>{};
    final bool hasCanonicalIndex = _nasSongIndex.isNotEmpty;

    final rawFallback = <String>[];
    final rawSeen = <String>{};

    for (final raw in songs) {
      final String rawCover = _songTagVisualCoverOf(raw);
      if (rawCover.isNotEmpty && !rawSeen.contains(rawCover)) {
        rawSeen.add(rawCover);
        rawFallback.add(rawCover);
      }

      final id = (raw['id'] ?? '').trim();
      final canonical = id.isEmpty ? null : _findCanonicalSongById(id);

      // 自建歌单里的“遗失歌曲”已经不在主页曲库索引里，封面缓存必须同步丢弃；
      // 否则旧 coverUrl 会继续占着 playlistCoverCache，导致主页封面不刷新。
      // 但首轮本地曲库还没完成时不能这么激进，否则登录到主页会短暂把歌单封面清空。
      if (id.isNotEmpty &&
          hasCanonicalIndex &&
          canonical == null &&
          _localLibraryPassFinished) {
        continue;
      }

      final song = canonical ?? raw;
      final String cover = _songTagVisualCoverOf(song);
      if (cover.isEmpty || seen.contains(cover)) continue;

      seen.add(cover);
      covers.add(cover);
      if (covers.length >= limit) break;
    }

    // 启动早期 canonical 索引未稳定时，使用远端返回的封面兜底，防止主页首屏空封面。
    // 对服务端官方歌单封面同步，还需要允许在 canonical 索引已经稳定但 ID 口径不一致时
    // 使用 getPlaylistSongs 返回的真实远端封面兜底。群晖 Audio Station 的歌单歌曲 ID
    // 在不同 DSM / 反代 / library 口径下可能与本地 Isar 快照的 ID 不完全一致；如果这里
    // 只信 canonical 命中，主页会把官方歌单误判为“无有效歌曲封面”，导致群晖端热门歌单
    // 全部退回默认图标。
    if (covers.isEmpty &&
        rawFallback.isNotEmpty &&
        (!_localLibraryPassFinished ||
            allowRawCoverFallbackWhenCanonicalEmpty)) {
      covers.addAll(rawFallback.take(limit));
    }

    return _withFreshCoverSid(covers);
  }

  Future<void> _persistPlaylistCoverCache() async {
    try {
      final String cacheKey = _isLocalPlaybackMode
          ? 'tt_local_home_playlist_covers_v1'
          : '${_accountScopedCachePrefix(currentAPI)}_cache_playlist_covers';
      await TTBlobStore.writeJson(cacheKey, playlistCoverCache);
    } catch (e) {
      debugPrint('【主页歌单封面】持久化封面缓存失败: $e');
    }
  }

  void _onGlobalPlaylistUpdated() {
    final payload = globalPlaylistUpdated.value;
    if (payload == null || !mounted) return;

    final eventType = (payload['type'] ?? '').toString().trim();
    if (eventType == 'playlist_sync_completed' &&
        payload['reason'] == 'playlist_deleted') {
      final id = (payload['playlistId'] ?? '').toString().trim();
      if (id.isEmpty) return;
      setState(() {
        nasPlaylists.removeWhere((p) => p['id'] == id);
        playlistCoverCache.remove(id);
        _loadingPlaylists.remove(id);
        _notifyPlaylistDataChanged();
      });
      _publishPlaylistSessionSnapshot(reason: 'playlist-deleted');
      unawaited(_persistPlaylistCoverCache());
      return;
    }
    final bool hasVisualPayload =
        eventType == 'playlist_visual_changed' ||
        payload.containsKey('songs') ||
        payload.containsKey('coverUrls') ||
        payload.containsKey('songIds');
    if (!hasVisualPayload) return;

    final playlistId = _playlistUpdateString(payload, const <String>[
      'playlistId',
      'id',
    ]);
    if (playlistId.isEmpty) return;

    final playlistName = _playlistUpdateString(payload, const <String>[
      'playlistName',
      'name',
      'title',
    ]);
    final payloadSongs = _normalizeSongList(payload['songs']);
    final payloadCoverUrls = _normalizeStringList(payload['coverUrls']);

    final nextCovers = payloadSongs.isNotEmpty
        ? _collectCanonicalPlaylistCoverUrls(
            payloadSongs,
            allowRawCoverFallbackWhenCanonicalEmpty: true,
          )
        : _withFreshCoverSid(payloadCoverUrls.take(4).toList(growable: false));

    bool cacheDirty = false;

    _beginHomeLocalGate(_homePlaylistRowGateKey, label: '更新歌单');
    setState(() {
      if (playlistName.isNotEmpty) {
        final playlistIndex = nasPlaylists.indexWhere(
          (item) => (item['id'] ?? '').trim() == playlistId,
        );
        if (playlistIndex >= 0 &&
            (nasPlaylists[playlistIndex]['name'] ?? '') != playlistName) {
          final updated = Map<String, String>.from(nasPlaylists[playlistIndex]);
          updated['name'] = playlistName;
          nasPlaylists[playlistIndex] = updated;
        }
      }

      final oldCovers = playlistCoverCache[playlistId];
      if (nextCovers.isEmpty) {
        if (playlistCoverCache.containsKey(playlistId)) {
          playlistCoverCache.remove(playlistId);
          cacheDirty = true;
        }
      } else if (!listEquals(oldCovers, nextCovers)) {
        playlistCoverCache[playlistId] = nextCovers;
        cacheDirty = true;
      }

      _loadingPlaylists.remove(playlistId);
      _notifyPlaylistDataChanged();
    });
    _publishPlaylistSessionSnapshot(reason: 'playlist-visual-updated');
    _completeHomeLocalGate(_homePlaylistRowGateKey);

    if (cacheDirty) {
      unawaited(_persistPlaylistCoverCache());
    }

    TTDebugProbe.mark(
      'HOME_PLAYLIST_VISUAL_REFRESH',
      data: {
        'playlistId': playlistId,
        'playlistName': playlistName,
        'covers': nextCovers.length,
        'reason': payload['reason'] ?? '',
        'revision': payload['revision'] ?? payload['updatedAt'] ?? 0,
      },
    );
  }

  void _onGlobalSongTagUpdated() {
    final TTSongTagOptimisticPatch? patch =
        TTSongTagOptimisticPatch.fromPayload(globalSongTagUpdated.value);
    if (patch == null || !patch.isValid || !mounted) return;

    // SongDetailEditor 会先同步修改 TTPlayer.globalSongs，而主页 nasSongs 在部分
    // 会话中与它共享 Map。此时再从 nasSongs 读取 beforeCover 已经拿不到旧值。
    // 必须优先采用事务中保存的 artworkBaselineUrl 映射，才能更新主页歌单卡片、
    // 音乐库歌单封面缓存以及所有依赖 playlistCoverCache 的视图。
    final Map<String, String> oldToNewCover = Map<String, String>.from(
      patch.artworkReplacements,
    );
    int touchedSongs = 0;
    final Set<String> affectedAlbumKeys = <String>{};
    final Map<String, Map<String, String>> matchedIndexUpdates =
        <String, Map<String, String>>{};
    final String serviceFallback = currentAPI.serviceName;
    final List<Map<String, String>> nextNasSongs = nasSongs
        .map((song) {
          if (!patch.matches(song)) return song;
          final String beforeCover = _songTagCoverOf(song);
          final String beforeVisualCover = _songTagVisualCoverOf(song);
          final String beforeAlbumKey =
              TTAudioStationAlbumMerge.songAlbumIdentity(
                song,
                serviceFallback: serviceFallback,
              );
          final Map<String, String> next = patch.applyTo(song);
          final String afterAlbumKey =
              TTAudioStationAlbumMerge.songAlbumIdentity(
                next,
                serviceFallback: serviceFallback,
              );
          if (beforeAlbumKey.isNotEmpty) affectedAlbumKeys.add(beforeAlbumKey);
          if (afterAlbumKey.isNotEmpty) affectedAlbumKeys.add(afterAlbumKey);
          final String afterVisualCover = _songTagVisualCoverOf(next);
          if (patch.hasCoverChanged) {
            if (beforeCover.isNotEmpty) {
              oldToNewCover[beforeCover] = afterVisualCover;
            }
            if (beforeVisualCover.isNotEmpty) {
              oldToNewCover[beforeVisualCover] = afterVisualCover;
            }
          }
          final String id = (next['id'] ?? '').trim();
          if (id.isNotEmpty) matchedIndexUpdates[id] = next;
          touchedSongs++;
          return next;
        })
        .toList(growable: false);

    final int playerTouched = _applySongTagPatchToPlayerCaches(
      patch,
      canonicalGlobalSongs: touchedSongs > 0 ? nextNasSongs : null,
    );
    if (touchedSongs == 0 && playerTouched == 0) return;

    if (touchedSongs > 0) {
      if (_recentAlbumTargetedSongs.isNotEmpty) {
        final Map<String, List<Map<String, String>>> updatedTargeted =
            <String, List<Map<String, String>>>{};
        _recentAlbumTargetedSongs.forEach((
          String key,
          List<Map<String, String>> songs,
        ) {
          var changed = false;
          final nextList = songs
              .map((Map<String, String> song) {
                if (!patch.matches(song)) return song;
                changed = true;
                return patch.applyTo(song);
              })
              .toList(growable: false);
          if (changed) updatedTargeted[key] = nextList;
        });
        updatedTargeted.forEach((String key, List<Map<String, String>> list) {
          _recentAlbumTargetedSongs[key] = list;
        });
      }
      final List<Map<String, dynamic>> nextAlbums = _patchAlbumsIncrementally(
        currentAlbums: nasAlbums,
        allSongs: nextNasSongs,
        affectedAlbumKeys: affectedAlbumKeys,
        serviceFallback: serviceFallback,
      );
      _commitHomeState(
        () {
          nasSongs = nextNasSongs;
          _nasSongIndex.addAll(matchedIndexUpdates);
          nasAlbums = nextAlbums;
          TTPlayer.instance.globalSongs = nasSongs;
          _refreshPlaylistCoverCacheAfterSongTagEdit(oldToNewCover);
          _notifyAllDataChanged();
          _recentAlbumUpdateTrigger.value++;
        },
        rebuildRoot: false,
        reason: 'song-tag-optimistic-refresh',
      );
    }

    TTDebugProbe.mark(
      'HOME_SONG_TAG_OPTIMISTIC_REFRESH',
      data: <String, dynamic>{
        'touchedSongs': touchedSongs,
        'playerTouched': playerTouched,
        'fields': patch.editedKeys.toList(growable: false),
        'ids': patch.songIds.toList(growable: false),
        'paths': patch.songPaths.length,
        'revision': patch.revision,
        'transactionId': patch.transactionId,
        'coverChanged': patch.hasCoverChanged,
      },
    );
    _scheduleSongTagRemoteReconcile();
  }

  int _applySongTagPatchToPlayerCaches(
    TTSongTagOptimisticPatch patch, {
    List<Map<String, String>>? canonicalGlobalSongs,
  }) {
    final TTPlayer player = TTPlayer.instance;
    int touched = 0;

    bool patchMutableSong(Map<String, String> song) {
      if (!patch.matches(song)) return false;
      final Map<String, String> next = patch.applyTo(song);
      song
        ..clear()
        ..addAll(next);
      touched++;
      return true;
    }

    bool playlistTouched = false;
    for (final Map<String, String> song in player.playlist) {
      if (patchMutableSong(song)) playlistTouched = true;
    }

    if (canonicalGlobalSongs == null) {
      for (final Map<String, String> song in player.globalSongs) {
        patchMutableSong(song);
      }
    }

    bool historyTouched = false;
    for (final Map<String, String> song in player.playHistory.value) {
      if (patchMutableSong(song)) historyTouched = true;
    }
    if (historyTouched) {
      player.playHistory.value = List<Map<String, String>>.from(
        player.playHistory.value,
      );
    }

    final Map<String, String>? current = player.currentSongSignal.value;
    if (current != null && patch.matches(current)) {
      player.currentSongSignal.value = patch.applyTo(current);
      touched++;
      playlistTouched = true;
    }

    if (playlistTouched || historyTouched) {
      player.nowPlayingRevision.value = player.nowPlayingRevision.value + 1;
    }
    return touched;
  }

  String _songTagIdentityValue(Map<String, String> song, List<String> keys) {
    for (final key in keys) {
      final value = (song[key] ?? '').trim();
      if (value.isNotEmpty && value != 'null') return value;
    }
    return '';
  }

  String _songTagCoverOf(Map<String, String> song) {
    if ((song['artworkRemoved'] ?? '').trim().toLowerCase() == 'true') {
      return '';
    }
    return _songTagIdentityValue(song, const [
      'optimisticArtworkUrl',
      'albumCoverUrl',
      'coverUrl',
      'coverPath',
      'artworkUrl',
      'imageUrl',
    ]);
  }

  String _songTagVisualCoverOf(Map<String, String> song) {
    return TTSongTagOptimisticPatch.withArtworkRevision(
      _songTagCoverOf(song),
      (song['coverRevision'] ?? '').trim(),
    );
  }

  void _refreshPlaylistCoverCacheAfterSongTagEdit(
    Map<String, String> oldToNewCover,
  ) {
    if (oldToNewCover.isEmpty || playlistCoverCache.isEmpty) return;

    // playlistCoverCache 中的 URL 往往已经换过 SID，甚至已经附带上一轮
    // tt_cover_rev，而歌曲对象仍可能保存另一版 URL。不能按完整字符串比较，
    // 也不能依赖缓存 Key 的具体实现；统一使用桥接层去除鉴权参数后的资源身份。
    final Map<String, String> replacementsByArtworkIdentity =
        <String, String>{};
    oldToNewCover.forEach((String oldUrl, String newUrl) {
      final String identity = TTSongTagOptimisticPatch.artworkIdentityOfUrl(
        oldUrl,
      );
      if (identity.isNotEmpty) {
        replacementsByArtworkIdentity[identity] = newUrl;
      }
    });

    var cacheDirty = false;
    playlistCoverCache = playlistCoverCache.map((playlistId, covers) {
      final next = <String>[];
      var changed = false;
      for (final cover in covers) {
        final String identity = TTSongTagOptimisticPatch.artworkIdentityOfUrl(
          cover,
        );
        final replacement =
            oldToNewCover[cover] ??
            replacementsByArtworkIdentity[identity] ??
            cover;
        if (replacement != cover) changed = true;
        if (replacement.trim().isEmpty) continue;
        if (!next.contains(replacement)) next.add(replacement);
      }
      if (changed) cacheDirty = true;
      return MapEntry(
        playlistId,
        _withFreshCoverSid(next.take(4).toList(growable: false)),
      );
    });

    if (cacheDirty) {
      _pulseHomeLocalGate(_homePlaylistRowGateKey, label: '更新歌单');
      _publishPlaylistSessionSnapshot(reason: 'song-tag-cover-refresh');
      unawaited(_persistPlaylistCoverCache());
    }
  }

  void _scheduleSongTagRemoteReconcile() {
    _songTagOptimisticSyncTimer?.cancel();
    _songTagOptimisticVerifyTimer?.cancel();

    final TTSongTagOptimisticPatch? patch =
        TTSongTagOptimisticPatch.fromPayload(globalSongTagUpdated.value);
    final bool needsCoverVerification =
        patch != null &&
        patch.perSongChangedValues.values.any(
          (Map<String, String> values) =>
              (values['artworkPending'] ?? '').trim().toLowerCase() == 'true',
        );

    final Set<String> targetSongIds = patch?.songIds ?? const <String>{};
    final bool canUseTargetedSynologyReconcile =
        currentAPI is SynologyAPI &&
        targetSongIds.isNotEmpty &&
        targetSongIds.length <= 96;

    if (canUseTargetedSynologyReconcile) {
      final bool coverChanged = patch?.hasCoverChanged ?? false;
      _songTagOptimisticSyncTimer = Timer(const Duration(seconds: 4), () {
        if (!mounted || _isNasSyncing) return;
        unawaited(
          _reconcileSynologyEditedSongs(
            targetSongIds,
            refreshCoverEpoch: coverChanged,
          ),
        );
      });

      if (needsCoverVerification) {
        _songTagOptimisticVerifyTimer = Timer(const Duration(seconds: 18), () {
          if (!mounted || _isNasSyncing) return;
          unawaited(
            _reconcileSynologyEditedSongs(
              targetSongIds,
              refreshCoverEpoch: true,
            ),
          );
        });
      }
      return;
    }

    _songTagOptimisticSyncTimer = Timer(const Duration(seconds: 8), () {
      if (!mounted || _isNasSyncing) return;
      unawaited(_silentSyncNAS(showSectionGates: false));
    });

    if (needsCoverVerification) {
      _songTagOptimisticVerifyTimer = Timer(const Duration(seconds: 30), () {
        if (!mounted || _isNasSyncing) return;
        unawaited(_silentSyncNAS(showSectionGates: false));
      });
    }
  }

  Future<void> _reconcileSynologyEditedSongs(
    Set<String> songIds, {
    required bool refreshCoverEpoch,
  }) async {
    if (!mounted ||
        currentAPI is! SynologyAPI ||
        _isNasSyncing ||
        songIds.isEmpty) {
      return;
    }
    final SynologyAPI api = currentAPI as SynologyAPI;
    final String expectedIdentity = _buildCurrentSessionIdentity();
    final int workEpoch = _backgroundWorkEpoch;
    bool stillCurrent() =>
        mounted &&
        workEpoch == _backgroundWorkEpoch &&
        expectedIdentity == _buildCurrentSessionIdentity() &&
        currentAPI == api;

    _isNasSyncing = true;
    try {
      if (!await _ensureApiReadyForNetwork('synology.tagReconcile') ||
          !stillCurrent()) {
        return;
      }
      if (refreshCoverEpoch) {
        await api.bumpCoverCacheEpochOnce();
        if (!stillCurrent()) return;
      }
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (!stillCurrent()) return;
      final SynoSyncEngine engine = SynoSyncEngine(
        isar: isar,
        cleanBaseUrl: api.activeBaseUrl,
        sid: api.sid,
        serviceName: api.serviceName,
        isRelayMode: SynologyAPI.isRelayMode,
        streamQuality: prefs.getString('setting_stream_quality') ?? 'hires',
        coverCacheEpoch: api.coverCacheEpoch,
        coverApiPath: api.coverApiPath,
        songApiPath: api.songApiPath,
        songApiVersion: api.songApiVersion,
        streamApiPath: api.streamApiPath,
        streamApiVersion: api.streamApiVersion,
      );
      final List<NasSong>? refreshed = await engine.syncSongsByIdReturningSongs(
        songIds,
        cacheRevision: api.coverCacheEpoch,
        shouldContinue: stillCurrent,
      );
      if (refreshed == null || !stillCurrent()) return;
      final bool patched = _applySynologyIncrementalSongsInMemory(
        api: api,
        upsertedSongs: refreshed,
        removedIds: const <String>{},
        expectedIdentity: expectedIdentity,
        reason: 'synology-tag-reconcile',
      );
      if (!patched && stillCurrent()) {
        await _reloadLocalLibraryFromIsar(
          reason: 'synology-tag-reconcile',
          force: true,
          showSectionGate: false,
        );
      }
      final SynologyLibraryProbe? updatedProbe = await api
          .getLibraryChangeProbe();
      if (updatedProbe != null && stillCurrent()) {
        _lastSynologyLibraryProbe = updatedProbe;
        _lastSynologyLibraryProbeAt = DateTime.now();
      }
    } catch (error) {
      debugPrint('【标签对账】定向刷新失败，保留乐观快照: ${error.runtimeType}');
    } finally {
      _isNasSyncing = false;
      _resumeDeferredIsarReloadIfNeeded();
    }
  }

  void _onGlobalRefreshTrigger() => unawaited(_requestHomeRefresh());

  void _onPlatformLibraryChanged() {
    final revision = widget.platformAccount?.favoriteRevision;
    if (revision == null || revision == _platformFavoriteRevision) {
      _onGlobalRefreshTrigger();
      return;
    }
    _platformFavoriteRevision = revision;
    _platformFavoriteRefreshPending = true;
    if (_activeNestedRouteName == _likedRoute) {
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 180), () async {
          if (!mounted ||
              revision != _platformFavoriteRevision ||
              !_platformFavoriteRefreshPending ||
              _activeNestedRouteName != _likedRoute) {
            return;
          }
          await _refreshLikedSongs(widget.platformAccount!);
        }),
      );
      return;
    }
    _resumePlatformFavoriteRefresh();
  }

  void _resumePlatformFavoriteRefresh() {
    if (!_platformFavoriteRefreshPending ||
        !_canRunRouteSafeBackgroundWork ||
        _activeSilentSyncFuture != null ||
        _isNasSyncing) {
      return;
    }
    _platformFavoriteRefreshPending = false;
    unawaited(_silentSyncNAS(showSectionGates: false));
  }

  void _onGlobalPlaylistRemoteRefreshTrigger() {
    // 歌单详情页仍在前台时，远端对账不能直接执行，也不能像旧实现一样在
    // 650ms 后因 _shouldSuspendBackgroundWork=true 而静默丢失。
    // 先登记 pending，详情页返回后由 _leaveHeavyDetailRoute 精确补做一次。
    if (!mounted) return;
    if (_shouldSuspendBackgroundWork) {
      _playlistRemoteRefreshPending = true;
      return;
    }

    _playlistRemoteRefreshDebounce?.cancel();
    _playlistRemoteRefreshDebounce = Timer(
      const Duration(milliseconds: 650),
      () => unawaited(
        _refreshRemotePlaylistsOnly(reason: 'global-playlist-remote-refresh'),
      ),
    );
  }

  Future<void> _refreshRemotePlaylistsOnly({required String reason}) async {
    if (_playlistRemoteRefreshRunning) {
      _playlistRemoteRefreshPending = true;
      return;
    }
    if (!this._canRunRouteSafeBackgroundWork) {
      if (mounted) _playlistRemoteRefreshPending = true;
      return;
    }

    _playlistRemoteRefreshRunning = true;
    _playlistRemoteRefreshPending = false;

    final int syncEpoch = _backgroundWorkEpoch;
    final String syncIdentity = _buildCurrentSessionIdentity();
    bool stillCurrent() {
      return mounted &&
          syncEpoch == _backgroundWorkEpoch &&
          syncIdentity == _buildCurrentSessionIdentity() &&
          !_immersiveRouteActive &&
          _heavyDetailRouteDepth == 0;
    }

    bool gateOpened = false;
    try {
      final bool apiReady = await _ensureApiReadyForNetwork(
        'playlistOnly.$reason',
      );
      if (!apiReady || !stillCurrent()) return;

      final api = currentAPI;
      final loginResult = await api.login().timeout(
        const Duration(seconds: 8),
        onTimeout: () => 'timeout',
      );
      if (loginResult != 'success' || !stillCurrent()) return;

      final remotePlaylists = await api.getPlaylists().timeout(
        const Duration(seconds: 12),
        onTimeout: () => null,
      );
      if (!stillCurrent()) return;
      if (remotePlaylists == null) {
        TTDebugProbe.mark(
          'HOME/PLAYLIST_ONLY_REFRESH_FAILED_KEEP_OLD',
          data: <String, dynamic>{
            'reason': reason,
            'oldCount': nasPlaylists.length,
          },
        );
        return;
      }
      if (remotePlaylists.isEmpty && nasPlaylists.isNotEmpty) {
        TTDebugProbe.markCritical(
          'HOME/PLAYLIST_ONLY_EMPTY_REJECTED',
          data: <String, dynamic>{
            'reason': reason,
            'oldCount': nasPlaylists.length,
          },
        );
        return;
      }

      final List<Map<String, String>> oldPlaylists =
          List<Map<String, String>>.from(nasPlaylists);
      final List<Map<String, String>> tempNodes = oldPlaylists
          .where((p) => (p['id'] ?? '').startsWith('temp_'))
          .map((p) => Map<String, String>.from(p))
          .toList(growable: false);
      final List<Map<String, String>> committed = remotePlaylists
          .map((p) => Map<String, String>.from(p))
          .toList(growable: true);

      bool cacheDirty = false;
      for (final temp in tempNodes) {
        final tempId = (temp['id'] ?? '').trim();
        final tempName = (temp['name'] ?? '').trim();
        if (tempId.isEmpty || tempName.isEmpty) continue;

        final int matchedIndex = committed.indexWhere(
          (p) => (p['name'] ?? '').trim() == tempName,
        );
        final List<String>? tempCovers = playlistCoverCache[tempId];
        if (matchedIndex >= 0) {
          final realId = (committed[matchedIndex]['id'] ?? '').trim();
          if (realId.isNotEmpty &&
              tempCovers != null &&
              tempCovers.isNotEmpty) {
            playlistCoverCache[realId] = List<String>.from(tempCovers);
            playlistCoverCache.remove(tempId);
            cacheDirty = true;
          }
        } else if (!committed.any((p) => (p['id'] ?? '').trim() == tempId)) {
          committed.insert(0, temp);
        }
      }

      // Emby 的歌单列表本身就携带服务端生成的 Primary 封面。
      // 轻量歌单刷新必须同步提交该封面，不能等下一轮全曲库同步。
      final Set<String> committedIds = committed
          .map((playlist) => (playlist['id'] ?? '').trim())
          .where((id) => id.isNotEmpty)
          .toSet();
      final int coverCountBeforePrune = playlistCoverCache.length;
      playlistCoverCache.removeWhere((playlistId, _) {
        if (committedIds.contains(playlistId) ||
            playlistId.startsWith('temp_')) {
          return false;
        }
        // 外接 Spotify / QQ / 网易歌单封面和服务端官方歌单封面共用同一个
        // playlistCoverCache，但外接歌单并不会写入 nasPlaylists。轻量刷新官方
        // 歌单时不能把外接歌单封面当作“无效服务端歌单”删掉。
        if (_knownLinkedPlaylistIds.contains(playlistId) ||
            playlistId.startsWith('linked_') ||
            playlistId.startsWith('spotify_') ||
            playlistId.startsWith('apple_playlist_') ||
            playlistId.startsWith('qq_') ||
            playlistId.startsWith('netease_')) {
          return false;
        }
        return true;
      });
      if (coverCountBeforePrune != playlistCoverCache.length) {
        cacheDirty = true;
      }

      for (final playlist in committed) {
        final String playlistId = (playlist['id'] ?? '').trim();
        final String directCover = (playlist['coverUrl'] ?? '').trim();
        if (playlistId.isEmpty || directCover.isEmpty) continue;

        final List<String> next = _withFreshCoverSid(<String>[directCover]);
        if (!listEquals(playlistCoverCache[playlistId], next)) {
          playlistCoverCache[playlistId] = List<String>.unmodifiable(next);
          cacheDirty = true;
        }
      }

      final bool listChanged = _playlistListChanged(committed);
      if (listChanged) {
        _beginHomeLocalGate(_homePlaylistRowGateKey, label: '更新歌单');
        gateOpened = true;
      }

      if (mounted) {
        setState(() {
          nasPlaylists = committed;
          _notifyPlaylistDataChanged();
        });
        _publishPlaylistSessionSnapshot(reason: reason);
      }

      if (stillCurrent()) {
        await TTBlobStore.writeJson(
          '${_accountScopedCachePrefix(currentAPI)}_cache_nas_playlists',
          committed,
        );
      }
      if (cacheDirty) {
        unawaited(_persistPlaylistCoverCache());
      }

      TTDebugProbe.mark(
        'HOME/PLAYLIST_ONLY_REFRESH_DONE',
        data: <String, dynamic>{
          'reason': reason,
          'playlists': committed.length,
          'listChanged': listChanged,
          'cacheDirty': cacheDirty,
        },
      );
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen.playlistOnlyRefresh.nonFatal',
        fatal: false,
        extra: <String, dynamic>{'reason': reason},
      );
    } finally {
      if (gateOpened) {
        _completeHomeLocalGate(_homePlaylistRowGateKey);
      }
      _playlistRemoteRefreshRunning = false;
      if (_playlistRemoteRefreshPending && mounted) {
        _playlistRemoteRefreshPending = false;
        _onGlobalPlaylistRemoteRefreshTrigger();
      }
    }
  }

  Future<void> _ensureFreshSessionForCoverUrls() async {
    if (!await _ensureApiReadyForNetwork('coverToken.preheat')) return;
    final MusicAPI api = currentAPI;
    final String expectedIdentity = _buildCurrentSessionIdentity();
    try {
      final String result = await api.login().timeout(
        const Duration(seconds: 10),
        onTimeout: () => '登录超时',
      );
      if (!this._isSessionContextCurrent(expectedIdentity)) {
        return;
      }
      if (result != 'success') {
        if (api is EmbyAPI && nasSongs.isNotEmpty) {
          _embyOfflineCacheMode = true;
          _refreshLibraryGateState(
            title: '离线资料库',
            subtitle: 'Emby 暂不可达，保留最后一次完整快照',
            badge: '${nasSongs.length} 首',
            force: true,
          );
        }
        return;
      }

      if (api is EmbyAPI && api.hasVerifiedSession && nasSongs.isNotEmpty) {
        _embyOfflineCacheMode = false;
        _lastLibraryBootError = '';
        // 不等待整库网络分页。先用当前 Token 立即重建现有快照的封面与流地址，
        // 解决“歌曲 ID 没变，所以主页跳过刷新，旧 api_key 永久留在 UI”问题。
        await _applyEmbyLibrarySnapshot(
          api,
          List<Map<String, String>>.from(nasSongs),
          expectedIdentity: expectedIdentity,
          reason: 'emby-session-media-rehydrated',
          showRowGate: false,
        );
      }
    } catch (e) {
      debugPrint('【鉴权隔离】预热 Token 失败: $e');
    }
  }

  List<String> _withFreshCoverSid(List<String> urls) {
    final api = currentAPI;
    return urls
        .map((rawUrl) {
          var url = rawUrl.trim();
          if (url.isEmpty) return url;

          if (api is SynologyAPI && api.sid.isNotEmpty) {
            url = CoverCacheManager.refreshSynologySidInUrl(url, api.sid);
          } else if (api is EmbyAPI && api.accessToken.isNotEmpty) {
            url = CoverCacheManager.refreshEmbyAccessTokenInUrl(
              url,
              api.accessToken,
            );
          } else if (api is NavidromeAPI) {
            url = api.refreshAuthInUrl(url);
          }

          return url;
        })
        .toList(growable: false);
  }

  List<Map<String, String>> _normalizeSongList(dynamic rawSongs) {
    if (rawSongs is! List) return <Map<String, String>>[];
    return rawSongs
        .whereType<Map>()
        .map((raw) {
          final map = <String, String>{};
          raw.forEach((key, value) {
            map[key.toString()] = value?.toString() ?? '';
          });
          return _ttCanonicalizeHomeSongMap(map);
        })
        .where((song) => (song['id'] ?? song['songId'] ?? '').trim().isNotEmpty)
        .toList(growable: false);
  }

  // 🚀 核心秒开优化：替换掉原本的 O(N) 全表遍历，改为 O(1) 索引映射获取，避免卡死主线程
  Map<String, String>? _findCanonicalSongById(String? id) {
    final safeId = (id ?? '').trim();
    if (safeId.isEmpty) return null;
    return _nasSongIndex[safeId];
  }

  Map<String, String> _sanitizeSongForCurrentService(
    Map<String, String> song, {
    bool requireCanonical = false,
  }) {
    final platform = widget.platformAccount;
    if (platform != null)
      return platform.owns(song) ? Map.of(song) : <String, String>{};
    final canonical = _findCanonicalSongById(song['id']);

    if (_isLocalPlaybackMode) {
      if (requireCanonical && canonical == null) {
        return <String, String>{};
      }
      final Map<String, String> local = <String, String>{
        ...song,
        if (canonical != null) ...canonical,
      };
      local.remove('__memoryScope');
      local.remove('memoryScope');
      local.remove('__memoryOwner');
      local['source'] = 'local';
      local['service'] = 'local';
      local['sourceService'] = 'local';
      local['dataProvider'] = 'local';
      local['isLocal'] = 'true';
      local['ttLocalPlayback'] = 'true';
      return local;
    }

    if (requireCanonical && canonical == null) {
      return <String, String>{};
    }

    final merged = <String, String>{
      ...song,
      if (canonical != null) ...canonical,
    };

    merged.remove('__memoryScope');
    merged.remove('memoryScope');
    merged.remove('__memoryOwner');

    final currentService = currentAPI.serviceName.trim();
    if (currentService.isNotEmpty) {
      final embeddedService = (merged['service'] ?? '').trim();
      if (embeddedService.isEmpty ||
          embeddedService.toLowerCase() != currentService.toLowerCase()) {
        if (canonical != null || embeddedService.isEmpty) {
          merged['service'] = currentService;
        }
      }
      merged['sourceService'] = currentService;
    }

    return merged;
  }

  List<Map<String, String>> _sanitizeSongsForCurrentService(
    Iterable<Map<String, String>> songs, {
    bool requireCanonical = false,
  }) {
    final result = <Map<String, String>>[];
    final seenIds = <String>{};

    for (final song in songs) {
      final safe = _sanitizeSongForCurrentService(
        song,
        requireCanonical: requireCanonical,
      );
      final id = (safe['id'] ?? '').trim();
      if (id.isEmpty || seenIds.contains(id)) continue;
      seenIds.add(id);
      result.add(safe);
    }

    return result;
  }

  bool _isGlobalLikedPlaylist(Map<String, String> playlist) {
    return (playlist['id'] ?? '').trim() == _ttGlobalLikedPlaylistId ||
        (playlist['type'] ?? '').trim() == 'tt_global_liked_playlist';
  }

  bool _isLinkedPlaylist(Map<String, String> playlist) {
    if (widget.platformAccount != null) return false;
    final String type = (playlist['type'] ?? '').trim();
    final String source = (playlist['source'] ?? '').trim().toLowerCase();
    return type == 'remote_playlist' ||
        type == 'spotify_playlist' ||
        source == 'spotify' ||
        source == 'apple' ||
        source == 'qq' ||
        source == 'netease' ||
        (playlist['remotePlaylistId'] ?? '').trim().isNotEmpty ||
        (playlist['spotifyPlaylistId'] ?? '').trim().isNotEmpty;
  }

  Map<String, String> _buildGlobalLikedPlaylistNode({int? likedCount}) {
    final serviceName = currentAPI.serviceName.trim();
    return <String, String>{
      'id': _ttGlobalLikedPlaylistId,
      'name': _ttGlobalLikedPlaylistName,
      'title': _ttGlobalLikedPlaylistName,
      'type': 'tt_global_liked_playlist',
      'isVirtual': 'true',
      'isOwner': 'true',
      'isLikedFolder': 'true',
      'owner':
          widget.platformAccount?.profile.name ??
          UserProfileManager.instance.userName.value,
      'songCount': (likedCount ?? this._getCurrentServiceLikedSongs().length)
          .toString(),
      if (serviceName.isNotEmpty) 'service': serviceName,
    };
  }

  List<Map<String, String>> _buildHomePopularPlaylistsWithLiked() =>
      buildHomePlaylistCards(
        linked: widget.platformAccount == null
            ? LinkedPlaylistService.instance.playlistsNotifier.value
            : const [],
        library: nasPlaylists,
        liked: _isLocalPlaybackMode ? null : _buildGlobalLikedPlaylistNode(),
      );

  String _artistAvatarRuntimeKey(String artistName) {
    if (_isLocalPlaybackMode) {
      return 'local|device|${artistName.trim().toLowerCase()}';
    }
    final service = currentAPI.serviceName.trim().toLowerCase();
    final account = currentAPI.account.trim().toLowerCase();
    return '$service|$account|${artistName.trim().toLowerCase()}';
  }

  void _scheduleArtistAvatarPrefetch(List<String> artistNames) {
    // 【修复 1】：移除这里的 if (_isLocalPlaybackMode) return; 拦截
    // 允许本地模式下，主页艺术家栏位也能向 TTArtistAvatarService 发起刮削请求
    final candidates = artistNames
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && e != '未知歌手')
        .take(15)
        .toList(growable: false);

    if (candidates.isEmpty) return;

    final hasPending = candidates.any((artist) {
      final key = _artistAvatarRuntimeKey(artist);
      return !_artistAvatarUrlCache.containsKey(key) &&
          !_artistAvatarLoadingKeys.contains(key);
    });
    if (!hasPending) return;

    _artistAvatarPrefetchDebounce?.cancel();
    _artistAvatarPrefetchDebounce = Timer(
      const Duration(milliseconds: 220),
      () {
        if (!mounted) return;
        if (_homeVerticalScrollActive.value) {
          _artistAvatarPrefetchDebounce = Timer(
            const Duration(milliseconds: 320),
            () => _scheduleArtistAvatarPrefetch(candidates),
          );
          return;
        }
        unawaited(_prefetchArtistAvatars(candidates));
      },
    );
  }

  Future<void> _prefetchArtistAvatars(List<String> artistNames) async {
    final List<String> candidates = artistNames
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty && value != '未知歌手')
        .toSet()
        .toList(growable: false);
    if (candidates.isEmpty || !mounted) return;

    // 第一阶段：批量读取上次启动保存的头像 URL，一次 setState 完成恢复。
    final Map<String, String> remembered =
        await CoverCacheManager.readRememberedArtistAvatarUrls(candidates);
    if (!mounted) return;

    final Map<String, String> restored = <String, String>{};
    remembered.forEach((String artist, String url) {
      final String key = _artistAvatarRuntimeKey(artist);
      if (!_artistAvatarUrlCache.containsKey(key) && url.trim().isNotEmpty) {
        restored[key] = url.trim();
      }
    });
    if (restored.isNotEmpty) {
      _artistAvatarUrlCache.addAll(restored);
      _notifyHomeArtistArtworkChanged();
    }

    final List<String> missing = candidates
        .where((String artist) {
          final String key = _artistAvatarRuntimeKey(artist);
          return !_artistAvatarUrlCache.containsKey(key) &&
              !_artistAvatarLoadingKeys.contains(key);
        })
        .toList(growable: false);
    if (missing.isEmpty) return;

    // 第二阶段：最多三路并发解析缺失头像，避免串行 15 次请求拖很久。
    const int maxConcurrent = 3;
    for (int offset = 0; offset < missing.length; offset += maxConcurrent) {
      if (!mounted) return;
      if (_homeVerticalScrollActive.value) {
        _scheduleArtistAvatarPrefetch(candidates);
        return;
      }
      final List<String> batch = missing
          .skip(offset)
          .take(maxConcurrent)
          .toList(growable: false);
      for (final String artist in batch) {
        _artistAvatarLoadingKeys.add(_artistAvatarRuntimeKey(artist));
      }

      final List<MapEntry<String, dynamic>> results = await Future.wait(
        batch.map((String artistName) async {
          try {
            final result = await _artistAvatarService.resolveArtistAvatar(
              artistName: artistName,
              preferCache: true,
            );
            return MapEntry<String, dynamic>(artistName, result);
          } catch (e) {
            debugPrint('【主页艺人头像】解析失败 artist=$artistName error=$e');
            return MapEntry<String, dynamic>(artistName, null);
          }
        }),
      );

      final Map<String, String> committed = <String, String>{};
      for (final MapEntry<String, dynamic> entry in results) {
        final String runtimeKey = _artistAvatarRuntimeKey(entry.key);
        _artistAvatarLoadingKeys.remove(runtimeKey);
        final dynamic result = entry.value;
        if (result != null && result.hasImage == true) {
          final String imageUrl = result.imageUrl.toString().trim();
          if (imageUrl.isNotEmpty) {
            committed[runtimeKey] = imageUrl;
            _artistAvatarSourceCache[runtimeKey] = result.sourceLabel
                .toString();
            unawaited(
              CoverCacheManager.rememberArtistAvatar(
                artistName: entry.key,
                imageUrl: imageUrl,
                sourceLabel: result.sourceLabel.toString(),
              ),
            );
          }
        }
      }

      if (mounted && committed.isNotEmpty) {
        _artistAvatarUrlCache.addAll(committed);
        _notifyHomeArtistArtworkChanged();
      }
    }
  }

  String _resolveHomeRemoteArtistAvatarUrl(String artistName) {
    final String runtimeKey = _artistAvatarRuntimeKey(artistName);
    final String remoteUrl = _artistAvatarUrlCache[runtimeKey]?.trim() ?? '';
    if (remoteUrl.isNotEmpty) return remoteUrl;

    final String remembered =
        CoverCacheManager.peekRememberedArtistAvatarUrl(artistName)?.trim() ??
        '';
    if (remembered.isNotEmpty) {
      _artistAvatarUrlCache[runtimeKey] = remembered;
    }
    return remembered;
  }

  List<Map<String, String>> _buildArtistSongsRouteSnapshot(String artistName) {
    // 与播放器入口共用索引快路径。索引冷时由 ArtistScreen 异步补齐，
    // 避免点击处理器同步扫描整个曲库，阻塞首个路由动画帧。
    return TTArtistRouteBootstrap.buildInitialArtistSongs(
      librarySongs: nasSongs,
      artistName: artistName,
    );
  }

  void _prewarmArtistRouteAssets(
    BuildContext context,
    String artistName,
    List<Map<String, String>> artistSongs,
  ) {
    // 【修复 2】：移除这里的 if (_isLocalPlaybackMode) return; 拦截
    // 让本地音乐在点击进入歌手页前，也能预热头像和封面
    final coverUrl = artistSongs.isNotEmpty
        ? (artistSongs.first['coverPath'] ??
                  artistSongs.first['coverUrl'] ??
                  '')
              .trim()
        : '';

    // 按来源本身预热；本地模式中的远程头像/封面不能交给 TTFileImage。
    if (_isRemoteArtworkSource(coverUrl)) {
      unawaited(
        precacheImage(
              CachedNetworkImageProvider(
                coverUrl,
                cacheManager: CoverCacheManager.instance,
              ),
              context,
            )
            .timeout(const Duration(milliseconds: 900), onTimeout: () {})
            .catchError((_) {}),
      );
    } else if (coverUrl.isNotEmpty) {
      unawaited(
        precacheImage(FileImage(File(_localVisualFilePath(coverUrl))), context)
            .timeout(const Duration(milliseconds: 900), onTimeout: () {})
            .catchError((_) {}),
      );
    }

    final avatarKey = _artistAvatarRuntimeKey(artistName);
    if (!_artistAvatarUrlCache.containsKey(avatarKey) &&
        !_artistAvatarLoadingKeys.contains(avatarKey)) {
      unawaited(_prefetchArtistAvatars(<String>[artistName]));
    }
  }

  void _openArtistFromHome(BuildContext context, String artistName, {Map<String, String>? seedSong}) {
    if (!_ensureHomeInteractive()) return;
    final safeArtist = artistName.trim().isEmpty ? '未知歌手' : artistName.trim();
    final artistSongs = _buildArtistSongsRouteSnapshot(safeArtist);
    HapticFeedback.selectionClick();

    // 【修复 1】：移除 if (_isLocalPlaybackMode) 的拦截降级
    // 统一预热资源并进入 ArtistScreen。即使在本地模式，也提供完整的艺术家沉浸式体验。
    _prewarmArtistRouteAssets(context, safeArtist, artistSongs);
    unawaited(
      TTArtistNavigation.open(
        context,
        artistName: safeArtist,
        allSongs: nasSongs,
        seedSong: seedSong,
        initialArtistSongs: artistSongs,
        // 直接把主页当前专辑目录交给 ArtistScreen。艺术家"音乐发行"只做
        // 艺人投影，不再维护第二套专辑分组规则。
        initialMergedAlbums: nasAlbums,
        albumServiceFallback: _isLocalPlaybackMode
            ? 'local'
            : currentAPI.serviceName,
        onNestedPush: (page, routeName, {preferOpaque = false}) =>
            _nestedPush(context, page, routeName: routeName),
      ),
    );
  }

  Future<TTMusicMemoryScope> _resolveHomePlaybackMemoryScope() {
    if (!_startupAuthenticationResolved || !_isApiReadyForNetwork) {
      return Future<TTMusicMemoryScope>.error(
        StateError('在线身份尚未完成鉴权，禁止提前解析播放作用域'),
      );
    }

    final TTMusicMemoryScope? cached = _homePlaybackMemoryScope;
    if (cached != null) return Future<TTMusicMemoryScope>.value(cached);

    final Future<TTMusicMemoryScope>? inFlight = _homePlaybackMemoryScopeFuture;
    if (inFlight != null) return inFlight;

    final Future<TTMusicMemoryScope> next = TTMusicMemoryScope.resolve()
        .then((TTMusicMemoryScope scope) {
          _homePlaybackMemoryScope = scope;
          return scope;
        })
        .whenComplete(() {
          _homePlaybackMemoryScopeFuture = null;
        });
    _homePlaybackMemoryScopeFuture = next;
    return next;
  }

  Future<void> _primeHomePlaybackMemoryScope() async {
    try {
      final TTMusicMemoryScope scope = await _resolveHomePlaybackMemoryScope();
      _repairActivePlaybackScopeAfterWarmup(scope);
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen.primePlaybackMemoryScope/nonFatal',
        fatal: false,
      );
    }
  }

  void _repairActivePlaybackScopeAfterWarmup(TTMusicMemoryScope scope) {
    final TTPlayer engine = TTPlayer.instance;
    final int index = engine.currentIndex.value;
    if (index < 0 || index >= engine.playlist.length) return;

    final Map<String, String> active = engine.playlist[index];
    if (scope.matchesSong(active)) return;

    final String currentService = currentAPI.serviceName.trim();
    final String songService =
        (active['service'] ?? active['sourceService'] ?? '').trim();
    if (songService.isNotEmpty &&
        currentService.isNotEmpty &&
        !songService.toLowerCase().contains(currentService.toLowerCase()) &&
        !currentService.toLowerCase().contains(songService.toLowerCase())) {
      return;
    }

    try {
      final Map<String, String> tagged = Map<String, String>.from(
        scope.tagSong(<String, String>{
          ...active,
          if ((active['service'] ?? '').trim().isEmpty)
            'service': currentService,
          'sourceService': currentService,
        }),
      );
      tagged.remove('ttScopePending');
      engine.playlist[index] = tagged;

      final Map<String, String>? signal = engine.currentSongSignal.value;
      if (signal != null && engine.songsSharePlaybackIdentity(signal, tagged)) {
        engine.currentSongSignal.value = <String, String>{...signal, ...tagged};
      }

      TTDebugProbe.mark(
        'HOME_ACTIVE_PLAYBACK_SCOPE_REPAIRED',
        data: <String, Object?>{
          'index': index,
          'songId': tagged['id'] ?? '',
          'title': tagged['title'] ?? '',
          'scopeKey': scope.scopeKey,
        },
      );
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen.repairActivePlaybackScope/nonFatal',
        fatal: false,
      );
    }
  }

  // 🚀 商业级修复：主页播放作用域构建（解决冷启动不弹出播放器）
  Future<List<Map<String, String>>> _buildScopedPlaybackPlaylist(
    List<Map<String, String>> playlist, {
    String? targetId,
    int preferredIndex = -1,
  }) async {
    if (playlist.isEmpty) return <Map<String, String>>[];

    final platform = widget.platformAccount;
    if (platform?.platform == TTMusicPlatform.netease &&
        playlist.any((row) => row.containsKey('ttPlatformScope'))) {
      if (!identical(platform, TTPlatformSession.current)) return [];
      return playlist.where(platform!.owns).toList(growable: false);
    }

    if (_isLocalPlaybackMode) {
      return _sanitizeSongsForCurrentService(playlist, requireCanonical: false);
    }

    final String currentService = currentAPI.serviceName.trim();
    final String safeTargetId = (targetId ?? '').trim();

    // 手机端首次播放最容易卡死的点：把“全部歌曲 / 大型首页队列”在 UI 线程里整表
    // canonical merge + scope tag。这里对大队列使用轻量挂载，只修补当前歌曲和临近几首，
    // 其余歌曲交给 TTPlayer 的分帧 warmup，保证首播点击这一帧一定先活下来。
    if (playlist.length > 800) {
      final TTMusicMemoryScope? scope = _homePlaybackMemoryScope;
      if (scope == null) unawaited(_primeHomePlaybackMemoryScope());

      String queueSample(Map<String, String> item) {
        final String id = (item['id'] ?? '').trim();
        if (id.isNotEmpty) return id;
        final String path =
            (item['path'] ?? item['streamUrl'] ?? item['localPath'] ?? '')
                .trim();
        if (path.isNotEmpty) return path;
        return '${item['title'] ?? ''}|${item['artist'] ?? ''}';
      }

      final int lastIndex = playlist.length - 1;
      final String edgeSignature = <String>[
        playlist.length.toString(),
        queueSample(playlist.first),
        queueSample(playlist[playlist.length ~/ 2]),
        queueSample(playlist[lastIndex]),
      ].join('::');
      final bool cacheHit =
          (identical(_homePlaybackQueueSourceIdentity, playlist) ||
              (_homePlaybackQueueEdgeSignature == edgeSignature &&
                  listEquals(_homePlaybackQueueCache, playlist))) &&
          _homePlaybackQueueSourceLength == playlist.length &&
          _homePlaybackQueueService == currentService &&
          _homePlaybackQueueCache.length == playlist.length;

      final List<Map<String, String>> mounted;
      if (cacheHit) {
        mounted = _homePlaybackQueueCache;
      } else {
        mounted = List<Map<String, String>>.of(playlist, growable: true);
        _homePlaybackQueueSourceIdentity = playlist;
        _homePlaybackQueueSourceLength = playlist.length;
        _homePlaybackQueueService = currentService;
        _homePlaybackQueueEdgeSignature = edgeSignature;
        _homePlaybackQueueCache = mounted;
      }

      bool targetMatches(int candidate) {
        if (candidate < 0 || candidate >= mounted.length) return false;
        if (safeTargetId.isEmpty) return true;
        return (mounted[candidate]['id'] ?? '').trim() == safeTargetId;
      }

      int targetIndex = preferredIndex;
      if (!targetMatches(targetIndex)) {
        // 先使用播放器已建立的全局 O(1) 索引。只有旧页面没有传索引且播放器
        // 尚未建立全局索引时，才允许一次性兜底扫描；结果随后由缓存复用。
        targetIndex = TTPlayer.instance.resolveGlobalSongIndex(<String, String>{
          ...playlist.first,
          if (safeTargetId.isNotEmpty) 'id': safeTargetId,
        });
      }
      if (!targetMatches(targetIndex)) {
        targetIndex = safeTargetId.isEmpty
            ? 0
            : mounted.indexWhere(
                (item) => (item['id'] ?? '').trim() == safeTargetId,
              );
      }
      if (targetIndex < 0) targetIndex = 0;

      void patchIndex(int index) {
        if (index < 0 || index >= mounted.length) return;
        final safe = _sanitizeSongForCurrentService(
          playlist[index],
          requireCanonical: false,
        );
        if ((safe['service'] ?? '').trim().isEmpty &&
            currentService.isNotEmpty) {
          safe['service'] = currentService;
        }
        safe['sourceService'] = currentService;
        if (scope == null) {
          safe['ttScopePending'] = 'true';
          mounted[index] = safe;
        } else {
          final Map<String, String> tagged = Map<String, String>.from(
            scope.tagSong(safe),
          );
          tagged.remove('ttScopePending');
          mounted[index] = tagged;
        }
      }

      // 只更新目标及少量预读窗口，不再每次点击重建完整作用域列表。
      for (int i = targetIndex - 2; i <= targetIndex + 4; i++) {
        patchIndex(i);
      }

      TTDebugProbe.markCritical(
        cacheHit ? 'HOME_PLAYLIST_CACHE_REUSED' : 'HOME_PLAYLIST_FAST_MOUNT',
        data: <String, Object?>{
          'playlist': playlist.length,
          'preferredIndex': targetIndex,
          'targetId': safeTargetId,
          'service': currentService,
          'cacheHit': cacheHit,
        },
      );
      return mounted;
    }

    final TTMusicMemoryScope scope = await _resolveHomePlaybackMemoryScope();

    // 1. 常规尝试：使用 requireCanonical=true 匹配本地数据库的完整信息
    List<Map<String, String>> cleanPlaylist = _sanitizeSongsForCurrentService(
      playlist,
      requireCanonical: true,
    );

    // 2. 🚨 降级容错（冷启动生命线）：
    // 如果过滤后列表为空，说明底层 _nasSongIndex 还在后台构建中。
    // 此时绝对不能返回空列表，必须切换到 requireCanonical=false，
    // 强制使用当前网络/UI层传进来的临时歌曲数据支撑播放！
    if (cleanPlaylist.isEmpty) {
      debugPrint('【TTMusic/引擎降级】本地索引未命中，启用临时播放队列穿透');
      cleanPlaylist = _sanitizeSongsForCurrentService(
        playlist,
        requireCanonical: false,
      );

      // 必须为其打上当前服务标签，否则会被作用域隔离器 (MemoryScope) 拦截
      for (var song in cleanPlaylist) {
        if ((song['service'] ?? '').trim().isEmpty &&
            currentService.isNotEmpty) {
          song['service'] = currentService;
        }
        song['sourceService'] = currentService;
      }
    }

    return cleanPlaylist.map(scope.tagSong).toList(growable: false);
  }

  void _unlockHomePlayCommand(int ticket, {Duration delay = Duration.zero}) {
    void unlock() {
      if (!mounted) return;
      if (ticket == _homePlayTicket) _homePlayCommandBusy = false;
    }

    if (delay <= Duration.zero) {
      unlock();
    } else {
      Future<void>.delayed(delay, unlock);
    }
  }

  // 配合上述方法的播放入口优化：防抖与安全寻址
  Future<void> _playHomeSongFromScopedPlaylist(
    Map<String, String> song,
    List<Map<String, String>> playlist, {
    int preferredIndex = -1,
    String? collectionId,
  }) async {
    if (!_ensureHomeInteractive()) return;

    final String targetId = (song['id'] ?? '').trim();
    final String playIdentity =
        '${_isLocalPlaybackMode ? 'local' : currentAPI.serviceName}|$collectionId|$targetId|${song['title'] ?? ''}';
    final DateTime now = DateTime.now();
    final bool duplicateHotTap =
        _homePlayCommandBusy &&
        playIdentity == _lastHomePlayIdentity &&
        now.difference(_lastHomePlayRequestAt).inMilliseconds < 650;

    if (duplicateHotTap) {
      TTDebugProbe.markCritical(
        'HOME_PLAY_DUPLICATE_TAP_DROPPED',
        data: {'identity': playIdentity, 'busy': _homePlayCommandBusy},
      );
      return;
    }

    final int ticket = ++_homePlayTicket;
    _homePlayCommandBusy = true;
    _lastHomePlayIdentity = playIdentity;
    _lastHomePlayRequestAt = now;

    TTDebugProbe.markCritical(
      'HOME_PLAY_REQUEST',
      data: {
        'ticket': ticket,
        'songId': targetId,
        'title': song['title'] ?? '',
        'service': song['service'] ?? '',
        'incomingPlaylist': playlist.length,
        'state': _debugSnapshot(),
      },
    );

    try {
      // 让本次 tap 的 ripple / hover / mobile layout 首帧先提交，再做队列准备。
      await Future<void>.delayed(Duration.zero);
      if (!this._isHomePlayContextCurrent(ticket)) {
        _unlockHomePlayCommand(ticket);
        return;
      }

      final scopedPlaylist =
          await TTDebugProbe.traceAsync<List<Map<String, String>>>(
            'HomeScreen.buildScopedPlaybackPlaylist',
            () => _buildScopedPlaybackPlaylist(
              playlist.isNotEmpty ? playlist : <Map<String, String>>[song],
              targetId: targetId,
              preferredIndex: preferredIndex,
            ),
            slowThreshold: const Duration(milliseconds: 450),
            data: {
              'ticket': ticket,
              'songId': targetId,
              'incomingPlaylist': playlist.length,
            },
          );

      if (!this._isHomePlayContextCurrent(ticket)) {
        _unlockHomePlayCommand(ticket);
        return;
      }

      if (scopedPlaylist.isEmpty) {
        _showHomeLibraryToast('歌曲数据未就绪，请稍后再试');
        _unlockHomePlayCommand(ticket);
        return;
      }

      bool selectedMatches(int candidate) {
        if (candidate < 0 || candidate >= scopedPlaylist.length) return false;
        if (targetId.isEmpty) return true;
        return (scopedPlaylist[candidate]['id'] ?? '').trim() == targetId;
      }

      int safeIndex = preferredIndex;
      if (!selectedMatches(safeIndex)) {
        safeIndex = TTPlayer.instance.resolveGlobalSongIndex(song);
      }
      if (!selectedMatches(safeIndex)) {
        safeIndex = scopedPlaylist.indexWhere(
          (item) => (item['id'] ?? '').trim() == targetId,
        );
      }

      // 只有缺少任何稳定身份的冷启动临时对象才回退第 0 首。
      if (safeIndex < 0 &&
          widget.platformAccount != null &&
          targetId.isNotEmpty) {
        _showHomeLibraryToast('当前账号无法播放这首歌');
        _unlockHomePlayCommand(ticket);
        return;
      }
      if (safeIndex < 0) safeIndex = 0;

      // MV 作用域属于视觉增强，不能位于音频首播关键路径。旧实现虽然声明
      // “失败不拦截”，但仍然 await 最多 650ms；现在由播放提交后异步预热。
      if (!this._isHomePlayContextCurrent(ticket)) {
        _unlockHomePlayCommand(ticket);
        return;
      }

      TTDebugProbe.markCritical(
        'HOME_CALL_TTPLAYER_PLAY_SCHEDULED',
        data: {
          'ticket': ticket,
          'safeIndex': safeIndex,
          'scopedPlaylist': scopedPlaylist.length,
          'targetId': targetId,
          'firstId': scopedPlaylist.isNotEmpty
              ? scopedPlaylist.first['id']
              : '',
        },
      );

      if (!this._isHomePlayContextCurrent(ticket)) {
        _unlockHomePlayCommand(ticket);
        return;
      }
      TTDebugProbe.markCritical(
        'HOME_CALL_TTPLAYER_PLAY',
        data: <String, Object?>{
          'ticket': ticket,
          'safeIndex': safeIndex,
          'scopedPlaylist': scopedPlaylist.length,
          'targetId': targetId,
        },
      );

      // 播放器内部会先提交当前歌曲和进度骨架帧，再继续网络/解码事务；主页
      // 不再额外等待下一帧，避免形成“主页一帧 + 播放器一帧”的串行门禁。
      unawaited(
        TTPlayer.instance.play(
          safeIndex,
          newPlaylist: scopedPlaylist,
          collectionId: collectionId,
        ),
      );

      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 280), () async {
          if (!mounted || ticket != _homePlayTicket) return;
          await TTDebugProbe.traceAsync<void>(
            'HomeScreen.ensureCurrentMvScopeAfterPlay',
            () => GlobalMvManager.instance.ensureCurrentScope().timeout(
              const Duration(milliseconds: 650),
              onTimeout: () {},
            ),
            slowThreshold: const Duration(milliseconds: 500),
            data: <String, Object?>{
              'ticket': ticket,
              'safeIndex': safeIndex,
              'scopedPlaylist': scopedPlaylist.length,
            },
          );
        }).catchError((Object e, StackTrace st) {
          TTDebugProbe.recordError(
            e,
            st,
            source: 'HomeScreen.ensureCurrentMvScopeAfterPlay/nonFatal',
            fatal: false,
            extra: <String, Object?>{'ticket': ticket, 'safeIndex': safeIndex},
          );
        }),
      );

      _unlockHomePlayCommand(ticket, delay: const Duration(milliseconds: 120));
    } catch (e, st) {
      TTDebugProbe.recordError(
        e,
        st,
        source: 'HomeScreen.playHomeSong/FAILED',
        extra: {
          'ticket': ticket,
          'songId': targetId,
          'playlist': playlist.length,
        },
      );
      _showHomeLibraryToast('播放失败，请查看后台日志');
      _unlockHomePlayCommand(ticket);
    }
  }

  Future<void> _toggleOrPlayHomeSong(
    Map<String, String> song,
    List<Map<String, String>> playlist, {
    int preferredIndex = -1,
  }) async {
    if (!_ensureHomeInteractive()) return;

    final targetId = (song['id'] ?? '').trim();
    final String playIdentity =
        '${_isLocalPlaybackMode ? 'local' : currentAPI.serviceName}|$targetId|${song['title'] ?? ''}';
    if (_homePlayCommandBusy &&
        playIdentity == _lastHomePlayIdentity &&
        DateTime.now().difference(_lastHomePlayRequestAt).inMilliseconds <
            650) {
      TTDebugProbe.markCritical(
        'HOME_TOGGLE_DUPLICATE_TAP_DROPPED',
        data: {'identity': playIdentity},
      );
      return;
    }

    final currentSong = TTPlayer.instance.currentSongSignal.value;
    final String currentService =
        (currentSong?['service'] ?? currentSong?['sourceService'] ?? '')
            .trim()
            .toLowerCase();
    final String activeService = _isLocalPlaybackMode
        ? 'local'
        : currentAPI.serviceName.trim().toLowerCase();

    final bool isCurrentTarget =
        currentSong != null &&
        (currentSong['id'] ?? '').trim() == targetId &&
        (currentService.isEmpty ||
            activeService.isEmpty ||
            currentService == activeService);

    if (isCurrentTarget) {
      if (TTPlayer.instance.isPlaying.value) {
        TTPlayer.instance.pause();
      } else {
        TTPlayer.instance.resume();
      }
      return;
    }

    await _playHomeSongFromScopedPlaylist(
      song,
      playlist,
      preferredIndex: preferredIndex,
    );
  }

  String _homeAlbumReleaseTypeLabel(Map<String, dynamic> album) {
    if (widget.platformAccount != null) {
      final kind = '${album['releaseType'] ?? album['album_type'] ?? ''}'
          .toLowerCase();
      if (kind == 'single' || kind == '单曲') return '单曲';
      if (kind == 'ep') return 'EP';
    }
    switch (TTAudioStationAlbumMerge.albumReleaseKindOf(album)) {
      case 'single':
        return '单曲';
      case 'ep':
        return 'EP';
      default:
        return '专辑';
    }
  }

  void _openAlbumFromHome(BuildContext context, Map<String, dynamic> album) {
    if (!_ensureHomeInteractive()) return;
    if (widget.platformAccount != null) {
      _openResolvedAlbumFromHome(context, album);
      return;
    }
    if (!_isLocalPlaybackMode && currentAPI is SynologyAPI) {
      // Audio Station remains authoritative for cold/missing albums, but most
      // home cards already carry complete local songs. Reveal the detail route
      // immediately and reconcile the server copy in the background; waiting
      // for another full album read made popular/recent cards feel stuck.
      final List<Map<String, String>> cachedSongs = _homeAlbumSongs(album);
      if (cachedSongs.isNotEmpty && album['recentRemotePending'] != true) {
        _openResolvedAlbumFromHome(context, album);
        unawaited(
          _openSynologyAlbumFromServer(
            context,
            album,
            openWhenReady: false,
            showFeedback: false,
          ).catchError((Object _) {}),
        );
        return;
      }
      unawaited(_openSynologyAlbumFromServer(context, album));
      return;
    }
    if (album['recentRemotePending'] == true) {
      unawaited(_openPendingRecentAlbum(context, album));
      return;
    }

    _openResolvedAlbumFromHome(context, album);
  }

  void _openResolvedAlbumFromHome(
    BuildContext context,
    Map<String, dynamic> album,
  ) {
    final albumSongs = _homeAlbumSongs(album);
    final platform = widget.platformAccount;
    final String displayArtist = _homeAlbumDisplayArtist(album);
    final String releaseTypeLabel = _homeAlbumReleaseTypeLabel(album);
    GlobalHistoryManager.instance.addRecentCollection(
      <String, dynamic>{
        'id': album['albumName'],
        'name': album['albumName'],
        'coverUrl': album['coverUrl'],
        'artist': displayArtist,
        'songs': albumSongs,
        if (_isLocalPlaybackMode) 'source': 'local',
        if (_isLocalPlaybackMode) 'service': 'local',
        if (!_isLocalPlaybackMode) 'service': currentAPI.serviceName,
        if (!_isLocalPlaybackMode) 'sourceService': currentAPI.serviceName,
      },
      'album',
      localPlaybackMode: _isLocalPlaybackMode,
      expectedOnlineSessionToken: _isLocalPlaybackMode
          ? null
          : GlobalHistoryManager.instance.activeOnlineSessionToken,
    );

    _nestedPush(
      context,
      AllSongsScreen(
        songs: platform == null ? albumSongs : const [],
        loadSongs: platform == null
            ? null
            : () => _loadHomePlatformAlbum(platform, album),
        playbackCollectionId: _homeAlbumCollectionId(album),
        title: album['albumName'],
        globalSongs: nasSongs,
        isAlbumView: true,
        shareCollection:
            _isLocalPlaybackMode || '${album['albumId'] ?? ''}'.trim().isEmpty
            ? null
            : {
                'id': '${album['albumId']}',
                'type': 'album',
                'service': currentAPI.serviceName,
                'name': '${album['albumName'] ?? ''}',
                'coverUrl': '${album['coverUrl'] ?? ''}',
                if (platform != null) 'ttPlatformScope': platform.libraryScope,
                if (platform == null)
                  'ttAccountScope': MusicAccountScope.fromApi(
                    currentAPI,
                  ).stableHash,
              },
        collectionAction: platform?.serviceName == 'netease'
            ? TTNetworkPlaylistSaveButton(
                playlist: {
                  'id':
                      '${album['albumId'] ?? _homeAlbumSongs(album).firstOrNull?['albumId'] ?? ''}',
                  'type': 'album',
                  'service': platform!.serviceName,
                  'source': platform.serviceName,
                  'ttPlatformScope': platform.libraryScope,
                },
              )
            : null,
        collectionTypeLabel: releaseTypeLabel,
        allowBatchEdit: !_isLocalPlaybackMode && widget.platformAccount == null,
        allowMissingCleanup:
            !_isLocalPlaybackMode && widget.platformAccount == null,
        allowReorder: !_isLocalPlaybackMode && widget.platformAccount == null,
      ),
      routeName: 'AllSongsScreen_Album_${album['albumName']}',
    );
  }

  Future<List<Map<String, String>>> _loadHomePlatformAlbum(
    TTPlatformSession platform,
    Map<String, dynamic> album,
  ) => platform.albumSongs({
    ...?_homeAlbumSongs(album).firstOrNull,
    'albumId':
        '${album['albumId'] ?? _homeAlbumSongs(album).firstOrNull?['albumId'] ?? ''}',
    'album': '${album['albumName'] ?? ''}',
    'ttPlatformScope': platform.libraryScope,
    'service': platform.serviceName,
    'artist': _homeAlbumDisplayArtist(album),
    'coverUrl': '${album['coverUrl'] ?? ''}',
  });

  Future<void> _openSynologyAlbumFromServer(
    BuildContext context,
    Map<String, dynamic> album, {
    bool playAfterLoad = false,
    bool openWhenReady = true,
    bool showFeedback = true,
  }) async {
    final key = _recentAlbumTargetedKey(album);
    final ticket = _synologyAlbumActions.begin(key);
    if (ticket == null) {
      if (playAfterLoad) throw StateError('正在读取专辑，请稍后重试');
      return;
    }
    final api = currentAPI;
    if (api is! SynologyAPI) {
      _synologyAlbumActions.finish(key, ticket);
      return;
    }
    final identity = _buildCurrentSessionIdentity();
    final workEpoch = _backgroundWorkEpoch;
    bool current() =>
        mounted &&
        context.mounted &&
        currentAPI == api &&
        _appInForeground &&
        workEpoch == _backgroundWorkEpoch &&
        _synologyAlbumActions.isCurrent(key, ticket) &&
        _isSessionContextCurrent(identity);
    // 播放专辑由卡片按钮的启动态反馈，不再额外弹“正在读取”。
    if (showFeedback && !playAfterLoad) {
      _showHomeLibraryToast('正在读取专辑歌曲');
    }
    try {
      final songs = await api.fetchAlbumSongs(
        albumName: (album['albumName'] ?? album['name'] ?? '').toString(),
        albumArtist: (album['albumArtist'] ?? album['album_artist'] ?? '')
            .toString(),
        maxSongs: 10000,
        requireComplete: true,
        shouldContinue: current,
      );
      if (!current()) return;
      if (songs == null) throw StateError('album_unavailable');
      if (songs.isEmpty) {
        _recentAlbumTargetedSongs.remove(key);
        _recentAlbumTargetedRetry.fail(key);
        _setRecentAlbumAvailability(album, available: false);
        _synologyFullReconcilePending = true;
        unawaited(_silentSyncNAS(showSectionGates: false));
        _showHomeLibraryToast('服务端暂无此专辑，正在更新资料库');
        if (playAfterLoad) throw StateError('album_missing');
        return;
      }

      final local = _homeAlbumSongs(album);
      String signature(Map<String, String> song) => jsonEncode([
        song['id'],
        song['path'],
        song['title'],
        song['album'],
        song['albumArtist'],
      ]);
      final oldSignatures = local.map(signature).toSet();
      final changed =
          local.length != songs.length ||
          !songs.every((song) => oldSignatures.contains(signature(song)));
      if (changed) _synologyFullReconcilePending = true;
      _recentAlbumTargetedSongs[key] = songs;
      _recentAlbumTargetedRetry.succeed(key);
      _setRecentAlbumAvailability(album, available: true);
      _publishRecentAlbumSongs(key, songs);
      final cover = _firstSongCoverUrl(songs);
      final resolved = <String, dynamic>{
        ...album,
        'songs': songs,
        'recentRemotePending': false,
        'recentRemoteUnavailable': false,
        if (cover.isNotEmpty) 'coverUrl': cover,
        if (cover.isNotEmpty) 'albumCoverUrl': cover,
      };
      // The selected album is usable immediately. Background reconciliation
      // repairs the persistent library without blocking this user action.
      if (playAfterLoad) {
        await TTPlayer.instance.play(
          0,
          newPlaylist: songs,
          collectionId: _homeAlbumCollectionId(resolved),
        );
      } else if (openWhenReady) {
        if (!context.mounted) return;
        _openResolvedAlbumFromHome(context, resolved);
      }
      if (changed && current()) {
        unawaited(_silentSyncNAS(showSectionGates: false));
      }
    } catch (_) {
      if (current()) _showHomeLibraryToast('专辑暂不可用，请重试');
      if (playAfterLoad) rethrow;
    } finally {
      _synologyAlbumActions.finish(key, ticket);
    }
  }

  Future<void> _openPendingRecentAlbum(
    BuildContext context,
    Map<String, dynamic> album, {
    bool playAfterLoad = false,
  }) async {
    final platform = widget.platformAccount;
    if (platform != null) {
      final songs = await _loadHomePlatformAlbum(platform, album);
      if (!mounted ||
          !context.mounted ||
          !identical(platform, TTPlatformSession.current))
        return;
      if (songs.isEmpty) throw const TTPlatformFailure('平台专辑暂无可播放歌曲');
      if (playAfterLoad) {
        await _playHomeSongFromScopedPlaylist(
          songs.first,
          songs,
          collectionId: _homeAlbumCollectionId(album),
        );
      } else {
        _openResolvedAlbumFromHome(context, {...album, 'songs': songs});
      }
      return;
    }
    if (currentAPI is SynologyAPI && !_isLocalPlaybackMode) {
      return _openSynologyAlbumFromServer(
        context,
        album,
        playAfterLoad: playAfterLoad,
      );
    }
    if (_openingRemoteRecentAlbum) {
      if (playAfterLoad) throw StateError('专辑正在同步，请稍后重试');
      return;
    }
    _openingRemoteRecentAlbum = true;
    final expectedIdentity = _buildCurrentSessionIdentity();
    if (!playAfterLoad) _showHomeLibraryToast('正在同步专辑歌曲');
    try {
      if (currentAPI is EmbyAPI) {
        final api = currentAPI as EmbyAPI;
        final songs = await api.getSongListFresh(
          forceRefresh: true,
          shouldContinue: () => _isEmbySessionContextCurrent(expectedIdentity),
        );
        if (songs != null && _isEmbySessionContextCurrent(expectedIdentity)) {
          await _applyEmbyLibrarySnapshot(
            api,
            songs,
            expectedIdentity: expectedIdentity,
            reason: 'emby-pending-album',
            showRowGate: false,
          );
        }
      } else {
        await _silentSyncNAS(showSectionGates: false);
      }
      if (!mounted ||
          !context.mounted ||
          !this._isSessionContextCurrent(expectedIdentity)) {
        return;
      }
      final requestedIdentity = TTAudioStationAlbumMerge.albumCardIdentity(
        album,
        serviceFallback: currentAPI.serviceName,
      );
      for (final resolved in _getRecentlyAddedAlbums()) {
        if (resolved['recentRemotePending'] != true &&
            (currentAPI is EmbyAPI || currentAPI is NavidromeAPI
                ? resolved['id'] == album['id']
                : TTAudioStationAlbumMerge.albumCardIdentity(
                        resolved,
                        serviceFallback: currentAPI.serviceName,
                      ) ==
                      requestedIdentity)) {
          if (playAfterLoad) {
            final songs = _homeAlbumSongs(resolved);
            if (songs.isEmpty) throw StateError('暂无可播放歌曲');
            await TTPlayer.instance.play(
              0,
              newPlaylist: songs,
              collectionId: _homeAlbumCollectionId(resolved),
            );
          } else {
            _openAlbumFromHome(context, resolved);
          }
          return;
        }
      }
      _showHomeLibraryToast('专辑歌曲尚未同步，请稍后重试');
      if (playAfterLoad) throw StateError('专辑歌曲尚未同步');
    } catch (_) {
      if (mounted) _showHomeLibraryToast('专辑歌曲同步失败，请稍后重试');
      if (playAfterLoad) rethrow;
    } finally {
      _openingRemoteRecentAlbum = false;
    }
  }

  Future<void> _applyEmbyLibrarySnapshot(
    EmbyAPI api,
    List<Map<String, String>> sourceSongs, {
    required String expectedIdentity,
    required String reason,
    bool showRowGate = false,
  }) async {
    if (!this._isEmbySessionContextCurrent(expectedIdentity)) {
      return;
    }

    final Stopwatch watch = Stopwatch()..start();
    final int mediaRevision = api.currentMediaSessionRevision;
    final LegacyData data =
        await compute(_processDataInIsolate, <String, dynamic>{
          'songs': sourceSongs,
          'sid': '',
          'embyToken': api.accessToken,
          'embyBaseUrl': api.mediaBaseUrl,
          'embyMediaRevision': mediaRevision,
        });

    if (!this._isEmbySessionContextCurrent(expectedIdentity)) {
      return;
    }

    // 冷启动磁盘快照直接提交；网络新快照则等安全帧，并在用户拖动时退避。
    if (reason != 'emby-cold-cache') {
      await _yieldForEmbyRefresh(
        EmbyLibraryRefreshYieldReason.beforeSnapshotCommit,
      );
      if (!this._isEmbySessionContextCurrent(expectedIdentity)) {
        return;
      }
    }

    final String nextPresentationSignature = data.embyPresentationSignature;
    final bool contentChanged =
        !_localLibraryPassFinished ||
        nextPresentationSignature != _lastAppliedEmbyPresentationSignature;
    final bool mediaSessionChanged =
        mediaRevision != _lastAppliedEmbyMediaRevision;

    if (!contentChanged && !mediaSessionChanged) {
      _localLibraryPassFinished = true;
      _refreshLibraryGateState(
        title: _embyOfflineCacheMode ? '离线资料库' : '资料库',
        subtitle: _embyOfflineCacheMode ? '只读快照' : '就绪',
        badge: '${nasSongs.length} 首',
        force: false,
      );
      TTDebugProbe.mark(
        'HOME/EMBY_LIBRARY_SNAPSHOT_NOOP',
        data: <String, dynamic>{
          'reason': reason,
          'songs': data.songs.length,
          'mediaRevision': mediaRevision,
          'costMs': watch.elapsedMilliseconds,
        },
      );
      return;
    }

    final bool collectionChanged =
        _localLibraryPassFinished &&
        data.songCollectionSignature != _lastAppliedEmbyCollectionSignature;
    if (collectionChanged && showRowGate) {
      _beginHomeLocalGate(_homeRecentAddedRowGateKey, label: '更新曲库');
    }

    await _waitForHomeRefreshCommitWindow(reason: 'emby-snapshot-$reason');
    if (!this._isEmbySessionContextCurrent(expectedIdentity)) return;

    final prepared = await TTHomeLibrarySnapshot.prepare(
      data.songs,
      shouldContinue: () => _isEmbySessionContextCurrent(expectedIdentity),
    );
    if (prepared == null || !_isEmbySessionContextCurrent(expectedIdentity)) {
      return;
    }
    final List<Map<String, String>> nextSongs = prepared.songs;
    final List<Map<String, dynamic>> nextAlbums = data.albums;
    final Map<String, Map<String, String>> nextSongIndex = prepared.index;

    final bool rebuildRoot =
        !_libraryGateHasOpenedOnce || !_libraryGateOpen || isLoading;
    _commitHomeState(
      () {
        nasSongs = nextSongs;
        // 分组和索引都已在提交前完成，提交回调只做引用切换。
        nasAlbums = nextAlbums;
        TTPlayer.instance.globalSongs = nasSongs;
        _nasSongIndex = nextSongIndex;
        _localLibraryPassFinished = true;
        _lastAppliedEmbyMediaRevision = mediaRevision;
        _lastAppliedEmbyPresentationSignature = nextPresentationSignature;
        _lastAppliedEmbyCollectionSignature = data.songCollectionSignature;
        if (api.hasVerifiedSession) {
          _embyOfflineCacheMode = false;
          _lastLibraryBootError = '';
        }
        _libraryGateBadge = '${nasSongs.length} 首';
        isLoading = !_canOpenLibraryGate;
        _notifyAllDataChanged();
      },
      rebuildRoot: rebuildRoot,
      reason: 'emby-library-$reason',
    );

    final bool coldCache = reason == 'emby-cold-cache';
    _refreshLibraryGateState(
      title: _embyOfflineCacheMode ? '离线资料库' : '资料库',
      subtitle: _embyOfflineCacheMode
          ? 'Emby 暂不可达，正在使用最后一次完整快照'
          : (coldCache ? '后台同步中' : '就绪'),
      badge: '${nasSongs.length} 首',
      force: coldCache || _embyOfflineCacheMode,
    );

    if (collectionChanged && showRowGate) {
      _completeHomeLocalGate(_homeRecentAddedRowGateKey);
    }

    TTDebugProbe.mark(
      'HOME/EMBY_LIBRARY_SNAPSHOT_APPLIED',
      data: <String, dynamic>{
        'reason': reason,
        'songs': nasSongs.length,
        'albums': nasAlbums.length,
        'contentChanged': contentChanged,
        'mediaSessionChanged': mediaSessionChanged,
        'mediaRevision': mediaRevision,
        'verified': api.hasVerifiedSession,
        'offline': _embyOfflineCacheMode,
        'costMs': watch.elapsedMilliseconds,
      },
    );
  }

  Future<void> _refreshEmbyOfficialRecentAlbumOrder(
    EmbyAPI api, {
    required String expectedIdentity,
  }) async {
    if (!mounted || currentAPI is! EmbyAPI || !api.hasVerifiedSession) return;
    final albums = await api.refreshRecentlyAddedAlbumsFromNetwork(
      maxAlbums: 60,
    );
    if (albums != null && _isEmbySessionContextCurrent(expectedIdentity)) {
      _applyServerRecentlyAddedAlbumOrder(albums, notify: true);
    }
  }

  Future<bool> _checkEmbyLibraryChanges() async {
    if (!mounted ||
        currentAPI is! EmbyAPI ||
        !_appInForeground ||
        _isNasSyncing ||
        _embyLibraryProbeRunning ||
        !_initialRemoteSyncFinished ||
        _homeVerticalScrollActive.value ||
        !_canRunRouteSafeBackgroundWork) {
      return false;
    }
    if (DateTime.now().difference(_lastEmbyLibraryProbeAt) <
        const Duration(seconds: 30)) {
      return false;
    }
    _embyLibraryProbeRunning = true;
    _lastEmbyLibraryProbeAt = DateTime.now();
    final api = currentAPI as EmbyAPI;
    final identity = _buildCurrentSessionIdentity();
    bool current() =>
        mounted &&
        currentAPI == api &&
        _appInForeground &&
        _isEmbySessionContextCurrent(identity) &&
        _canRunRouteSafeBackgroundWork;
    try {
      if (!await _ensureApiReadyForNetwork('emby.libraryProbe') || !current()) {
        return false;
      }
      final recentFuture = api.refreshRecentlyAddedAlbumsFromNetwork(
        maxAlbums: 60,
      );
      final probe = await api.probeLibraryChangeToken();
      final recent = await recentFuture;
      if (!current()) return false;
      final orderChanged =
          recent != null &&
          _recentAlbumOrderChanged(recent, coversFullLibrary: false);
      // Publishing the latest cards must not consume a change signal before
      // the full library is committed. Keep failed/cancelled work for retry.
      _embyLibraryReconcilePending |= orderChanged;
      if (recent != null) _applyServerRecentlyAddedAlbumOrder(recent);
      final knownProbe = probe != null && !probe.isUnknown;
      if (knownProbe) {
        _embyLibraryReconcilePending |=
            probe.totalCount != nasSongs.length ||
            (_lastEmbyLibraryProbe != null &&
                probe.indicatesChangeFrom(_lastEmbyLibraryProbe));
      }
      if (_embyLibraryReconcilePending) {
        final songs = await api.getSongListFresh(
          forceRefresh: true,
          shouldContinue: current,
          yieldForUi: _yieldForEmbyRefresh,
        );
        if (songs == null || !current()) return false;
        await _applyEmbyLibrarySnapshot(
          api,
          songs,
          expectedIdentity: identity,
          reason: 'emby-library-change',
          showRowGate: false,
        );
        if (!current()) return false;
        _embyLibraryReconcilePending = false;
        _sessionLastLibrarySyncAt = DateTime.now();
      }
      if (knownProbe) _lastEmbyLibraryProbe = probe;
      return knownProbe && recent != null;
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/embyLibraryProbe.nonFatal',
        fatal: false,
      );
      return false;
    } finally {
      _embyLibraryProbeRunning = false;
    }
  }

  Future<void> _restoreEmbyColdStartSnapshot(EmbyAPI api) async {
    final String expectedIdentity = _buildCurrentSessionIdentity();
    final Stopwatch watch = Stopwatch()..start();

    try {
      final List<Map<String, String>>? cached = await api.getCachedSongList();
      if (!this._isSessionContextCurrent(expectedIdentity)) {
        return;
      }

      if (cached == null) {
        // 首次账号没有本地快照时继续保留全局门禁。只有服务端 Items 分页形成
        // 权威快照后才能进入主页，避免 Emby 首次登录同样出现全 0 内容。
        setState(() {
          _localLibraryPassFinished = true;
          _libraryGateBadge = '首次同步中';
        });
        _refreshLibraryGateState(
          title: '资料库',
          subtitle: '正在同步服务端资料库',
          badge: '首次同步中',
        );
        TTDebugProbe.mark(
          'HOME/EMBY_COLD_CACHE_MISS',
          data: <String, dynamic>{'costMs': watch.elapsedMilliseconds},
        );
        return;
      }

      await _applyEmbyLibrarySnapshot(
        api,
        cached,
        expectedIdentity: expectedIdentity,
        reason: 'emby-cold-cache',
      );

      // 与群晖端保持一致：本地快照只负责秒开，不在这里偷偷再启动一次全库刷新。
      // _silentSyncNAS 会在主页可交互后显式启动唯一一条 Emby 后台同步链。
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/restoreEmbyColdStartSnapshot.nonFatal',
        fatal: false,
      );
      if (!this._isSessionContextCurrent(expectedIdentity)) {
        return;
      }
      setState(() {
        _localLibraryPassFinished = true;
      });
      _refreshLibraryGateState(
        title: '资料库',
        subtitle: '正在恢复服务端资料库',
        badge: '首次同步中',
      );
    }
  }

  bool get _homeIsActivelyScrolling {
    if (TTFramePerformanceController.instance.isScrolling) return true;
    if (!_homeScrollController.hasClients) return false;
    try {
      for (final ScrollPosition position in _homeScrollController.positions) {
        if (position.isScrollingNotifier.value) return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> _yieldForEmbyRefresh(
    EmbyLibraryRefreshYieldReason reason,
  ) async {
    if (!mounted) return;

    if (reason == EmbyLibraryRefreshYieldReason.beforeNetworkWindow) {
      await Future<void>.delayed(Duration.zero);
      return;
    }

    try {
      await SchedulerBinding.instance.endOfFrame.timeout(
        const Duration(milliseconds: 120),
      );
    } catch (_) {}

    if (reason == EmbyLibraryRefreshYieldReason.beforeSnapshotCommit) {
      var loops = 0;
      while (mounted &&
          _homeIsActivelyScrolling &&
          !_shouldSuspendBackgroundWork &&
          loops < 10) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        loops++;
      }
      await Future<void>.delayed(const Duration(milliseconds: 12));
      return;
    }

    if (reason == EmbyLibraryRefreshYieldReason.afterNetworkWindow) {
      await Future<void>.delayed(
        defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS
            ? const Duration(milliseconds: 18)
            : const Duration(milliseconds: 8),
      );
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 8));
  }

  Future<void> _yieldForSynologySync(SynoSyncYieldReason reason) async {
    if (!mounted) return;

    // 网络窗口之间只让出当前事件循环；原子提交前等待真实帧预算。
    if (reason == SynoSyncYieldReason.beforeNetworkWindow) {
      await Future<void>.delayed(Duration.zero);
      return;
    }

    try {
      await SchedulerBinding.instance.endOfFrame.timeout(
        const Duration(milliseconds: 120),
      );
    } catch (_) {}

    // 用户正在拖动主页时，后台写入短暂退避。最多等待约 480ms，避免用户持续
    // 滚动时同步永久饿死；松手后下一小批立即继续。
    if (reason == SynoSyncYieldReason.beforeDatabaseWrite) {
      var loops = 0;
      while (mounted &&
          _homeIsActivelyScrolling &&
          !_shouldSuspendBackgroundWork &&
          loops < 8) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        loops++;
      }
      await Future<void>.delayed(const Duration(milliseconds: 8));
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 12));
  }

  void _scheduleDeferredIsarReload({
    String reason = 'isar-watch',
    Duration delay = const Duration(milliseconds: 260),
  }) {
    if (!mounted) return;
    if (_suppressIsarReloadDuringSync || _isNasSyncing) {
      _isarReloadPending = true;
      return;
    }

    final TTFramePerformanceController performance =
        TTFramePerformanceController.instance;
    if (performance.isScrolling) {
      _isarReloadPending = true;
      performance.scheduleLowPriority('home-isar-reload', () {
        if (!mounted || _suppressIsarReloadDuringSync || _isNasSyncing) {
          return;
        }
        _isarReloadPending = false;
        unawaited(_reloadLocalLibraryFromIsar(reason: '$reason-after-scroll'));
      }, debounce: delay);
      return;
    }

    _isarReloadDebounce?.cancel();
    _isarReloadDebounce = Timer(delay, () {
      if (!mounted) return;
      unawaited(_reloadLocalLibraryFromIsar(reason: reason));
    });
  }

  void _resumeDeferredIsarReloadIfNeeded() {
    if (!_isarReloadPending || !this._canRunBackgroundWork) return;
    if (_suppressIsarReloadDuringSync ||
        _isNasSyncing ||
        TTFramePerformanceController.instance.isScrolling) {
      return;
    }
    _isarReloadPending = false;
    _scheduleDeferredIsarReload(
      reason: 'deferred-route-or-lifecycle-resume',
      delay: const Duration(milliseconds: 120),
    );
  }

  Future<void> _reloadLocalLibraryFromIsar({
    required String reason,
    bool force = false,
    bool showSectionGate = true,
  }) {
    if (!mounted) return Future<void>.value();
    if (!force && TTFramePerformanceController.instance.isScrolling) {
      _isarReloadPending = true;
      _scheduleDeferredIsarReload(
        reason: '$reason-scroll-deferred',
        delay: const Duration(milliseconds: 120),
      );
      return Future<void>.value();
    }
    if (!force && (_suppressIsarReloadDuringSync || _isNasSyncing)) {
      _isarReloadPending = true;
      return Future<void>.value();
    }

    final Future<void>? running = _isarReloadFuture;
    if (running != null) {
      _isarReloadPending = true;
      return running;
    }

    final Future<void> operation = _reloadLocalLibraryFromIsarInternal(
      reason: reason,
      showSectionGate: showSectionGate,
    );
    _isarReloadFuture = operation;
    return operation.whenComplete(() {
      if (identical(_isarReloadFuture, operation)) {
        _isarReloadFuture = null;
      }
      if (!mounted) return;
      if (_isarReloadPending &&
          !_suppressIsarReloadDuringSync &&
          !_isNasSyncing &&
          !_shouldSuspendBackgroundWork) {
        _isarReloadPending = false;
        _scheduleDeferredIsarReload(
          reason: 'coalesced-after-$reason',
          delay: const Duration(milliseconds: 80),
        );
      }
    });
  }

  Future<void> _reloadLocalLibraryFromIsarInternal({
    required String reason,
    required bool showSectionGate,
  }) async {
    final String expectedIdentity = _buildCurrentSessionIdentity();
    final Stopwatch watch = Stopwatch()..start();

    final List<NasSong> storedSongs = await isar.nasSongs
        .where()
        .sortByAddedAtDesc()
        .findAll();
    if (!this._isSessionContextCurrent(expectedIdentity)) return;

    final List<int> corruptLegacyIds = <int>[
      for (final NasSong song in storedSongs)
        if (_ttIsLegacyShiftedNasSongModel(song)) song.id,
    ];
    final Set<int> corruptLegacyIdSet = corruptLegacyIds.toSet();
    final List<NasSong> allSongs = corruptLegacyIds.isEmpty
        ? storedSongs
        : storedSongs
              .where((NasSong song) => !corruptLegacyIdSet.contains(song.id))
              .toList(growable: false);
    if (corruptLegacyIds.isNotEmpty) {
      await isar.writeTxn(() => isar.nasSongs.deleteAll(corruptLegacyIds));
      AppLogger.warning(
        '已自动清理历史 Isar 字段错位歌曲',
        tag: 'LIBRARY_REPAIR',
        details: <String, Object?>{'removed': corruptLegacyIds.length},
        showInUi: false,
      );
      if (!this._isSessionContextCurrent(expectedIdentity)) return;
    }

    if (allSongs.isEmpty) {
      final String emptyAuthFingerprint =
          '${currentAPI.serviceName}|${currentAPI.account}|'
          '${currentAPI is SynologyAPI ? (currentAPI as SynologyAPI).sid : ''}';
      final bool snapshotChanged =
          !_localLibraryPassFinished ||
          nasSongs.isNotEmpty ||
          nasAlbums.isNotEmpty ||
          _nasSongIndex.isNotEmpty ||
          _lastAppliedLocalPresentationSignature != 'empty' ||
          _lastAppliedLocalAuthFingerprint != emptyAuthFingerprint;
      final bool songsChanged =
          _localLibraryPassFinished && nasSongs.isNotEmpty;
      if (songsChanged && showSectionGate) {
        _beginHomeLocalGate(_homeRecentAddedRowGateKey, label: '更新曲库');
      }

      if (snapshotChanged) {
        await _waitForHomeRefreshCommitWindow(reason: 'isar-empty-$reason');
        if (!this._isSessionContextCurrent(expectedIdentity)) return;
        final bool rebuildRoot =
            !_libraryGateHasOpenedOnce || !_libraryGateOpen || isLoading;
        _commitHomeState(
          () {
            nasSongs = <Map<String, String>>[];
            nasAlbums = <Map<String, dynamic>>[];
            TTPlayer.instance.globalSongs = <Map<String, String>>[];
            _nasSongIndex.clear();
            _localLibraryPassFinished = true;
            _lastAppliedLocalPresentationSignature = 'empty';
            _lastAppliedLocalAuthFingerprint = emptyAuthFingerprint;
            _libraryGateBadge = _initialRemoteSyncFinished ? '0 首' : '本地为空';
            isLoading = !_canOpenLibraryGate;
            _notifyAllDataChanged();
          },
          rebuildRoot: rebuildRoot,
          reason: 'isar-empty-$reason',
        );
      } else {
        _localLibraryPassFinished = true;
      }

      _refreshLibraryGateState(
        title: '资料库',
        subtitle: _hasAuthoritativeEmptyLibrary ? '就绪' : '正在同步 Audio Station',
        badge: _hasAuthoritativeEmptyLibrary ? '0 首' : '首次同步中',
      );
      if (songsChanged && showSectionGate) {
        _completeHomeLocalGate(_homeRecentAddedRowGateKey);
      }
      TTDebugProbe.mark(
        snapshotChanged
            ? 'HOME/ISAR_SNAPSHOT_APPLIED'
            : 'HOME/ISAR_SNAPSHOT_NOOP',
        data: <String, dynamic>{
          'reason': reason,
          'songs': 0,
          'costMs': watch.elapsedMilliseconds,
        },
      );
      return;
    }

    final String currentSid = currentAPI is SynologyAPI
        ? (currentAPI as SynologyAPI).sid
        : '';
    final EmbyAPI? activeEmby = currentAPI is EmbyAPI
        ? currentAPI as EmbyAPI
        : null;
    final String embyToken = activeEmby?.accessToken ?? '';

    final LegacyData data =
        await compute(_processDataInIsolate, <String, dynamic>{
          'songs': allSongs,
          'sid': currentSid,
          'embyToken': embyToken,
          'embyBaseUrl': activeEmby?.mediaBaseUrl ?? '',
          'embyMediaRevision': activeEmby?.currentMediaSessionRevision ?? -1,
        });
    if (!this._isSessionContextCurrent(expectedIdentity)) return;

    final String authFingerprint =
        '${currentAPI.serviceName}|${currentAPI.account}|$currentSid|'
        '${activeEmby?.currentMediaSessionRevision ?? -1}';
    final bool presentationChanged =
        !_localLibraryPassFinished ||
        data.orderedPresentationSignature !=
            _lastAppliedLocalPresentationSignature ||
        authFingerprint != _lastAppliedLocalAuthFingerprint;
    final bool songsChanged =
        presentationChanged &&
        _localLibraryPassFinished &&
        _songCollectionChanged(data.songs);
    if (songsChanged && showSectionGate) {
      _beginHomeLocalGate(_homeRecentAddedRowGateKey, label: '更新曲库');
    }

    if (presentationChanged) {
      await _waitForHomeRefreshCommitWindow(reason: 'isar-snapshot-$reason');
      if (!this._isSessionContextCurrent(expectedIdentity)) return;
      final prepared = await TTHomeLibrarySnapshot.prepare(
        data.songs,
        shouldContinue: () => _isSessionContextCurrent(expectedIdentity),
      );
      if (prepared == null || !_isSessionContextCurrent(expectedIdentity)) {
        return;
      }
      final List<Map<String, String>> nextSongs = prepared.songs;
      final Map<String, Map<String, String>> nextIndex = prepared.index;
      final bool rebuildRoot =
          !_libraryGateHasOpenedOnce || !_libraryGateOpen || isLoading;
      _commitHomeState(
        () {
          nasSongs = nextSongs;
          // 专辑分组已经在 isolate 内完成，避免回到 UI isolate 再遍历整库。
          nasAlbums = data.albums;
          TTPlayer.instance.globalSongs = nasSongs;
          _nasSongIndex = nextIndex;
          _localLibraryPassFinished = true;
          _lastAppliedLocalPresentationSignature =
              data.orderedPresentationSignature;
          _lastAppliedLocalAuthFingerprint = authFingerprint;
          _libraryGateBadge = '${nasSongs.length} 首';
          isLoading = !_canOpenLibraryGate;
          _notifyAllDataChanged();
        },
        rebuildRoot: rebuildRoot,
        reason: 'isar-library-$reason',
      );
    } else {
      _localLibraryPassFinished = true;
      _libraryGateBadge = '${nasSongs.length} 首';
    }

    _refreshLibraryGateState(
      title: '资料库',
      subtitle: _initialRemoteSyncFinished ? '就绪' : '后台同步中',
      badge: '${nasSongs.length} 首',
    );
    if (songsChanged && showSectionGate) {
      _completeHomeLocalGate(_homeRecentAddedRowGateKey);
    }

    TTDebugProbe.mark(
      presentationChanged
          ? 'HOME/ISAR_SNAPSHOT_APPLIED'
          : 'HOME/ISAR_SNAPSHOT_NOOP',
      data: <String, dynamic>{
        'reason': reason,
        'songs': nasSongs.length,
        'albums': nasAlbums.length,
        'costMs': watch.elapsedMilliseconds,
      },
    );
  }

  Future<void> _listenToIsar() async {
    if (widget.platformAccount != null) {
      // The platform supplies account-owned IDs that the legacy NAS schema cannot represent.
      _localLibraryPassFinished = true;
      return;
    }
    // Emby 使用账号级 gzip 快照秒开，不监听 Synology Isar 表。
    if (currentAPI is EmbyAPI) {
      await _restoreEmbyColdStartSnapshot(currentAPI as EmbyAPI);
      return;
    }

    final StreamSubscription<void>? previousSubscription =
        _isarSongsSubscription;
    if (previousSubscription != null) {
      await previousSubscription.cancel();
    }
    _isarSongsSubscription = isar.nasSongs
        .watchLazy(fireImmediately: false)
        .listen((_) {
          if (!mounted) return;
          if (_suppressIsarReloadDuringSync || _isNasSyncing) {
            _isarReloadPending = true;
            return;
          }
          _scheduleDeferredIsarReload();
        });

    // 启动阶段明确等待本地快照完成后再开放主页、再启动网络同步。
    await _reloadLocalLibraryFromIsar(
      reason: 'startup-local-snapshot',
      force: true,
    );
  }

  Future<void> _silentSyncNAS({
    bool isInitialBootSync = false,
    bool allowDestructivePlaylistEmpty = false,
    bool showSectionGates = true,
  }) async {
    final Future<void>? running = _activeSilentSyncFuture;
    if (running != null) {
      // 全量曲库同步只允许单飞。顶部手动刷新期间 showSectionGates=false，
      // 这种请求只复用当前飞行中的同步，绝不排队再跑第二轮。否则用户连续
      // 下拉或其他页面广播会在上一轮结束后立刻触发新的 nativeLogin + Song.list，
      // 正是日志里刷新动画卡住的核心原因。
      if (allowDestructivePlaylistEmpty && showSectionGates) {
        _queuedSilentSync = true;
        _queuedSilentSyncAllowDestructiveEmpty = true;
        _queuedSilentSyncShowSectionGates =
            _queuedSilentSyncShowSectionGates || showSectionGates;
      } else {
        TTDebugProbe.mark(
          'HOME/SILENT_SYNC_COALESCED_ACTIVE',
          data: <String, dynamic>{
            'initial': isInitialBootSync,
            'allowDestructive': allowDestructivePlaylistEmpty,
            'showSectionGates': showSectionGates,
            'reason': 'reuse-active-sync-no-tail-run',
          },
        );
      }
      if (isInitialBootSync) {
        _updateLibraryGateText(
          title: '资料库',
          subtitle: '同步中',
          badge: nasSongs.isNotEmpty ? '${nasSongs.length} 首' : '等待中',
        );
      }
      await running;
      if (isInitialBootSync && mounted && !_canOpenLibraryGate) {
        // 当前飞行中的任务会自行提交权威状态；如果它不是首启任务或没有形成
        // 权威结果，只启动恢复看门狗，绝不把“等待结束”当作同步成功。
        _scheduleInitialGateSafetyRelease();
      }
      return;
    }

    late final Future<void> task;
    task = _performSilentSyncNAS(
      isInitialBootSync: isInitialBootSync,
      allowDestructivePlaylistEmpty: allowDestructivePlaylistEmpty,
      showSectionGates: showSectionGates,
    );
    _activeSilentSyncFuture = task;

    try {
      await task;
    } finally {
      if (identical(_activeSilentSyncFuture, task)) {
        _activeSilentSyncFuture = null;
      }

      if (_queuedSilentSync && this._canRunRouteSafeBackgroundWork) {
        final bool queuedAllowDestructive =
            _queuedSilentSyncAllowDestructiveEmpty;
        final bool queuedShowGates = _queuedSilentSyncShowSectionGates;
        _queuedSilentSync = false;
        _queuedSilentSyncAllowDestructiveEmpty = false;
        _queuedSilentSyncShowSectionGates = false;
        unawaited(
          _silentSyncNAS(
            allowDestructivePlaylistEmpty: queuedAllowDestructive,
            showSectionGates: queuedShowGates,
          ),
        );
      }
      _resumePlatformFavoriteRefresh();
    }
  }

  Future<void> _performSilentSyncNAS({
    bool isInitialBootSync = false,
    bool allowDestructivePlaylistEmpty = false,
    bool showSectionGates = true,
  }) async {
    if (!isInitialBootSync && !this._canRunRouteSafeBackgroundWork) {
      return;
    }
    if (_isNasSyncing) {
      if (isInitialBootSync) {
        _updateLibraryGateText(
          title: '资料库',
          subtitle: '同步中',
          badge: nasSongs.isNotEmpty ? '${nasSongs.length} 首' : '等待中',
        );
        while (mounted && _isNasSyncing) {
          await Future.delayed(const Duration(milliseconds: 120));
        }
        if (!_canOpenLibraryGate) {
          _scheduleInitialGateSafetyRelease();
        }
      }
      return;
    }

    final int syncEpoch = _backgroundWorkEpoch;
    final String syncIdentity = _buildCurrentSessionIdentity();
    final favoriteRevision = widget.platformAccount?.favoriteRevision;
    bool syncContextCurrent() {
      return mounted &&
          syncEpoch == _backgroundWorkEpoch &&
          favoriteRevision == widget.platformAccount?.favoriteRevision &&
          syncIdentity == _buildCurrentSessionIdentity() &&
          !_immersiveRouteActive &&
          _heavyDetailRouteDepth == 0;
    }

    if (isInitialBootSync && mounted) {
      setState(() {
        _initialRemoteSyncRunning = true;
        _initialRemoteSyncFinished = false;
        _initialRemoteSnapshotAuthoritative = false;
        _initialRemoteConfirmedEmpty = false;
        _initialRemoteReportedSongCount = -1;
        // 有账号级本地快照时门禁已由 _reloadLocalLibraryFromIsar 打开；
        // 没有快照时保持全局骨架，直到远端权威列表提交完成。
        _libraryGateTitle = '资料库';
        _libraryGateSubtitle = '正在同步 Audio Station';
        _libraryGateBadge = nasSongs.isNotEmpty
            ? '${nasSongs.length} 首'
            : '首次同步中';
        _lastLibraryBootError = '';
      });
      _publishHomeInteractionLock(reason: 'initial-remote-sync-start');
      _suppressHomeLocalGates(
        reason: 'initial-remote-sync-start',
        quietWindow: _homeLocalGateAfterGlobalQuietWindow,
      );
    }

    final bool apiReady = await _ensureApiReadyForNetwork('silentSyncNAS');
    if (!syncContextCurrent()) {
      TTDebugProbe.mark(
        'HOME/SYNC_CANCELLED_BEFORE_START',
        data: <String, dynamic>{
          'syncEpoch': syncEpoch,
          'currentEpoch': _backgroundWorkEpoch,
          'immersive': _immersiveRouteActive,
        },
      );
      if (isInitialBootSync &&
          mounted &&
          syncIdentity == _buildCurrentSessionIdentity()) {
        _finishInitialRemoteSync(error: 'sync_cancelled_route_transition');
      }
      return;
    }
    if (!apiReady) {
      if (isInitialBootSync) {
        _finishInitialRemoteSync(error: 'api_not_ready');
      }
      return;
    }

    _isNasSyncing = true;
    if (mounted && isInitialBootSync) {
      setState(() {
        _libraryGateSubtitle = '同步中';
        _libraryGateBadge = nasSongs.isNotEmpty
            ? '${nasSongs.length} 首'
            : '连接中';
      });
    }

    final api = currentAPI;
    final String cachePrefix = _accountScopedCachePrefix(api);
    String syncError = '';
    bool syncAuthoritative = false;
    bool syncConfirmedEmpty = false;
    int syncRemoteSongCount = -1;

    try {
      final loginResult = await api.login();
      if (loginResult != "success") {
        syncError = loginResult;
        debugPrint("【同步】登录失败，使用本地缓存: $loginResult");
        return;
      }
      if (!syncContextCurrent()) {
        syncError = 'sync_cancelled_route_transition';
        TTDebugProbe.mark(
          'HOME/SYNC_LOGIN_RESULT_DROPPED',
          data: <String, dynamic>{
            'syncEpoch': syncEpoch,
            'currentEpoch': _backgroundWorkEpoch,
          },
        );
        return;
      }

      final String currentSid = (api is SynologyAPI) ? api.sid : '';
      final String embyToken = (api is EmbyAPI) ? api.accessToken : '';

      if (mounted && isInitialBootSync) {
        setState(() {
          _libraryGateSubtitle = '同步中';
          _libraryGateBadge = nasSongs.isNotEmpty
              ? '${nasSongs.length} 首'
              : '读取中';
        });
      }

      final prefs = await SharedPreferences.getInstance();
      bool synologyLibraryIncrementalApplied = false;
      if (api is SynologyAPI &&
          !isInitialBootSync &&
          !_synologyFullReconcilePending &&
          DateTime.now().difference(_lastSynologyFullSyncAt) <
              const Duration(minutes: 30)) {
        final SynologyLibraryProbe? previousProbe = _lastSynologyLibraryProbe;
        final SynologyLibraryProbe? currentProbe = await api
            .getLibraryChangeProbe();
        if (currentProbe != null &&
            syncContextCurrent()) {
          synologyLibraryIncrementalApplied = previousProbe != null
              ? await _tryApplySynologyIncrementalProbe(
                api: api,
                previous: previousProbe,
                current: currentProbe,
                expectedIdentity: syncIdentity,
              )
              : await _tryApplySynologyColdStartIncrementalProbe(
                api: api,
                current: currentProbe,
                expectedIdentity: syncIdentity,
              );
          if (synologyLibraryIncrementalApplied) {
            syncRemoteSongCount = currentProbe.total;
            _initialRemoteReportedSongCount = currentProbe.total;
            syncAuthoritative = true;
            syncConfirmedEmpty = currentProbe.total == 0;
          }
        }
      }

      // 非群晖服务的曲库与歌单互不依赖。旧代码先完整等待歌单及封面，
      // 才开始拉取 Emby 全曲库，冷启动总耗时被串行相加。
      // 现在提前启动曲库 Future，让它与歌单请求并行。
      final Future<List<Map<String, String>>?>? remoteSongFuture =
          api is SynologyAPI
          ? null
          : api is EmbyAPI
          ? api.getSongListFresh(
              bootstrapMode: isInitialBootSync,
              forceRefresh: allowDestructivePlaylistEmpty,
              shouldContinue: syncContextCurrent,
              yieldForUi: _yieldForEmbyRefresh,
            )
          : api is NavidromeAPI
          ? api.refreshSongListFromNetwork(
              forceRefresh: true,
              shouldContinue: syncContextCurrent,
            )
          : api.getSongList();
      // Playlist reads and library reads can fail independently before the later await.
      remoteSongFuture?.ignore();

      // 与歌单、曲库同步并发执行。
      // Synology 拉取 Audio Station Album.list(time DESC)；
      // Navidrome 拉取 OpenSubsonic getAlbumList2(type=newest)；
      // Emby 拉取 /Users/{UserId}/Items/Latest(GroupItems=true) 的服务端分组。
      // 都只读取官方轻量最近添加元数据，不用客户端从整库 DateCreated 猜顺序。
      final Future<List<Map<String, String>>?>? serverRecentAlbumFuture =
          api is SynologyAPI
          ? (synologyLibraryIncrementalApplied
                ? api.refreshRecentlyAddedAlbumsFromNetwork(
                    maxAlbums: 10000,
                    reuseRecent: false,
                    shouldContinue: syncContextCurrent,
                  )
                : null) // Full sync reads the order after its commit.
          : api is NavidromeAPI
          ? api.refreshRecentlyAddedAlbumsFromNetwork(
              maxAlbums: 10000,
              forceRefresh: true,
            )
          : api is EmbyAPI
          ? api.refreshRecentlyAddedAlbumsFromNetwork(maxAlbums: 60)
          : null;

      final List<Map<String, String>>? remotePlaylists = await api
          .getPlaylists();
      if (!syncContextCurrent()) {
        syncError = 'sync_cancelled_route_transition';
        TTDebugProbe.mark(
          'HOME/PLAYLIST_RESULT_DROPPED_ROUTE_ACTIVE',
          data: <String, dynamic>{
            'syncEpoch': syncEpoch,
            'currentEpoch': _backgroundWorkEpoch,
            'immersive': _immersiveRouteActive,
            'remoteWasNull': remotePlaylists == null,
            'remoteCount': remotePlaylists?.length ?? -1,
          },
        );
        return;
      }
      if (isInitialBootSync) {
        // getPlaylists 已返回明确结果（包括 null/失败结果），首屏可以稳定展示
        // 当前快照，不再因为等待封面补齐而出现第二次整行骨架。
        _initialHomePlaylistsReady = true;
      }

      List<Map<String, String>>? acceptedRemotePlaylists = remotePlaylists;
      final int stablePlaylistCount = nasPlaylists.isNotEmpty
          ? nasPlaylists.length
          : _sessionPlaylistSnapshot.length;
      final bool suspiciousDestructiveEmpty =
          remotePlaylists != null &&
          remotePlaylists.isEmpty &&
          stablePlaylistCount > 0;

      if (suspiciousDestructiveEmpty) {
        acceptedRemotePlaylists = null;

        // 远端“从非空突然变为 0”属于破坏性更新。自动后台同步永远不直接提交；
        // 只有用户主动刷新时才发起第二次独立请求确认，防止 FileStation
        // 会话切换或弱网把一次异常空结果写入主页与磁盘缓存。
        if (allowDestructivePlaylistEmpty) {
          await Future<void>.delayed(const Duration(milliseconds: 360));
          final List<Map<String, String>>? confirmed = await api.getPlaylists();
          if (!syncContextCurrent()) {
            syncError = 'sync_cancelled_route_transition';
            return;
          }
          bool serviceSessionHealthy = true;
          if (api is SynologyAPI) {
            serviceSessionHealthy = await api.getTotalSongCount() != null;
          }
          if (!syncContextCurrent()) {
            syncError = 'sync_cancelled_route_transition';
            return;
          }
          if (confirmed != null && confirmed.isEmpty && serviceSessionHealthy) {
            acceptedRemotePlaylists = confirmed;
          }
        }

        if (acceptedRemotePlaylists == null) {
          TTDebugProbe.markCritical(
            'HOME/PLAYLIST_SUSPICIOUS_EMPTY_REJECTED',
            data: <String, dynamic>{
              'service': api.serviceName,
              'account': api.account,
              'stablePlaylists': stablePlaylistCount,
              'manualConfirmation': allowDestructivePlaylistEmpty,
              'identityHash': syncIdentity.hashCode,
            },
          );
          _publishPlaylistSessionSnapshot(
            reason: 'remote-suspicious-empty-keep-stable',
          );
          unawaited(
            _persistStablePlaylistSnapshotToDisk(
              reason: 'remote-suspicious-empty-keep-stable',
            ),
          );
        }
      }

      if (acceptedRemotePlaylists != null) {
        final List<Map<String, String>> committedPlaylists =
            List<Map<String, String>>.from(acceptedRemotePlaylists);
        if (!syncContextCurrent()) {
          syncError = 'sync_cancelled_route_transition';
          return;
        }

        final List<Map<String, String>> tempNodes = nasPlaylists
            .where(
              (Map<String, String> p) => (p['id'] ?? '').startsWith('temp_'),
            )
            .map((Map<String, String> p) => Map<String, String>.from(p))
            .toList(growable: false);
        final List<Map<String, String>> nextPlaylists =
            List<Map<String, String>>.from(committedPlaylists);
        for (final Map<String, String> temp in tempNodes) {
          if (!nextPlaylists.any(
            (Map<String, String> p) => p['name'] == temp['name'],
          )) {
            nextPlaylists.insert(0, temp);
          }
        }

        final bool playlistStructureChanged =
            _playlistListSignature(nasPlaylists) !=
            _playlistListSignature(nextPlaylists);
        final bool playlistSnapshotChanged = _playlistSnapshotChanged(
          nextPlaylists,
        );

        // 已有歌单持续可用。只有快照真正变化时才原子替换引用，避免每次点击
        // 全局刷新都让主页与资料库无意义重建一次。
        if (mounted && playlistSnapshotChanged) {
          await _waitForHomeRefreshCommitWindow(
            reason: 'official-playlist-snapshot',
          );
          if (!syncContextCurrent()) {
            syncError = 'sync_cancelled_route_transition';
            return;
          }
          _commitHomeState(
            () {
              nasPlaylists = nextPlaylists;
              _notifyPlaylistDataChanged();
            },
            rebuildRoot: false,
            reason: 'official-playlist-snapshot',
          );
          _publishPlaylistSessionSnapshot(
            reason: 'remote-playlists',
            allowEmpty:
                committedPlaylists.isEmpty && allowDestructivePlaylistEmpty,
          );
        } else if (!playlistSnapshotChanged) {
          TTDebugProbe.mark(
            'HOME/PLAYLIST_SNAPSHOT_NOOP',
            data: <String, dynamic>{
              'service': api.serviceName,
              'count': nextPlaylists.length,
              'structureChanged': playlistStructureChanged,
            },
          );
        }

        if (syncContextCurrent()) {
          await TTBlobStore.writeJson(
            '${cachePrefix}_cache_nas_playlists',
            committedPlaylists,
          );
        }
        if (syncContextCurrent()) {
          final Future<void> coverRefresh = _fetchAndCachePlaylistCovers(
            api,
            committedPlaylists,
            cachePrefix,
            expectedWorkEpoch: syncEpoch,
            expectedIdentity: syncIdentity,
            allowSectionGate: showSectionGates && !isInitialBootSync,
          );

          // 封面补齐永远是低优先级视觉任务，不再串行阻塞完整曲库同步。
          // 缓存函数内部使用暂存 Map，全部批次完成后只提交一次 UI revision。
          unawaited(
            coverRefresh.catchError((Object error, StackTrace stackTrace) {
              TTDebugProbe.recordError(
                error,
                stackTrace,
                source: 'HomeScreen/playlistCoverRefresh.nonFatal',
                fatal: false,
              );
            }),
          );
        }
      } else if (!suspiciousDestructiveEmpty) {
        // 网络、SID 或权限异常时保留当前账号最后一份稳定歌单。
        // 旧实现使用 `?? []`，一次瞬时失败就会把主页歌单永久覆盖为空。
        if (nasPlaylists.isEmpty) {
          // 歌单请求失败时保留空结果语义，首屏仍可在曲库快照与失败结论
          // 一起确认后进入；后续后台刷新继续尝试补齐官方歌单。
          AppLogger.warning(
            '远端歌单暂不可用，保留当前账号稳定快照',
            tag: 'HOME_BOOTSTRAP',
            details: <String, Object?>{
              'service': api.serviceName,
              'account': api.account,
            },
            showInUi: false,
          );
        }
        TTDebugProbe.markCritical(
          'HOME/PLAYLIST_REMOTE_FAILED_KEEP_SNAPSHOT',
          data: <String, dynamic>{
            'service': api.serviceName,
            'account': api.account,
            'keptPlaylists': nasPlaylists.length,
            'identityHash': _buildCurrentSessionIdentity().hashCode,
          },
        );
        _publishPlaylistSessionSnapshot(
          reason: 'remote-playlists-failed-keep-old',
        );
      }

      if (api is SynologyAPI && synologyLibraryIncrementalApplied) {
        try {
          final remoteRecentAlbums = await serverRecentAlbumFuture!;
          if (remoteRecentAlbums != null && syncContextCurrent()) {
            _applyServerRecentlyAddedAlbumOrder(remoteRecentAlbums);
          }
        } catch (error, stackTrace) {
          TTDebugProbe.recordError(
            error,
            stackTrace,
            source: 'HomeScreen/refreshSynologyRecentlyAdded.nonFatal',
            fatal: false,
          );
        }
      } else if (api is SynologyAPI) {
        try {
          await api.warmUpStreamEndpoint();
        } catch (error) {
          TTDebugProbe.recordError(
            error,
            StackTrace.current,
            source: 'HomeScreen/audioStreamEndpointWarmup.nonFatal',
            fatal: false,
          );
        }
        final engine = SynoSyncEngine(
          isar: isar,
          cleanBaseUrl: api.activeBaseUrl,
          sid: api.sid,
          serviceName: api.serviceName,
          isRelayMode: SynologyAPI.isRelayMode,
          streamQuality: prefs.getString('setting_stream_quality') ?? 'hires',
          coverCacheEpoch: api.coverCacheEpoch,
          coverApiPath: api.coverApiPath,
          songApiPath: api.songApiPath,
          songApiVersion: api.songApiVersion,
          streamApiPath: api.streamApiPath,
          streamApiVersion: api.streamApiVersion,
        );
        final List<NasSong> previousSynologySongs = await isar.nasSongs
            .where()
            .findAll();
        if (!syncContextCurrent()) {
          syncError = 'sync_cancelled_route_transition';
          return;
        }
        if (mounted && isInitialBootSync) {
          setState(() {
            _libraryGateSubtitle = '后台同步中';
            _libraryGateBadge = nasSongs.isNotEmpty
                ? '${nasSongs.length} 首'
                : '本地为空';
          });
        }

        // 原子提交期间 watcher 只设置 pending；同步完成后统一重载稳定快照。
        _suppressIsarReloadDuringSync = true;
        _isarReloadPending = false;
        SynoSyncResult syncResult;
        DateTime lastGateProgressPaintAt = DateTime.fromMillisecondsSinceEpoch(
          0,
        );
        SynoSyncStage? lastGateProgressStage;
        try {
          syncResult = await engine.startBackgroundSync(
            bootstrapMode: isInitialBootSync,
            shouldContinue: syncContextCurrent,
            yieldForUi: _yieldForSynologySync,
            onProgress: (SynoSyncProgress progress) {
              if (!isInitialBootSync || !mounted || !syncContextCurrent()) {
                return;
              }

              final DateTime now = DateTime.now();
              final bool stageChanged = progress.stage != lastGateProgressStage;
              final bool terminalProgress =
                  progress.totalSongs > 0 &&
                  progress.writtenSongs >= progress.totalSongs;
              if (!stageChanged &&
                  !terminalProgress &&
                  now.difference(lastGateProgressPaintAt) <
                      const Duration(milliseconds: 420)) {
                return;
              }
              lastGateProgressPaintAt = now;
              lastGateProgressStage = progress.stage;

              final String subtitle = switch (progress.stage) {
                SynoSyncStage.probing => '正在读取曲库规模',
                SynoSyncStage.fetching => '正在下载歌曲资料',
                SynoSyncStage.writing => '正在建立本地资料库',
                SynoSyncStage.cleaning => '正在完成资料库校验',
                SynoSyncStage.completed => '正在准备主页',
                SynoSyncStage.failed => '同步失败，正在重试',
                SynoSyncStage.cancelled => '同步已暂停',
                SynoSyncStage.idle => '正在连接 Audio Station',
              };
              final int visibleDone = math.max(
                progress.fetchedSongs,
                progress.writtenSongs,
              );
              final String progressBadge = progress.totalSongs > 0
                  ? '$visibleDone / ${progress.totalSongs} 首'
                  : '首次同步中';
              _updateLibraryGateText(
                title: '资料库',
                subtitle: subtitle,
                badge: progressBadge,
              );
            },
          );
        } finally {
          _suppressIsarReloadDuringSync = false;
        }

        if (syncResult.cancelled || !syncContextCurrent()) {
          _isarReloadPending = false;
          syncError = 'sync_cancelled_route_transition';
          return;
        }
        if (!syncResult.success) {
          syncError = syncResult.message;
          _isarReloadPending = false;
          // 验证失败或事务回滚时保留上一次稳定快照，等待后续重试。
          return;
        }

        syncRemoteSongCount = syncResult.totalSongs;
        _initialRemoteReportedSongCount = syncResult.totalSongs;
        _isarReloadPending = false;
        await _reloadLocalLibraryFromIsar(
          reason: 'synology-sync-completed',
          force: true,
          showSectionGate: showSectionGates,
        );
        if (!syncContextCurrent()) {
          syncError = 'sync_cancelled_route_transition';
          return;
        }
        final Set<String> currentSynologySongIds = nasSongs
            .map((Map<String, String> song) => (song['id'] ?? '').trim())
            .where((String id) => id.isNotEmpty)
            .toSet();
        final List<String> removedArtworkUrls = previousSynologySongs
            .where(
              (NasSong song) =>
                  song.serviceName.trim().toLowerCase() ==
                      api.serviceName.trim().toLowerCase() &&
                  !currentSynologySongIds.contains(song.nasId),
            )
            .map((NasSong song) => song.coverUrl.trim())
            .where((String url) => url.isNotEmpty)
            .toSet()
            .toList(growable: false);
        if (removedArtworkUrls.isNotEmpty) {
          // A directory move can retire tens of thousands of image keys.
          // Their IDs are already absent from the committed view; disk cleanup
          // must not keep the library's syncing flag or recent albums waiting.
          unawaited(
            CoverCacheManager.invalidateArtworkMutation(
              staleUrls: removedArtworkUrls,
              transactionId:
                  'synology-pruned-artwork-$syncEpoch-'
                  '${DateTime.now().microsecondsSinceEpoch}',
            ).catchError((Object error, StackTrace stackTrace) {
              AppLogger.warning(
                '旧群晖封面清理失败',
                tag: 'HOME_SYNC',
                details: {'errorType': error.runtimeType.toString()},
                showInUi: false,
              );
            }),
          );
        }

        // 远端报告非空但账号级 Isar 提交后仍没有任何歌曲，说明写库、作用域
        // 或快照转换出现异常。此时继续保留全局门禁，不能展示“0 首”的假主页。
        if (syncRemoteSongCount > 0 && nasSongs.isEmpty) {
          syncError = 'synology_snapshot_commit_empty';
          TTDebugProbe.markCritical(
            'HOME/SYNO_BOOTSTRAP_COMMIT_EMPTY',
            data: <String, dynamic>{
              'remoteTotal': syncRemoteSongCount,
              'written': syncResult.writtenSongs,
              'databaseScope': MusicAccountScope.fromApi(api).storagePrefix,
              'identityHash': syncIdentity.hashCode,
            },
          );
          return;
        }
        _synologyFullReconcilePending = false;
        _lastSynologyFullSyncAt = DateTime.now();
        // 只有远端枚举、Isar 写入、快照回读和非空一致性校验全部通过后，才
        // 提交账号级 WatchDog 基线。失败时保留旧值，下一轮继续重试。
        SynologyLibraryProbe? committedProbe;
        try {
          committedProbe = await api.getLibraryChangeProbe();
        } catch (_) {}
        await _commitRemoteCountBaseline(
          api,
          syncResult.totalSongs,
          probe: committedProbe,
        );
        syncAuthoritative = true;
        syncConfirmedEmpty = syncRemoteSongCount == 0;

        // Reconcile the recent-album cache against the server only after the
        // full library commit, so stale pending albums disappear immediately.
        try {
          _clearRecentAlbumTargetedResolveCache();
          final remoteRecentAlbums = await api
              .refreshRecentlyAddedAlbumsFromNetwork(
                maxAlbums: 10000,
                forceRefresh: true,
                shouldContinue: syncContextCurrent,
              );
          if (remoteRecentAlbums != null && syncContextCurrent()) {
            _applyServerRecentlyAddedAlbumOrder(remoteRecentAlbums);
          }
        } catch (error, stackTrace) {
          TTDebugProbe.recordError(
            error,
            stackTrace,
            source:
                'HomeScreen/refreshSynologyRecentlyAddedAfterFullSync.nonFatal',
            fatal: false,
          );
        }
      } else {
        if (mounted && isInitialBootSync) {
          setState(() {
            _libraryGateSubtitle = '同步中';
            _libraryGateBadge = nasSongs.isNotEmpty
                ? '${nasSongs.length} 首'
                : '读取中';
          });
        }

        final List<Map<String, String>>? allSongs = await remoteSongFuture!;
        if (!syncContextCurrent()) {
          syncError = 'sync_cancelled_route_transition';
          return;
        }
        if (allSongs != null) {
          syncRemoteSongCount = allSongs.length;
          _initialRemoteReportedSongCount = syncRemoteSongCount;
          if (api is EmbyAPI) {
            await _applyEmbyLibrarySnapshot(
              api,
              allSongs,
              expectedIdentity: syncIdentity,
              reason: isInitialBootSync
                  ? 'emby-initial-sync'
                  : 'emby-background-sync',
              showRowGate: showSectionGates && !isInitialBootSync,
            );
            // Emby 的官方最近添加顺序已经在曲库同步开始时并发发起。
            // 这里提交本次同步的顺序；尚无本地歌曲的原生专辑保留待同步卡片。
            if (serverRecentAlbumFuture != null) {
              unawaited(() async {
                try {
                  final List<Map<String, String>>? remoteRecentAlbums =
                      await serverRecentAlbumFuture;
                  if (remoteRecentAlbums != null && syncContextCurrent()) {
                    _applyServerRecentlyAddedAlbumOrder(remoteRecentAlbums);
                  }
                } catch (error, stackTrace) {
                  TTDebugProbe.recordError(
                    error,
                    stackTrace,
                    source: 'HomeScreen/refreshEmbyRecentlyAdded.nonFatal',
                    fatal: false,
                  );
                }
              }());
            } else {
              unawaited(
                _refreshEmbyOfficialRecentAlbumOrder(
                  api,
                  expectedIdentity: syncIdentity,
                ),
              );
            }
            if (!syncContextCurrent()) {
              syncError = 'sync_cancelled_route_transition';
              return;
            }
          } else {
            // Map -> NasSong -> isolate -> Map 的旧链路会在 UI isolate 创建数万对象。
            // 直接把可发送的字符串 Map 交给 isolate，避免冷启动卡顿和高峰内存。
            final data = await compute(_processDataInIsolate, {
              'songs': allSongs,
              'sid': currentSid,
              'embyToken': embyToken,
            });
            if (!syncContextCurrent()) {
              syncError = 'sync_cancelled_route_transition';
              return;
            }

            final String authFingerprint =
                '${api.serviceName}|${api.account}|$currentSid';
            final bool presentationChanged =
                !_localLibraryPassFinished ||
                data.orderedPresentationSignature !=
                    _lastAppliedLocalPresentationSignature ||
                authFingerprint != _lastAppliedLocalAuthFingerprint;
            final bool songsChanged =
                presentationChanged &&
                !isInitialBootSync &&
                _songCollectionChanged(data.songs);
            if (songsChanged && showSectionGates) {
              _beginHomeLocalGate(_homeRecentAddedRowGateKey, label: '更新曲库');
            }

            if (mounted && presentationChanged) {
              await _waitForHomeRefreshCommitWindow(
                reason: 'network-library-${api.serviceName}',
              );
              if (!syncContextCurrent()) {
                syncError = 'sync_cancelled_route_transition';
                return;
              }
              final prepared = await TTHomeLibrarySnapshot.prepare(
                data.songs,
                shouldContinue: syncContextCurrent,
              );
              if (prepared == null || !syncContextCurrent()) {
                syncError = 'sync_cancelled_route_transition';
                return;
              }
              final bool rebuildRoot =
                  !_libraryGateHasOpenedOnce || !_libraryGateOpen || isLoading;
              _commitHomeState(
                () => _publishNetworkLibrary(data, prepared, authFingerprint),
                rebuildRoot: rebuildRoot,
                reason: 'network-library-${api.serviceName}',
              );
              if (songsChanged && showSectionGates) {
                _completeHomeLocalGate(_homeRecentAddedRowGateKey);
              }
            } else if (!presentationChanged) {
              _localLibraryPassFinished = true;
              _libraryGateBadge = '${nasSongs.length} 首';
              TTDebugProbe.mark(
                'HOME/LIBRARY_SNAPSHOT_NOOP',
                data: <String, dynamic>{
                  'service': api.serviceName,
                  'songs': data.songs.length,
                  'initial': isInitialBootSync,
                },
              );
            }

            // Navidrome 的 getAlbumList2(type=newest) 与全量曲库并发执行。
            // 必须等本地专辑已经重建后再提交顺序和 coverArt，避免先出现空卡片，
            // 同时保持最近添加区域不阻塞主页首屏。
            if (api is NavidromeAPI && serverRecentAlbumFuture != null) {
              unawaited(() async {
                try {
                  final List<Map<String, String>>? remoteRecentAlbums =
                      await serverRecentAlbumFuture;
                  if (remoteRecentAlbums != null && syncContextCurrent()) {
                    _applyServerRecentlyAddedAlbumOrder(remoteRecentAlbums);
                  }
                } catch (error, stackTrace) {
                  TTDebugProbe.recordError(
                    error,
                    stackTrace,
                    source: 'HomeScreen/refreshNavidromeRecentlyAdded.nonFatal',
                    fatal: false,
                  );
                }
              }());
            }
          }

          if (syncRemoteSongCount > 0 && nasSongs.isEmpty) {
            syncError = '${api.serviceName}_snapshot_commit_empty';
            TTDebugProbe.markCritical(
              'HOME/REMOTE_BOOTSTRAP_COMMIT_EMPTY',
              data: <String, dynamic>{
                'service': api.serviceName,
                'remoteTotal': syncRemoteSongCount,
                'identityHash': syncIdentity.hashCode,
              },
            );
            return;
          }
          syncAuthoritative = true;
          syncConfirmedEmpty = syncRemoteSongCount == 0;
          if (syncContextCurrent() && (api is EmbyAPI || api is NavidromeAPI)) {
            TTPlayer.instance.acceptServerPlayLibrarySnapshot(
              readStartedAtMicros: api is EmbyAPI
                  ? api.lastSongSnapshotReadStartedAtMicros
                  : (api as NavidromeAPI).lastSongSnapshotReadStartedAtMicros,
            );
          }
        } else {
          syncError = 'song_list_unavailable';
          debugPrint("【同步】曲库请求不可用，保留本地缓存并继续门禁恢复");
        }
      }
    } catch (e) {
      syncError = e.toString();
      debugPrint("【同步】引擎运行失败: $e");
    } finally {
      _isNasSyncing = false;
      if (currentAPI is SynologyAPI && _serverRecentAlbumOrderResolved) {
        _scheduleRecentAlbumTargetedResolve();
      }
      _resumeDeferredIsarReloadIfNeeded();
      if (syncError.isEmpty && syncAuthoritative) {
        _sessionLastLibrarySyncAt = DateTime.now();
        if (api is NativeFavoriteOrder &&
            api is! EmbyAPI &&
            syncContextCurrent()) {
          unawaited(TTPlayer.instance.refreshServerFavoriteOrder(api));
        }
      }
      if (isInitialBootSync) {
        _finishInitialRemoteSync(
          badge: nasSongs.isNotEmpty
              ? '${nasSongs.length} 首'
              : (syncAuthoritative && syncConfirmedEmpty ? '0 首' : '首次同步中'),
          error: syncError,
          authoritative: syncAuthoritative,
          confirmedEmpty: syncConfirmedEmpty,
          remoteSongCount: syncRemoteSongCount,
        );
      } else if (syncAuthoritative) {
        // 某个非首启刷新恰好完成了当前账号的第一份权威快照时，也允许它
        // 解锁门禁；这覆盖了首启请求与已有飞行任务合并的竞态。
        _initialRemoteSyncFinished = true;
        _initialRemoteSnapshotAuthoritative = true;
        _initialRemoteConfirmedEmpty = syncConfirmedEmpty;
        _initialRemoteReportedSongCount = syncRemoteSongCount;
        _sessionLibraryAuthoritativeEmpty = syncConfirmedEmpty;
        _sessionLibraryAuthoritativeSongCount = syncRemoteSongCount;
        _refreshLibraryGateState(
          title: '资料库',
          subtitle: '就绪',
          badge: nasSongs.isNotEmpty ? '${nasSongs.length} 首' : '0 首',
        );
      }
    }
  }

  void _resumePendingPlaylistCoverRefresh() {
    if (!_playlistCoverRefreshPending ||
        !mounted ||
        _isLocalPlaybackMode ||
        _immersiveRouteActive ||
        _heavyDetailRouteDepth > 0) {
      return;
    }
    _playlistCoverRefreshPending = false;
    unawaited(
      _fetchAndCachePlaylistCovers(
        currentAPI,
        List<Map<String, String>>.from(nasPlaylists),
        _accountScopedCachePrefix(currentAPI),
        expectedWorkEpoch: _backgroundWorkEpoch,
        expectedIdentity: _buildCurrentSessionIdentity(),
        onlyMissing: true,
      ).catchError((Object error, StackTrace stack) {
        AppLogger.warning(
          '歌单封面续补失败',
          tag: 'PLAYLIST-COVER',
          details: {'errorType': error.runtimeType.toString()},
        );
      }),
    );
  }

  Future<void> _fetchAndCachePlaylistCovers(
    MusicAPI api,
    List<Map<String, String>> playlists,
    String cachePrefix, {
    required int expectedWorkEpoch,
    required String expectedIdentity,
    bool allowSectionGate = false,
    bool onlyMissing = false,
  }) async {
    bool contextCurrent() {
      return mounted &&
          expectedWorkEpoch == _backgroundWorkEpoch &&
          expectedIdentity == _buildCurrentSessionIdentity() &&
          !_immersiveRouteActive &&
          _heavyDetailRouteDepth == 0;
    }

    bool cacheDirty = false;
    final Map<String, List<String>> stagedCoverCache = <String, List<String>>{
      for (final MapEntry<String, List<String>> entry
          in playlistCoverCache.entries)
        entry.key: entry.value,
    };
    final Set<String> validPlaylistIds = playlists
        .map((Map<String, String> p) => (p['id'] ?? '').trim())
        .where((String id) => id.isNotEmpty)
        .toSet();

    void releaseSectionGate() {
      if (mounted && expectedIdentity == _buildCurrentSessionIdentity()) {
        _playlistCoverRefreshPending = true;
        scheduleMicrotask(_resumePendingPlaylistCoverRefresh);
      }
      if (allowSectionGate) {
        _completeHomeLocalGate(_homePlaylistRowGateKey);
      }
    }

    if (!contextCurrent()) {
      releaseSectionGate();
      return;
    }
    _playlistCoverRefreshPending = false;

    final int beforeRemove = stagedCoverCache.length;
    stagedCoverCache.removeWhere((String id, List<String> _) {
      if (validPlaylistIds.contains(id) || id.startsWith('temp_')) return false;
      // 外接平台歌单的封面缓存不能被当前服务端官方歌单封面同步清理。
      if (_knownLinkedPlaylistIds.contains(id) ||
          id.startsWith('linked_') ||
          id.startsWith('spotify_') ||
          id.startsWith('apple_playlist_') ||
          id.startsWith('qq_') ||
          id.startsWith('netease_')) {
        return false;
      }
      return true;
    });
    if (stagedCoverCache.length != beforeRemove) {
      cacheDirty = true;
    }

    final bool needsPlaylistRowGate =
        allowSectionGate &&
        validPlaylistIds.any((String playlistId) {
          final List<String>? cached = stagedCoverCache[playlistId];
          return cached == null ||
              !cached.any((String url) => url.trim().isNotEmpty);
        });
    if (needsPlaylistRowGate) {
      _beginHomeLocalGate(_homePlaylistRowGateKey, label: '同步歌单');
    }

    // 网络仍按 4 个歌单一组限制并发，但结果只写入暂存 Map。所有批次完成后
    // 一次性切换引用，避免刷新期间每 4 个歌单触发主页重建和滚动掉帧。
    final targets = onlyMissing
        ? playlists
              .where((playlist) {
                final covers = stagedCoverCache[(playlist['id'] ?? '').trim()];
                return covers == null ||
                    !covers.any((url) => url.trim().isNotEmpty);
              })
              .toList(growable: false)
        : playlists;
    const int batchSize = 4;
    for (int i = 0; i < targets.length; i += batchSize) {
      if (!contextCurrent()) {
        releaseSectionGate();
        return;
      }

      final List<Map<String, String>> batch = targets
          .skip(i)
          .take(batchSize)
          .toList(growable: false);
      final Map<String, List<String>?> batchMutations =
          <String, List<String>?>{};

      List<String>? currentCovers(String playlistId) {
        if (batchMutations.containsKey(playlistId)) {
          return batchMutations[playlistId];
        }
        return stagedCoverCache[playlistId];
      }

      await Future.wait<void>(
        batch.map((Map<String, String> p) async {
          final String playlistId = (p['id'] ?? '').trim();
          if (playlistId.isEmpty) return;
          try {
            final String directCover = (p['coverUrl'] ?? '').trim();
            if (directCover.isNotEmpty) {
              final List<String> newCovers = List<String>.unmodifiable(
                _withFreshCoverSid(<String>[directCover]),
              );
              if (!listEquals(currentCovers(playlistId), newCovers)) {
                batchMutations[playlistId] = newCovers;
              }
              return;
            }

            final dynamic rawSongs = await api
                .getPlaylistSongs(playlistId)
                .timeout(const Duration(seconds: 12));
            if (rawSongs == null || !contextCurrent()) return;

            final List<Map<String, String>> songs = _normalizeSongList(
              rawSongs,
            );
            List<String> newCovers = _collectCanonicalPlaylistCoverUrls(
              songs,
              allowRawCoverFallbackWhenCanonicalEmpty: true,
            );

            if (newCovers.isEmpty && !_localLibraryPassFinished) {
              newCovers = _withFreshCoverSid(
                songs
                    .map(
                      (Map<String, String> song) =>
                          ((song['albumCoverUrl'] ?? '').trim().isNotEmpty
                                  ? song['albumCoverUrl']
                                  : song['coverUrl'])
                              ?.trim() ??
                          '',
                    )
                    .where((String cover) => cover.isNotEmpty)
                    .take(4)
                    .toList(growable: false),
              );
            }

            final List<String>? oldCovers = currentCovers(playlistId);
            if (newCovers.isEmpty) {
              if (oldCovers != null && oldCovers.isNotEmpty) {
                debugPrint(
                  '【主页歌单封面/保护】playlist=$playlistId 本轮未拿到有效封面，保留旧缓存 ${oldCovers.length} 张',
                );
                return;
              }
              if (stagedCoverCache.containsKey(playlistId) ||
                  batchMutations.containsKey(playlistId)) {
                batchMutations[playlistId] = null;
              }
              return;
            }

            final List<String> immutableCovers = List<String>.unmodifiable(
              newCovers,
            );
            if (!listEquals(oldCovers, immutableCovers)) {
              batchMutations[playlistId] = immutableCovers;
            }
          } catch (error, stackTrace) {
            TTDebugProbe.recordError(
              error,
              stackTrace,
              source: 'HomeScreen/fetchPlaylistCover.nonFatal',
              fatal: false,
              extra: <String, dynamic>{'playlistId': playlistId},
            );
            debugPrint('【主页歌单封面】playlist=$playlistId 更新失败: $error');
          }
        }),
        eagerError: false,
      );

      if (batchMutations.isNotEmpty) {
        for (final MapEntry<String, List<String>?> entry
            in batchMutations.entries) {
          final List<String>? covers = entry.value;
          if (covers == null) {
            stagedCoverCache.remove(entry.key);
          } else {
            stagedCoverCache[entry.key] = covers;
          }
        }
        cacheDirty = true;
      }

      // 只让出事件循环，不在批次之间提交 UI。
      if (i + batchSize < targets.length && contextCurrent()) {
        await Future<void>.delayed(const Duration(milliseconds: 8));
      }
    }

    if (!contextCurrent()) {
      releaseSectionGate();
      return;
    }

    if (cacheDirty) {
      playlistCoverCache = stagedCoverCache;
      _notifyPlaylistDataChanged();
      await TTBlobStore.writeJson(
        '${cachePrefix}_cache_playlist_covers',
        playlistCoverCache,
      );
      if (mounted && contextCurrent()) {
        _publishPlaylistSessionSnapshot(reason: 'playlist-covers-atomic');
      }
    }
    if (needsPlaylistRowGate) {
      _completeHomeLocalGate(_homePlaylistRowGateKey);
    }
  }

  String _normalizeRecentAlbumText(String value) {
    return TTAudioStationAlbumMerge.normalizeText(value);
  }

  String _localAlbumName(Map<String, dynamic> album) {
    return TTAudioStationAlbumMerge.albumNameOf(album);
  }

  String _localAlbumClassificationArtist(Map<String, dynamic> album) {
    return TTAudioStationAlbumMerge.albumClassificationArtistIdentityOf(album);
  }

  int _coerceRecentAlbumEpochMillis(dynamic raw) {
    final text = raw?.toString().trim() ?? '';
    if (text.isEmpty) return 0;
    final number = int.tryParse(text);
    if (number != null && number > 0) {
      // Synology WebAPI 常见为秒级 Unix 时间；客户端字段也可能已是毫秒。
      return number < 100000000000 ? number * 1000 : number;
    }
    return DateTime.tryParse(text)?.millisecondsSinceEpoch ?? 0;
  }

  int _localAlbumAddedTime(Map<String, dynamic> album) {
    var newest = 0;
    final songs = album['songs'];
    if (songs is! List) return newest;
    const keys = <String>[
      'addedAt',
      'added_at',
      'addedTime',
      'uploadTime',
      'uploadedAt',
      'createdAt',
      'dateCreated',
      // 故意不使用 modifiedAt/mtime：Audio Station 移动或后续修改文件时，
      // “最近添加”既有顺序不应改变。
    ];
    for (final raw in songs) {
      if (raw is! Map) continue;
      for (final key in keys) {
        final time = _coerceRecentAlbumEpochMillis(raw[key]);
        if (time > newest) newest = time;
      }
    }
    return newest;
  }

  List<Map<String, dynamic>> _computeRecentlyAddedAlbums() {
    if (_isLocalPlaybackMode) return nasAlbums;
    if (currentAPI is EmbyAPI ||
        (currentAPI is NavidromeAPI && _serverRecentAlbumOrderResolved)) {
      return serverRecentAlbumCards(_serverRecentAlbumOrder, nasSongs);
    }
    if (nasAlbums.isEmpty && !_serverRecentAlbumOrderResolved) {
      return <Map<String, dynamic>>[];
    }

    // 只有服务端明确给出最近添加顺序时才按服务端排序。
    // Synology：Audio Station Album.list；Emby：Items/Latest；
    // Navidrome：OpenSubsonic getAlbumList2(type=newest)。
    if (!_serverRecentAlbumOrderResolved) {
      final indexed = nasAlbums.asMap().entries.toList(growable: false);
      indexed.sort((a, b) {
        final timeCompare = _localAlbumAddedTime(
          b.value,
        ).compareTo(_localAlbumAddedTime(a.value));
        return timeCompare != 0 ? timeCompare : a.key.compareTo(b.key);
      });
      return indexed.map((entry) => entry.value).toList(growable: false);
    }

    // 官方仓库已经明确返回空集时，空集本身就是权威状态。旧实现因为只判断
    // List.isEmpty 会再次按本地时间排序，从而把已删除专辑完整复活。
    if (_serverRecentAlbumOrder.isEmpty) {
      return <Map<String, dynamic>>[];
    }

    final Map<String, List<int>> byAlbumId = <String, List<int>>{};
    final Map<String, List<int>> byName = <String, List<int>>{};
    final Map<String, List<int>> byNameAndArtist = <String, List<int>>{};
    for (var i = 0; i < nasAlbums.length; i++) {
      final Map<String, dynamic> album = nasAlbums[i];
      final Set<String> albumIds = TTAudioStationAlbumMerge.albumIdsOfAlbum(
        album,
      );
      for (final String albumId in albumIds) {
        byAlbumId.putIfAbsent(albumId, () => <int>[]).add(i);
      }

      final String name = _normalizeRecentAlbumText(_localAlbumName(album));
      if (name.isEmpty) continue;
      byName.putIfAbsent(name, () => <int>[]).add(i);
      final String artist = _localAlbumClassificationArtist(album);
      if (artist.isNotEmpty) {
        byNameAndArtist.putIfAbsent('$name|$artist', () => <int>[]).add(i);
      }
    }

    final Set<int> used = <int>{};
    final List<Map<String, dynamic>> ordered = <Map<String, dynamic>>[];

    int? firstUnused(Iterable<int>? candidates) {
      if (candidates == null) return null;
      for (final int index in candidates) {
        if (!used.contains(index)) return index;
      }
      return null;
    }

    int? onlyUnused(Iterable<int>? candidates) {
      if (candidates == null) return null;
      int? result;
      for (final int index in candidates) {
        if (used.contains(index)) continue;
        if (result != null) return null;
        result = index;
      }
      return result;
    }

    for (final Map<String, String> remote in _serverRecentAlbumOrder) {
      final String remoteAlbumId = (remote['albumId'] ?? remote['id'] ?? '')
          .trim();
      final String name = _normalizeRecentAlbumText(
        remote['albumName'] ?? remote['name'] ?? remote['album'] ?? '',
      );
      if (name.isEmpty && remoteAlbumId.isEmpty) continue;

      final String remoteArtist =
          TTAudioStationAlbumMerge.albumClassificationArtistIdentityOf(remote);

      // 最近添加顺序匹配也必须以“专辑名 + 专辑演出者”为第一身份。
      // albumId 可能因重新扫描、分碟或服务端异常复用而变化/冲突，绝不能
      // 覆盖 albumArtist 造成同名不同演出者串卡。
      int? match;
      if (name.isNotEmpty && remoteArtist.isNotEmpty) {
        match = firstUnused(byNameAndArtist['$name|$remoteArtist']);
      }

      if (match == null && remoteAlbumId.isNotEmpty) {
        final Iterable<int>? rawIdCandidates = byAlbumId[remoteAlbumId];
        final Iterable<int>? compatibleIdCandidates = rawIdCandidates?.where((
          int index,
        ) {
          final Map<String, dynamic> local = nasAlbums[index];
          final String localName = _normalizeRecentAlbumText(
            _localAlbumName(local),
          );
          final String localArtist = _localAlbumClassificationArtist(local);
          if (name.isNotEmpty && localName != name) return false;
          if (remoteArtist.isNotEmpty &&
              localArtist.isNotEmpty &&
              localArtist != remoteArtist) {
            return false;
          }
          return true;
        });
        // ID 只在兼容候选唯一时兜底；多个候选意味着元数据不足，禁止猜测。
        match = onlyUnused(compatibleIdCandidates);
      }

      if (match == null && name.isNotEmpty && remoteArtist.isEmpty) {
        // 只有同名候选唯一时才允许退化为纯专辑名匹配。存在多个 albumArtist
        // 时禁止猜测，否则远端 A 的顺序/封面可能被套到本地 B 的专辑卡上。
        match = onlyUnused(byName[name]);
      }

      if (match == null) {
        if (currentAPI is SynologyAPI) {
          // 本地曲库还没同步到这张新专辑。若定向解析已取回其歌曲，则用稳定
          // getsongcover 覆盖不可靠的 getcover(album_name) 封面，避免丢图；
          // 仍保留 recentRemotePending；点击时只读取这一张专辑的完整歌曲。
          final String targetedKey = name.isEmpty ? '' : '$name|$remoteArtist';
          final List<Map<String, String>>? targetedSongs = targetedKey.isEmpty
              ? null
              : _recentAlbumTargetedSongs[targetedKey];
          if (targetedSongs != null && targetedSongs.isNotEmpty) {
            final Map<String, dynamic> pending = <String, dynamic>{
              ...remote,
              'songs': targetedSongs,
              'recentRemotePending': true,
              'recentRemoteUnavailable': _recentAlbumTargetedRetry.hasFailure(
                targetedKey,
              ),
            };
            final String targetedCover = _firstSongCoverUrl(targetedSongs);
            if (targetedCover.isNotEmpty) {
              pending['coverUrl'] = targetedCover;
              pending['albumCoverUrl'] = targetedCover;
            }
            ordered.add(pending);
          } else {
            ordered.add(<String, dynamic>{
              ...remote,
              'songs': const <Map<String, String>>[],
              'recentRemotePending': true,
              'recentRemoteUnavailable': _recentAlbumTargetedRetry.hasFailure(
                targetedKey,
              ),
            });
          }
        }
        continue;
      }
      if (!used.add(match)) continue;
      final Map<String, dynamic> merged = Map<String, dynamic>.from(
        nasAlbums[match],
      );

      final bool localHasOptimisticCover =
          (merged['optimisticArtworkUrl']?.toString().trim().isNotEmpty ??
              false) ||
          (merged['coverRevision']?.toString().trim().isNotEmpty ?? false) ||
          (merged['artworkRemoved']?.toString().trim().toLowerCase() == 'true');
      final String optimisticLocalCover = localHasOptimisticCover
          ? _resolveHomeAlbumVisualCover(merged)
          : '';
      final String localCover =
          <String>[
                merged['albumCoverUrl']?.toString() ?? '',
                merged['coverUrl']?.toString() ?? '',
              ]
              .firstWhere(
                (String value) => value.trim().isNotEmpty,
                orElse: () => '',
              )
              .trim();
      final String remoteCover =
          <String>[
                remote['albumCoverUrl'] ?? '',
                remote['coverUrl'] ?? '',
                remote['coverFallbackUrl'] ?? '',
              ]
              .firstWhere(
                (String value) => value.trim().isNotEmpty,
                orElse: () => '',
              )
              .trim();

      final String remoteService =
          (remote['sourceService'] ??
                  remote['service'] ??
                  currentAPI.serviceName)
              .trim()
              .toLowerCase();
      final String coverPolicy = (remote['coverPolicy'] ?? '').trim();
      final String coverAuthority = (remote['coverAuthority'] ?? '')
          .trim()
          .toLowerCase();

      // 三端封面优先级必须按服务拆分：
      // 1. Emby Items/Latest 的 ImageTag 是权威版本，远端封面优先；
      // 2. Navidrome getAlbumList2 的 coverArt 是权威专辑资源，远端封面优先；
      // 3. Synology Album.list 只提供最近顺序。其 getcover(album_name) 在中文、
      //    群星、同名专辑与部分 DSM 上不稳定，本地 getsongcover(songId) 优先。
      final bool remoteCoverIsAuthoritative =
          coverAuthority == 'authoritative' ||
          coverPolicy == 'remote_album_preferred' ||
          remoteService == 'emby' ||
          remoteService == 'navidrome';
      final String selectedCover = localHasOptimisticCover
          ? optimisticLocalCover
          : remoteCoverIsAuthoritative
          ? (remoteCover.isNotEmpty ? remoteCover : localCover)
          : (localCover.isNotEmpty ? localCover : remoteCover);
      if (localHasOptimisticCover || selectedCover.isNotEmpty) {
        merged['coverUrl'] = selectedCover;
        merged['albumCoverUrl'] = selectedCover;
        if (localHasOptimisticCover) {
          merged.remove('albumCoverStableKey');
        }
      }

      for (final String key in <String>[
        'albumId',
        'coverArtId',
        'albumImageSourceId',
        'albumPrimaryImageTag',
        'albumCoverStableKey',
        'coverFallbackUrl',
        'coverAuthority',
        'coverPolicy',
        'coverSource',
        'dateCreated',
        'createdAt',
        'addedTime',
        'time',
        'uploadTime',
        'recentOrderEpochMs',
        'recentOrderRank',
        'recentOrderServerIndex',
        'recentOrderDirection',
        'recentOrderSortKey',
        'service',
        'sourceService',
      ]) {
        if (key == 'albumCoverStableKey' &&
            (localHasOptimisticCover ||
                (!remoteCoverIsAuthoritative && localCover.isNotEmpty))) {
          continue;
        }
        final String value = (remote[key] ?? '').trim();
        if (value.isNotEmpty) merged[key] = value;
      }
      if (currentAPI is SynologyAPI) {
        final Map<String, dynamic> projected =
            synologyRecentAlbumWithResolvedSongs(
              merged,
              _recentAlbumTargetedSongs[_recentAlbumTargetedKey(remote)],
            );
        if (localHasOptimisticCover &&
            (projected['coverRevision']?.toString().trim().isEmpty ?? true)) {
          projected['coverUrl'] = optimisticLocalCover;
          projected['albumCoverUrl'] = optimisticLocalCover;
          if (merged['optimisticArtworkUrl'] != null) {
            projected['optimisticArtworkUrl'] = merged['optimisticArtworkUrl'];
          }
          if (merged['coverRevision'] != null) {
            projected['coverRevision'] = merged['coverRevision'];
          }
          if (merged['artworkPending'] != null) {
            projected['artworkPending'] = merged['artworkPending'];
          }
          if (merged['artworkRemoved'] != null) {
            projected['artworkRemoved'] = merged['artworkRemoved'];
          }
          projected.remove('albumCoverStableKey');
        }
        ordered.add(projected);
      } else {
        ordered.add(merged);
      }
    }

    // A bounded Album.list window is authoritative for the cards it displays.
    return ordered;
  }

  List<Map<String, dynamic>> _getRecentlyAddedAlbums() {
    final identity = _buildCurrentSessionIdentity();
    if (_recentAlbumProjectionDirty ||
        _recentAlbumProjectionIdentity != identity) {
      _cachedRecentlyAddedAlbums = List<Map<String, dynamic>>.unmodifiable(
        currentAPI is SynologyAPI
            ? visibleSynologyRecentAlbums(
                _computeRecentlyAddedAlbums(),
                _serverRecentAlbumOrder,
              )
            : _computeRecentlyAddedAlbums(),
      );
      _recentAlbumProjectionIdentity = identity;
      _recentAlbumProjectionDirty = false;
      _recentAlbumProjection.replace(_cachedRecentlyAddedAlbums);
    }
    return _cachedRecentlyAddedAlbums;
  }

  List<Map<String, dynamic>> _getRecommendedAlbums() {
    _ensureHomeDerivedData();
    return _cachedRecommendedAlbums;
  }

  Future<void> _backgroundSyncCheck() async {
    if (_canOpenLibraryGate &&
        _sessionLibraryGateOpened &&
        _initialRemoteSyncFinished) {
      await _requestHomeRefresh();
      return;
    }
    if (!this._canRunBackgroundWork) return;

    setState(() {
      _initialRemoteSyncRunning = true;
      _initialRemoteSyncFinished = false;
      if (!_hasRenderableLibrarySnapshot) {
        _initialRemoteSnapshotAuthoritative = false;
        _initialRemoteConfirmedEmpty = false;
        _initialRemoteReportedSongCount = -1;
      }
      _libraryGateTitle = '资料库';
      _libraryGateSubtitle = _libraryGateHasOpenedOnce ? '后台同步中' : '同步中';
      _libraryGateBadge = nasSongs.isNotEmpty ? '${nasSongs.length} 首' : '准备中';
      _lastLibraryBootError = '';
    });
    _suppressHomeLocalGates(
      reason: 'initial-background-sync-start',
      quietWindow: _homeLocalGateAfterGlobalQuietWindow,
    );

    try {
      if (!await _ensureApiReadyForNetwork('backgroundSyncCheck')) {
        _finishInitialRemoteSync(error: 'api_not_ready');
        return;
      }

      // 收藏作用域已在真实鉴权后的 bindAuthenticatedOnlineSession 中完成绑定。
      // 禁止在后台再次从全局偏好推算账号，否则账号切换期间可能重新载入旧收藏。

      // _silentSyncNAS 内部统一负责一次登录和后续同步。旧逻辑在这里先 login，
      // 随后又在 _silentSyncNAS 中 login，导致同一次启动重复鉴权和门禁延长。
      await _silentSyncNAS(isInitialBootSync: true);
    } catch (e) {
      debugPrint('后台同步检查失败: $e');
      _finishInitialRemoteSync(error: e.toString());
    }
  }

  Future<void> _manualRefresh() async {
    if (!_ensureHomeInteractive()) return;

    if (widget.platformAccount == null) {
    _homeRecommendationGeneration++;
    _homeDataUpdateTrigger.value = _homeDataUpdateTrigger.value + 1;
    }

    HapticFeedback.mediumImpact();
    TTDebugProbe.markStage(
      'HOME/MANUAL_REFRESH_REQUESTED',
      data: <String, dynamic>{
        'localMode': _isLocalPlaybackMode,
        'songs': nasSongs.length,
        'playlists': nasPlaylists.length,
      },
      flushMainLog: false,
    );

    final platform = widget.platformAccount;
    if (platform == null || platform.platform == TTMusicPlatform.netease) {
      final featured =
          platform?.featuredController ?? TTNeteaseFeaturedController.instance;
      unawaited(featured.refreshSelected(force: true));
    }
    if (_isLocalPlaybackMode) {
      if (_localLibraryMutationBusy) return;
      _localLibraryMutationBusy = true;
      try {
        // homeDetached 会在顶部动画完全收回后才调用本方法，因此这里不再
        // 叠加 endOfFrame + 固定延迟，避免两套可见时序互相等待。
        await _localLibrary.refreshWatchedFolders(source: '下拉刷新本地资料库');
        if (mounted) {
          await _applyLocalLibrarySnapshot(reason: 'manual-refresh');
        }
      } catch (error, stackTrace) {
        AppLogger.error(
          '本地资料库刷新失败',
          tag: 'LOCAL_PLAYER',
          error: error,
          stackTrace: stackTrace,
        );
        if (mounted) _showHomeLibraryToast('本地资料库刷新失败');
      } finally {
        _localLibraryMutationBusy = false;
      }
      HapticFeedback.lightImpact();
      return;
    }

    // 主页榜单现由当前页面唯一拥有；手动刷新时并行触发 SWR，
    // 不让第三方榜单网络延迟占住主资料库刷新事务。
    if (platform != null) {
      unawaited(platform.refreshDiscovery().catchError((Object _) {}));
    } else {
      unawaited(TTHomeChartHub.instance.ensureLoaded(forceRefresh: true));
    }

    // stale-while-revalidate：旧数据和播放状态始终保留。该 Future 可以很长，
    // 但 TTSliverNetworkRefreshController.homeDetached 只把它作为后台单飞任务，
    // 不再用它占住顶部刷新控件的动画生命周期。
    await _enqueueCommercialHomeRefresh(
      reason: 'home-manual-refresh',
      forceLinkedPlaylists: true,
      allowDestructivePlaylistEmpty: true,
    );

    HapticFeedback.lightImpact();
  }

  GlobalKey<NavigatorState> _navigatorKeyForTab(int index) {
    switch (index) {
      case _aiTab:
        return _aiNavKey;
      case 1:
        return _searchNavKey;
      case 0:
      default:
        return _homeNavKey;
    }
  }

  TTNavigationObserver _navigatorObserverForTab(int index) {
    switch (index) {
      case _aiTab:
        return _aiNavObserver;
      case 1:
        return _searchNavObserver;
      case 0:
      default:
        return _homeNavObserver;
    }
  }

  GlobalKey<NavigatorState> get _activeNavigatorKey =>
      _navigatorKeyForTab(_currentTabIndex);

  TTNavigationObserver get _activeTopBarNavigatorObserver =>
      _navigatorObserverForTab(_currentTabIndex);

  String? get _activeNestedRouteName =>
      _activeTopBarNavigatorObserver.currentRouteName;

  /// MV 歌词预览专用的“严格栈顶关闭”通道。
  ///
  /// 只有调用方给出的 routeName 与当前激活 Navigator 的真实栈顶完全一致时才 pop。
  /// 这样歌词开关不会因为 MVDrawer 位于最外层 Stack 而误关 Root Navigator、设置页
  /// 或其它详情页，也不会依赖延时 bool 猜测页面是否已经关闭。
  bool _popActiveNestedRouteIfMatches(String routeName) {
    if (!_ensureHomeInteractive(toast: false)) return false;
    final String safeRouteName = routeName.trim();
    if (safeRouteName.isEmpty) return false;

    final TTNavigationObserver observer = _activeTopBarNavigatorObserver;
    if (observer.currentRouteName != safeRouteName) return false;

    final NavigatorState? navigator = _activeNavigatorKey.currentState;
    if (navigator == null || !navigator.canPop()) return false;

    navigator.pop();
    // didPop 会在同一导航事务里更新 observer；这里额外请求一次 chrome 同步，
    // 让 MV 歌词按钮无需等待其它业务事件即可从绿色开启态恢复。
    _notifyTopBarNavigationChanged();
    return true;
  }

  bool get _activeNavigatorCanPop {
    final nav = _activeNavigatorKey.currentState;
    return nav != null && nav.canPop();
  }

  bool get _topBarCanGoBack => _navigationHistory.canGoBack;
  bool get _topBarCanGoForward => _navigationHistory.canGoForward;

  bool get _isHomeRootVisible =>
      _currentTabIndex == 0 && _homeNavObserver.routesAboveRoot.isEmpty;

  void _dismissGlobalSearchPanel() {
    ++_searchNavigationRevision;
    TTSearchPanelDismissal.dismiss(_globalSearchController);
    _globalSearchFocusNode.unfocus();
  }

  void _scheduleGlobalSearchFocus() {
    final revision = _searchNavigationRevision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          revision == _searchNavigationRevision &&
          (_homeRootRoute?.isCurrent ?? true)) {
        _globalSearchFocusNode.requestFocus();
      }
    });
  }

  void _notifyTopBarNavigationChanged() {
    if (!mounted) return;
    final visit = _activeNestedRouteName == TTAiChatPage.routeName
        ? _activeTopBarNavigatorObserver
              .routesFromNameToTop(TTAiChatPage.routeName)
              .lastOrNull
        : null;
    if (!identical(visit, _aiWorkspaceVisit)) {
      ++_deskIntentRevision;
      _aiWorkspaceVisit = visit;
      _aiWorkspaceRail = null;
    }
    // Keep the final lyric geometry until its reverse reveal has finished.
    // Panel preferences themselves are untouched and restore on return.
    _lyricsContentExpanded.value =
        (_activeNestedRouteName?.startsWith('EmbeddedLyricScreen_') ?? false) ||
        _mvLyricsRoute?.animation?.status == AnimationStatus.reverse;

    final homeVisible = _isHomeRootVisible;
    if (homeVisible && !_navigationChrome.value.$5) {
      unawaited(
        widget.platformAccount
            ?.refreshNativeHome(onlyIfStale: true)
            .catchError((Object _) {}),
      );
    }
    _navigationChrome.value = (
      _currentTabIndex,
      _topBarCanGoBack,
      _topBarCanGoForward,
      _activeNestedRouteName,
      homeVisible,
    );
  }

  @override
  void didPushNext() {
    _homeScrollToTopAnimation.cancel();
    _dismissGlobalSearchPanel();
  }

  @override
  void didPopNext() {
    _dismissGlobalSearchPanel();
    final revision = _searchNavigationRevision;
    // Navigator restores the previous route's focus after didPopNext. Clear
    // that automatic restoration before it can reopen the search overlay.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && revision == _searchNavigationRevision) {
        _dismissGlobalSearchPanel();
      }
    });
    // Full-screen player uses the root navigator. Only reset when returning
    // to home itself, rather than to a detail page or another top-level tab.
    if (_currentTabIndex == 0 && _homeNavObserver.routesAboveRoot.isEmpty) {
      _scrollHomeToTop();
    }
  }

  void _scrollHomeToTop() {
    if (!mounted) return;
    _homeScrollToTopAnimation.cancel();
    ttResetHomeScrollToTop(_homeScrollController);
    ttUpdateProfileCollapseProgress(_homeProfileCollapseProgress, 0);
  }

  void _switchTopLevelTab(
    int index, {
    bool focusSearch = false,
    bool recordHistory = true,
  }) {
    if (!mounted || index < 0 || index > _aiTab) return;
    _dismissGlobalSearchPanel();
    if (recordHistory) {
      _navigationHistory.visitTab(index);
      if (focusSearch) {
        _scheduleGlobalSearchFocus();
      }
      return;
    }
    final int previousIndex = _currentTabIndex;

    // 同 Tab 再次点击时直接在本帧完成根路由归位。旧实现把 popUntil 放到
    // post-frame，导致下载页/详情页先参与一帧绘制再开始反向动画。
    if (previousIndex == index) {
      if (index == 0) _scrollHomeToTop();
      _notifyTopBarNavigationChanged();
      if (focusSearch) {
        _scheduleGlobalSearchFocus();
      }
      return;
    }

    if (previousIndex == 0) _homeScrollToTopAnimation.cancel();

    // 在 Offstage 的主页重新显示前同步归零；尚未挂载时由初始位置 0 接管，
    // 不恢复 PageStorage 的旧位置，也不追加首帧后的滚动动画。
    if (index == 0) _scrollHomeToTop();

    setState(() => _currentTabIndex = index);
    if (index != _aiTab) _persistHomeTabPreference(index);
    if (focusSearch) _scheduleGlobalSearchFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _notifyTopBarNavigationChanged();
    });
  }

  void _selectTopLevelTab(
    int index, {
    bool focusSearch = false,
    bool animateHomeReselect = false,
  }) {
    if (!_ensureHomeInteractive()) return;

    // 顶栏主页按钮只有在已经显示主页根内容时才播放回顶动画。
    // 详情页返回、跨 Tab 返回及手机底栏仍走同步归零路径。
    if (animateHomeReselect &&
        index == 0 &&
        _currentTabIndex == 0 &&
        !_activeNavigatorCanPop) {
      _homeScrollToTopAnimation.start(
        disableAnimations: MediaQuery.disableAnimationsOf(context),
      );
      return;
    }

    _switchTopLevelTab(index, focusSearch: focusSearch, recordHistory: true);
  }

  Future<void> _topBarBack() async {
    if (!mounted || !_ensureHomeInteractive(toast: false)) return;
    _dismissGlobalSearchPanel();
    if (_currentTabIndex == _aiTab && _aiNavObserver.routesAboveRoot.isEmpty) {
      final root = _aiNavObserver
          .routesFromNameToTop(TTAiChatPage.routeName)
          .firstOrNull;
      if (root?.popDisposition == RoutePopDisposition.doNotPop) {
        root!.onPopInvokedWithResult(false, null);
        return;
      }
    }
    await _navigationHistory.back();
    _notifyTopBarNavigationChanged();
  }

  Future<void> _topBarForward() async {
    if (!_ensureHomeInteractive(toast: false)) return;
    _dismissGlobalSearchPanel();
    await _navigationHistory.forward();
    _notifyTopBarNavigationChanged();
  }

  void _onHistoryRouteReplay(Route<dynamic> route) {
    final name = route.settings.name;
    if (!(name ?? '').startsWith('AllSongsScreen_') &&
        !(name ?? '').startsWith('LibraryDetailScreen_')) {
      return;
    }
    _enterHeavyDetailRoute(name);
    unawaited(route.popped.then<void>((_) => _leaveHeavyDetailRoute(name)));
  }

  bool get _isDownloadsRouteVisible =>
      _activeTopBarNavigatorObserver.currentRouteName == 'TTDownloadsScreen';

  void _openAiFromTopBar() {
    if (_activeNestedRouteName == TTAiChatPage.routeName) return;
    _selectTopLevelTab(_aiTab);
  }

  Iterable<String> _aiAvailablePages() sync* {
    if (!mounted || !_ensureHomeInteractive(toast: false)) return;
    for (final page in TTAiAppAccess.pages) {
      if (_isLocalPlaybackMode &&
          const {
            'sources',
            'profile',
            'updates',
            'favorites',
            'cache',
            'library_settings',
            'create_playlist',
            'import_playlist',
            'export_playlist',
          }.contains(page))
        continue;
      if (!_isLocalPlaybackMode &&
          const {'local_files', 'local_folder'}.contains(page))
        continue;
      if (page == 'create_playlist' &&
          !currentAPI.capabilities.canCreatePlaylist)
        continue;
      if (page == 'import_playlist' && !_canImportPlaylist) continue;
      if (page == 'mv' && !globalEnableMvDrawer.value) continue;
      if (page == 'now_playing' && !TTPlayer.instance.hasActiveSong) continue;
      if (const {'mini_player', 'island'}.contains(page) &&
          !TTDesktopPlayerHost.supported)
        continue;
      if (page == 'lyrics_settings' &&
          !(Platform.isWindows || Platform.isMacOS || Platform.isLinux))
        continue;
      yield page;
    }
  }

  Future<void> _focusAiDestination() async {
    if (Platform.isWindows) {
      if (await windowManager.isMinimized()) await windowManager.restore();
      if (!await windowManager.isVisible()) await windowManager.show();
      await windowManager.focus();
    }
    if (!mounted ||
        !_ensureHomeInteractive(toast: false) ||
        !(_homeRootRoute?.isCurrent ?? true)) {
      throw const TTAiException('请先返回主窗口并关闭正在操作的弹窗。');
    }
  }

  Future<void> _openAiSongWorkflow(
    String kind,
    Map<String, String> song,
  ) async {
    final session = _buildCurrentSessionIdentity();
    await _focusAiDestination();
    if (!mounted || session != _buildCurrentSessionIdentity())
      throw const TTAiException('账号已切换，未打开歌曲操作。');
    switch (kind) {
      case 'download':
        unawaited(
          showTTNetworkMusicDownloadDialog(context: context, song: song),
        );
      case 'edit_tags':
        if (_isLocalPlaybackMode ||
            !currentAPI.capabilities.canApplySongTagEdit)
          throw const TTAiException('当前服务不支持此标签编辑入口。');
        unawaited(SongDetailEditor.showSingle(context, song: song));
      case 'share':
        if (_isLocalPlaybackMode && !TTShareHelper.hasOfficialSongPage(song)) {
          throw const TTAiException('本地歌曲没有可分享的服务端链接。');
        }
        unawaited(TTShareHelper.shareSong(context, song));
      default:
        throw const TTAiException('歌曲操作尚未接入。');
  }
  }

  Future<void> _openAiApplicationPage(String page) async {
    final session = _buildCurrentSessionIdentity();
    await _focusAiDestination();
    if (!mounted ||
        session != _buildCurrentSessionIdentity() ||
        !_aiAvailablePages().contains(page)) {
      throw const TTAiException('音乐库正在加载或主窗口不可用，请稍后重试。');
    }
    final section = TTSettingsDestination.values
        .where((item) => item.id == page)
        .firstOrNull;
    if (section != null) {
      _nestedPush(
        context,
        MusicSettingsScreen(
          localPlaybackMode: _isLocalPlaybackMode,
          section: section,
        ),
        routeName: 'MusicSettings_${section.id}',
      );
      return;
    }
    final light = globalLightMode.value;
    switch (page) {
      case 'home':
        _selectTopLevelTab(0);
      case 'browse':
        _selectTopLevelTab(1);
      case 'settings':
        _openSettingsInsideContent();
      case 'downloads':
        _openDownloadsFromTopBar();
      case 'library':
        _openAllLibrarySongs();
      case 'library_management':
        _openLibraryManagement(context);
      case 'search':
        _openSearchFromTopBar();
      case 'queue':
        _openGlobalQueuePanel();
      case 'lyrics_settings':
        _openDesktopLyricsSettingsFromSatellite();
      case 'now_playing':
        final player = TTPlayer.instance;
        final mode = await NowPlayingScreen.loadCoverMode();
        if (!mounted ||
            !player.hasActiveSong ||
            session != _buildCurrentSessionIdentity())
          throw const TTAiException('播放状态已变化，请重试。');
        final screen = TTArtistNavigationScope(
          spokenActions: _playingSpokenActions,
          onNestedPush: (page, name) => _nestedPush(context, page, routeName: name),
          child: NowPlayingScreen(
          playlist: player.playlist,
          startIndex: player.currentIndex.value,
          initialCoverMode: mode,
          onNestedPush: (page, routeName) =>
              _nestedPush(context, page, routeName: routeName),
          onQueueHandoff: (page, routeName) =>
              _nestedPush(context, page, routeName: routeName),
        ));
        unawaited(
          Navigator.of(context, rootNavigator: true).push(
            TTImmersiveRouteController.buildPageRoute<void>(
              pageBuilder: (_, _, _) => screen,
            ),
          ),
        );
      case 'mini_player':
        await TTDesktopPlayerHost.instance.open(TTDesktopPlayerMode.mini);
      case 'island':
        await TTDesktopPlayerHost.instance.open(TTDesktopPlayerMode.island);
      case 'mv':
        _setMvPanelOpen(true);
      case 'history':
        _openRecentPlaybackBrowse();
      case 'playlists':
        _openHomePlaylistsBrowse(context);
      case 'favorites':
        await _openHomePlaylist(context, _buildGlobalLikedPlaylistNode());
      case 'artists':
        _openHomeArtistsBrowse(context);
      case 'albums':
        _openHomeAlbumsBrowse(
          context,
          title: '全部专辑',
          albums: () => nasAlbums,
          routeName: 'AllAlbumsScreen_所有专辑',
        );
      case 'charts':
        _openHomeChartsBrowse(context);
      case 'network_playlists':
        _openNetworkPlaylistsBrowse(context);
      case 'updates':
        _openArtistUpdatesFromTopBar(
          light,
          light ? kTTLightInk : Colors.white,
          light ? kTTLightInkSecondary : Colors.white54,
          light ? kTTLightAccent : const Color(0xff1db954),
        );
      case 'profile':
        _nestedPush(
          context,
          UserProfileScreen(isLight: light),
          routeName: 'UserProfileScreen',
        );
      case 'sources':
        PlatformManagerUI.show(context);
      case 'create_playlist':
        unawaited(_createSidebarPlaylist());
      case 'import_playlist':
        unawaited(_openPlaylistTransfer(false));
      case 'export_playlist':
        unawaited(_openPlaylistTransfer(true));
      case 'local_files':
        unawaited(_pickLocalFiles());
      case 'local_folder':
        unawaited(_pickLocalFolder());
      case 'themes':
        _nestedPush(
          context,
          const TTPlaybackThemeGallery(),
          routeName: 'TTPlaybackThemeGallery',
        );
      case 'cache':
        _nestedPush(
          context,
          const StorageSettingsScreen(),
          routeName: 'StorageSettingsScreen',
        );
      case 'developer':
        _nestedPush(
          context,
          const DeveloperSettingsScreen(),
          routeName: 'DeveloperSettingsScreen',
        );
      default:
        throw const TTAiException('该页面尚未接入。');
    }
  }

  void _openDownloadsFromTopBar() {
    if (!_ensureHomeInteractive()) return;
    if (_isDownloadsRouteVisible) {
      HapticFeedback.selectionClick();
      return;
    }
    _globalSearchFocusNode.unfocus();
    _nestedPush(
      context,
      const TTDownloadsScreen(),
      routeName: 'TTDownloadsScreen',
    );
  }

  void _openSearchFromTopBar({bool focusSearch = true}) {
    if (!mounted || !_ensureHomeInteractive()) return;
    ++_searchNavigationRevision;
    if (focusSearch) TTSearchPanelActivation.open(_globalSearchController);
  }

  void _topBarSearchChanged(String query) {
    // The shared controller drives search without visiting or resetting a tab.
  }

  void _openArtistUpdatesFromTopBar(
    bool isLight,
    Color mainText,
    Color subText,
    Color accentColor,
  ) {
    if (!_ensureHomeInteractive()) return;

    if (widget.platformAccount?.platform == TTMusicPlatform.netease) {
      _nestedPush(
        context,
        _homeCategoryBody(
          const TTHomeSelection(TTHomeCategory.music, following: true),
        ),
        routeName: 'NeteaseFollowedReleases',
      );
      return;
    }

    final page = ArtistUpdatesScreen(
      globalSongs: nasSongs,
      onOpenPodcasts: () => _openSpokenBrowse(TTSpokenKind.podcast),
      isLight: isLight,
      mainText: mainText,
      subText: subText,
      accentColor: accentColor,
    );
    _nestedPush(context, page, routeName: 'ArtistUpdatesScreen');
  }

  void _toggleHistoryFromTopBar(bool isLargeScreen) {
    if (!_ensureHomeInteractive()) return;

    // 商业级输入合并：部分桌面/电视焦点组件会把同一次指针操作同时
    // 派发给焦点层和内部 GestureDetector。短窗口内只接受一次切换。
    final DateTime now = DateTime.now();
    if (now.difference(_lastHistoryToggleAt) <
        const Duration(milliseconds: 220)) {
      return;
    }
    _lastHistoryToggleAt = now;

    final GlobalHistoryManager manager = GlobalHistoryManager.instance;
    if (!manager.isCurrentDrawerHost(_historyDrawerHostOwner)) return;
    if (manager.showHistoryDrawer.value && _narrowHistoryExpanded) {
      setState(() => _narrowHistoryExpanded = false);
    }

      manager.toggleHistoryDrawerForHost(_historyDrawerHostOwner);
  }

  void _setGlobalQueuePanelVisible(bool visible) {
    if (!mounted || _showGlobalQueuePanel == visible) return;
    setState(() => _showGlobalQueuePanel = visible);
  }

  void _closeGlobalQueuePanelOnly() {
    // 这里只关闭队列覆盖层，绝不改写 GlobalMvManager.showMvDrawer。
    // 因此 MV 在队列打开前处于开启状态时，队列退出后会自然恢复。
    _setGlobalQueuePanelVisible(false);
  }

  void _setMvPanelOpen(bool open) {
    if (!_ensureHomeInteractive()) return;
    _collapseAiDesk();
    if (open) {
    _batchPanel.dismiss();
      _closeGlobalQueuePanelOnly();
      if (_narrowHistoryExpanded) {
        setState(() => _narrowHistoryExpanded = false);
      }
    }
    GlobalMvManager.instance.setShowMvDrawer(open);
  }

  void _toggleGlobalQueuePanel() {
    if (!_ensureHomeInteractive() || !mounted) return;
    _collapseAiDesk();
    final wasBatchVisible = _batchPanel.visible.value;
    _batchPanel.dismiss();

    // 队列与 MV 可以保留各自独立的“开启状态”。队列显示时只在布局层
    // 暂时遮蔽 MV，不再改写 GlobalMvManager 的 MV 可见状态。
    _setGlobalQueuePanelVisible(wasBatchVisible || !_showGlobalQueuePanel);
  }

  void _openGlobalQueuePanel() {
    _collapseAiDesk();
    if (!_ensureHomeInteractive() || !mounted) return;
    _batchPanel.dismiss();
    _setGlobalQueuePanelVisible(true);
  }

  // All nested detail pages use the same opaque surface and immediate switch.
  // The host's side panels, top bar and mini player stay outside this route.
  Route<dynamic> _buildContentRoute(Widget child, {String? routeName}) {
    if (child is LyricScreen &&
        (routeName ?? '').startsWith('EmbeddedLyricScreen_')) {
      final preview = _mvLyricsPreviewKey.currentContext?.findRenderObject();
      final route = TTMvLyricsRoute<dynamic>(
        page: child,
        name: routeName,
        sourceWidth: preview is RenderBox && preview.hasSize
            ? preview.size.width
            : TTMvLyricsRoute.previewWidth,
        onInstalled: (installed) {
          _mvLyricsRoute = installed;
          installed.animation?.addStatusListener((status) {
            if (mounted &&
                _mvLyricsRoute == installed &&
                status == AnimationStatus.dismissed) {
              _notifyTopBarNavigationChanged();
            }
          });
          unawaited(
            installed.completed.then((_) {
              if (!mounted || _mvLyricsRoute != installed) return;
              _notifyTopBarNavigationChanged();
              // Restore panel geometry in the lyric route's final frame.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _mvLyricsRoute == installed) {
                  _mvLyricsRoute = null;
                }
              });
            }),
          );
        },
      );
      return route;
    }
    return TTPageRoute<dynamic>(
      settings: RouteSettings(name: routeName),
      pageBuilder: (_, __, ___) => child,
    );
  }

  Future<void> _toggleFullscreenLyrics() async {
    if (!mounted || !_ensureHomeInteractive()) return;
    final navigator = _activeNavigatorKey.currentState;
    if (navigator == null) return;
    final route = _mvLyricsRoute;
    if (route?.navigator == navigator && route?.animation?.isAnimating == true) {
      return;
    }
    final currentRoute = _activeNestedRouteName;
    if (currentRoute == TTMvLyricsRoute.routeName) {
      _popActiveNestedRouteIfMatches(TTMvLyricsRoute.routeName);
      return;
    }

    final manager = GlobalMvManager.instance;
    if (manager.isVideoMode) {
      try {
        await manager.closePictureInPicture();
      } catch (_) {
        if (mounted) _showHomeLibraryToast('暂时无法打开全屏歌词，请重试');
        return;
      }
      if (!mounted ||
          _activeNavigatorKey.currentState != navigator ||
          _activeNestedRouteName != currentRoute) {
        return;
      }
    }
    final Map<String, String>? song =
        TTPlayer.instance.currentSongSignal.value ??
        TTPlayer.instance.safeCurrentSong;
    if (song == null || song.isEmpty) return;

    _nestedPush(
      context,
      MvLyricCard.fullscreenPage(song),
      routeName: TTMvLyricsRoute.routeName,
    );
  }

  void _openSettingsInsideContent() {
    if (!_ensureHomeInteractive()) return;
    _nestedPush(
      context,
      MusicSettingsScreen(localPlaybackMode: _isLocalPlaybackMode),
      routeName: 'MusicSettingsScreen',
    );
  }

  /// 桌面歌词控制条上的齿轮。走内容区嵌套导航，与从设置页进入时同一个页面；
  /// 同名路由防护保证连点不会叠两层。
  void _openDesktopLyricsSettingsFromSatellite() {
    if (!mounted) return;
    _nestedPush(
      context,
      const TTDesktopLyricsSettingsScreen(),
      routeName: 'TTDesktopLyricsSettingsScreen',
    );
  }

  void _enterHeavyDetailRoute(String? routeName) {
    _heavyDetailResumeTimer?.cancel();
    _heavyDetailRouteDepth++;
    if (_heavyDetailRouteDepth != 1) return;

    // 记录进入详情页前的歌单业务版本。详情页中的重命名、删除、清理失效曲目、
    // 批量编辑等操作都会通过 globalPlaylistMutationRevision 广播。
    // 返回时只有版本真正变化，才需要做一次歌单结构轻量对账。
    _heavyDetailPlaylistRevisionAtEntry = globalPlaylistMutationRevision.value;

    // 立即使主页旧同步结果失效。详情页使用自己的稳定快照，主页无需继续在
    // 后台 setState/重建数万首曲库与封面区域。
    ++_backgroundWorkEpoch;
    _artistAvatarPrefetchDebounce?.cancel();
    TTDebugProbe.markCritical(
      'HOME/HEAVY_DETAIL_ROUTE_ENTER',
      data: <String, dynamic>{
        'route': routeName ?? '',
        'epoch': _backgroundWorkEpoch,
        'songs': nasSongs.length,
        'syncing': _isNasSyncing,
        'playlistRevision': _heavyDetailPlaylistRevisionAtEntry,
      },
    );
  }

  void _leaveHeavyDetailRoute(String? routeName) {
    if (_heavyDetailRouteDepth > 0) _heavyDetailRouteDepth--;
    if (_heavyDetailRouteDepth > 0 || !mounted) return;
    _resumeDeferredIsarReloadIfNeeded();
    _resumePendingPlaylistCoverRefresh();
    _resumePlatformFavoriteRefresh();

    final int currentPlaylistRevision = globalPlaylistMutationRevision.value;
    final bool playlistMutated =
        currentPlaylistRevision != _heavyDetailPlaylistRevisionAtEntry;
    final bool needsPlaylistReconcile =
        playlistMutated || _playlistRemoteRefreshPending;

    TTDebugProbe.mark(
      'HOME/HEAVY_DETAIL_ROUTE_LEAVE',
      data: <String, dynamic>{
        'route': routeName ?? '',
        'epoch': _backgroundWorkEpoch,
        'songs': nasSongs.length,
        'playlistRevisionAtEntry': _heavyDetailPlaylistRevisionAtEntry,
        'playlistRevisionNow': currentPlaylistRevision,
        'playlistMutated': playlistMutated,
        'playlistRefreshPending': _playlistRemoteRefreshPending,
      },
    );

    _heavyDetailResumeTimer?.cancel();

    // Audio Station/DS audio 在普通页面返回时只恢复已有视图，不会重新枚举全部歌单、
    // 最近添加专辑与完整曲库。旧实现无条件调用 _silentSyncNAS()，会依次触发：
    // 1. 每个歌单的歌曲读取与封面补齐；
    // 2. 最近添加专辑全分页；
    // 3. SynoSyncEngine 扫描 2 万+ 曲库；
    // 4. Isar 与全字搜索索引重复重建。
    //
    // 现在普通返回完全零网络请求。只有详情页确实修改过歌单，或修改广播在页面
    // 被遮挡期间尚未完成，才在反向路由动画结束后执行“歌单列表轻量对账”。
    if (!needsPlaylistReconcile) {
      _playlistRemoteRefreshPending = false;
      return;
    }

    _playlistRemoteRefreshPending = false;
    _heavyDetailResumeTimer = Timer(const Duration(milliseconds: 260), () {
      if (!this._canRunBackgroundWork) {
        _playlistRemoteRefreshPending = true;
        return;
      }
      unawaited(
        _refreshRemotePlaylistsOnly(
          reason: playlistMutated
              ? 'heavy-detail-playlist-mutated'
              : 'heavy-detail-pending-playlist-refresh',
        ),
      );
    });
  }

  bool _isHeavyDetailRoute(Widget page, String? routeName) {
    if (page is AllSongsScreen) return true;
    final String name = (routeName ?? '').trim();
    return name.startsWith('AllSongsScreen_') ||
        name.startsWith('LibraryDetailScreen_');
  }

  void _nestedPush(BuildContext context, Widget page, {String? routeName}) {
    if (!_ensureHomeInteractive()) return;
    _dismissGlobalSearchPanel();
    if ((page is TTSpokenShowPage || page is TTSpokenAuthorPage) &&
        routeName != null && _returnToSpokenRoute(routeName)) return;

    final NavigatorState? nestedNavigator = _activeNavigatorKey.currentState;
    final bool embeddedLyricsRoute = (routeName ?? '').startsWith(
      'EmbeddedLyricScreen_',
    );

    if (routeName != null) {
      final TTNavigationObserver activeObserver =
          _activeTopBarNavigatorObserver;

      if (activeObserver.currentRouteName == routeName) {
        debugPrint('⛔ [TT 路由防护网] 已阻断重复连续跳转: $routeName');
        return;
      }

      // MV 内嵌歌词是跨歌曲复用的单例页面。即使将来有其它页面暂时压在它上方，
      // 再次打开也只回到已有实例，禁止向 Navigator 继续堆叠第二个歌词页。
      if (embeddedLyricsRoute &&
          activeObserver.routesFromNameToTop(routeName).isNotEmpty) {
        if (nestedNavigator == null) return;
        nestedNavigator.popUntil(
          (Route<dynamic> route) => route.settings.name == routeName,
        );
        _notifyTopBarNavigationChanged();
        return;
      }
    }

    final bool heavyDetail = _isHeavyDetailRoute(page, routeName);
    final Route<dynamic> route = _buildContentRoute(page, routeName: routeName);

    if (heavyDetail) _enterHeavyDetailRoute(routeName);

    late final Future<dynamic> routeResult;
    try {
      routeResult = nestedNavigator != null
          ? nestedNavigator.push(route)
          : Navigator.of(context).push(route);
    } catch (error, stackTrace) {
      if (heavyDetail) _leaveHeavyDetailRoute(routeName);
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/nestedPush.nonFatal',
        fatal: false,
      );
      return;
    }

    if (nestedNavigator != null) {
      _notifyTopBarNavigationChanged();
    }

    if (heavyDetail) {
      unawaited(
        routeResult.then<void>(
          (_) => _leaveHeavyDetailRoute(routeName),
          onError: (Object error, StackTrace stackTrace) {
            _leaveHeavyDetailRoute(routeName);
            TTDebugProbe.recordError(
              error,
              stackTrace,
              source: 'HomeScreen/nestedPushResult.nonFatal',
              fatal: false,
            );
          },
        ),
      );
    }
  }

  void _showHomeLibraryToast(String message) {
    showTTGlobalBottomNotice(
      context: context,
      message: message,
      duration: const Duration(milliseconds: 1300),
    );
  }

  void _openHomeLibraryDetailPage(
    Map<String, dynamic> stat, {
    required bool isDailyRandom,
  }) {
    if (_isOpeningLibraryDetailPage) {
      debugPrint('⛔ [首页入口防抖] 已阻断重复打开: ${stat['title']}');
      return;
    }

    if (!_ensureHomeInteractive()) return;

    // 🚑 曲库门禁已经接管首次启动阶段。
    // 启动后后台同步、歌单封面预热、WatchDog 都可能让首页短暂处于刷新状态，
    // 但本地 Isar 里的 nasSongs 已经可用。这里以“是否有本地曲库”作为进入条件，
    // 保证不放歌时也能立即打开“我的 XXX”页面。
    if (!isDbReady && nasSongs.isEmpty) {
      _showHomeLibraryToast('曲库还在初始化，请稍后再进入');
      return;
    }

    if (nasSongs.isEmpty) {
      _showHomeLibraryToast('当前曲库为空，先同步歌曲后再进入');
      return;
    }

    _isOpeningLibraryDetailPage = true;
    HapticFeedback.selectionClick();

    final String safeTitle = (stat['title'] ?? '曲库详情').toString();
    final LibraryType safeType = stat['type'] is LibraryType
        ? stat['type'] as LibraryType
        : LibraryType.song;

    final List<Map<String, String>> targetSongs = isDailyRandom
        ? DailyRandomLogic.getDailyRandom100(nasSongs)
        : nasSongs;

    final Widget page = LibraryDetailScreen(
      type: safeType,
      title: safeTitle,
      globalSongs: targetSongs,
      globalAlbums: nasAlbums,
    );
    final String routeName = _isLocalPlaybackMode
        ? 'LibraryDetailScreen_Local_$safeTitle'
        : 'LibraryDetailScreen_$safeTitle';

    // 重型曲库页统一交给 _nestedPush 的 opaque route 与后台冻结策略。
    // 页面进入后主页不再继续参与 raster，也不会在后台同步返回时整树重建。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        _isOpeningLibraryDetailPage = false;
        return;
      }

      try {
        _nestedPush(context, page, routeName: routeName);
      } catch (e, stack) {
        debugPrint('❌ [首页入口] 打开 $safeTitle 失败: $e\n$stack');
        _showHomeLibraryToast('打开失败，请查看调试日志');
      } finally {
        Future.delayed(const Duration(milliseconds: 520), () {
          _isOpeningLibraryDetailPage = false;
        });
      }
    });
  }

  double _resolveMvDrawerLayoutWidth(
    double screenWidth,
    double? syncedDrawerWidth,
  ) {
    final mgr = GlobalMvManager.instance;
    final double defaultWidth = mgr.drawerDefaultWidthForViewport(screenWidth);
    return mgr.clampDrawerWidthForViewport(
      syncedDrawerWidth ?? defaultWidth,
      screenWidth,
    );
  }

  /// 音乐库侧边栏宽度由当前档位、用户拖拽宽度与视口共同约束。
  double _resolveHistoryDrawerLayoutWidth(double screenWidth) {
    return GlobalHistoryManager.instance.resolvedDrawerWidthForViewport(
      screenWidth,
    );
  }

  double _snapLayoutExtentToPhysicalPixel(
    double logicalExtent,
    double devicePixelRatio,
  ) {
    if (!logicalExtent.isFinite) return 0.0;
    if (!devicePixelRatio.isFinite || devicePixelRatio <= 0.0) {
      return logicalExtent;
    }
    return (logicalExtent * devicePixelRatio).roundToDouble() /
        devicePixelRatio;
  }

  void _openHistoryPageInsideContent(
    BuildContext drawerContext,
    Widget page, {
    String? routeName,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _nestedPush(context, page, routeName: routeName);
    });
  }

  double _homeVerticalCacheExtent(BuildContext context) {
    final double viewportHeight = MediaQuery.sizeOf(context).height;
    // 一屏以内的预构建足够消除临界构建抖动；继续放大只会提前解码大量封面。
    return (viewportHeight * 0.72).clamp(420.0, 760.0).toDouble();
  }

  bool _handleHomeVerticalScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }

    ttUpdateProfileCollapseProgress(
      _homeProfileCollapseProgress,
      notification.metrics.pixels,
    );

    // 下拉刷新超出顶部时保留刷新控件动画，不进入滚动降载模式。
    final bool pullingRefresh =
        notification.metrics.pixels <
        notification.metrics.minScrollExtent - 6.0;
    if (pullingRefresh) {
      _homeScrollIdleTimer?.cancel();
      _setHomeScrollActive(false);
      return false;
    }

    if (notification is ScrollStartNotification ||
        notification is ScrollUpdateNotification ||
        notification is OverscrollNotification) {
      _homeScrollIdleTimer?.cancel();
      _setHomeScrollActive(true);
      return false;
    }

    if (notification is ScrollEndNotification ||
        (notification is UserScrollNotification &&
            notification.direction == ScrollDirection.idle)) {
      _homeScrollIdleTimer?.cancel();
      _homeScrollIdleTimer = Timer(const Duration(milliseconds: 120), () {
        if (!mounted || !_homeVerticalScrollActive.value) return;
        _setHomeScrollActive(false);
      });
    }
    return false;
  }

  String _homeAlbumDisplayArtist(Map<String, dynamic> album) {
    final String resolved = TTAudioStationAlbumMerge.albumDisplayArtistOf(
      album,
    ).trim();
    return TTAudioStationAlbumMerge.normalizeArtistText(resolved).isEmpty
        ? '未知歌手'
        : resolved;
  }

  String _homeAlbumStableKey(Map<String, dynamic> album) {
    if (album['coverSource'] == 'opensubsonic_getAlbumList2' ||
        album['coverSource'] == 'emby_items_latest') {
      return '${album['service']}:${album['id']}';
    }
    final String identity = TTAudioStationAlbumMerge.albumCardIdentity(
      album,
      serviceFallback: _isLocalPlaybackMode ? 'local' : currentAPI.serviceName,
    ).trim();
    if (identity.isNotEmpty) return identity;
    return <String>[
      '${album['albumName'] ?? album['name'] ?? ''}',
      _homeAlbumDisplayArtist(album),
      '${album['albumId'] ?? album['id'] ?? ''}',
    ].join('|');
  }

  List<Map<String, String>> _homeAlbumSongs(Map<String, dynamic> album) {
    final Object? rawSongs = album['songs'];
    final int rawLength = rawSongs is List ? rawSongs.length : 0;
    final _TTHomeAlbumSongsCacheEntry? cached = _homeAlbumSongsCache[album];
    if (cached != null &&
        identical(cached.rawSongsIdentity, rawSongs) &&
        cached.rawLength == rawLength) {
      return cached.songs;
    }

    final List<Map<String, String>> normalized =
        List<Map<String, String>>.unmodifiable(_normalizeSongList(rawSongs));
    _homeAlbumSongsCache[album] = _TTHomeAlbumSongsCacheEntry(
      rawSongsIdentity: rawSongs,
      rawLength: rawLength,
      songs: normalized,
    );
    return normalized;
  }

  Widget _withPageBottomSpace(Widget child, bool desktop) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        TTPlayer.instance.currentSongSignal,
        globalMiniPlayerLayoutMode,
      ]),
      child: child,
      builder: (context, child) => TTPageBottomSpace(
        obstruction: TTPageBottomSpace.forShell(
          context,
          desktop: desktop,
          visibleMiniPlayer:
              _loadingChromeLocked ||
              (TTPlayer.instance.currentSongSignal.value != null &&
                  TTPlayer.instance.playlist.isNotEmpty),
          appleWaveform:
              globalMiniPlayerLayoutMode.value ==
              kMiniPlayerLayoutAppleWaveform,
        ),
        child: child!,
      ),
    );
  }

  Widget _aiPanelAbovePlayer(Widget panel) => _withPageBottomSpace(
    Builder(
      builder: (context) => ColoredBox(
        color: TTFlatInteraction.canvas(
          Theme.of(context).brightness == Brightness.light,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: TTPageBottomSpace.fixedPaneInset(context),
          ),
          child: panel,
        ),
      ),
    ),
    true,
  );

  Widget _buildGlobalSearchHost() => ListenableBuilder(
    listenable: Listenable.merge([
      _searchDataUpdateTrigger,
      TTPlayer.instance.favoriteUpdateTrigger,
    ]),
    builder: (context, _) {
      _ensureHomeDerivedData();
      return GlobalSearchScreen(
        key: ValueKey('global-search-${_buildCurrentSessionIdentity()}'),
        allSongs: nasSongs,
        likedSongs: _cachedLikedSongs,
        nasAlbums: nasAlbums,
        searchController: _globalSearchController,
        searchFocusNode: _globalSearchFocusNode,
        useExternalTopBar: true,
        overlayOnly: true,
        localPlaybackMode: _isLocalPlaybackMode,
        allowNetworkFeaturesInLocalMode: _isLocalPlaybackMode,
      );
    },
  );

  List<Widget> _buildStableTopLevelNavigators() {
    return <Widget>[
      TTNestedRouteObserverScope(
        observer: _homeDetailRouteObserver,
        child: Navigator(
          key: _homeNavKey,
          observers: <NavigatorObserver>[
            _homeNavObserver,
            _homeReturnScrollObserver,
            _homeDetailRouteObserver,
          ],
          onGenerateRoute: (RouteSettings settings) =>
              _buildContentRoute(_buildNestedHomeContent()),
        ),
      ),
      TTNestedRouteObserverScope(
        observer: _searchDetailRouteObserver,
        child: Navigator(
          key: _searchNavKey,
          observers: <NavigatorObserver>[
            _searchNavObserver,
            _searchDetailRouteObserver,
          ],
          onGenerateRoute: (RouteSettings settings) => _buildContentRoute(
            TTDeferredTabPage(
              child: ValueListenableBuilder<int>(
                valueListenable: _searchDataUpdateTrigger,
                builder: (BuildContext context, int revision, Widget? child) {
                  return ValueListenableBuilder<int>(
                    valueListenable: TTPlayer.instance.favoriteUpdateTrigger,
                    builder:
                        (
                          BuildContext context,
                          int favoriteRevision,
                          Widget? child,
                        ) {
                          _ensureHomeDerivedData();
                          return GlobalSearchScreen(
                            key: ValueKey(_buildCurrentSessionIdentity()),
                            allSongs: nasSongs,
                            likedSongs: _cachedLikedSongs,
                            nasAlbums: nasAlbums,
                            browseOnly: true,
                            browsePlatform: widget.platformAccount,
                            browseLibrary:
                                !_isLocalPlaybackMode &&
                                    widget.platformAccount == null
                                ? currentAPI
                                : null,
                            useExternalTopBar: true,
                            localPlaybackMode: _isLocalPlaybackMode,
                            allowNetworkFeaturesInLocalMode:
                                _isLocalPlaybackMode,
                          );
                        },
                  );
                },
              ),
            ),
          ),
        ),
      ),
      TTNestedRouteObserverScope(
        observer: _aiDetailRouteObserver,
        child: Navigator(
          key: _aiNavKey,
          observers: [_aiNavObserver, _aiDetailRouteObserver],
          onGenerateRoute: (_) => _AiTabRoute(
            onBack: _topBarBack,
            pageBuilder: (_, _, _) => ValueListenableBuilder<int>(
              valueListenable: _aiAccountRevision,
              builder: (_, revision, _) => TTDeferredTabPage(
                key: ValueKey(revision),
                child: const TTAiChatPage(),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildNestedHomeContent() {
    return ValueListenableBuilder<bool>(
      valueListenable: globalLightMode,
      builder: (context, isLight, _) {
        Color mainText = isLight ? kTTLightInk : Colors.white;
        Color subText = isLight ? kTTLightInkSecondary : Colors.white54;
        Color dividerColor = isLight ? kTTLightHairline : Colors.white12;
        Color accentColor = isLight ? kTTLightAccent : const Color(0xFF1DB954);
        Color cardBg = isLight ? kTTLightSurface : const Color(0xFF2A2A2A);
        bool isLargeScreen = true;

        return ValueListenableBuilder<bool>(
          valueListenable: _homeInteractionLockedSignal,
          builder: (context, interactionLocked, __) {
            return _buildHomeContent(
              context,
              isLight,
              mainText,
              subText,
              cardBg,
              accentColor,
              dividerColor,
              isLargeScreen,
              interactionLocked: interactionLocked,
            );
          },
        );
      },
    );
  }

  Widget _buildLockedDesktopTopBar({
    required bool isLight,
    required Color mainText,
    required Color subText,
    required Color accentColor,
    required bool enabled,
    bool isHistoryVisible = false,
    bool isMvVisible = false,
    bool hasPlayingSong = false,
  }) {
    VoidCallback guard(VoidCallback action) {
      return () {
        if (!enabled) {
          _ensureHomeInteractive();
          return;
        }
        action();
      };
    }

    ValueChanged<int> guardedTabSelected() {
      return (int index) {
        if (!enabled) {
          _ensureHomeInteractive();
          return;
        }
        _selectTopLevelTab(index, animateHomeReselect: true);
      };
    }

    return RepaintBoundary(
      child: AbsorbPointer(
        absorbing: !enabled,
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.88,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: TTUnifiedTopBar(
            isLight: isLight,
            accentColor: accentColor,
            mainText: mainText,
            subText: subText,
            currentTabIndex: _currentTabIndex,
            isHomeRootVisible: _isHomeRootVisible,
            searchController: _globalSearchController,
            searchFocusNode: _globalSearchFocusNode,
            isHistoryVisible: isHistoryVisible,
            isAiVisible:
                _activeTopBarNavigatorObserver.currentRouteName ==
                TTAiChatPage.routeName,
            hasPlayingSong: hasPlayingSong,
            onTabSelected: guardedTabSelected(),
            onSearchTap: guard(() => _openSearchFromTopBar(focusSearch: true)),
            onSearchChanged: enabled ? _topBarSearchChanged : (_) {},
            onClearSearch: guard(() => _globalSearchController.clear()),
            onBack: enabled && _topBarCanGoBack ? _topBarBack : null,
            onForward: enabled && _topBarCanGoForward ? _topBarForward : null,
            onOpenDownloads: guard(_openDownloadsFromTopBar),
            isDownloadsVisible: _isDownloadsRouteVisible,
            onToggleHistory: guard(() => _toggleHistoryFromTopBar(true)),
            onOpenAi: guard(_openAiFromTopBar),
            onOpenSources: (anchorContext) =>
                guard(() => PlatformManagerUI.show(anchorContext))(),
            showUpdateDot: false,
            isUpdatesVisible:
                _activeTopBarNavigatorObserver.currentRouteName ==
                'ArtistUpdatesScreen',
            onOpenUpdates: guard(
              () => _openArtistUpdatesFromTopBar(
                isLight,
                mainText,
                subText,
                accentColor,
              ),
            ),
            onOpenSettings: guard(_openSettingsInsideContent),
            isSettingsVisible:
                _activeTopBarNavigatorObserver.currentRouteName ==
                'MusicSettingsScreen',
            onOpenProfile: guard(
              () => _nestedPush(
                context,
                UserProfileScreen(isLight: isLight),
                routeName: 'UserProfileScreen',
              ),
            ),
            localPlaybackMode: _isLocalPlaybackMode,
            onOpenLocalFiles: _isLocalPlaybackMode
                ? guard(() => unawaited(_pickLocalFiles()))
                : null,
            onOpenLocalFolder: _isLocalPlaybackMode
                ? guard(() => unawaited(_pickLocalFolder()))
                : null,
            onExitLocalMode: _isLocalPlaybackMode
                ? guard(() => unawaited(_exitLocalPlaybackMode()))
                : null,
          ),
        ),
      ),
    );
  }

  // 旧版启动骨架 Scaffold（_buildHomeStartupSkeletonShell）已删除：
  // 现在 build 从第一帧起只挂载同一套主 Shell，门禁由 Shell 内的全局内容门禁承担。

  @override
  Widget build(BuildContext context) {
    TTDebugProbe.count('HomeScreen.build');

    // 🚑 商业级首启门禁：不要在 isDbReady=false 时返回另一套 Scaffold。
    // 旧流程：启动骨架 Scaffold -> isDbReady=true 后销毁骨架 -> 主 Shell 重新挂载
    // -> _TTLibraryReadyGateOverlay 再次淡入。两套门禁之间会露出一帧背景黑场，
    // 用户看到的就是“门禁一次、黑屏、门禁第二次、真实内容”。
    // 新流程：HomeScreen 从第一帧开始只挂载同一套主 Shell / 顶栏 / 底栏 /
    // 内嵌 Navigator，资料库未就绪时只由主 Shell 内的全局内容门禁覆盖。
    // isDbReady 与本地快照状态只改变门禁文字和交互锁，不再改变根 Widget 树。

    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = true;
    final bool isMvDrawerLiveResizing =
        GlobalMvManager.instance.isDrawerResizing.value;
    // 音乐库侧边栏拖拽时关闭吸附动画，让侧栏与主内容区跟随指针同步移动。
    final bool isAnySideDrawerLiveResizing =
        isMvDrawerLiveResizing ||
        GlobalHistoryManager.instance.isSidebarResizing.value;
    final bool reducePanelMotion = MediaQuery.disableAnimationsOf(context);
    final double devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final double mvDrawerWidth = _snapLayoutExtentToPhysicalPixel(
      _resolveMvDrawerLayoutWidth(
        screenWidth,
        GlobalMvManager.instance.drawerWidth.value,
      ),
      devicePixelRatio,
    );
    final double historyDrawerWidth = _snapLayoutExtentToPhysicalPixel(
      _resolveHistoryDrawerLayoutWidth(screenWidth),
      devicePixelRatio,
    );

    // 商业级三栏 Split View：历史 / 主页 / MV 使用严格不重叠的几何边界。
    // 可见黑色分割线由左右面板自己绘制在边缘，主页不再通过 1px overlap
    // 延伸到侧栏下面。这样拖拽时三栏始终共享同一条边界，不会出现黑缝、
    // 双层命中区域或“侧栏先动、主页后追”的错位感。

    final Widget shell = TVRemoteControlScope(
      pageId: 'home-main-shell',
      onBack: () {
        if (_loadingChromeLocked) return;
        if (_historyOverlayVisible) {
          setState(() => _narrowHistoryExpanded = false);
          return;
        }
        if (_topBarCanGoBack) {
          _topBarBack();
          return;
        }
        Navigator.maybePop(context);
      },
      onMenu: () {
        if (!_loadingChromeLocked) _toggleHistoryFromTopBar(isLargeScreen);
      },
      onPlayPause: () {
        if (_loadingChromeLocked) return;
        if (TTPlayer.instance.isPlaying.value) {
          unawaited(TTPlayer.instance.pause());
        } else {
          unawaited(TTPlayer.instance.resume());
        }
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([
          GlobalMvManager.instance.showMvDrawer,
          _aiDesk,
          _lyricsContentExpanded,
          _navigationChrome,
        ]),
        builder: (context, _) {
          final showMvDrawer = GlobalMvManager.instance.showMvDrawer.value;
          final lyricsExpanded = _lyricsContentExpanded.value;
          return ValueListenableBuilder<bool>(
            valueListenable: GlobalHistoryManager.instance.showHistoryDrawer,
            builder: (context, showHistoryDrawer, _) {
              final bool effectiveShowQueuePanel =
                  !_loadingChromeLocked &&
                  (_showGlobalQueuePanel || _batchPanel.visible.value) &&
                  isLargeScreen;
              // 骨架与就绪内容共用开关意图、宽度和折叠规则，解锁只替换内容。
              final chrome = _startupChrome.resolve(
                loading: _loadingChromeLocked,
                mvEnabled: globalEnableMvDrawer.value,
                showMv: showMvDrawer,
                showHistory: showHistoryDrawer,
              );
              final bool isHistoryDrawerHostOwner = GlobalHistoryManager
                  .instance
                  .isCurrentDrawerHost(_historyDrawerHostOwner);
              final bool effectiveShowHistoryDrawer =
                  chrome.showHistory &&
                  isLargeScreen &&
                  isHistoryDrawerHostOwner &&
                  (_loadingChromeLocked || !_historyDrawerBootSuppressed);
              final workspaceOwner =
                  !_loadingChromeLocked &&
                  isHistoryDrawerHostOwner &&
                  _activeNestedRouteName == TTAiChatPage.routeName;
              final workspaceRail = _aiWorkspaceRail;
              final workspaceVisible =
                  workspaceOwner &&
                  effectiveShowHistoryDrawer &&
                  workspaceRail != null;

              final desk = workspaceOwner && _aiDesk?.live == true
                  ? _aiDesk
                  : null;
              final defaultDeskFits = TTHomeSidePanelLayout.aiWorkbenchFits(
                screenWidth,
                mvDrawerWidth,
              );
              final wantDesk =
                  workspaceOwner && (_deskPreferredOpen ?? defaultDeskFits);
              final splitDesk = wantDesk && desk?.panes.length == 2;
              const deskGutters = kTTPanelGutter + kTTPanelSeam / 2;
              final panelLayout = TTHomeSidePanelLayout.resolve(
                viewportWidth: screenWidth,
                mvWidth: splitDesk
                    ? math.max(
                        mvDrawerWidth,
                        TTAiWorkbench.preferredSplitWidth + deskGutters,
                      )
                    : mvDrawerWidth,
                historyWidth: historyDrawerWidth,
                showMv: wantDesk || chrome.showMv,
                showHistory: effectiveShowHistoryDrawer,
                showQueue: effectiveShowQueuePanel && !wantDesk,
                lyricsExpanded: lyricsExpanded,
                historyExpanded: _narrowHistoryExpanded,
              );
              final autoDeskFull =
                  screenWidth < 800 ||
                  (splitDesk &&
                      panelLayout.mvWidth <
                          TTAiWorkbench.minimumSplitWidth + deskGutters);
              final deskFullscreen = wantDesk && (_deskFull || autoDeskFull);
              // Keep the source panes at their normal widths while the lyrics
              // route owns the expanded navigator. The queue stays independent.
              final lyricMotion =
                  lyricsExpanded &&
                      _mvLyricsRoute?.navigator == _activeNavigatorKey.currentState
                  ? _mvLyricsRoute?.exposure
                  : null;
              final sourceLayout = lyricMotion == null
                  ? panelLayout
                  : TTHomeSidePanelLayout.resolve(
                      viewportWidth: screenWidth,
                      mvWidth: mvDrawerWidth,
                      historyWidth: historyDrawerWidth,
                      showMv: chrome.showMv,
                      showHistory: effectiveShowHistoryDrawer,
                      showQueue: effectiveShowQueuePanel,
                      historyExpanded: _narrowHistoryExpanded,
                    );
              final double historyPaintWidth = sourceLayout.historyWidth;
              final bool layoutShowHistoryDrawer =
                  !(autoDeskFull && deskFullscreen) && panelLayout.showHistory;
              _historyOverlayVisible =
                  layoutShowHistoryDrawer &&
                  panelLayout.compactHistory &&
                  _narrowHistoryExpanded;
              final bool layoutShowQueuePanel = panelLayout.showQueue;
              final bool layoutShowMvDrawer =
                  panelLayout.showMv || (wantDesk && autoDeskFull);
              final showDesk = wantDesk && layoutShowMvDrawer;
              final mvPanelOpen = layoutShowMvDrawer && !showDesk;
              final mediaVisible = showDesk
                  ? TTHomeSidePanelLayout.resolve(
                      viewportWidth: screenWidth,
                      mvWidth: mvDrawerWidth,
                      historyWidth: historyDrawerWidth,
                      showMv: chrome.showMv,
                      showHistory: effectiveShowHistoryDrawer,
                      showQueue: effectiveShowQueuePanel,
                      lyricsExpanded: lyricsExpanded,
                      historyExpanded: _narrowHistoryExpanded,
                    ).showMv
                  : mvPanelOpen;
              final double safeContentLeft = layoutShowHistoryDrawer
                  ? panelLayout.leftInset
                  : 0;
              final double rightPanelPaintWidth = deskFullscreen
                  ? screenWidth - safeContentLeft
                  : sourceLayout.mvWidth;
              final double safeContentRight = panelLayout.rightInset;
              final double? queueMaxWidth = lyricsExpanded && isLargeScreen
                  ? screenWidth - 420
                  : null;
              final double queuePaintWidth = queueMaxWidth == null
                  ? rightPanelPaintWidth
                  : math.min(rightPanelPaintWidth, queueMaxWidth);

              return ValueListenableBuilder<String>(
                valueListenable: globalBgMode,
                builder: (context, bgMode, _) {
                  return ValueListenableBuilder<bool>(
                    valueListenable: globalLightMode,
                    builder: (context, isLight, _) {
                      Color mainText = isLight ? kTTLightInk : Colors.white;
                              Color subText = isLight
                                  ? kTTLightInkSecondary
                                  : Colors.white54;
                              Color accentColor = isLight
                                  ? kTTLightAccent
                                  : const Color(0xFF1DB954);

                      final List<Widget> pages = _stableTopLevelNavigators;
                      final framedLyrics = bgMode == 'dark' && isLargeScreen;
                      final halfGap = framedLyrics ? kTTPanelSeam / 2 : 0.0;
                      final leading = lyricMotion != null && sourceLayout.showHistory
                          ? sourceLayout.leftInset - halfGap
                          : 0.0;
                      final trailing = lyricMotion != null && sourceLayout.showMv
                          ? sourceLayout.rightInset - halfGap
                          : 0.0;
                      final travel = lyricMotion == null
                          ? 0.0
                          : math.max(
                              0.0,
                              screenWidth - safeContentRight - trailing -
                                  (framedLyrics ? kTTPanelGutter : 0),
                            );
                      final historyContentWidth = math.max(
                        0.0,
                        historyPaintWidth -
                            (bgMode == 'dark' && isLargeScreen ? deskGutters : 0),
                      );

                              return ExitConfirmWrapper(
                                child: Scaffold(
                                  extendBody: true,
                                  resizeToAvoidBottomInset: false,
                                  backgroundColor: Colors.transparent,
                                  body: TTDesktopSplitMotion(
                                    viewportWidth: screenWidth,
                                    left: safeContentLeft,
                                    right: safeContentRight,
                            mv: layoutShowMvDrawer ? rightPanelPaintWidth : 0,
                                    duration:
                                        (_loadingChromeLocked ||
                                            !_historyDrawerAnimationsEnabled ||
                                            _historyDrawerBootSuppressed ||
                                            !isHistoryDrawerHostOwner ||
                                            isAnySideDrawerLiveResizing ||
                                            reducePanelMotion ||
                                            (_mvLyricsRoute != null &&
                                        _mvLyricsRoute?.animation?.status !=
                                                    AnimationStatus.completed))
                                        ? Duration.zero
                                        : TTDesktopSplitMotion.defaultDuration,
                                    child: Stack(
                              fit: StackFit.expand,
                                      clipBehavior: Clip.none,
                                      children: [
                                        Positioned(
                                          left: 0,
                                          top: 0,
                                          child: _buildGlobalSearchHost(),
                                        ),

                                        // 中间主页就是 Split View 的 center pane。左右侧栏打开后
                                        // 直接改变 left/right inset，而不是覆盖在主页上。
                                        TTDesktopSplitPane(
                                          pane: TTSplitPane.content,
                                          top: kTTUnifiedTopBarHeight,
                                  ignoreContentInsets: _loadingChromeLocked,
                                          child: Builder(
                                            builder: (context) {
                                              final framed =
                                          bgMode == 'dark' && isLargeScreen;
                                              final leftGutter =
                                                  !_loadingChromeLocked &&
                                                      safeContentLeft > 0
                                                  ? kTTPanelSeam / 2
                                                  : kTTPanelGutter;
                                              final rightGutter =
                                                  !_loadingChromeLocked &&
                                                      safeContentRight > 0
                                                  ? kTTPanelSeam / 2
                                                  : kTTPanelGutter;
                                              final targetWidth =
                                                  screenWidth -
                                                  (_loadingChromeLocked
                                                      ? 0
                                                      : safeContentLeft +
                                                            safeContentRight) -
                                                  (framed
                                                      ? leftGutter + rightGutter
                                                      : 0);
                                              final Widget centerBody =
                                                  TTDesktopSplitContentViewport(
                                                    targetWidth: targetWidth,
                                                    resizeWithPane: workspaceOwner,
                                            child: TTAiWorkspaceMount(
                                              openChat: _openAiFromTopBar,
                                              active: workspaceOwner,
                                              open: workspaceVisible,
                                              setWorkbench: _showAiDesk,
                                              selectWorkbench: _selectAiDesk,
                                              workbenchRevision: () =>
                                                  _deskIntentRevision,
                                              closeWorkbench: _collapseAiDesk,
                                              workbenchOpen:
                                                  showDesk && desk != null,
                                              requestWorkbench:
                                                  showDesk && desk == null,
                                              openInitially:
                                                  workspaceOwner &&
                                                  effectiveShowHistoryDrawer,
                                              expandRail: _expandAiRail,
                                              collapseRail: () =>
                                                  _toggleHistoryScale(false),
                                              setRail: _setAiWorkspaceRail,
                                              child: TTMvLyricsStage(
                                                leading: leading,
                                                trailing: trailing,
                                                travel: travel,
                                                framed: framedLyrics,
                                                exposure: lyricMotion,
                                                pageColor: framedLyrics
                                                    ? kTTDarkBackgroundColor
                                                    : Colors.transparent,
                                                child: _TTStableNestedNavigatorHost(
                                                  activeIndex: _currentTabIndex,
                                                  navigators: pages,
                                                ),
                                              ),
                                            ),
                                                  );
                                              // 深色大屏：主内容做成 Spotify 式圆角卡片，
                                              // 四周留纯黑间距。外层 Container 铺纯黑作为
                                              // 无缝黑缝，ClipRRect 圆角，内层 ColoredBox
                                              // 补回 0xFF121212 卡面（原来靠壳层填充透出），
                                              // 保证卡面与黑缝有层次且无漏光。
                                      if (bgMode == 'dark' && isLargeScreen) {
                                                return TTHomeContentPanel(
                                                  key: const ValueKey(
                                                    'home-content-panel',
                                                  ),
                                                  loading: _loadingChromeLocked,
                                                  hasLeftPanel:
                                                      !_loadingChromeLocked &&
                                                      safeContentLeft > 0,
                                                  hasRightPanel:
                                                      !_loadingChromeLocked &&
                                                      safeContentRight > 0,
                                                  child: _withPageBottomSpace(
                                                    centerBody,
                                                    isLargeScreen,
                                                  ),
                                                );
                                              }
                                              return ClipRect(
                                                child: _withPageBottomSpace(
                                                  centerBody,
                                                  isLargeScreen,
                                                ),
                                              );
                                            },
                                          ),
                                        ),

                                        Positioned(
                                          top: 0,
                                          left: 0,
                                          right: 0,
                                          height: kTTUnifiedTopBarHeight,
                                          child: AnimatedBuilder(
                                            animation: Listenable.merge([
                                              _navigationChrome,
                                      TTPlayer.instance.nowPlayingRevision,
                                      TTPlayer.instance.currentSongSignal,
                                              TTPlayer.instance.isPlaying,
                                            ]),
                                            builder: (context, _) {
                                              final bool hasActiveSong =
                                                  TTPlayer
                                                          .instance
                                                          .currentSongSignal
                                                          .value !=
                                                      null ||
                                                  TTPlayer
                                                      .instance
                                                      .playlist
                                                      .isNotEmpty ||
                                                  GlobalMvManager
                                                          .instance
                                                          .currentSong !=
                                                      null;

                                              return _buildLockedDesktopTopBar(
                                                isLight: isLight,
                                                mainText: mainText,
                                                subText: subText,
                                                accentColor: accentColor,
                                                enabled: !_loadingChromeLocked,
                                                isHistoryVisible:
                                                    layoutShowHistoryDrawer,
                                                isMvVisible: layoutShowMvDrawer,
                                                hasPlayingSong: hasActiveSong,
                                              );
                                            },
                                          ),
                                        ),

                                        TTDesktopSplitPane(
                                          pane: TTSplitPane.mv,
                                          contentOwner: workspaceOwner &&
                                                  !layoutShowQueuePanel &&
                                                  !mvPanelOpen
                                              ? (_aiAccountRevision.value, desk)
                                              : null,
                                          top: kTTUnifiedTopBarHeight,
                                          visible: layoutShowMvDrawer,
                                          layoutWidth: rightPanelPaintWidth,
                                          paintAtLayoutWidth:
                                              lyricMotion != null && sourceLayout.showMv,
                                          child: FadeTransition(
                                            opacity: lyricMotion == null
                                                ? kAlwaysCompleteAnimation
                                                : ReverseAnimation(lyricMotion),
                                            child: RepaintBoundary(
                                              child: Material(
                                                color: lyricMotion == null
                                                    ? TTPageBackground.color(context, Colors.black)
                                                    : Colors.transparent,
                                                animationDuration: Duration.zero,
                                                child: AnimatedBuilder(
                                                  animation: _navigationChrome,
                                                  builder: (context, _) {
                                          final mvContent = TTAiMvPanelSlot(
                                            showTools: showDesk,
                                            tools: _aiDesks.isEmpty
                                                ? null
                                                : _aiPanelAbovePlayer(
                                                    TTAiWorkbenchStack(
                                                      desks: _aiDesks,
                                                      active: showDesk
                                                          ? desk
                                                          : null,
                                                      fullscreen:
                                                          deskFullscreen,
                                                      onCollapse:
                                                          _collapseAiDesk,
                                                      onFullscreen: () {
                                                        if (autoDeskFull) {
                                                          _collapseAiDesk();
                                                        } else {
                                                          setState(() {
                                                            _deskFull =
                                                                !_deskFull;
                                                            desk?.fullscreen =
                                                                _deskFull;
                                                          });
                                                        }
                                                      },
                                                    ),
                                                  ),
                                            media: MvDrawer(
                                              key: _mvLyricsPreviewKey,
                                              showPinnedHeaderShadow:
                                                  !_isHomeRootVisible,
                                                    showResizeHandle: false,
                                              loading: _loadingChromeLocked,
                                              isVisible: mediaVisible,
                                              lyricsExposure: lyricMotion,
                                              layoutWidth: rightPanelPaintWidth,
                                                    maxLayoutWidth:
                                                        TTHomeSidePanelLayout.rightPanelMaxWidth(
                                                          screenWidth,
                                                          layoutShowHistoryDrawer
                                                              ? TTHomeSidePanelLayout
                                                                    .historyRailWidth
                                                              : 0,
                                                        ),
                                              onNestedPush: (page, routeName) =>
                                                            _nestedPush(
                                                              context,
                                                              page,
                                                    routeName: routeName,
                                                            ),
                                                    onBrowseSearch: () =>
                                                        _openSearchFromTopBar(
                                                          focusSearch: true,
                                                        ),
                                                    onOpenQueue:
                                                        _openGlobalQueuePanel,
                                                    activeNestedRouteName:
                                                        _activeNestedRouteName,
                                                    onNestedPop:
                                                        _popActiveNestedRouteIfMatches,
                                            ),
                                          );
                                                  // 深色大屏：MV 面板圆角卡片，内侧贴主内容留半间距，
                                                  // 外侧贴窗口留整间距；Material 的纯黑透出为无缝黑缝。
                                                  if (bgMode == 'dark' &&
                                                      isLargeScreen) {
                                                    return Padding(
                                              padding: EdgeInsets.fromLTRB(
                                                            kTTPanelSeam / 2,
                                                            kTTPanelGutter,
                                                            kTTPanelGutter,
                                                            kTTPanelGutter,
                                                          ),
                                                      child: TTPanelPixelSnap(
                                                        child: _TTHomePanelClip(
                                                  loading: _loadingChromeLocked,
                                                          child: mvContent,
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                  return mvContent;
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        Positioned(
                                          top: (kTTUnifiedTopBarHeight),
                                          bottom: 0,
                                          right: 0,
                                          width: queuePaintWidth,
                                          child: IgnorePointer(
                                            ignoring: !layoutShowQueuePanel,
                                            child: AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 300,
                                              ),
                                              reverseDuration: const Duration(
                                                milliseconds: 220,
                                              ),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      transitionBuilder: (child, animation) {
                                        final Animation<double> curved =
                                            CurvedAnimation(
                                                      parent: animation,
                                              curve: Curves.easeOutCubic,
                                              reverseCurve: Curves.easeInCubic,
                                                    );
                                                    return FadeTransition(
                                                      opacity: curved,
                                                      child: SlideTransition(
                                                        position: Tween<Offset>(
                                              begin: const Offset(0.035, 0.0),
                                                          end: Offset.zero,
                                                        ).animate(curved),
                                                        child: child,
                                                      ),
                                                    );
                                                  },
                                              child: layoutShowQueuePanel
                                                  ? RepaintBoundary(
                                              key: const ValueKey<String>(
                                                            'global-queue-panel',
                                                          ),
                                                      child:
                                                          (bgMode == 'dark' &&
                                                              isLargeScreen)
                                                          ? Container(
                                                      color: const Color(
                                                                    0xFF000000,
                                                                  ),
                                                      padding:
                                                          EdgeInsets.fromLTRB(
                                                            kTTPanelSeam / 2,
                                                                kTTPanelGutter,
                                                                kTTPanelGutter,
                                                                kTTPanelGutter,
                                                              ),
                                                              child: TTPanelPixelSnap(
                                                                child: _TTHomePanelClip(
                                                                  loading:
                                                                      _loadingChromeLocked,
                                                          child:
                                                              _buildRightActionPanel(
                                                                    isLight,
                                                                    maxWidth:
                                                                        queueMaxWidth,
                                                                  ),
                                                                ),
                                                              ),
                                                            )
                                                          : _buildRightActionPanel(
                                                              isLight,
                                                      maxWidth: queueMaxWidth,
                                                            ),
                                                    )
                                                  : const SizedBox.shrink(
                                                      key: ValueKey<String>(
                                                        'global-queue-hidden',
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        ),

                                        TTDesktopSplitPane(
                                          pane: TTSplitPane.history,
                                          contentOwner: workspaceOwner
                                              ? _aiAccountRevision.value
                                              : null,
                                          top: kTTUnifiedTopBarHeight,
                                          visible: layoutShowHistoryDrawer,
                                          layoutWidth: historyPaintWidth,
                                          paintAtLayoutWidth:
                                              lyricMotion != null && sourceLayout.showHistory,
                                          child: AnimatedBuilder(
                                            animation: lyricMotion ?? kAlwaysDismissedAnimation,
                                            builder: (context, child) => Transform.translate(
                                              offset: lyricMotion?.workspaceOffset(travel, leading) ??
                                                  Offset.zero,
                                              child: child,
                                            ),
                                            child: RepaintBoundary(
                                              child: Material(
                                        color: TTPageBackground.color(
                                          context,
                                          Colors.black,
                                        ),
                                                child: Builder(
                                                  builder: (context) {
                                            final Widget musicLibraryContent =
                                                        (isLargeScreen &&
                                                            isHistoryDrawerHostOwner)
                                                        ? TTLibraryDropZone(
                                                    accentColor: accentColor,
                                                            onAccept:
                                                                _pinFromHomeCardDrag,
                                                    canAccept: _canPinInSidebar,
                                                            onAcceptAt:
                                                                (
                                                                  TTHomeCardDragData
                                                                  data,
                                                                  int index,
                                                                ) =>
                                                                    _pinFromHomeCardDrag(
                                                                      data,
                                                              index: index,
                                                                    ),
                                                            child: HistoryDrawer(
                                                      showResizeHandle: false,
                                                              layoutWidth:
                                                                  historyPaintWidth,
                                                              onToggleScale: () =>
                                                                  _toggleHistoryScale(
                                                                    historyPaintWidth <=
                                                                        TTCollectionSidebarMetrics
                                                                            .compactBreakpoint,
                                                                  ),
                                                              likedSongsBuilder: () =>
                                                                  _isLocalPlaybackMode ||
                                                                      _isHomeInteractionLocked
                                                                  ? const <
                                                                      Map<
                                                                        String,
                                                                        String
                                                                      >
                                                                    >[]
                                                                  : _getCurrentServiceLikedSongs(),
                                                              playlistCoverUrlsBuilder:
                                                                  _sidebarPlaylistCoverUrls,
                                                              searchIndexBuilder:
                                                                  _buildMusicCollectionSearchIndex,
                                                              libraryChanges:
                                                                  _musicCollectionSearchChanges,
                                                              onOpenSearchCollection:
                                                                  _openMusicCollectionSearchEntry,
                                                              libraryMode: true,
                                                      libraryScopeKey:
                                                          _isLocalPlaybackMode
                                                          ? 'local'
                                                          : _accountScopedCachePrefix(
                                                              currentAPI,
                                                            ),
                                                      libraryService:
                                                          _isLocalPlaybackMode
                                                          ? 'local'
                                                          : currentAPI
                                                                .serviceName,
                                                              onCreatePlaylist:
                                                                  _isLocalPlaybackMode
                                                                  ? null
                                                                  : _createSidebarPlaylist,
                                                              onManageLibraryAt:
                                                                  _openLibraryManagement,
                                                      onImportPlaylist:
                                                          _canImportPlaylist
                                                          ? () =>
                                                                _openPlaylistTransfer(
                                                                  false,
                                                                )
                                                          : null,
                                                      onExportPlaylist:
                                                          _isLocalPlaybackMode
                                                          ? null
                                                          : () =>
                                                                _openPlaylistTransfer(
                                                                  true,
                                                                ),
                                                              onOpenAllSongs:
                                                                  _openAllLibrarySongs,
                                                              libraryCollectionsBuilder:
                                                                  _sidebarLibraryCollections,
                                                              onPlayCollection:
                                                                  _playSidebarCollection,
                                                              collectionPlaybackId:
                                                                  _sidebarCollectionPlaybackId,
                                                              loading:
                                                                  _loadingChromeLocked,
                                                              isVisible:
                                                          layoutShowHistoryDrawer &&
                                                          !workspaceVisible,
                                                              onOpenPage:
                                                                  _openHistoryPageInsideContent,
                                                              onOpenProfile: () =>
                                                                  _nestedPush(
                                                                    context,
                                                                    UserProfileScreen(
                                                              isLight: isLight,
                                                                    ),
                                                                    routeName:
                                                                        'UserProfileScreen',
                                                                  ),
                                                              localPlaybackMode:
                                                                  _isLocalPlaybackMode,
                                                            ),
                                                          )
                                                        : const SizedBox.shrink();
                                            final sidebarContent = Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                Offstage(
                                                  offstage: workspaceVisible,
                                                  child: TickerMode(
                                                    enabled: !workspaceVisible,
                                                    child: TTPanelWidthViewport(
                                                      width: historyContentWidth,
                                                      child: musicLibraryContent,
                                                    ),
                                                  ),
                                                ),
                                                if (workspaceVisible)
                                                  _aiPanelAbovePlayer(
                                                    TTDesktopRailTransition(
                                                      width: historyContentWidth,
                                                      compact: historyPaintWidth <=
                                                          TTCollectionSidebarMetrics.compactBreakpoint,
                                                      child: workspaceRail,
                                                    ),
                                                  ),
                                              ],
                                            );
                                                    // 深色大屏：左侧音乐库圆角卡片，外侧贴窗口留整间距，
                                                    // 内侧贴主内容留半间距；Material 纯黑透出为无缝黑缝。
                                                    if (bgMode == 'dark' &&
                                                        isLargeScreen &&
                                                        isHistoryDrawerHostOwner) {
                                                      return Padding(
                                                padding: EdgeInsets.fromLTRB(
                                                              kTTPanelGutter,
                                                              kTTPanelGutter,
                                                              kTTPanelSeam / 2,
                                                              kTTPanelGutter,
                                                            ),
                                                        child: TTPanelPixelSnap(
                                                          child: _TTHomePanelClip(
                                                            loading:
                                                                _loadingChromeLocked,
                                                    child: sidebarContent,
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                    return sidebarContent;
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                for (final right in const [false, true])
                                          TTDesktopSplitHandle(
                                            right: right,
                                            top:
                                        kTTUnifiedTopBarHeight + kTTPanelGutter,
                                            bottom:
                                                kTTPanelGutter +
                                                TTPageBottomSpace.forShell(
                                                  context,
                                                  desktop: true,
                                                  visibleMiniPlayer:
                                                      _loadingChromeLocked ||
                                                      (TTPlayer
                                                                  .instance
                                                                  .currentSongSignal
                                                                  .value !=
                                                              null &&
                                                          TTPlayer
                                                              .instance
                                                              .playlist
                                                              .isNotEmpty),
                                                  appleWaveform:
                                                      globalMiniPlayerLayoutMode
                                                          .value ==
                                                      kMiniPlayerLayoutAppleWaveform,
                                                ),
                                    builder: (context, paintWidth) =>
                                        TTHomePanelDivider(
                                              key: ValueKey(
                                                right
                                                    ? 'home-mv-divider'
                                                    : 'home-history-divider',
                                              ),
                                              mv: right,
                                          workspace: right
                                              ? showDesk
                                              : workspaceVisible,
                                              centerLine: true,
                                              width: paintWidth,
                                              enabled:
                                                  !_loadingChromeLocked &&
                                                  (right
                                                  ? layoutShowMvDrawer &&
                                                        !deskFullscreen
                                                      : layoutShowHistoryDrawer),
                                              maxWidth: right
                                                  ? TTHomeSidePanelLayout.rightPanelMaxWidth(
                                                      screenWidth,
                                                      layoutShowHistoryDrawer
                                                          ? TTHomeSidePanelLayout
                                                                .historyRailWidth
                                                          : 0,
                                                    )
                                                  : null,
                                              onToggle: right
                                              ? showDesk
                                                    ? _collapseAiDesk
                                                    : () => GlobalMvManager
                                                        .instance
                                                          .setShowMvDrawer(
                                                            false,
                                                          )
                                                  : () => _toggleHistoryScale(
                                                      historyPaintWidth <=
                                                          TTCollectionSidebarMetrics
                                                              .compactBreakpoint,
                                                    ),
                                            ),
                                          ),
                                        // 手机端主页根页面：在玻璃播放器和导航栏下方增加自适应压黑层。
                                        // 仅提升明亮背景上的可读性，不截获触摸，不影响其他标签页和内嵌页面。
                                        const SizedBox.shrink(),

                                        Positioned.fill(
                                          child: IgnorePointer(
                                            ignoring: !_loadingChromeLocked,
                                            // Do not cross-fade the full skeleton tree with the
                                            // real home tree. On Windows that produces one AXTree
                                            // update containing both large semantics subtrees and
                                            // can crash flutter_windows.dll with 0xC0000005.
                                            child:
                                                _loadingChromeLocked &&
                                                    _isLocalPlaybackMode
                                                ? _TTLibraryReadyGateOverlay(
                                                    isLight: isLight,
                                                    framed:
                                                        bgMode == 'dark' &&
                                                        isLargeScreen,
                                                    failed:
                                                        _lastLibraryBootError
                                                            .trim()
                                                            .isNotEmpty &&
                                                        !_hasRenderableLibrarySnapshot,
                                                    leftInset: safeContentLeft,
                                            rightInset: safeContentRight,
                                                    title: _libraryGateTitle,
                                            subtitle: _libraryGateSubtitle,
                                            badge: _libraryGateEffectiveBadge,
                                            accountName: _isLocalPlaybackMode
                                                        ? 'Local Music'
                                                : (currentAPI.account.isNotEmpty
                                                      ? currentAPI.account
                                                              : 'Friend'),
                                                    localPlaybackMode:
                                                        _isLocalPlaybackMode,
                                                    compact:
                                                        MediaQuery.of(
                                                          context,
                                                        ).size.width <
                                                        800.0,
                                                    // 手机端门禁只替换主页内容区，不再覆盖顶部 AppBar、
                                                    // 当前歌曲悬浮播放器和底部液态玻璃导航栏。
                                            topInset: (kTTUnifiedTopBarHeight),
                                                    bottomInset: (0.0),
                                                  )
                                                : const SizedBox.shrink(),
                                          ),
                                        ),

                                        ValueListenableBuilder<bool>(
                                          valueListenable:
                                              TTImmersiveRouteController.active,
                                          builder: (context, immersiveRouteActive, _) {
                                            // 沉浸页覆盖期间不再销毁 GlobalMiniPlayer State。
                                            // 尤其“大屏进入 -> 窗口缩到手机 -> 返回”时，旧版会在
                                            // didPop 同一时刻冷启动 Liquid Glass 播放器，和反向
                                            // 路由动画、主页手机布局一起抢主线程。现在保留 State，
                                            // resize 期间就完成响应式子树切换，返回只恢复绘制。
                                            return ValueListenableBuilder<
                                              Map<String, String>?
                                            >(
                                      valueListenable:
                                          TTPlayer.instance.currentSongSignal,
                                              builder: (context, song, __) {
                                                if (!_loadingChromeLocked &&
                                                    (song == null ||
                                                        TTPlayer
                                                            .instance
                                                            .playlist
                                                            .isEmpty)) {
                                                  return const SizedBox.shrink();
                                                }
                                                return Builder(
                                                  builder: (context) {
                                            final double playerBottom = (0.0);

                                                    // 必须移动整个 Positioned 布局盒，而不是仅在
                                                    // 播放器内部 Transform.translate。后者会让视觉
                                                    // 控件离开父级 hitTest 边界，造成单行模式按钮
                                                    // 看得到但完全收不到点击事件。
                                                    return Positioned(
                                                      left: 0.0,
                                                      right: 0.0,
                                                      bottom: playerBottom,
                                                      // Offstage 保留 Element/State 和布局适配，
                                                      // TickerMode 则冻结隐藏路由下的动画，做到
                                                      // “保活但不抢帧”。返回时不会重新初始化
                                                      // GlobalMiniPlayer / 液态玻璃 / 封面监听。
                                                      child: Offstage(
                                                        offstage:
                                                            immersiveRouteActive &&
                                                            !_loadingChromeLocked,
                                                        child: TickerMode(
                                                          enabled:
                                                              !immersiveRouteActive ||
                                                              _loadingChromeLocked,
                                                          child: (GlobalMiniPlayer(
                                                            loading:
                                                                _loadingChromeLocked,
                                                    globalSongs: nasSongs,
                                                            initialMemoryScope:
                                                                _homePlaybackMemoryScope,
                                                            localPlaybackMode:
                                                                _isLocalPlaybackMode,
                                                            // 全局队列入口必须作为“播放中置”
                                                            // 悬浮播放器内部按钮渲染，不再使用
                                                            // HomeScreen 额外覆盖层。
                                                            globalQueueOpen:
                                                                layoutShowQueuePanel,
                                                            onGlobalQueueTap:
                                                                _toggleGlobalQueuePanel,
                                                    mvPanelOpen: mvPanelOpen,
                                                    onMvTap: () =>
                                                        _setMvPanelOpen(
                                                          !mvPanelOpen,
                                                        ),
                                                    fullscreenLyricsOpen:
                                                        _activeNestedRouteName ==
                                                        TTMvLyricsRoute.routeName,
                                                    onFullscreenLyricsTap:
                                                        _toggleFullscreenLyrics,
                                                            onRefresh:
                                                                _isLocalPlaybackMode
                                                                ? _manualRefresh
                                                                : _requestHomeRefresh,
                                                            onPlaylistCreated: (newPlaylist) {
                                                              if (_isLocalPlaybackMode)
                                                                return;
                                                              if (mounted) {
                                                                _beginHomeLocalGate(
                                                                  _homePlaylistRowGateKey,
                                                                  label: '更新歌单',
                                                                );
                                                                setState(() {
                                                          nasPlaylists.insert(
                                                                        0,
                                                                        newPlaylist,
                                                                      );
                                                                  _notifyPlaylistDataChanged();
                                                                });
                                                                _publishPlaylistSessionSnapshot(
                                                                  reason:
                                                                      'mini-player-playlist-created',
                                                                );
                                                                _completeHomeLocalGate(
                                                                  _homePlaylistRowGateKey,
                                                                );
                                                              }
                                                            },
                                                            onNestedPush:
                                                        (page, routeName) {
                                                                  _nestedPush(
                                                                    context,
                                                                    page,
                                                                    routeName:
                                                                        routeName,
                                                                  );
                                                                },
                                                          )),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },
                                            );
                                          },
                                        ),

                                        const SizedBox.shrink(),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
      ),
    );
    return TTBatchPanelScope(
      controller: _batchPanel,
      available: isLargeScreen && !_loadingChromeLocked,
      child: TTArtistNavigationScope(
        spokenActions: _playingSpokenActions,
        onNestedPush: (page, routeName) {
          if (mounted) _nestedPush(context, page, routeName: routeName);
        },
        onQueueHandoff: (page, routeName) {
          if (!mounted) return;
          _nestedPush(context, page, routeName: routeName);
          _openGlobalQueuePanel();
          {}
        },
        child: TTHomeLoadingInteractionLock(
          locked: _loadingChromeLocked,
          child: TTAccountLoadingGate(
            loading: !_isLocalPlaybackMode && _loadingChromeLocked,
            failed:
                !_isLocalPlaybackMode &&
                _loadingChromeLocked &&
                _lastLibraryBootError.trim().isNotEmpty &&
                !_hasRenderableLibrarySnapshot,
            child: TTThemeBackground(child: shell),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeContent(
    BuildContext context,
    bool isLight,
    Color mainText,
    Color subText,
    Color cardBg,
    Color accentColor,
    Color dividerColor,
    bool isLargeScreen, {
    required bool interactionLocked,
  }) {
    final categories = ValueListenableBuilder<TTHomeSelection>(
      valueListenable: _homeCategory,
      builder: (context, selection, _) {
        Widget ready({bool musicOnly = false}) {
          final content = _buildHomeReadyContent(
        context,
        isLight,
        mainText,
        subText,
        cardBg,
        accentColor,
        dividerColor,
        isLargeScreen,
        interactionLocked: interactionLocked,
            musicOnly: musicOnly,
          );
          return widget.platformAccount == null
              ? content
              : TTHomePlatformContentGate(
                  session: widget.platformAccount!,
                  child: content,
                );
        }

        return _usesHomeCategories
            ? TTHomeCategoryView(
                session: _spokenSession,
                selection: selection,
                isLight: isLight,
                onChanged: _selectHomeCategory,
                builder: (selected) =>
                    selected.following ||
                        selected.category == TTHomeCategory.podcast ||
                        selected.category == TTHomeCategory.audiobook
                    ? _homeCategoryBody(selected)
                    : ready(
                        musicOnly: selected.category == TTHomeCategory.music,
      ),
              )
            : ready();
      },
    );
    // Platform sections already own their cold-start gate. A pull refresh
    // leaves the live scroll view mounted, visible and interactive.
    if (widget.platformAccount != null) return categories;
    return ListenableBuilder(
      listenable: _homePageRefreshController,
      child: categories,
      builder: (context, child) => TTPageLoadingGate(
        loading: _homePageRefreshController.isVisibleRefreshing,
        child: child!,
    ),
  );
  }

  Widget _buildHomeReadyContent(
    BuildContext context,
    bool isLight,
    Color mainText,
    Color subText,
    Color cardBg,
    Color accentColor,
    Color dividerColor,
    bool isLargeScreen, {
    required bool interactionLocked,
    bool musicOnly = false,
  }) {
    final double bottomContentPadding = TTPageBottomSpace.padding(context);
    const double contentTopInset = 0.0;

    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      appBar: null,
      body: TTArtworkColorScope(
        artworkColor: TTGlobalArtworkThemeController.instance.color,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (!_usesHomeCategories)
            Positioned.fill(
              child: TTGlobalArtworkGradientLayer(isLight: isLight),
            ),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(top: contentTopInset),
                child: AbsorbPointer(
                  absorbing: interactionLocked,
                  // 首启门禁只遮挡输入，真实滚动树始终保持挂载。
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _handleHomeVerticalScrollNotification,
                    child: CustomScrollView(
                      key: const ValueKey<String>('home-content-sliver-tree'),
                      controller: _homeScrollController,
                      cacheExtent: _homeVerticalCacheExtent(context),
                      physics: const TTScrollPhysics(alwaysScrollable: true),
                      slivers:
                          <Widget>[
                        TTSliverNetworkRefreshControl(
                          key: const ValueKey<String>(
                            'home-native-refresh-sliver',
                          ),
                          controller: _homePageRefreshController,
                                  blocksPage: widget.platformAccount == null,
                          onRefresh: _manualRefresh,
                          isLight: isLight,
                                  policy:
                                      TTSliverNetworkRefreshPolicy.homeDetached,
                        ),

                        // Three pane headers share their first-row axis.
                                if (!_usesHomeCategories)
                        _buildPinnedStatChipBarSliver(
                          context,
                          isLight: isLight,
                          mainText: mainText,
                        ),

                        _buildHomeHeaderSliver(
                          context,
                          isLight: isLight,
                          mainText: mainText,
                          subText: subText,
                          cardBg: cardBg,
                          isLargeScreen: isLargeScreen,
                        ),

                                if (widget.platformAccount?.platform ==
                                    TTMusicPlatform.netease)
                                  SliverToBoxAdapter(
                                    child: _buildNeteaseFeaturedSection(
                                      isLight,
                                    ),
                                  ),

                                if (widget.platformAccount == null)
                        ListenableBuilder(
                          listenable: Listenable.merge([
                            _homeDataUpdateTrigger,
                            _recentAlbumUpdateTrigger,
                          ]),
                                    builder:
                                        (BuildContext context, Widget? child) {
                            return _buildLazyHomeBoxSliver((
                              BuildContext sliverContext,
                            ) {
                              return _buildRecentAddedSectionBox(
                                sliverContext,
                                isLight: isLight,
                                mainText: mainText,
                                subText: subText,
                                accentColor: accentColor,
                              );
                            });
                          },
                        ),

                                if (widget.platformAccount != null) ...[
                                  SliverToBoxAdapter(
                                    child: _buildPlatformLibraryPlaylists(
                                      context,
                                      owned: true,
                                      isLight: isLight,
                                    ),
                                  ),
                                  _buildNativePlatformHomeSliver(
                                    context,
                                    isLight: isLight,
                                    musicOnly: musicOnly,
                                  ),
                                  if (widget.platformAccount!.platform ==
                                          TTMusicPlatform.qq ||
                                      widget.platformAccount!.platform ==
                                          TTMusicPlatform.kugou)
                                    SliverToBoxAdapter(
                                      child: TTHomeRecentlyPlayed(
                                        localPlaybackMode: false,
                                        isLight: isLight,
                                        collectionCardBuilder:
                                            _buildRecentCollectionCard,
                                        onShowAll: _openRecentPlaybackBrowse,
                                      ),
                                    ),
                                  SliverToBoxAdapter(
                                    child: _buildPlatformLibraryPlaylists(
                                      context,
                                      owned: false,
                                      isLight: isLight,
                                    ),
                                  ),
                                ] else
                        SliverToBoxAdapter(
                          child: _buildDailyMixSection(
                            context,
                            isLight: isLight,
                          ),
                        ),

                                if (widget.platformAccount == null)
                        SliverToBoxAdapter(
                                    child: _buildNeteaseFeaturedSection(
                                      isLight,
                          ),
                        ),

                                if (widget.platformAccount == null)
                        SliverToBoxAdapter(
                          child: _isLocalPlaybackMode
                              ? _buildSectionHeader(
                                  context,
                                  '歌单与本地文件夹',
                                  mainText,
                                  accentColor,
                                  showAll: true,
                                  onTapAll: () =>
                                                _openHomePlaylistsBrowse(
                                                  context,
                                                ),
                                )
                              : TTHomeSectionHeader(
                                  title: '你的热门歌单',
                                  subtitle: '根据你最爱的歌曲',
                                  isLight: isLight,
                                  onShowAll: () =>
                                                _openHomePlaylistsBrowse(
                                                  context,
                                ),
                        ),
                                  ),
                                if (widget.platformAccount == null)
                        _buildPopularPlaylistsRailSliver(
                          context,
                          isLight: isLight,
                          mainText: mainText,
                          subText: subText,
                        ),

                                if (widget.platformAccount == null)
                        SliverToBoxAdapter(
                          child: TTHomeRecentlyPlayed(
                            localPlaybackMode: _isLocalPlaybackMode,
                            isLight: isLight,
                                      collectionCardBuilder:
                                          _buildRecentCollectionCard,
                            onShowAll: _openRecentPlaybackBrowse,
                          ),
                        ),

                                if (widget.platformAccount == null)
                        SliverToBoxAdapter(
                          child: _buildSectionHeader(
                            context,
                            '最常播放',
                            mainText,
                            accentColor,
                          ),
                        ),
                                if (widget.platformAccount == null)
                        _buildMostPlayedGridSliver(
                          context,
                          isLight,
                          cardBg,
                          mainText,
                          subText,
                        ),

                                if (widget.platformAccount == null)
                        _buildNetworkPlaylistsSliver(
                          context,
                          isLight: isLight,
                          mainText: mainText,
                          accentColor: accentColor,
                        ),

                                if (widget.platformAccount == null)
                        ValueListenableBuilder<int>(
                          valueListenable: _homeDataUpdateTrigger,
                          builder:
                              (
                                BuildContext context,
                                int revision,
                                Widget? child,
                              ) {
                                return ValueListenableBuilder<int>(
                                  valueListenable:
                                      _homeArtistArtworkUpdateTrigger,
                                  builder:
                                      (
                                        BuildContext context,
                                        int artworkRevision,
                                        Widget? child,
                                      ) {
                                        return _buildLazyHomeBoxSliver((
                                          BuildContext sliverContext,
                                        ) {
                                          return _buildHotArtistsSectionBox(
                                            sliverContext,
                                            isLight: isLight,
                                            mainText: mainText,
                                            subText: subText,
                                            accentColor: accentColor,
                                          );
                                        });
                                      },
                                );
                              },
                        ),
                        if (_isLocalPlaybackMode)
                          ..._buildFavoriteSongsSectionSlivers(
                            context,
                            isLight: isLight,
                            mainText: mainText,
                            subText: subText,
                            accentColor: accentColor,
                          ),
                        if (_isLocalPlaybackMode) ...<Widget>[
                          SliverToBoxAdapter(
                            child: _buildSectionHeader(
                              context,
                              '本地专辑',
                              mainText,
                              accentColor,
                              showAll: true,
                              onTapAll: () => _openHomeAlbumsBrowse(
                                context,
                                title: '本地专辑',
                                albums: _getRecommendedAlbums,
                                routeName: 'AllAlbumsScreen_所有专辑',
                              ),
                            ),
                          ),
                          _buildLocalAlbumsRailSliver(
                            context,
                            isLight,
                            mainText,
                            subText,
                          ),
                                ] else if (widget.platformAccount == null)
                          _buildFeaturedAndAlbumsSectionSliver(
                            context,
                            isLight: isLight,
                            mainText: mainText,
                            subText: subText,
                            accentColor: accentColor,
                          ),

                                if (!_isLocalPlaybackMode &&
                                    widget.platformAccount == null)
                          ..._buildFavoriteSongsSectionSlivers(
                            context,
                            isLight: isLight,
                            mainText: mainText,
                            subText: subText,
                            accentColor: accentColor,
                          ),

                                if (!_isLocalPlaybackMode &&
                                    widget.platformAccount == null)
                          ValueListenableBuilder<int>(
                            valueListenable: _homeDataUpdateTrigger,
                            builder:
                                (
                                  BuildContext context,
                                  int revision,
                                  Widget? child,
                                ) {
                                  return _buildLazyHomeBoxSliver((
                                    BuildContext sliverContext,
                                  ) {
                                    return TTForYouMvSection(
                                      globalSongs: nasSongs,
                                      scrollActiveListenable:
                                          _homeVerticalScrollActive,
                                    );
                                  });
                                },
                          ),

                                if (widget.platformAccount case final platform?)
                                  _buildPlatformForYouSliver(platform, isLight),
                        SliverToBoxAdapter(
                          child: SizedBox(height: bottomContentPadding),
                        ),
                              ].indexed
                              .map((entry) {
                        // Refresh/pinned chrome own their native geometry;
                        // content sections preserve the reader's visual anchor.
                        if (entry.$1 < 2) return entry.$2;
                        return TTHomeStableSliver(
                          key: entry.$2.key == null
                              ? null
                                      : ValueKey((
                                          'home-stable-section',
                                          entry.$2.key,
                                        )),
                          sliver: entry.$2,
                        );
                              })
                              .toList(growable: false),
                    ),
                  ),
                ),
              ),
            ),
            ...[],
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // 商业级区块 Sliver 包装器
  //
  // SliverToBoxAdapter 自己不插入 RepaintBoundary，而它包住的是一整个区块
  // （标题 + 横向 Rail / 网格）。没有边界时，区块内部任何一次重绘——横向 Rail
  // 滚动、封面淡入、marquee 走字——的脏区都会一路上冒到视口图层，逼着同一帧里
  // 其它区块跟着重新光栅化。这是首页滚动掉帧最典型的成因之一。
  //
  // 注意这里不能用 AutomaticKeepAliveClientMixin：keep-alive 是
  // SliverMultiBoxAdaptorElement 的能力，装在 SliverToBoxAdapter 里是纯空转。
  // 而 SliverToBoxAdapter 本身就不会回收子节点，本来就不需要保活。
  // ============================================================================
  Widget _buildLazyHomeBoxSliver(
    Widget Function(BuildContext context) builder,
  ) {
    return SliverToBoxAdapter(
      child: RepaintBoundary(child: Builder(builder: builder)),
    );
  }

  Widget _buildHomeHeaderSliver(
    BuildContext context, {
    required bool isLight,
    required Color mainText,
    required Color subText,
    required Color cardBg,
    required bool isLargeScreen,
  }) {
    return ValueListenableBuilder<int>(
      valueListenable: _homeDataUpdateTrigger,
      builder: (BuildContext context, int revision, Widget? child) {
        return SliverToBoxAdapter(
          child: _buildHomeHeaderBox(
            context,
            isLight: isLight,
            mainText: mainText,
            subText: subText,
            cardBg: cardBg,
            isLargeScreen: isLargeScreen,
          ),
        );
      },
    );
  }

  Widget _buildHomeHeaderBox(
    BuildContext context, {
    required bool isLight,
    required Color mainText,
    required Color subText,
    required Color cardBg,
    required bool isLargeScreen,
  }) {
    final Widget greeting = _buildGreeting(mainText, isLargeScreen);

    // 移动端只有竖直排布，没有滚动折叠：直接给容器传 0 进度。
    // 移动端统计仍是大图卡片 rail，随问候语一起折叠。
    {}

    // 桌面端：统计标签已抽到常驻胶囊栏（_buildPinnedStatChipBarSliver），翻页时钟
    // 已移除，Hero 只剩问候语随滚动折叠。折叠数学统一交给 TTHomeCollapsibleHeader，
    // 它只监听 _homeProfileCollapseProgress 重建这一小块 Hero，不触发下方长列表、
    // 封面与导航树重建。
    return TTHomeCollapsibleHeader(
      progressListenable: _homeProfileCollapseProgress,
      greeting: greeting,
    );
  }

  /// 四个入口胶囊的横向排布，桌面常驻栏与中屏 Hero 内联复用同一份。
  Widget _buildStatChipRow(
    List<Map<String, Object>> stats, {
    required bool isLight,
    required Color mainText,
  }) {
    return TTHorizontalRail(
      shrinkWrap: true,
      builder: (controller) => SingleChildScrollView(
        controller: controller,
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int index = 0; index < stats.length; index++) ...[
              if (index > 0) const SizedBox(width: TTModuleLayout.unit),
              _buildDesktopStatChip(
                stats[index],
                isLight: isLight,
                mainText: mainText,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 桌面端常驻在固定顶栏正下方的资料库入口胶囊栏。
  ///
  /// 滚动吸顶后淡入与艺术家详情页同款的不透明衬底（ttProfileCollapseSurfaceColor）
  /// + 底部分隔线，无缝贴合固定顶栏；静止在内容流中时无衬底，胶囊直接浮在页面上。
  Widget _buildPinnedStatChipBarSliver(
    BuildContext context, {
    required bool isLight,
    required Color mainText,
  }) {
    final Widget chips = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: TTHomeMediaLayout.sectionHorizontalPadding,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: _usesHomeCategories
            ? TTHomeCategoryBar(
                category:
                    widget.platformAccount?.platform.isSpokenOnlyHome == true
                    ? TTHomeCategory.podcast
                    : TTHomeCategory.all,
                categories: ttHomeCategories(widget.platformAccount?.platform),
                isLight: isLight,
                onSelected: (category) =>
                    _selectHomeCategory(TTHomeSelection(category)),
              )
            : _buildStatChipRow(
                _buildHomeStatsData(),
                isLight: isLight,
                mainText: mainText,
              ),
      ),
    );

    // 衬底与艺术家详情页固定顶栏统一：横向铺满整栏，底色由实时封面主色推导，
    // 展开动画随 Hero 折叠进度施加 easeOutCubic。静止在内容流里时折叠进度为 0、
    // 衬底透明，胶囊浮在页面上；Hero 折叠吸顶时淡入纯不透明单色 + 底部分隔线。
    final Widget backdrop = TTHomePinnedChipBackdrop(
      collapseProgress: _homeProfileCollapseProgress,
      isLight: isLight,
    );

    return SliverPersistentHeader(
      pinned: true,
      delegate: TTHomePinnedChipBarDelegate(
        extent: TTModuleLayout.panelHeaderExtent(
          MediaQuery.textScalerOf(context),
        ),
        rebuildToken: isLight ? 1 : 0,
        builder: (BuildContext context) {
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Positioned.fill(child: backdrop),
              chips,
            ],
          );
        },
      ),
    );
  }

  Widget _buildPopularPlaylistsRailSliver(
    BuildContext context, {
    required bool isLight,
    required Color mainText,
    required Color subText,
  }) {
    return ValueListenableBuilder<int>(
      valueListenable: _homeDataUpdateTrigger,
      builder: (BuildContext context, int revision, Widget? child) {
        return ValueListenableBuilder<int>(
          valueListenable: TTPlayer.instance.favoriteUpdateTrigger,
          builder: (BuildContext context, int favoriteRevision, Widget? child) {
            return TTHomePlaylistBuilder(
              includeLinked: false,
              linked: LinkedPlaylistService.instance.playlistsNotifier,
              library: nasPlaylists,
              liked: _isLocalPlaybackMode
                  ? null
                  : _buildGlobalLikedPlaylistNode(),
              builder: (context, homePopularPlaylists) =>
                  _buildLazyHomeBoxSliver((BuildContext sliverContext) {
                    return TTCardGateRefresh(
                      state: _localCardGates.listenableFor(
                        _homePlaylistRowGateKey,
                      ),
                      isLight: isLight,
                      borderRadius: TTCornerRadius.all,
                      layout: TTCardGateLayout.playlistRail,
                      semanticLabel: '你的热门歌单',
                      child: TTHomeMediaRail(
                        controller: _homePopularPlaylistsRailController,
                        storageKey: 'home-popular-playlists-rail',
                        itemCount: homePopularPlaylists.length,
                        itemBuilder: (BuildContext listContext, int index) =>
                            _buildPlaylistCardDynamic(
                              listContext,
                              homePopularPlaylists[index],
                              isLight,
                              mainText,
                              subText,
                            ),
                      ),
                    );
                  }),
            );
          },
        );
      },
    );
  }

  Widget _buildRecentAddedSectionBox(
    BuildContext context, {
    required bool isLight,
    required Color mainText,
    required Color subText,
    required Color accentColor,
  }) {
    final recentAlbums = _getRecentlyAddedAlbums();
    if (recentAlbums.isEmpty) return const SizedBox.shrink();
    final displayAlbums = recentAlbums.take(15).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          "最近添加",
          mainText,
          accentColor,
          showAll: true,
          onTapAll: () => _openHomeAlbumsBrowse(
            context,
            title: '最近添加',
            albums: _getRecentlyAddedAlbums,
            routeName: 'AllAlbumsScreen_最近添加',
            useServerAddedOrder: true,
          ),
        ),
        TTCardGateRefresh(
          state: _localCardGates.listenableFor(_homeRecentAddedRowGateKey),
          isLight: isLight,
          borderRadius: TTCornerRadius.all,
          layout: TTCardGateLayout.albumRail,
          semanticLabel: '最近添加',
          child: TTHomeMediaRail(
            controller: _homeRecentAlbumsRailController,
            storageKey: 'home-recent-added-rail',
            itemCount: displayAlbums.length,
            findChildIndexCallback: (key) {
              if (key is! ValueKey<String>) return null;
              final index = displayAlbums.indexWhere(
                (album) => _homeAlbumStableKey(album) == key.value,
              );
              return index < 0 ? null : index;
            },
            itemBuilder: (listContext, index) => _buildHomeAlbumCard(
              listContext,
              displayAlbums[index],
              isLight,
              mainText,
              subText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHotArtistsSectionBox(
    BuildContext context, {
    required bool isLight,
    required Color mainText,
    required Color subText,
    required Color accentColor,
  }) {
    _ensureHomeDerivedData();
    if (nasSongs.isEmpty || _cachedHomeArtists.isEmpty) {
      return const SizedBox.shrink();
    }
    final List<String> displayArtists = _cachedHomeArtists
        .take(15)
        .toList(growable: false);
    _scheduleArtistAvatarPrefetch(displayArtists);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          "当红艺人",
          mainText,
          accentColor,
          showAll: true,
          onTapAll: () => _openHomeArtistsBrowse(context),
        ),
        TTHomeMediaRail(
          controller: _homeHotArtistsRailController,
          storageKey: 'home-hot-artists-rail',
          itemCount: displayArtists.length,
          itemBuilder: (context, index) => _buildHomeArtistCard(
            context,
            displayArtists[index],
            isLight,
            mainText,
            subText,
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting(Color mainText, bool isLargeScreen) {
    final String accountName = _isLocalPlaybackMode
        ? 'Local Music'
        : (currentAPI.account.isNotEmpty ? currentAPI.account : 'Friend');
    return TTHomeGreeting(
      accountName: accountName,
      color: mainText,
      isLargeScreen: isLargeScreen,
    );
  }

  List<Map<String, Object>> _buildHomeStatsData() {
    _ensureHomeDerivedData();
    final int artistCount = _cachedArtistCount;
    final int albumCount = nasAlbums.length;
    final int songCount = nasSongs.length;

    return <Map<String, Object>>[
      <String, Object>{
        'type': LibraryType.artist,
        'title': '我的艺术家',
        'icon': TTIcons.userLine,
        'count': artistCount.toString(),
        'label': '艺术家',
        'imageAsset': UiAssets.homeArtistBg,
      },
      <String, Object>{
        'type': LibraryType.album,
        'title': '我的专辑',
        'icon': TTIcons.albumLine,
        'count': albumCount.toString(),
        'label': '专辑',
        'imageAsset': UiAssets.homeAlbumBg,
      },
      <String, Object>{
        'type': LibraryType.song,
        'title': '我的曲目',
        'icon': TTIcons.music2Fill,
        'count': songCount.toString(),
        'label': '曲目',
        'imageAsset': UiAssets.homeSongBg,
      },
      <String, Object>{
        'type': LibraryType.song,
        'title': '每日随机精选',
        'icon': kTTShuffleIcon,
        'count': songCount >= 100 ? '100' : songCount.toString(),
        'label': '每日随机 100',
        'imageAsset': UiAssets.homeDailyRandomBg,
        'isDailyRandom': true,
      },
    ];
  }

  /// 主页资料库入口胶囊：纯文字，无图标、无计数，对齐 Spotify 筛选 chip。
  ///
  /// 这些是导航入口而非互斥筛选项，没有持久选中态，因此统一渲染为中性胶囊，
  /// 交互反馈仅改变胶囊内部底色，不绘制外扩焦点背景或缩放按钮。
  Widget _buildDesktopStatChip(
    Map<String, Object> stat, {
    required bool isLight,
    required Color mainText,
  }) {
    final bool isDailyRandom = stat['isDailyRandom'] == true;
    final String title = stat['title']! as String;
    final String label = stat['label']! as String;

    return RepaintBoundary(
      key: ValueKey<String>('home-desktop-stat-$title'),
      child: TTFilterPill(
        label: label,
        foreground: mainText,
        isLight: isLight,
        onTap: () => _openHomeLibraryDetailPage(
          Map<String, dynamic>.from(stat),
          isDailyRandom: isDailyRandom,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    Color mainText,
    Color accentColor, {
    bool showAll = false,
    VoidCallback? onTapAll,
  }) {
    // Same geometry as every other home header; only the marquee title differs.
    return TTHomeSectionHeader(
      title: title,
      isLight: globalLightMode.value,
      titleBuilder: (style) => TTMarqueeText(
        title,
        style: style.copyWith(color: mainText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onShowAll: !showAll
          ? null
          : onTapAll ??
                () => _nestedPush(
                  context,
                  _buildHomeSongsBrowse(
                    title: _isLocalPlaybackMode ? '全部本地音乐' : '所有歌曲',
                    songs: () => nasSongs,
                  ),
                  routeName: 'HomeBrowse_AllSongs',
                ),
    );
  }

  Widget _buildMostPlayedGridSliver(
    BuildContext context,
    bool isLight,
    Color cardBg,
    Color mainText,
    Color subText,
  ) => ListenableBuilder(
    listenable: _mostPlayedChanges,
    builder: (context, _) {
      final player = TTPlayer.instance;
      final service = normalizeMusicServiceName(
        _isLocalPlaybackMode ? 'local' : currentAPI.serviceName,
      );
      final scope = _isLocalPlaybackMode
          ? null
          : MusicAccountScope.fromApi(currentAPI);
      final scopeKey = scope?.storagePrefix ?? 'local';
      final localCounts = service == 'local' || service == 'synology';
      final store = player.playFrequency;
      final ready = store.ready && store.scope == scopeKey;
      final serverScopeCurrent =
          scope != null && scope.sameIdentity(player.authenticatedAccountScope);
      final statisticsIssue = localCounts
          ? store.scope == scopeKey && store.failed
                ? ready
                      ? '播放统计尚未保存'
                      : '播放统计读取失败'
                : null
          : serverScopeCurrent && player.serverPlaySyncUncertain
          ? '播放记录尚未确认，当前显示已读取的服务端次数'
          : null;
      Future<void> retryStatistics() async {
        if (localCounts) {
          await (ready ? store.flush() : store.bind(scopeKey));
        } else {
          await _manualRefresh();
        }
      }

      final queue = _mostPlayedCache.read(
        source: nasSongs,
        scope: _buildCurrentSessionIdentity(),
        sourceRevision: _homeDataRevision,
        playRevision: localCounts
            ? store.revision
            : player.serverPlayRevision.value,
        accepts: (song) {
          final source = normalizeMusicServiceName(
            song['service'] ?? song['sourceService'],
          );
          final marker = (song['ttAccountScope'] ?? '').trim();
          return (source.isEmpty || source == service) &&
              (marker.isEmpty || marker == scope?.stableHash);
        },
        countFor: (song) => localCounts
            ? (ready ? store[(song['id'] ?? '').trim()]?.count ?? 0 : 0)
            : (serverScopeCurrent
                      ? player.serverPlayStats[(song['id'] ?? '').trim()]?.count
                      : null) ??
                  homePlayCount(song),
        lastPlayedFor: (song) => localCounts
            ? (ready ? store[(song['id'] ?? '').trim()]?.lastPlayedMs ?? 0 : 0)
            : serverScopeCurrent &&
                  player.serverPlayStats[(song['id'] ?? '').trim()] != null
            ? homeLastPlayedAt({
                'lastPlayedDate': player
                    .serverPlayStats[(song['id'] ?? '').trim()]!
                    .lastPlayed,
              })
            : homeLastPlayedAt(song),
        prepare: (song) =>
            _sanitizeSongForCurrentService(song, requireCanonical: true),
      );
      if (queue.isEmpty) {
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(
              left: TTHomeMediaLayout.sectionHorizontalPadding,
              bottom: TTModuleLayout.sectionTrailing,
            ),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    statisticsIssue ??
                        (localCounts && !ready
                            ? '正在读取播放统计…'
                            : localCounts
                            ? '开始听歌，常听的歌曲会出现在这里'
                            : '暂无服务端播放记录'),
                    style: TextStyle(color: subText),
                  ),
                ),
                if (statisticsIssue != null)
                  TTSilentRecovery(
                    operation: ('statistics', scopeKey),
                    recover: retryStatistics,
                  ),
              ],
            ),
          ),
        );
      }
      return SliverMainAxisGroup(
        slivers: [
          if (statisticsIssue != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: TTHomeMediaLayout.sectionHorizontalPadding,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        statisticsIssue,
                        style: TextStyle(color: subText),
                      ),
                    ),
                    TTSilentRecovery(
                      operation: ('statistics', scopeKey),
                      recover: retryStatistics,
                    ),
                  ],
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              TTHomeMediaLayout.sectionHorizontalPadding,
              0,
              TTHomeMediaLayout.sectionHorizontalPadding,
              TTModuleLayout.sectionTrailing,
            ),
            sliver: TTHomeRecentGridSliver(
              songs: queue,
              itemBuilder: (context, index) => _buildCard(
                queue[index],
                isLight,
                cardBg,
                mainText,
                customPlaylist: queue,
                playbackIndex: index,
                preparedPlaylist: true,
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _buildPlaylistCoverFallback({
    double borderRadius = TTCornerRadius.small,
  }) {
    return ClipRRect(
      borderRadius: TTCornerRadius.from(borderRadius),
      child: const TTArtworkPlaceholder(),
    );
  }

  Widget _buildGridCover(List<String>? urls, {int cacheSize = 420}) {
    return ValueListenableBuilder<bool>(
      valueListenable: globalQuadCoverMode,
      builder: (context, useQuad, child) {
        final String visualSignature =
            '${useQuad ? 'quad' : 'single'}|${_playlistCoverVisualSignature(urls)}';
        if (urls == null || urls.isEmpty) {
          return KeyedSubtree(
            key: ValueKey<String>('playlist-cover::$visualSignature'),
            child: _buildPlaylistCoverFallback(),
          );
        }
        Widget cover(String url, {required double borderRadius}) {
          return buildCover(
            url,
            borderRadius: borderRadius,
            cacheSize: cacheSize,
            animateLoadTransition: false,
            placeholderBuilder: () =>
                _buildPlaylistCoverFallback(borderRadius: borderRadius),
          );
        }

        if (!useQuad || urls.length < 4) {
          return KeyedSubtree(
            key: ValueKey<String>('playlist-cover::$visualSignature'),
            child: cover(urls.first, borderRadius: 10),
          );
        }
        return KeyedSubtree(
          key: ValueKey<String>('playlist-cover::$visualSignature'),
          child: Container(
            decoration: BoxDecoration(borderRadius: TTCornerRadius.all),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: cover(urls[0], borderRadius: 0)),
                      Expanded(child: cover(urls[1], borderRadius: 0)),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: cover(urls[2], borderRadius: 0)),
                      Expanded(child: cover(urls[3], borderRadius: 0)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================================
  // 我的锁定（历史侧边栏顶部固定区）
  // --------------------------------------------------------------------------
  // 主页是唯一持有当前服务端曲库与嵌套路由的一方，因此由主页向锁定仓库注册
  // 打开器：锁定条目只保存定位信息，打开瞬间才用最新数据解析，永不读到过期
  // 歌曲快照。三端（群晖 / Emby / Navidrome）与本地播放模式共用同一实现，
  // 数据按 `MusicAccountScope.storagePrefix` 天然隔离。
  // ==========================================================================

  TTMusicCollectionSearchIndex _buildMusicCollectionSearchIndex() {
    // Home owns the authenticated/current local snapshot and its navigation.
    // Never source a search from playback history or a previous account cache.
    if (_isHomeInteractionLocked) {
      return TTMusicCollectionSearchIndex(
        songs: const [],
        collections: const [],
      );
    }
    return TTMusicCollectionSearchIndex(
      songs: nasSongs,
      collections: _sidebarLibraryEntries(),
    );
  }

  List<TTMusicCollectionSearchEntry> _sidebarLibraryEntries() {
    if (_isHomeInteractionLocked) return const [];
    _ensureHomeDerivedData();
    final native = widget.platformAccount?.serviceName == 'netease';
    final sections =
        widget.platformAccount?.homeSections.value ??
        const <TTPlatformHomeSection>[];
    final artists =
        sections
            .where((section) => section.id == 'artists')
            .firstOrNull
            ?.rows ??
        const <TTPlatformRow>[];
    final albums = native
        ? sections
                  .where((section) => section.id == 'albums')
                  .firstOrNull
                  ?.rows ??
              const <TTPlatformRow>[]
        : nasAlbums;
    return <TTMusicCollectionSearchEntry>[
      for (final playlist in _buildSidebarPlaylists())
        TTMusicCollectionSearchEntry(
          type: 'playlist',
          id: playlist['id'] ?? '',
          name: playlist['name'] ?? playlist['title'] ?? '',
          coverUrl: playlist['coverUrl'] ?? playlist['coverPath'] ?? '',
          source: playlist,
        ),
      if (native)
        for (final artist in artists)
          TTMusicCollectionSearchEntry(
            type: 'artist',
            id: artist['id']!,
            name: artist['name'] ?? '',
            source: artist,
            coverUrl: artist['coverUrl'] ?? '',
          ),
      if (!native)
      for (final artist in _cachedHomeArtists)
        TTMusicCollectionSearchEntry(
          type: 'artist',
          id: artist,
          name: artist,
          source: artist,
          coverUrl: _isLocalPlaybackMode
              ? (_cachedArtistCovers[artist] ?? '')
              : _resolveHomeRemoteArtistAvatarUrl(artist),
        ),
      for (final album in albums)
        TTMusicCollectionSearchEntry(
          type: 'album',
          id: _homeAlbumStableKey(album),
          name: '${album['albumName'] ?? album['name'] ?? ''}',
          artist: _homeAlbumDisplayArtist(album),
          coverUrl:
              '${album['coverUrl'] ?? album['albumCoverUrl'] ?? album['coverPath'] ?? ''}',
          source: album,
        ),
    ];
  }

  List<Map<String, String>> _buildSidebarPlaylists() => buildHomePlaylistCards(
    linked: const [],
    library: nasPlaylists.where((playlist) => !_isLinkedPlaylist(playlist)),
    liked: _isLocalPlaybackMode ? null : _buildGlobalLikedPlaylistNode(),
    includeLinked: false,
  );

  Map<String, dynamic>? _sidebarCollectionSource(Map<String, dynamic> item) {
    final type = item['type'];
    if (type == 'playlist') {
      return _buildSidebarPlaylists()
          .where((p) => p['id'] == item['id'])
          .firstOrNull;
    }
    if (type == 'artist') {
      final entry = item['searchEntry'];
      if (entry is TTMusicCollectionSearchEntry &&
          entry.source is Map<String, String>) {
        return entry.source as Map<String, String>;
      }
      return {'name': item['name'] ?? item['id']};
    }
    if (type == 'album') {
      final entry = item['searchEntry'];
      if (entry is TTMusicCollectionSearchEntry &&
          entry.source is Map<String, dynamic>) {
        return entry.source as Map<String, dynamic>;
      }
      return nasAlbums
          .where(
            (album) =>
                (_homeAlbumStableKey(album) == item['id'] ||
                    album['albumName'] == item['name']) &&
                ('${item['artist'] ?? ''}'.isEmpty ||
                    _homeAlbumDisplayArtist(album) == item['artist']),
          )
          .firstOrNull;
    }
    return null;
  }

  String? _sidebarCollectionPlaybackId(Map<String, dynamic> item) {
    final source = _sidebarCollectionSource(item);
    if (source == null) return null;
    return switch (item['type']) {
      'playlist' => _homePlaylistCollectionId(Map<String, String>.from(source)),
      'album' => _homeAlbumCollectionId(source),
      'artist' => _homeCollectionId('artist', '${source['name']}'),
      _ => null,
    };
  }

  void _playSidebarCollection(Map<String, dynamic> item) {
    unawaited(_playSidebarCollectionAsync(item));
  }

  Future<void> _playSidebarCollectionAsync(Map<String, dynamic> item) async {
    if (!_ensureHomeInteractive()) return;
    final source = _sidebarCollectionSource(item);
    final id = _sidebarCollectionPlaybackId(item);
    if (source == null || id == null) return;
    try {
      final player = TTPlayer.instance;
      if (player.playbackCollectionId.value == id &&
          player.playlist.isNotEmpty) {
        await (player.isPlaying.value ? player.pause() : player.resume());
        return;
      }
      if (item['type'] == 'playlist') {
        await _playHomePlaylist(context, Map<String, String>.from(source));
        return;
      }
      _ensureHomeDerivedData();
      var songs = item['type'] == 'artist'
          ? (_cachedHomeArtistSongs['${source['name']}'] ??
                const <Map<String, String>>[])
          : _homeAlbumSongs(source);
      final platform = widget.platformAccount;
      if (item['type'] == 'artist' &&
          songs.isEmpty &&
          platform?.serviceName == 'netease' &&
          source['ttPlatformScope'] == platform?.libraryScope) {
        songs = await platform!.neteaseArtistSongs('${source['id']}');
        if (!mounted || !identical(platform, TTPlatformSession.current)) return;
      }
      if (item['type'] == 'album' &&
          (widget.platformAccount != null ||
              songs.isEmpty ||
              source['recentRemotePending'] == true)) {
        await _openPendingRecentAlbum(context, source, playAfterLoad: true);
        return;
      }
      if (songs.isEmpty) {
        _showHomeLibraryToast('暂无可播放歌曲');
        return;
      }
      await _playHomeSongFromScopedPlaylist(
        songs.first,
        songs,
        collectionId: id,
      );
    } catch (_) {
      if (mounted) _showHomeLibraryToast('暂时无法播放，请稍后重试');
    }
  }

  List<Map<String, dynamic>> _sidebarLibraryCollections() => [
    for (final entry in _sidebarLibraryEntries()) entry.snapshot,
  ];

  void _openAllLibrarySongs() {
    if (!_ensureHomeInteractive()) return;
    _nestedPush(
      context,
      AllSongsScreen(
        title: '全部歌曲',
        songs: nasSongs.map((song) => Map<String, dynamic>.from(song)).toList(),
        globalSongs: nasSongs,
        onRefresh: _manualRefresh,
        loadSongs: () async =>
            nasSongs.map((song) => Map<String, String>.from(song)).toList(),
      ),
      routeName: 'AllSongsScreen_LibraryAll',
    );
  }

  void _openLibraryManagement(BuildContext anchorContext) {
    if (!_ensureHomeInteractive()) return;
    final Widget page = ListenableBuilder(
      listenable: _libraryDataUpdateTrigger,
      builder: (context, _) => TTLibraryManagementPage(
        songs: nasSongs,
        playlists: nasPlaylists,
        playlistCovers: playlistCoverCache,
        onRefresh: _manualRefresh,
        localController: _isLocalPlaybackMode ? _localLibrary : null,
        onAddFiles: _pickLocalFiles,
        onAddFolder: _pickLocalFolder,
        onLocalLibraryChanged: _reconcileLocalPlayerAfterLibraryMutation,
        onPlaylistsUpdated: (updated) {
          if (!mounted) return;
          setState(() => nasPlaylists = updated);
          _notifyPlaylistDataChanged();
          _publishPlaylistSessionSnapshot(reason: 'sidebar-playlists-updated');
        },
        dialogMode: true,
        onOpenPlaylist: (playlist) {
          Navigator.of(context, rootNavigator: true).pop();
          unawaited(_openHomePlaylist(context, playlist));
        },
        onOpenLiked: () {
          Navigator.of(context, rootNavigator: true).pop();
          unawaited(
            _openHomePlaylist(context, _buildGlobalLikedPlaylistNode()),
          );
        },
      ),
    );
    final bool desktop =
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS;
    if (!desktop && _isLocalPlaybackMode) {
      _nestedPush(context, page, routeName: 'TTLibraryManagementPage');
      return;
    }
    if (_isLocalPlaybackMode) {
      unawaited(
        showTTPlaylistDialog<void>(
          context: context,
          barrierLabel: '关闭本地文件管理',
          inputDialog: false,
        builder: (dialogContext) {
          final size = MediaQuery.sizeOf(dialogContext);
          return TTPlaylistDialogFrame(
            width: (size.width - 48).clamp(320.0, 920.0),
              height: (size.height - 72).clamp(320.0, 820.0),
              child: page,
          );
        },
        ),
      );
      return;
    }
    unawaited(
      TTPlaylistPopover.show(
      context: anchorContext,
      label: '管理歌单',
      builder: (_) => page,
      ),
    );
  }

  bool _creatingSidebarPlaylist = false;
  bool _playlistTransferOpen = false;
  TTPlaylistImportController? _playlistImport;

  bool get _canImportPlaylist =>
      !_isLocalPlaybackMode &&
      (currentAPI.capabilities.canCreatePlaylist ||
          currentAPI is TTPlatformSession &&
              currentAPI.capabilities.canAddSongToPlaylist);

  Future<void> _openPlaylistTransfer(bool exportMode) async {
    if (_playlistTransferOpen || !_ensureHomeInteractive()) return;
    if (!exportMode && !_canImportPlaylist) return;
    final api = currentAPI;
    final session = _buildCurrentSessionIdentity();
    bool isCurrent() =>
        mounted &&
        session == _buildCurrentSessionIdentity() &&
        identical(api, currentAPI);
    _playlistTransferOpen = true;
    _dismissGlobalSearchPanel();
    try {
      if (!exportMode) {
        if (_playlistImport?.current != true) {
          _playlistImport?.dispose();
          _playlistImport = TTPlaylistImportController(
            api: api,
            library: () => nasSongs,
            isCurrent: isCurrent,
            onStarted: TTLibraryImportPrompt.dismiss,
          onImported: (playlist) {
              if (!isCurrent()) return;
            PlaylistActionHelper.invalidatePlaylistCache();
              if (api.capabilities.canCreatePlaylist) {
            globalPlaylistCreated.value = {
                  ...playlist,
                  'service': api.serviceName,
                  'sourceService': api.serviceName,
            };
              }
            unawaited(_manualRefresh());
          },
          );
        }
        await _playlistImport!.open(
          _activeNavigatorKey.currentState?.overlay?.context ?? context,
        );
        return;
      }
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            TTPlaylistTransferView.export(api: api, isCurrent: isCurrent),
      );
    } finally {
      _playlistTransferOpen = false;
    }
  }

  Future<void> _createSidebarPlaylist() async {
    if (_creatingSidebarPlaylist || !_ensureHomeInteractive()) return;
    final api = currentAPI;
    if (!api.capabilities.canCreatePlaylist) {
      _showHomeLibraryToast('当前服务不支持创建歌单');
      return;
    }
    final session = _buildCurrentSessionIdentity();
    _creatingSidebarPlaylist = true;
    _dismissGlobalSearchPanel();
    try {
      await showTTPlaylistDialog<void>(
        context: context,
        inputDialog: true,
        builder: (dialogContext) => TTPlaylistDialogFrame(
          child: TTPlaylistCreateForm(
            showPlaylistType: api is SynologyAPI,
            onSubmit: (draft) => _submitSidebarPlaylist(api, session, draft),
            onCancel: () =>
                Navigator.of(dialogContext, rootNavigator: true).pop(),
            onCreated: () =>
                Navigator.of(dialogContext, rootNavigator: true).pop(),
          ),
        ),
      );
    } finally {
      _creatingSidebarPlaylist = false;
    }
  }

  Future<String?> _submitSidebarPlaylist(
    MusicAPI api,
    String session,
    TTPlaylistDraft draft,
  ) async {
              if (!mounted || session != _buildCurrentSessionIdentity())
                return '登录状态已变化，请重新打开创建窗口';
    if (api is TTPlatformSession) {
      final id = await api.createVerifiedPlaylist(
                    draft.name,
                    isPublic: draft.isPublic,
      );
      if (mounted && identical(MusicAPI.platformAccount, api)) {
        PlaylistActionHelper.invalidatePlaylistCache();
        globalPlaylistCreated.value = {
          'id': id,
          'remotePlaylistId': id,
          'name': draft.name,
          'type': 'personal',
          'canEdit': 'true',
          'isOwner': 'true',
          'ownerId': api.account,
          'service': api.serviceName,
          'source': api.serviceName,
          'ttPlatformScope': api.libraryScope,
        };
        unawaited(_manualRefresh());
      }
      return null;
    }
    final success = await api
        .createPlaylist(draft.name, type: draft.type, isPublic: draft.isPublic)
                  .timeout(const Duration(seconds: 45));
              if (!success) return '创建失败，请检查连接或歌单权限后重试';
              PlaylistActionHelper.invalidatePlaylistCache();
              if (mounted && session == _buildCurrentSessionIdentity()) {
                globalPlaylistCreated.value = {
                  'id': 'temp_${DateTime.now().microsecondsSinceEpoch}',
                  'name': draft.name,
                  'type': draft.type == 'personal' ? '个人歌单' : '群组共享',
                  'isPublic': '${draft.isPublic}',
                  'service': api.serviceName,
                  'sourceService': api.serviceName,
                };
                unawaited(_manualRefresh());
              }
              return null;
  }

  void _openMusicCollectionSearchEntry(
    BuildContext drawerContext,
    TTMusicCollectionSearchEntry entry,
  ) {
    if (!_ensureHomeInteractive()) return;
    final session = _buildCurrentSessionIdentity();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          session != _buildCurrentSessionIdentity() ||
          !_ensureHomeInteractive()) {
        return;
      }
      switch (entry.type) {
        case 'playlist':
          unawaited(
            _openHomePlaylist(context, entry.source as Map<String, String>),
          );
        case 'album':
          _openAlbumFromHome(context, entry.source as Map<String, dynamic>);
        case 'artist':
          if (entry.source case final Map<String, String> artist) {
            final platform = TTPlatformSession.current;
            if (platform == null || artist['ttPlatformScope'] != platform.libraryScope ||
                artist['service'] != platform.serviceName) return;
            unawaited(
              TTArtistNavigation.open(
                context,
                artistName: entry.name,
                platformArtistId: artist['id'],
                boundAvatarUrl: artist['coverUrl'] ?? '',
                allSongs: nasSongs,
                onNestedPush: (page, name, {preferOpaque = false}) =>
                    _nestedPush(context, page, routeName: name),
              ),
            );
          } else {
          _openArtistFromHome(context, entry.name);
      }
      }
    });
  }

  /// 主页歌单卡 -> 锁定描述符。
  TTPinnedShortcut? _playlistPinnedShortcut(Map<String, String> playlist) {
    final String id = (playlist['id'] ?? '').trim();
    final String name = (playlist['name'] ?? playlist['title'] ?? '').trim();
    if (id.isEmpty || name.isEmpty) return null;
    return TTPinnedShortcut(
      kind: kTTPinnedPlaylistKind,
      id: id,
      name: name,
      typeLabel: '歌单',
      service: _isLocalPlaybackMode ? 'local' : currentAPI.serviceName,
      hints: <String, String>{
        if ((playlist['source'] ?? '').trim().isNotEmpty)
          'source': (playlist['source'] ?? '').trim(),
        if ((playlist['coverUrl'] ?? '').trim().isNotEmpty)
          'coverUrl': (playlist['coverUrl'] ?? '').trim(),
        if ((playlist['coverPath'] ?? '').trim().isNotEmpty)
          'coverUrl': (playlist['coverPath'] ?? '').trim(),
      },
    );
  }

  /// 主页专辑/单曲卡 -> 锁定描述符。
  ///
  /// 身份统一用专辑名，与历史模块 `addRecentCollection('album')` 的 id 规则
  /// 一致，因此同一张专辑从主页或侧边栏锁定都会命中同一条记录。
  TTPinnedShortcut? _albumPinnedShortcut(Map<String, dynamic> album) {
    final String name = '${album['albumName'] ?? album['name'] ?? ''}'.trim();
    if (name.isEmpty || name == '未知专辑') return null;
    return TTPinnedShortcut(
      kind: kTTPinnedAlbumKind,
      id: name,
      name: name,
      typeLabel: _homeAlbumReleaseTypeLabel(album),
      service: _isLocalPlaybackMode ? 'local' : currentAPI.serviceName,
      hints: <String, String>{
        'albumName': name,
        if (_homeAlbumDisplayArtist(album).trim().isNotEmpty)
          'artist': _homeAlbumDisplayArtist(album).trim(),
        if ('${album['coverUrl'] ?? album['albumCoverUrl'] ?? album['coverPath'] ?? ''}'
            .trim()
            .isNotEmpty)
          'coverUrl':
              '${album['coverUrl'] ?? album['albumCoverUrl'] ?? album['coverPath']}'
                  .trim(),
      },
    );
  }

  /// 主页艺人卡 -> 锁定描述符。艺人名称作为稳定身份，头像只作为封面展示线索，
  /// 打开时仍由当前曲库重新解析歌曲，避免把歌曲快照写入锁定仓库。
  TTPinnedShortcut? _artistPinnedShortcut(String artistName) {
    final String name = artistName.trim();
    if (name.isEmpty || name == '未知歌手') return null;
    final String avatar = _resolveHomeRemoteArtistAvatarUrl(name).trim();
    final String fallback = (_cachedArtistCovers[name] ?? '').trim();
    return TTPinnedShortcut(
      kind: kTTPinnedArtistKind,
      id: name,
      name: name,
      typeLabel: '艺人',
      service: _isLocalPlaybackMode ? 'local' : currentAPI.serviceName,
      hints: <String, String>{
        if (avatar.isNotEmpty) 'artistAvatarUrl': avatar,
        if (fallback.isNotEmpty) 'coverUrl': fallback,
      },
    );
  }

  /// 主页卡片的「我的锁定」锚点式菜单。
  ///
  /// [anchorContext] 由 [TVHoverScale.onContextMenu] 提供，指向被操作的卡片，
  /// 因此遥控器菜单键（无指针坐标）也能把菜单锚定到卡片下沿。
  Future<void> _showHomePinnedMenu(
    BuildContext anchorContext,
    TTPinnedShortcut? shortcut,
    Offset? globalPosition, {
    Map<String, String>? playlist,
  }) async {
    if (shortcut == null || !_ensureHomeInteractive()) return;
    await showTTPinnedShortcutMenu(
      context: anchorContext,
      shortcut: shortcut,
      globalPosition: globalPosition,
      onShare: playlist != null && TTShareHelper.canSharePlaylist(playlist)
          ? () => TTShareHelper.sharePlaylist(context, playlist)
          : null,
    );
  }

  /// 把一张主页卡片包成「长按拖拽入库」的拖源。
  ///
  /// 仅在大屏生效；[shortcut] 为空（歌曲等不可锁定）时仍可拖拽，但落区拒收、
  /// 悬浮预览恒显禁止环，对应需求里「不能拖拽时显示红色警示圆环」。
  Widget _wrapHomeCardDraggable(
    BuildContext context, {
    required TTPinnedShortcut? shortcut,
    required String title,
    required Widget child,
  }) {
    {}
    return TTHomeCardDraggable(
      key: child.key,
      data: TTHomeCardDragData(shortcut: shortcut, title: title),
      child: child,
    );
  }

  /// 拖拽命中「音乐库」落区后的锁定动作。复用 [TTPinnedShortcuts] 既有链路，
  /// 失败时按原因给出友好提示，绝不静默吞掉。
  Future<void> _pinFromHomeCardDrag(
    TTHomeCardDragData data, {
    int? index,
  }) async {
    final TTPinnedShortcut? shortcut = data.shortcut;
    if (shortcut == null || !_canPinInSidebar(data)) return;
    _homeCardDragDidAccept = true;
    if (!_ensureHomeInteractive()) return;
    final TTPinnedShortcuts pins = TTPinnedShortcuts.instance;
    if (pins.containsShortcut(shortcut)) {
      if (!mounted) return;
      showTTGlobalBottomNotice(
        context: context,
        message: '「${shortcut.name}」已在音乐库中',
        type: TTGlobalBottomNoticeType.warning,
      );
      return;
    }
    final bool ok = await pins.pinAt(shortcut, index ?? 0);
    if (!mounted) return;
    if (ok) {
      showTTGlobalBottomNotice(
        context: context,
        message: '已添加「${shortcut.name}」到音乐库',
        type: TTGlobalBottomNoticeType.success,
      );
    } else {
      final String message = !pins.scopeReady
          ? '资料库尚未就绪，请稍后再试'
          : (pins.canPinMore
                ? '添加失败，请稍后再试'
                : '音乐库锁定已满（最多 ${TTPinnedShortcuts.maxPinned} 个）');
      showTTGlobalBottomNotice(
        context: context,
        message: message,
        type: TTGlobalBottomNoticeType.warning,
      );
    }
  }

  bool _canPinInSidebar(TTHomeCardDragData data) {
    final shortcut = data.shortcut;
    return shortcut != null &&
        (!shortcut.isPlaylist ||
            _buildSidebarPlaylists().any(
              (playlist) => playlist['id'] == shortcut.id,
            ));
  }

  /// 拖拽开始/结束时联动「音乐库」侧栏：关闭态自动揭示以承接落区，未成功落下
  /// 再收回，成功落下则保持打开以呈现结果。
  void _onHomeCardDragActiveChanged() {
    if (!mounted) return;
    final TTHomeCardDragData? active =
        TTHomeCardDragController.instance.active.value;
    final GlobalHistoryManager manager = GlobalHistoryManager.instance;
    final bool isLargeScreen = true;
    if (active != null) {
      if (isLargeScreen &&
          manager.isCurrentDrawerHost(_historyDrawerHostOwner) &&
          !manager.showHistoryDrawer.value) {
        _homeCardDragAutoRevealedHistory = true;
        _homeCardDragDidAccept = false;
        manager.setShowHistoryDrawer(true);
      }
      return;
    }
    // 拖拽结束。
    if (_homeCardDragAutoRevealedHistory &&
        !_homeCardDragDidAccept &&
        manager.isCurrentDrawerHost(_historyDrawerHostOwner)) {
      manager.setShowHistoryDrawer(false);
    }
    _homeCardDragAutoRevealedHistory = false;
    _homeCardDragDidAccept = false;
  }

  /// 打开一条锁定记录。由 [TTPinnedShortcuts] 在侧边栏点击时回调。
  void _openPinnedShortcut(
    BuildContext drawerContext,
    TTPinnedShortcut shortcut,
  ) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_resolveAndOpenPinnedShortcut(shortcut));
    });
  }

  Future<void> _resolveAndOpenPinnedShortcut(TTPinnedShortcut shortcut) async {
    if (!_ensureHomeInteractive()) return;

    if (shortcut.isPlaylist) {
      Map<String, String>? target;
      for (final Map<String, String> playlist
          in _buildHomePopularPlaylistsWithLiked()) {
        if ((playlist['id'] ?? '').trim() == shortcut.id) {
          target = playlist;
          break;
        }
      }
      if (target == null) {
        _reportPinnedShortcutUnavailable(shortcut);
        return;
      }
      unawaited(
        TTPinnedShortcuts.instance.syncDisplay(
          shortcut.copyWith(
            name: (target['name'] ?? target['title'] ?? shortcut.name).trim(),
          ),
        ),
      );
      await _openHomePlaylist(context, target);
      return;
    }

    if (shortcut.isArtist) {
      final artistId = shortcut.hint('platformArtistId');
      if (artistId.isNotEmpty) {
        final platform = TTPlatformSession.current;
        if (platform == null || shortcut.service != platform.serviceName ||
            shortcut.hint('ttPlatformScope') != platform.libraryScope) {
          _reportPinnedShortcutUnavailable(shortcut);
          return;
        }
        await TTArtistNavigation.open(
          context,
          artistName: shortcut.name,
          platformArtistId: artistId,
          boundAvatarUrl: shortcut.hint('boundAvatarUrl'),
          allSongs: nasSongs,
          onNestedPush: (page, name, {preferOpaque = false}) =>
              _nestedPush(context, page, routeName: name),
        );
        return;
      }
      final String artistName = shortcut.id.trim().isEmpty
          ? shortcut.name.trim()
          : shortcut.id.trim();
      if (artistName.isEmpty) {
        _reportPinnedShortcutUnavailable(shortcut);
        return;
      }
      unawaited(
        TTPinnedShortcuts.instance.syncDisplay(
          shortcut.copyWith(name: artistName, typeLabel: '艺人'),
        ),
      );
      if (!mounted) return;
      _openArtistFromHome(context, artistName);
      return;
    }

    final String artistHint = shortcut.hint('artist');
    Map<String, dynamic>? album;
    Map<String, dynamic>? nameOnlyMatch;
    for (final Map<String, dynamic> candidate in nasAlbums) {
      final String candidateName = '${candidate['albumName'] ?? ''}'.trim();
      if (candidateName != shortcut.id) continue;
      nameOnlyMatch ??= candidate;
      if (artistHint.isEmpty ||
          _homeAlbumDisplayArtist(candidate).trim() == artistHint) {
        album = candidate;
        break;
      }
    }
    album ??= nameOnlyMatch;
    if (album == null) {
      _reportPinnedShortcutUnavailable(shortcut);
      return;
    }

    unawaited(
      TTPinnedShortcuts.instance.syncDisplay(
        shortcut.copyWith(typeLabel: _homeAlbumReleaseTypeLabel(album)),
      ),
    );
    if (!mounted) return;
    _openAlbumFromHome(context, album);
  }

  void _reportPinnedShortcutUnavailable(TTPinnedShortcut shortcut) {
    if (!mounted) return;
    showTTGlobalBottomNotice(
      context: context,
      message: '「${shortcut.name}」在当前资料库中不存在，可长按取消锁定',
      type: TTGlobalBottomNoticeType.warning,
    );
  }

  List<String>? _sidebarPlaylistCoverUrls(String playlistId) {
    if (_isHomeInteractionLocked) return const [];
    for (final playlist in _buildHomePopularPlaylistsWithLiked()) {
      if ((playlist['id'] ?? '').trim() == playlistId) {
        return _homePlaylistCoverUrls(playlist);
      }
    }
    return null;
  }

  /// 歌单封面解析。卡片渲染与打开逻辑共用同一份解析，避免两处各写一遍。
  List<String>? _homePlaylistCoverUrls(
    Map<String, String> playlist, {
    List<Map<String, String>>? likedSongs,
  }) {
    final String playlistId = (playlist['id'] ?? '').trim();
    if (_isGlobalLikedPlaylist(playlist)) {
      return _collectCanonicalPlaylistCoverUrls(
        likedSongs ?? this._getCurrentServiceLikedSongs(),
      );
    }

    final String directCoverUrl = _ttResolveLinkedPlaylistCoverUrl(playlist);
    final List<String>? cachedCoverUrls = playlistCoverCache[playlistId];
    if (_isLinkedPlaylist(playlist) && (cachedCoverUrls?.isNotEmpty ?? false)) {
      return cachedCoverUrls;
    }
    if (directCoverUrl.isNotEmpty) {
      return _withFreshCoverSid(<String>[directCoverUrl]);
    }
    return cachedCoverUrls;
  }

  /// 打开一个歌单节点。
  ///
  /// 主页歌单卡与侧边栏「我的锁定」共用该入口，因此外接网络歌单、本地文件夹
  /// 歌单、全局已点赞歌单与服务端歌单四条分支只有一份实现。
  Future<void> _openHomePlaylist(
    BuildContext context,
    Map<String, String> playlist,
  ) async {
    final String playlistId = (playlist['id'] ?? '').trim();
    final bool isGlobalLikedPlaylist = _isGlobalLikedPlaylist(playlist);
    final bool isLinkedPlaylist = _isLinkedPlaylist(playlist);
    final String title = playlist['name'] ?? playlist['title'] ?? '未知歌单';
    if (!isGlobalLikedPlaylist && _loadingPlaylists.contains(playlistId)) {
      return;
    }
    final List<String>? coverUrls = _homePlaylistCoverUrls(playlist);

    // 点击瞬间冻结服务身份。异步拉取歌单期间即使用户切换 Emby/Synology，
    // 迟到结果也仍携带原服务证据，GlobalHistoryManager 会据此拒绝跨端落库。
    final MusicAPI requestApi = currentAPI;
    final shareScope = MusicAccountScope.fromApi(requestApi).stableHash;
    final String historyServiceAtTap = normalizeMusicServiceName(
      requestApi.serviceName,
    );
    final String historySessionAtTap =
        GlobalHistoryManager.instance.activeOnlineSessionToken;

    // 网络歌单必须先于本地文件夹分支判断。旧实现只要处于本地模式就
    // 把任何卡片都当成本地文件夹，导致 Spotify/QQ/网易歌单点击后错误地
    // 打开“全部本地音乐”。
    if (isLinkedPlaylist) {
      if (playlistId.isEmpty) return;
      GlobalHistoryManager.instance.addRecentCollection(
        <String, dynamic>{
          'id': playlistId,
          'name': title,
          'owner': playlist['owner'] ?? playlist['creatorName'] ?? '',
          'coverUrls': coverUrls ?? <String>[],
          'songs': const <Map<String, String>>[],
          'source': playlist['source'] ?? 'external',
          'service': playlist['service'] ?? playlist['sourceName'] ?? '',
          if (!_isLocalPlaybackMode) 'sourceService': historyServiceAtTap,
        },
        'playlist',
        localPlaybackMode: _isLocalPlaybackMode,
        expectedOnlineSessionToken: _isLocalPlaybackMode
            ? null
            : historySessionAtTap,
      );

      if (!mounted) return;
      _nestedPush(
        context,
        _TTHomeLinkedPlaylistScreen(
          playlist: Map<String, String>.from(playlist),
          globalSongs: nasSongs,
          collectionId: _homePlaylistCollectionId(playlist),
        ),
        routeName:
            'LinkedPlaylistScreen_${playlist['source'] ?? 'remote'}_$playlistId',
      );
      return;
    }

    if (_isLocalPlaybackMode) {
      final String folder = (playlist['localFolderPath'] ?? '').trim();
      final List<Map<String, String>> songs = folder.isEmpty
          ? List<Map<String, String>>.from(nasSongs)
          : _localLibrary.songsInFolder(folder);
      GlobalHistoryManager.instance.addRecentCollection(
        <String, dynamic>{
          'id': playlistId.isEmpty ? folder : playlistId,
          'name': title,
          'localFolderPath': folder,
          'coverUrls': coverUrls ?? <String>[],
          'songs': songs,
          'source': 'local',
          'service': 'local',
        },
        'playlist',
        localPlaybackMode: true,
      );
      if (!mounted) return;
      _nestedPush(
        context,
        AllSongsScreen(
          songs: songs,
          title: title,
          playbackCollectionId: _homePlaylistCollectionId(playlist),
          globalSongs: nasSongs,
          allowBatchEdit: false,
          isPlaylistView: true,
          allowMissingCleanup: false,
          allowReorder: false,
          allowImmersivePlayback: true,
        ),
        routeName: 'AllSongsScreen_Local_$playlistId',
      );
      return;
    }

    if (isGlobalLikedPlaylist) {
      final likedSongs = _HomeLikedSongs(
        () =>
            mounted &&
                shareScope == MusicAccountScope.fromApi(currentAPI).stableHash
            ? this._getCurrentServiceLikedSongs()
            : const [],
        Listenable.merge([
          _libraryDataUpdateTrigger,
          TTPlayer.instance.favoriteUpdateTrigger,
        ]),
      );
      final currentLikedSongs = likedSongs.value;
      final List<String> likedCoverUrls = _collectCanonicalPlaylistCoverUrls(
        currentLikedSongs,
      );
      GlobalHistoryManager.instance.addRecentCollection(
        <String, dynamic>{
          'id': _ttGlobalLikedPlaylistId,
          'name': '已点赞的歌曲',
          'coverUrls': likedCoverUrls,
          'songs': currentLikedSongs,
          'service': historyServiceAtTap,
          'sourceService': historyServiceAtTap,
        },
        'playlist',
        localPlaybackMode: false,
        expectedOnlineSessionToken: historySessionAtTap,
      );

      if (!mounted) return;
      _nestedPush(
        context,
        AllSongsScreen(
          songs: currentLikedSongs,
          liveSongs: likedSongs,
          onRefresh: () => _refreshLikedSongs(requestApi),
          title: '已点赞的歌曲',
          playbackCollectionId: _homePlaylistCollectionId(playlist),
          globalSongs: nasSongs,
          startInBatchEdit: false,
        ),
        routeName: _likedRoute,
      );
      if (_platformFavoriteRefreshPending ||
          (_isNasSyncing && requestApi is TTPlatformSession) ||
          DateTime.now().difference(_sessionLastLibrarySyncAt) >
              const Duration(seconds: 30)) {
        unawaited(_refreshLikedSongs(requestApi));
      }
      return;
    }

    if (playlistId.isEmpty) return;

    setState(() => _loadingPlaylists.add(playlistId));

    try {
      final request = requestApi.getPlaylistSongs(playlistId);
      final dynamic rawSongs = await (requestApi is TTPlatformSession
          ? request
          : request.timeout(const Duration(seconds: 15)));
      if (!mounted || !context.mounted) return;
      if (_isLocalPlaybackMode ||
          shareScope != MusicAccountScope.fromApi(currentAPI).stableHash ||
          (requestApi is TTPlatformSession &&
              !identical(TTPlatformSession.current, requestApi))) {
        showTTGlobalBottomNotice(context: context, message: '账号已切换，请重新打开歌单。');
        return;
      }
      final List<Map<String, String>> songs = _normalizeSongList(rawSongs);
      GlobalHistoryManager.instance.addRecentCollection(
        <String, dynamic>{
          'id': playlistId,
          'name': title,
          'owner': playlist['owner'] ?? playlist['creatorName'] ?? '',
          'coverUrls': coverUrls ?? <String>[],
          'songs': songs,
          'service': historyServiceAtTap,
          'sourceService': historyServiceAtTap,
        },
        'playlist',
        localPlaybackMode: false,
        expectedOnlineSessionToken: historySessionAtTap,
      );

      if (!mounted || !context.mounted) return;
      _nestedPush(
        context,
        AllSongsScreen(
          songs: songs,
          title: title,
          globalSongs: nasSongs,
          playlistId: playlistId,
          shareCollection: {
            if (requestApi is! TTPlatformSession) 'ttAccountScope': shareScope,
            ...playlist,
          },
          playbackCollectionId: _homePlaylistCollectionId(playlist),
          isPlaylistView: true,
          allowReorder: requestApi is! TTPlatformSession,
          allowBatchEdit:
              requestApi is! TTPlatformSession || playlist['canEdit'] == 'true',
          allowMissingCleanup: requestApi is! TTPlatformSession,
          collectionAction:
              requestApi is TTPlatformSession &&
                  playlist['canEdit'] != 'true' &&
                  playlist['isLikedFolder'] != 'true'
              ? TTNetworkPlaylistSaveButton(playlist: playlist)
              : null,
          startInBatchEdit: false,
        ),
        routeName: 'AllSongsScreen_Playlist_$playlistId',
      );
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/openPlaylist.nonFatal',
        fatal: false,
        extra: <String, dynamic>{'playlistId': playlistId},
      );
      if (mounted && context.mounted) {
        showTTGlobalBottomNotice(
          context: context,
          message: '歌单暂时无法读取，请检查连接状态',
          type: TTGlobalBottomNoticeType.error,
        );
      }
    } finally {
      if (mounted && _loadingPlaylists.contains(playlistId)) {
        setState(() => _loadingPlaylists.remove(playlistId));
      }
    }
  }

  String _homeCollectionId(String kind, String identity) => jsonEncode([
    _isLocalPlaybackMode
        ? 'local'
        : GlobalHistoryManager.instance.currentScopeKey,
    kind,
    identity,
  ]);

  String _homePlaylistCollectionId(Map<String, String> playlist) {
    final platform = widget.platformAccount;
    if (platform != null &&
        platform.platform == TTMusicPlatform.netease &&
        _isGlobalLikedPlaylist(playlist)) {
      final scope = platform.libraryScope;
      final folder = nasPlaylists
          .where(
            (row) =>
                row['ttPlatformScope'] == scope &&
                row['isLikedFolder'] == 'true',
          )
          .firstOrNull;
      final id = folder?['remotePlaylistId'] ?? folder?['id'];
      if (id != null && id.isNotEmpty) {
        playlist = {
          ...playlist,
          'source': platform.serviceName,
          'remotePlaylistId': id,
        };
      }
    }
    return ttPlaylistPlaybackCollectionId(
        playlist,
        scope: _isLocalPlaybackMode
            ? 'local'
            : GlobalHistoryManager.instance.currentScopeKey,
      );
  }

  String _homeAlbumCollectionId(Map<String, dynamic> album) =>
      ttAlbumPlaybackCollectionId(
        album,
        scope: _isLocalPlaybackMode
            ? 'local'
            : GlobalHistoryManager.instance.currentScopeKey,
      );

  Future<void> _playHomePlaylist(
    BuildContext context,
    Map<String, String> playlist,
  ) async {
    final String playlistId = (playlist['id'] ?? '').trim();
    final bool isGlobalLikedPlaylist = _isGlobalLikedPlaylist(playlist);
    final bool isLinkedPlaylist = _isLinkedPlaylist(playlist);
    final bool localPlaybackMode = _isLocalPlaybackMode;
    final MusicAPI requestApi = currentAPI;
    final String collectionId = _homePlaylistCollectionId(playlist);
    final String title = playlist['name'] ?? playlist['title'] ?? '未知歌单';
    final String loadingKey = playlistId.isNotEmpty
        ? playlistId
        : 'home-playlist::$title';
    if (_loadingPlaylists.contains(loadingKey)) return;
    final int linkedPlayTicket = isLinkedPlaylist ? ++_homePlayTicket : -1;

    setState(() => _loadingPlaylists.add(loadingKey));
    try {
      List<Map<String, String>> songs;
      if (isGlobalLikedPlaylist) {
        songs = this._getCurrentServiceLikedSongs();
      } else if (isLinkedPlaylist) {
        songs = await LinkedPlaylistService.instance
            .loadTracks(playlist)
            .timeout(const Duration(seconds: 30));
      } else if (localPlaybackMode) {
        final String folder = (playlist['localFolderPath'] ?? '').trim();
        songs = folder.isEmpty
            ? List<Map<String, String>>.from(nasSongs)
            : _localLibrary.songsInFolder(folder);
      } else {
        if (playlistId.isEmpty) return;
        final request = requestApi.getPlaylistSongs(playlistId);
        final dynamic rawSongs = await (requestApi is TTPlatformSession
            ? request
            : request.timeout(const Duration(seconds: 15)));
        songs = _normalizeSongList(rawSongs);
      }

      if (songs.isEmpty) {
        if (mounted && context.mounted) {
          showTTGlobalBottomNotice(
            context: context,
            message: '歌单暂无可播放歌曲',
            type: TTGlobalBottomNoticeType.warning,
          );
        }
        return;
      }
      if (!mounted ||
          !context.mounted ||
          (requestApi is TTPlatformSession &&
              !identical(requestApi, TTPlatformSession.current)) ||
          collectionId != _homePlaylistCollectionId(playlist)) {
        return;
      }
      if (isLinkedPlaylist) {
        if (linkedPlayTicket != _homePlayTicket) return;
        await _homeLinkedPlaylistDispatcher.dispatchQueue(
          context: context,
          selectedSong: Map<String, dynamic>.from(songs.first),
          queue: songs,
          allSongs: nasSongs.isNotEmpty
              ? nasSongs
              : TTPlayer.instance.globalSongs,
          onStartPlaying: (_) {},
          queueId:
              'linked_${playlist['source'] ?? 'remote'}_${playlistId}_${songs.length}',
          collectionId: collectionId,
          queueSource: playlist['sourceName'] ?? playlist['source'] ?? '',
          showMatchingNotice: false,
          isStale: () =>
              !mounted ||
              !context.mounted ||
              linkedPlayTicket != _homePlayTicket,
        );
        return;
      }
      await _playHomeSongFromScopedPlaylist(
        songs.first,
        songs,
        collectionId: collectionId,
      );
    } catch (error, stackTrace) {
      TTDebugProbe.recordError(
        error,
        stackTrace,
        source: 'HomeScreen/playPlaylist.nonFatal',
        fatal: false,
        extra: <String, dynamic>{'playlistId': playlistId},
      );
      if (mounted && context.mounted) {
        showTTGlobalBottomNotice(
          context: context,
          message: '歌单暂时无法播放，请检查连接状态',
          type: TTGlobalBottomNoticeType.error,
        );
      }
    } finally {
      if (mounted && _loadingPlaylists.contains(loadingKey)) {
        setState(() => _loadingPlaylists.remove(loadingKey));
      }
    }
  }

  Widget _buildPlaylistCardDynamic(
    BuildContext context,
    Map<String, String> playlist,
    bool isLight,
    Color mainText,
    Color subText, {
    bool keepVisibleAfterPlay = true,
  }) {
    final String playlistId = (playlist['id'] ?? '').trim();
    final bool isGlobalLikedPlaylist = _isGlobalLikedPlaylist(playlist);
    final bool isLinkedPlaylist = _isLinkedPlaylist(playlist);
    final List<Map<String, String>> likedSongs = isGlobalLikedPlaylist
        ? this._getCurrentServiceLikedSongs()
        : const <Map<String, String>>[];
    final String linkedSource = (playlist['source'] ?? '').trim().toLowerCase();
    final List<String>? coverUrls = isGlobalLikedPlaylist
        ? ttLatestLikedCovers(likedSongs)
        : _homePlaylistCoverUrls(playlist);
    final String coverSignature = isGlobalLikedPlaylist
        ? 'global-liked-${likedSongs.length}-${_playlistCoverVisualSignature(coverUrls)}'
        : '${isLinkedPlaylist ? (playlist['source'] ?? 'remote') : 'local'}-${_playlistCoverVisualSignature(coverUrls)}';
    final String themeArtworkSource = coverUrls == null || coverUrls.isEmpty
        ? ''
        : coverUrls.first;
    final String title = playlist['name'] ?? playlist['title'] ?? '未知歌单';
    final platform = widget.platformAccount;
    final uncredited = platform != null &&
        playlist['type'] == 'playlist' &&
        playlist['ttPlatformScope'] == platform.libraryScope &&
        playlist['isOwner'] != 'true' &&
        ttPlaylistCreatorName(playlist).isEmpty;
    final subtitle = playlist['source'] == 'local'
        ? '${playlist['songCount'] ?? '0'} 首 · 本地音乐'
        : uncredited
        ? '${platform.platform.label} · 歌单'
        : ttPlaylistCreatorSubtitle(
            playlist,
            currentUserName:
                widget.platformAccount?.profile.name ??
                UserProfileManager.instance.userName.value,
          );
    Future<void> openPlaylist() => _openHomePlaylist(context, playlist);
    void showPinnedActions(BuildContext anchorContext, Offset? position) =>
        unawaited(
          _showHomePinnedMenu(
            anchorContext,
            _playlistPinnedShortcut(playlist),
            position,
            playlist: playlist,
          ),
        );

    final Widget cover = KeyedSubtree(
      key: ValueKey<String>('$playlistId::$coverSignature'),
      child: isGlobalLikedPlaylist
          ? TTLikedPlaylistCover.stacked(coverUrls: coverUrls!)
          : (isLinkedPlaylist &&
                    linkedSource == 'netease' &&
                    coverUrls != null &&
                    coverUrls.isNotEmpty
                ? _TTNeteasePlaylistCover(
                    url: coverUrls.first,
                    onAllCandidatesFailed: (String failedUrl, Object error) {
                      _onNeteasePlaylistCoverFailed(playlist, failedUrl, error);
                    },
                  )
                : _buildGridCover(coverUrls)),
    );

    return _wrapHomeCardDraggable(
      context,
      shortcut: _playlistPinnedShortcut(playlist),
      title: title,
      child: TTHomePlaylistCard(
        collectionId: _homePlaylistCollectionId(playlist),
        title: title,
        subtitle: subtitle,
        cover: cover,
        isLight: isLight,
        mainText: mainText,
        subText: subText,
        keepVisibleAfterPlay: keepVisibleAfterPlay,
        coverRadius: isGlobalLikedPlaylist
            ? TTCornerRadius.thumbnail
            : TTHomeMediaLayout.coverRadius,
        onOpen: openPlaylist,
        onPlay: () => _playHomePlaylist(context, playlist),
        onContextMenu: showPinnedActions,
        onHoverChanged: (hovered) =>
            _handleHomeArtworkHover(themeArtworkSource, hovered),
      ),
    );
  }

  Widget _buildHorizontalCardDynamic(
    BuildContext context,
    Map<String, String> song,
    List<Map<String, String>> customPlaylist,
    int playbackIndex,
    bool isLight,
    Color mainText,
    Color subText, {
    bool playlistIsScoped = false,
  }) {
    final bool fastMount = customPlaylist.length > 800;
    // 旧版在每张卡片 build 时复制整份播放列表。1000 首收藏、8 张预构建卡片
    // 就会瞬间分配 8000 个列表槽位；这里直接复用稳定列表引用。
    final List<Map<String, String>> playbackPlaylist =
        fastMount || playlistIsScoped
        ? customPlaylist
        : _sanitizeSongsForCurrentService(
            customPlaylist,
            requireCanonical: true,
          );
    final playbackSong = _sanitizeSongForCurrentService(
      song,
      requireCanonical: !fastMount,
    );
    final int safeIndex = playbackPlaylist.isEmpty
        ? 0
        : playbackIndex.clamp(0, playbackPlaylist.length - 1).toInt();
    final bool canPlay = playbackSong.isNotEmpty && playbackPlaylist.isNotEmpty;
    final String themeArtworkSource = _homeArtworkFromSong(
      playbackSong.isNotEmpty ? playbackSong : song,
    );

    final String artist = playbackSong['artist'] ?? song['artist'] ?? '未知歌手';
    return RepaintBoundary(
      key: ValueKey(
        'home-song-${song['service']}-${song['id']}-$playbackIndex',
      ),
      child: TTHomeMediaHoverSurface(
        isLight: isLight,
        onTap: canPlay
            ? () => _playHomeSongFromScopedPlaylist(
                playbackSong,
                playbackPlaylist,
                preferredIndex: safeIndex,
              )
            : null,
        onHoverChanged: (bool hovered) =>
            _handleHomeArtworkHover(themeArtworkSource, hovered),
        child: TTHomeMediaCardContent(
          cover: TTInteractiveCoverPlayButton(
            debugLabel: 'home_song_${song['id'] ?? ''}',
            playlist: playbackPlaylist,
            index: safeIndex,
            enabled: canPlay,
            targetMode: TTInteractivePlayTargetMode.song,
            buttonSize: TTHomeMediaLayout.playButtonSize,
            borderRadius: BorderRadius.circular(TTHomeMediaLayout.coverRadius),
            enableHoverScale: false,
            showAlwaysOnTouchDevice: false,
            revealOnLongPressOnTouchDevice: false,
            onCoverTap: canPlay
                ? () => _playHomeSongFromScopedPlaylist(
                    playbackSong,
                    playbackPlaylist,
                    preferredIndex: safeIndex,
                  )
                : null,
            onPlayTap: canPlay
                ? () => _toggleOrPlayHomeSong(
                    playbackSong,
                    playbackPlaylist,
                    preferredIndex: safeIndex,
                  )
                : null,
            child: buildCover(
              playbackSong['coverUrl'] ?? song['coverUrl'],
              cacheSize: 420,
              animateLoadTransition: false,
              borderRadius: TTHomeMediaLayout.coverRadius,
              sampleRate: playbackSong['sampleRate'] ?? song['sampleRate'],
              bitDepth: playbackSong['bitDepth'] ?? song['bitDepth'],
            ),
          ),
          title: TTMarqueeText(
            playbackSong['title'] ?? song['title'] ?? '未知歌曲',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: mainText,
              fontSize: TTHomeMediaLayout.titleFontSize,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: ttIsSpokenPlayback(song)
              ? ttPlaybackByline(
                  song,
                  actions: _playingSpokenActions(),
                  light: isLight,
                  color: subText,
                  fontSize: TTHomeMediaLayout.subtitleFontSize,
                )
              : TTCoArtistLinks(
            text: artist,
            song: playbackSong.isNotEmpty ? playbackSong : song,
            isLight: isLight,
            idleColor: subText,
            fontSize: TTHomeMediaLayout.subtitleFontSize,
            onSongArtistTap: (selected) =>
                _openArtistFromHome(context, selected['artist']!, seedSong: selected),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeAlbumArtwork(
    Map<String, dynamic> album, {
    required double borderRadius,
  }) {
    final String imageUrl = _resolveHomeAlbumVisualCover(album);
    return buildCover(imageUrl, borderRadius: borderRadius, isAlbum: true);
  }

  Widget _buildHomeAlbumCard(
    BuildContext context,
    Map<String, dynamic> album,
    bool isLight,
    Color mainText,
    Color subText, {
    bool keepVisibleAfterPlay = true,
  }) {
    final albumSongs = _homeAlbumSongs(album);
    final pending = album['recentRemotePending'] == true;
    final String displayArtist = _homeAlbumDisplayArtist(album);
    final String themeArtworkSource = _homeAlbumArtworkSource(album);
    void showPinnedActions(BuildContext anchorContext, Offset? position) =>
        unawaited(
          _showHomePinnedMenu(
            anchorContext,
            _albumPinnedShortcut(album),
            position,
          ),
        );
    return _wrapHomeCardDraggable(
      context,
      shortcut: _albumPinnedShortcut(album),
      title: '${album['albumName'] ?? album['name'] ?? ''}'.trim(),
      child: RepaintBoundary(
        key: ValueKey(_homeAlbumStableKey(album)),
        child: TTHomeMediaHoverSurface(
          isLight: isLight,
          enableLongPressContextMenu: false,
          onHoverChanged: (bool hovered) =>
              _handleHomeArtworkHover(themeArtworkSource, hovered),
          onTap: () => _openAlbumFromHome(context, album),
          onContextMenu: showPinnedActions,
          child: TTHomeMediaCardContent(
            cover: TTInteractiveCoverPlayButton(
              keepVisibleAfterPlay: keepVisibleAfterPlay,
              debugLabel: 'home_album_${album['albumName'] ?? ''}',
              collectionId: _homeAlbumCollectionId(album),
              playlist: albumSongs,
              index: 0,
              enabled:
                  albumSongs.isNotEmpty ||
                  pending ||
                  widget.platformAccount != null,
              targetMode: TTInteractivePlayTargetMode.collection,
              buttonSize: TTHomeMediaLayout.playButtonSize,
              borderRadius: BorderRadius.circular(
                TTHomeMediaLayout.coverRadius,
              ),
              enableHoverScale: false,
              showAlwaysOnTouchDevice: false,
              revealOnLongPressOnTouchDevice: false,
              onCoverTap: () => _openAlbumFromHome(context, album),
              onPlayTap:
                  pending ||
                      widget.platformAccount != null ||
                      (!_isLocalPlaybackMode && currentAPI is SynologyAPI)
                  ? () => _openPendingRecentAlbum(
                      context,
                      album,
                      playAfterLoad: true,
                    )
                  : null,
              child: _buildHomeAlbumArtwork(
                album,
                borderRadius: TTHomeMediaLayout.coverRadius,
              ),
            ),
            title: TTInlineMediaLink(
              text: album['albumName'] ?? '未知专辑',
              isLight: isLight,
              idleColor: mainText,
              fontSize: TTHomeMediaLayout.titleFontSize,
              fontWeight: FontWeight.bold,
              enabled:
                  (album['albumName'] ?? '').trim().isNotEmpty &&
                  (album['albumName'] ?? '').trim() != '未知专辑',
              onTap: () => _openAlbumFromHome(context, album),
            ),
            subtitle: TTCoArtistLinks(
              song: TTArtistCredits.albumSeed(displayArtist, albumSongs.firstOrNull),
              text: pending && albumSongs.isEmpty
                  ? (album['recentRemoteUnavailable'] == true
                        ? '暂不可用，稍后重试'
                        : '正在获取歌曲资料')
                  : displayArtist,
              isLight: isLight,
              idleColor: subText,
              fontSize: TTHomeMediaLayout.subtitleFontSize,
              onSongArtistTap: (selected) =>
                  _openArtistFromHome(context, selected['artist']!, seedSong: selected),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeAlbumsRail(
    BuildContext context,
    List<Map<String, dynamic>> albums,
    bool isLight,
    Color mainText,
    Color subText, {
    double? itemExtent,
  }) {
    final positions = <String, int>{
      for (int index = 0; index < albums.length; index++)
        _homeAlbumStableKey(albums[index]): index,
    };
    return TTHomeMediaRail(
      controller: _homePopularAlbumsRailController,
      storageKey: 'home-popular-albums-rail',
      itemExtent: itemExtent,
      itemCount: albums.length,
      findChildIndexCallback: (key) =>
          key is ValueKey<String> ? positions[key.value] : null,
      itemBuilder: (context, index) => _buildHomeAlbumCard(
        context,
        albums[index],
        isLight,
        mainText,
        subText,
      ),
    );
  }

  Widget _buildLocalAlbumsRailSliver(
    BuildContext context,
    bool isLight,
    Color mainText,
    Color subText,
  ) {
    return ValueListenableBuilder<int>(
      valueListenable: _homeDataUpdateTrigger,
      builder: (BuildContext context, int revision, Widget? child) {
        final albums = _getRecommendedAlbums().take(15).toList(growable: false);
        if (albums.isEmpty) {
          return const SliverToBoxAdapter(
            child: SizedBox(height: TTModuleLayout.sectionTrailing),
          );
        }
        return _buildLazyHomeBoxSliver(
          (context) =>
              _buildHomeAlbumsRail(context, albums, isLight, mainText, subText),
        );
      },
    );
  }

  Widget _buildCard(
    Map<String, String> song,
    bool isLight,
    Color cardBg,
    Color mainText, {
    List<Map<String, String>>? customPlaylist,
    int playbackIndex = 0,
    bool preparedPlaylist = false,
  }) {
    final List<Map<String, String>> rawList = customPlaylist ?? nasSongs;
    final bool fastMount = rawList.length > 800;
    // 大列表直接复用引用；旧版每个主页播放卡片都会复制整库。
    final List<Map<String, String>> list = fastMount || preparedPlaylist
        ? rawList
        : _sanitizeSongsForCurrentService(rawList, requireCanonical: true);
    final playbackSong = preparedPlaylist
        ? song
        : _sanitizeSongForCurrentService(song, requireCanonical: !fastMount);
    final int idx = list.isEmpty
        ? 0
        : playbackIndex.clamp(0, list.length - 1).toInt();
    final bool canPlay = playbackSong.isNotEmpty && list.isNotEmpty;
    final String themeArtworkSource = _homeArtworkFromSong(
      playbackSong.isNotEmpty ? playbackSong : song,
    );

    return TTHomeRecentCard(
      key: ValueKey('recent-${song['service']}-${song['id']}'),
      playlist: list,
      index: idx,
      title: playbackSong['title'] ?? song['title'] ?? '未知歌曲',
      isLight: isLight,
      enabled: canPlay,
      background: ttHomeControlSurface(isLight),
      textColor: mainText,
      onHoverChanged: (hovered) =>
          _handleHomeArtworkHover(themeArtworkSource, hovered),
      onPlay: canPlay
          ? () => _toggleOrPlayHomeSong(playbackSong, list, preferredIndex: idx)
          : null,
      artwork: buildCover(
        playbackSong['coverUrl'] ?? song['coverUrl'],
        width: TTHomeRecentLayout.height,
        height: TTHomeRecentLayout.height,
        borderRadius: 0,
        sampleRate: playbackSong['sampleRate'] ?? song['sampleRate'],
        bitDepth: playbackSong['bitDepth'] ?? song['bitDepth'],
      ),
    );
  }
}

/// 主页外接歌单统一播放页。
///
/// 主页 Spotify / QQ / 网易等接入歌单全部复用这条链路：
/// 1. 完整列表一次性上墙并成为 TTPlayer 当前队列；
/// 2. 仅在播放到某首时解析真实音源；
/// 3. 无音源时由 TTPlayer 自动跳过；
/// 4. Meting 只保留列表元数据，不参与播放解析。
class _TTHomeLinkedPlaylistScreen extends StatefulWidget {
  final Map<String, String> playlist;
  final List<Map<String, String>> globalSongs;
  final String collectionId;

  const _TTHomeLinkedPlaylistScreen({
    required this.playlist,
    required this.globalSongs,
    required this.collectionId,
  });

  @override
  State<_TTHomeLinkedPlaylistScreen> createState() =>
      _TTHomeLinkedPlaylistScreenState();
}

class _TTHomeLinkedPlaylistScreenState
    extends State<_TTHomeLinkedPlaylistScreen> {
  final LinkedPlaylistService _service = LinkedPlaylistService.instance;
  final AudioSourceDispatcher _dispatcher = AudioSourceDispatcher();

  List<Map<String, String>> _tracks = <Map<String, String>>[];
  bool _loading = true;
  String _error = '';
  int _loadRevision = 0;
  late Map<String, String> _requestedPlaylist;

  // 第三方歌单播放命令版本。用户连续点击不同歌曲时，较早的队列构造任务必须
  // 立即失效，不能在后台完成后再反向覆盖最新播放请求。
  int _externalPlayCommandRevision = 0;

  List<Map<String, String>> get _library => widget.globalSongs.isNotEmpty
      ? widget.globalSongs
      : TTPlayer.instance.globalSongs;

  String get _playlistId =>
      (widget.playlist['id'] ??
              widget.playlist['remotePlaylistId'] ??
              widget.playlist['spotifyPlaylistId'] ??
              '')
          .trim();

  String get _title =>
      (widget.playlist['name'] ?? widget.playlist['title'] ?? '外部歌单').trim();

  String get _sourceLabel {
    final String source =
        (widget.playlist['sourceName'] ?? widget.playlist['source'] ?? '')
            .trim();
    return source.isEmpty ? '外部平台' : source;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant _TTHomeLinkedPlaylistScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!mapEquals(_requestedPlaylist, widget.playlist)) {
      ++_externalPlayCommandRevision;
      unawaited(_load());
    }
  }

  bool get _isNeteasePlaylist {
    final String source = (widget.playlist['source'] ?? '')
        .trim()
        .toLowerCase();
    final String service =
        (widget.playlist['service'] ?? widget.playlist['sourceName'] ?? '')
            .trim()
            .toLowerCase();
    final String id = _playlistId.toLowerCase();
    return source == 'netease' ||
        source.contains('网易') ||
        service.contains('网易') ||
        id.startsWith('netease_playlist_');
  }

  String _trackArtworkOf(Map<String, String> song) {
    for (final String key in const <String>[
      'albumCoverUrl',
      'coverUrl',
      'coverImgUrl',
      'imageUrl',
      'picUrl',
      'artworkUrl',
      'image',
    ]) {
      final String value = (song[key] ?? '').trim();
      if (value.isNotEmpty && value.toLowerCase() != 'null') return value;
    }
    return '';
  }

  Map<String, String> _normalizeNeteaseTrackArtworkAliases(
    Map<String, String> raw,
  ) {
    final Map<String, String> song = Map<String, String>.from(raw);
    final String artwork = NeteasePlaylistService.normalizeImageUrl(
      _trackArtworkOf(song),
      size: 500,
    );
    if (artwork.isNotEmpty) {
      for (final String key in const <String>[
        'albumCoverUrl',
        'coverUrl',
        'coverImgUrl',
        'imageUrl',
        'picUrl',
        'artworkUrl',
        'image',
      ]) {
        song[key] = artwork;
      }
      song['coverReferer'] = 'https://music.163.com/';
    }
    song['source'] = 'netease';
    song['sourceName'] = '网易云音乐';
    song['service'] = '网易云音乐';
    song['isExternal'] = 'true';
    return song;
  }

  int _artworkCount(Iterable<Map<String, String>> tracks) {
    return tracks.where((Map<String, String> song) {
      return _trackArtworkOf(song).isNotEmpty;
    }).length;
  }

  String _djExternalSongIdentity(Map<String, String> song) {
    final String platform =
        (song['source'] ?? song['service'] ?? song['sourceName'] ?? '')
            .trim()
            .toLowerCase();
    for (final String key in const <String>[
      'id',
      'songId',
      'trackId',
      'remoteId',
      'sourceId',
      'platformTrackId',
      'spotifyTrackId',
      'neteaseSongId',
      'qqSongId',
      'mid',
    ]) {
      final String value = (song[key] ?? '').trim();
      if (value.isNotEmpty && value.toLowerCase() != 'null') {
        return 'remote:${platform.isEmpty ? 'unknown' : platform}:$value';
      }
    }
    for (final String key in const <String>[
      'streamUrl',
      'playUrl',
      'resolvedUrl',
      'url',
      'path',
      'filePath',
    ]) {
      final String value = (song[key] ?? '').trim();
      if (value.isNotEmpty && value.toLowerCase() != 'null') {
        return 'source:${value.toLowerCase()}';
      }
    }
    final String title = (song['title'] ?? song['name'] ?? '')
        .trim()
        .toLowerCase();
    final String artist = (song['artist'] ?? song['artists'] ?? '')
        .trim()
        .toLowerCase();
    final String album = (song['album'] ?? song['albumName'] ?? '')
        .trim()
        .toLowerCase();
    final String duration = (song['duration'] ?? song['durationMs'] ?? '')
        .trim()
        .toLowerCase();
    if (title.isEmpty && artist.isEmpty) return '';
    return 'meta:${platform.isEmpty ? 'unknown' : platform}:$title|$artist|$album|$duration';
  }

  Future<void> _load() async {
    final revision = ++_loadRevision;
    _requestedPlaylist = Map<String, String>.of(widget.playlist);
    if (mounted) {
      setState(() {
        _loading = true;
        _error = '';
      });
    }
    try {
      final String source = _isNeteasePlaylist
          ? 'netease'
          : (widget.playlist['source'] ?? '').trim().toLowerCase();
      List<Map<String, String>> tracks;

      // 网易云必须直达专用服务，不能先经过通用 LinkedPlaylistService。
      // 通用适配层面向多平台，旧缓存或字段白名单可能只保留标题/歌手，导致
      // picUrl、al.picUrl 等封面元数据在进入 AllSongsScreen 前被截断。
      if (source == 'netease') {
        tracks = await NeteasePlaylistService.instance
            .getPlaylistTracks(_playlistId, maxItems: 2000)
            .timeout(const Duration(seconds: 35));
        tracks = tracks
            .map(_normalizeNeteaseTrackArtworkAliases)
            .toList(growable: false);
      } else {
        tracks = await _service
            .loadTracks(_requestedPlaylist)
            .timeout(const Duration(seconds: 90));
      }

      // 网易歌单详情偶发返回“曲目信息完整、专辑图字段为空”的精简对象。
      // 数据服务已主动批量补图；这里再做一次结果完整性闸门。只有整批或大部分
      // 曲目仍缺图时才强制绕过详情缓存重试，正常歌单不会产生额外网络请求。
      if (source == 'netease' && tracks.isNotEmpty) {
        int artworkCount = _artworkCount(tracks);
        final double coverage = artworkCount / tracks.length;

        // 只要仍有明显缺图就绕过详情/歌曲缓存复核一次。95% 以上的小概率
        // 下架歌曲不触发全量回源，避免超大歌单产生不必要的网络压力。
        if (coverage < 0.95) {
          try {
            final List<Map<String, String>> repaired =
                await NeteasePlaylistService.instance
                    .getPlaylistTracks(
                      _playlistId,
                      maxItems: 2000,
                      forceArtworkRefresh: true,
                    )
                    .timeout(const Duration(seconds: 25));
            final List<Map<String, String>> normalizedRepaired = repaired
                .map(_normalizeNeteaseTrackArtworkAliases)
                .toList(growable: false);
            final int repairedArtworkCount = _artworkCount(normalizedRepaired);
            if (normalizedRepaired.isNotEmpty &&
                repairedArtworkCount > artworkCount) {
              tracks = normalizedRepaired;
              artworkCount = repairedArtworkCount;
            }

            AppLogger.log(
              '网易云歌单歌曲封面完整性复核完成',
              tag: 'NETEASE-TRACK-COVER',
              details: <String, Object?>{
                'playlistId': _playlistId,
                'trackCount': tracks.length,
                'artworkCount': artworkCount,
                'coverage': tracks.isEmpty ? 0 : artworkCount / tracks.length,
              },
              showInUi: false,
            );
          } catch (repairError, repairStackTrace) {
            AppLogger.warning(
              '网易云歌单歌曲封面强制复核失败',
              tag: 'NETEASE-TRACK-COVER',
              details: <String, Object?>{
                'playlistId': _playlistId,
                'error': '$repairError',
                'stackTrace': '$repairStackTrace',
              },
            );
          }
        }
      }

      if (!mounted || revision != _loadRevision) return;
      setState(() => _tracks = tracks);

      // 歌单内容先上墙；本地/NAS 大曲库匹配索引随后在后台协作式预热。
      // 这样用户大多数时候首次点击就直接命中 O(1) 索引，同时预热本身也不会
      // 抢占 UI Isolate。
      unawaited(_dispatcher.warmLocalResolverLibrary(_library));
    } catch (error, stackTrace) {
      if (!mounted || revision != _loadRevision) return;
      AppLogger.error(
        '主页外接歌单加载失败',
        tag: 'EXTERNAL-QUEUE',
        error: error.runtimeType,
        stackTrace: stackTrace,
        details: <String, Object?>{
          'playlistId': _playlistId,
          'source': widget.playlist['source'] ?? '',
        },
      );
      setState(() => _error = 'load-failed');
    } finally {
      if (mounted && revision == _loadRevision) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _playSong(
    BuildContext context,
    Map<String, String> song,
    List<Map<String, String>> playlist,
  ) async {
    if (playlist.isEmpty) return;
    final int commandRevision = ++_externalPlayCommandRevision;
    final Stopwatch mountWatch = Stopwatch()..start();

    int selectedIndex = playlist.indexWhere(
      (Map<String, String> item) => identical(item, song),
    );
    if (selectedIndex < 0) {
      final String selectedIdentity = _djExternalSongIdentity(song);
      selectedIndex = selectedIdentity.isEmpty
          ? 0
          : playlist.indexWhere(
              (Map<String, String> item) =>
                  _djExternalSongIdentity(item) == selectedIdentity,
            );
    }
    if (selectedIndex < 0) selectedIndex = 0;

    final String queueSource =
        (widget.playlist['sourceName'] ??
                widget.playlist['source'] ??
                widget.playlist['service'] ??
                '外接歌单')
            .trim();
    final String queueId =
        'linked_${widget.playlist['source'] ?? 'remote'}_'
        '${_playlistId}_${playlist.length}';

    // 主页不再 deep-copy 整份第三方歌单，也不提前操作 DJ Engine。
    // 当前 AllSongsScreen 给出的稳定队列引用直接交给 Dispatcher；真正的
    // ttExternalQueue / djQueue* 标签由 Dispatcher 在协作式分片中一次完成。
    AppLogger.log(
      '外接歌单点击事务已进入轻量调度',
      tag: 'EXTERNAL-QUEUE-PERF',
      details: <String, Object?>{
        'queueId': queueId,
        'source': queueSource,
        'count': playlist.length,
        'selectedIndex': selectedIndex,
        'prepareCostMs': mountWatch.elapsedMilliseconds,
        'djEnabled': TTPlayer.instance.isDjMixMode.value,
      },
      showInUi: false,
    );

    try {
      await _dispatcher.dispatchQueue(
        context: context,
        selectedSong: Map<String, dynamic>.from(song),
        queue: playlist,
        allSongs: _library,
        queueId: queueId,
        queueSource: queueSource,
        collectionId: widget.collectionId,

        // 页面层只提交播放意图，TTPlayer 是普通播放 / DJ / AutoMix 的唯一
        // 队列所有者，禁止在回调里二次 takeOverQueue。
        onStartPlaying: (_) {},
        isStale: () =>
            !mounted || commandRevision != _externalPlayCommandRevision,
      );
    } catch (error, stackTrace) {
      if (commandRevision != _externalPlayCommandRevision) return;
      AppLogger.error(
        '外接歌单队列启动失败',
        tag: 'EXTERNAL-QUEUE',
        error: error,
        stackTrace: stackTrace,
        details: <String, Object?>{
          'queueId': queueId,
          'source': queueSource,
          'count': playlist.length,
          'selectedIndex': selectedIndex,
          'selectedIdentity': _djExternalSongIdentity(song),
          'costMs': mountWatch.elapsedMilliseconds,
        },
      );
      rethrow;
    }
  }

  Future<void> _playCollection(
    BuildContext context,
    List<Map<String, String>> playlist,
    bool shuffle,
  ) async {
    if (playlist.isEmpty) return;
    final List<Map<String, String>> queue = shuffle
        ? (List<Map<String, String>>.from(playlist)..shuffle())
        : playlist;
    await _playSong(context, queue.first, queue);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const TTPlaylistLoadingView();
    }

    if (_error.isNotEmpty) {
      return TTPageLoadFailure(onRetry: _load);
    }

    return AllSongsScreen.embeddedCollection(
      songs: _tracks
          .map<Map<String, dynamic>>(
            (Map<String, String> item) => Map<String, dynamic>.from(item),
          )
          .toList(growable: false),
      title: _title,
      globalSongs: _library,
      shareCollection: widget.playlist,
      isPlaylistView: true,
      collectionTypeLabel: _sourceLabel,
      collectionAction: TTNetworkPlaylistLibrary.supports(widget.playlist)
          ? TTNetworkPlaylistSaveButton(playlist: widget.playlist)
          : null,
      collectionMetaLabel: '$_sourceLabel · ${_tracks.length} 首',

      // 第三方 linked playlist 是只读远端内容：页面内不显示/执行 TT Music
      // 的“添加到喜欢”操作，避免把 Spotify / 网易 / QQ 等远端歌单条目
      // 误写入当前 NAS/Emby/Navidrome 收藏域。悬浮播放器的全局喜欢按钮
      // 仍保持原逻辑，用户若明确从播放器操作不受这里影响。
      allowFavoriteAction: false,
      collectionCoverUrl: () {
        final String playlistCover = _ttResolveLinkedPlaylistCoverUrl(
          widget.playlist,
        );
        if (playlistCover.isNotEmpty) return playlistCover;
        for (final Map<String, String> song in _tracks) {
          final String artwork = _trackArtworkOf(song);
          if (artwork.isNotEmpty) return artwork;
        }
        return '';
      }(),
      onExternalSongPlay: _playSong,
      onExternalCollectionPlay: _playCollection,
    );
  }
}

/// 网易云歌单主页封面。
///
/// 与本地/NAS 封面链路隔离：
/// - 携带网易 CDN 所需完整请求头；
/// - p1/p2/p3/p4 节点按有限候选顺序切换；
/// - 所有候选失败后只回调一次，由主页触发详情/首曲封面修复；
/// - 不显示持续转圈，避免整排卡片出现“永久加载”视觉噪声。
class _TTNeteasePlaylistCover extends StatefulWidget {
  final String url;
  final void Function(String failedUrl, Object error) onAllCandidatesFailed;

  const _TTNeteasePlaylistCover({
    required this.url,
    required this.onAllCandidatesFailed,
  });

  @override
  State<_TTNeteasePlaylistCover> createState() =>
      _TTNeteasePlaylistCoverState();
}

class _TTNeteasePlaylistCoverState extends State<_TTNeteasePlaylistCover> {
  List<String> _candidates = <String>[];
  int _candidateIndex = 0;
  bool _reportedTerminalFailure = false;

  @override
  void initState() {
    super.initState();
    _resetCandidates();
  }

  @override
  void didUpdateWidget(covariant _TTNeteasePlaylistCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url.trim() != widget.url.trim()) {
      _resetCandidates();
    }
  }

  void _resetCandidates() {
    _candidates = NeteasePlaylistService.imageUrlCandidates(
      widget.url,
      size: 600,
    );
    _candidateIndex = 0;
    _reportedTerminalFailure = false;
  }

  Widget _placeholder() {
    return ClipRRect(
      borderRadius: TTCornerRadius.all,
      child: const TTArtworkPlaceholder(),
    );
  }

  void _handleFailure(String failedUrl, Object error) {
    if (!mounted) return;
    if (_candidateIndex + 1 < _candidates.length) {
      setState(() => _candidateIndex++);
      return;
    }
    if (_reportedTerminalFailure) return;
    _reportedTerminalFailure = true;
    widget.onAllCandidatesFailed(failedUrl, error);
  }

  @override
  Widget build(BuildContext context) {
    if (_candidates.isEmpty) return _placeholder();
    final String imageUrl = _candidates[_candidateIndex];

    return ClipRRect(
      borderRadius: TTCornerRadius.all,
      child: CachedNetworkImage(
        key: ValueKey<String>('netease-cover::$_candidateIndex::$imageUrl'),
        imageUrl: imageUrl,
        cacheKey: CoverCacheManager.stableCoverKeyFromUrl(imageUrl),
        cacheManager: CoverCacheManager.instance,
        httpHeaders: NeteasePlaylistService.coverRequestHeaders,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        memCacheWidth: 600,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (BuildContext context, String url) => _placeholder(),
        errorWidget: (BuildContext context, String failedUrl, Object error) {
          scheduleMicrotask(() => _handleFailure(failedUrl, error));
          return _placeholder();
        },
      ),
    );
  }
}

/// 局部保活容器 (KeepAlive Wrapper)
///
/// 只在 SliverList / SliverGrid 这类 SliverMultiBoxAdaptor 的子节点里有效：
/// keep-alive 信号由 SliverMultiBoxAdaptorElement 接收，装在 SliverToBoxAdapter
/// 下面是空转（SliverToBoxAdapter 本身也从不回收子节点，无需保活）。
/// 保留此组件供真正需要保活的多子 Sliver 使用。
class TTHomeSectionKeepAliveWrapper extends StatefulWidget {
  final Widget child;

  const TTHomeSectionKeepAliveWrapper({Key? key, required this.child})
    : super(key: key);

  @override
  State<TTHomeSectionKeepAliveWrapper> createState() =>
      _TTHomeSectionKeepAliveWrapperState();
}

class _TTHomeSectionKeepAliveWrapperState
    extends State<TTHomeSectionKeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  // 核心开关：返回 true 表示坚决不销毁此节点及其子树的状态
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    // 必须调用 super.build 才能将保活信号注册到父级 Viewport
    super.build(context);
    return widget.child;
  }
}
