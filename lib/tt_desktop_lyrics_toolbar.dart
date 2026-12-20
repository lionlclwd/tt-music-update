import 'tt_dj_visuals.dart';
import 'package:flutter/material.dart';

import 'tt_desktop_lyrics_metrics.dart';
import 'tt_icons.dart';
import 'tt_tooltip.dart';
import 'tv_components.dart';

class TTDesktopLyricsWindowFrame extends StatelessWidget {
  const TTDesktopLyricsWindowFrame({
    super.key,
    required this.lyrics,
    required this.controls,
    required this.controlsVisible,
    this.interactionLayers = const [],
    this.resizeHandles = const [],
  });

  final Widget lyrics;
  final Widget? controls;
  final bool controlsVisible;
  final List<Widget> interactionLayers;
  final List<Widget> resizeHandles;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Positioned.fill(
          top: controls == null
              ? 0
              : TTDesktopLyricsMetrics.toolbarReservedHeight,
          child: ClipRect(child: lyrics),
        ),
        ...interactionLayers,
        if (controls != null)
          Positioned(
            left: 8,
            right: 8,
            top: TTDesktopLyricsMetrics.toolbarTop,
            height: TTDesktopLyricsMetrics.toolbarButtonExtent,
            child: IgnorePointer(
              ignoring: !controlsVisible,
              child: AnimatedSlide(
                offset: controlsVisible ? Offset.zero : const Offset(0, -0.22),
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: controlsVisible ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  child: Align(alignment: Alignment.center, child: controls),
                ),
              ),
            ),
          ),
        ...resizeHandles,
      ],
    );
  }
}

/// 桌面歌词悬浮控制条。
///
/// 视觉：一排紧凑的纯白线性/实心小图标，直接浮在歌词上方，没有面板底衬也没有
/// 玻璃按钮。桌面歌词是「浮在壁纸上的文字」，控制条要和文字同一种语言：靠图标
/// 自带的投影保证任意壁纸上的可读性，而不是再画一块板把窗口边界暴露出来。
///
/// 复用约定：
/// - 图标一律取 [TTIcons]；
/// - 交互一律走 [TVHoverScale]，即全局小按钮规格 `TTControlFeedback`
///   （0.82→1 高亮 + 1.035 原位放大，按下零缩放）；
/// - 文字取主题 `textTheme.labelMedium`，继承全局字体族与 CJK fallback。
///
/// 所有按钮的命中区尺寸固定，播放/暂停切换、偏移到达上限都不会改变整条宽度，
/// 鼠标停在某个按钮上时它不会被挤走。
class TTDesktopLyricsToolbar extends StatelessWidget {
  const TTDesktopLyricsToolbar({
    super.key,
    required this.playing,
    this.djEnabled,
    this.transitionStatus,
    required this.offsetMs,
    required this.offsetLimitMs,
    required this.onOpenPlayer,
    required this.onOffset,
    required this.onPrevious,
    required this.onPlayPause,
    required this.onNext,
    required this.onOpenSettings,
    required this.onLock,
    required this.onClose,
  });

  final bool playing;
  final bool? djEnabled;
  final TTDjEdgeStatus? transitionStatus;
  final int offsetMs;
  final int offsetLimitMs;
  final VoidCallback onOpenPlayer;
  final ValueChanged<int> onOffset;
  final VoidCallback onPrevious;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;
  final VoidCallback onOpenSettings;
  final VoidCallback onLock;
  final VoidCallback onClose;

  /// 单步校准量。
  static const int offsetStepMs = 500;

  /// 图标按钮命中区边长。
  static const double buttonExtent = TTDesktopLyricsMetrics.toolbarButtonExtent;

  /// 偏移文字按钮命中区宽度。
  static const double offsetButtonWidth = 38;

  static const double iconSize = 18;

  /// 播放键略大一号，作为整条的视觉重心。
  static const double playIconSize = 20;

  static const Color foreground = Color(0xF2FFFFFF);
  static const Color disabledForeground = Color(0x59FFFFFF);

  /// 图标与文字共用的投影，保证浅色壁纸上依然可读。
  static const List<Shadow> legibilityShadows = <Shadow>[
    Shadow(color: Color(0x99000000), blurRadius: 4),
  ];

  static Key buttonKey(String id) =>
      ValueKey<String>('desktopLyricsToolbar.$id');

  @override
  Widget build(BuildContext context) {
    // 窗口被拖得很窄时整条等比缩小，而不是溢出或横向滚动：控制条的价值在于
    // 「一眼看全」，藏到滚动里等于没有。
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _icon(
            id: 'openPlayer',
            icon: TTIcons.music2Fill,
            tooltip: '打开播放器',
            onTap: onOpenPlayer,
          ),
          _OffsetButton(
            key: buttonKey('offsetBack'),
            deltaMs: -offsetStepMs,
            currentMs: offsetMs,
            limitMs: offsetLimitMs,
            onOffset: onOffset,
          ),
          _OffsetButton(
            key: buttonKey('offsetForward'),
            deltaMs: offsetStepMs,
            currentMs: offsetMs,
            limitMs: offsetLimitMs,
            onOffset: onOffset,
          ),
          _icon(
            id: 'previous',
            icon: TTIcons.skipBackMiniFill,
            tooltip: '上一首',
            onTap: onPrevious,
          ),
          _icon(
            id: 'playPause',
            icon: playing ? TTIcons.pauseFill : TTIcons.playFill,
            tooltip: playing ? '暂停' : '播放',
            size: playIconSize,
            onTap: onPlayPause,
          ),
          _icon(
            id: 'next',
            icon: TTIcons.skipForwardMiniFill,
            tooltip: '下一首',
            onTap: onNext,
          ),
          _icon(
            id: 'settings',
            icon: TTIcons.settings3Line,
            tooltip: '桌面歌词设置',
            onTap: onOpenSettings,
          ),
          _icon(
            id: 'lock',
            icon: TTIcons.lockLine,
            tooltip: '锁定桌面歌词',
            onTap: onLock,
          ),
          _icon(
            id: 'close',
            icon: TTIcons.closeFill,
            tooltip: '关闭桌面歌词',
            onTap: onClose,
          ),
        ],
      ),
    );
  }

  Widget _icon({
    required String id,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    double size = iconSize,
  }) {
    return TTDesktopLyricsIconButton(
      key: buttonKey(id),
      djEnabled: djEnabled,
      transitionStatus: transitionStatus,
      icon: icon,
      tooltip: tooltip,
      size: size,
      onTap: onTap,
    );
  }
}

/// 控制条上的单枚图标按钮。锁定态的「解锁」入口也用它，保证两种状态下按钮
/// 手感与尺寸一致。
class TTDesktopLyricsIconButton extends StatelessWidget {
  const TTDesktopLyricsIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = TTDesktopLyricsToolbar.iconSize,
    this.djEnabled,
    this.transitionStatus,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;
  final bool? djEnabled;
  final TTDjEdgeStatus? transitionStatus;

  @override
  Widget build(BuildContext context) {
    return TTTooltip(
      important: true,
      message: tooltip,
      waitDuration: const Duration(milliseconds: 400),
      child: TVHoverScale(
        isLight: false,
        semanticLabel: tooltip,
        onTap: onTap,
        child: SizedBox.square(
          dimension: TTDesktopLyricsToolbar.buttonExtent,
          child: Center(
            child: TTPlaybackGlyph(
              icon,
              size: size,
              color: TTDesktopLyricsToolbar.foreground,
              shadows: TTDesktopLyricsToolbar.legibilityShadows,
            ),
          ),
        ),
      ),
    );
  }
}

/// 歌词时间轴校准按钮。
///
/// 刻意用文字而不是图标：这一对按钮改的是**歌词相对人声的偏移**，不是播放进度。
/// 用 replay_5 / forward_5 这类图标会被理解成快退快进。直接把 `-0.5s` 印在按钮
/// 上，语义没有歧义，累计值放进提示里。
class _OffsetButton extends StatelessWidget {
  const _OffsetButton({
    super.key,
    required this.deltaMs,
    required this.currentMs,
    required this.limitMs,
    required this.onOffset,
  });

  final int deltaMs;
  final int currentMs;
  final int limitMs;
  final ValueChanged<int> onOffset;

  static String _seconds(int ms) => (ms.abs() / 1000).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final bool exhausted = deltaMs > 0
        ? currentMs >= limitMs
        : currentMs <= -limitMs;
    final String label = '${deltaMs > 0 ? '+' : '-'}${_seconds(deltaMs)}s';
    final String currentLabel =
        '${currentMs > 0
            ? '+'
            : currentMs < 0
            ? '-'
            : ''}${_seconds(currentMs)}s';
    final TextStyle base =
        Theme.of(context).textTheme.labelMedium ?? const TextStyle();
    return TTTooltip(
      important: true,
      message: exhausted
          ? '歌词时间轴已到调节上限（$currentLabel）'
          : '歌词${deltaMs > 0 ? '提前' : '延后'}${_seconds(deltaMs)}s，'
                '当前 $currentLabel',
      waitDuration: const Duration(milliseconds: 400),
      child: TVHoverScale(
        isLight: false,
        enabled: !exhausted,
        semanticLabel: label,
        onTap: () =>
            onOffset((currentMs + deltaMs).clamp(-limitMs, limitMs).toInt()),
        child: SizedBox(
          width: TTDesktopLyricsToolbar.offsetButtonWidth,
          height: TTDesktopLyricsToolbar.buttonExtent,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: base.copyWith(
                fontSize: 12,
                height: 1.0,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                color: exhausted
                    ? TTDesktopLyricsToolbar.disabledForeground
                    : TTDesktopLyricsToolbar.foreground,
                shadows: TTDesktopLyricsToolbar.legibilityShadows,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
