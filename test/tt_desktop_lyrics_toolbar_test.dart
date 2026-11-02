import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tt_music/tt_desktop_lyrics_toolbar.dart';
import 'package:tt_music/tt_icons.dart';

/// 桌面歌词控制条的交互与稳定性测试。
///
/// 交互：每枚按钮只触发自己的回调；偏移按钮按步长累加并在上限处禁用。
/// 稳定性：播放态切换、偏移到达上限、窄窗口、连点都不能改变整条的尺寸或抛错。
void main() {
  late List<String> calls;
  late List<int> offsets;

  Widget harness({
    bool playing = false,
    int offsetMs = 0,
    int limitMs = 3000,
    double width = 600,
  }) {
    return MaterialApp(
      theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: SizedBox(
            width: width,
            height: TTDesktopLyricsToolbar.buttonExtent + 4,
            child: Center(
              child: TTDesktopLyricsToolbar(
                playing: playing,
                offsetMs: offsetMs,
                offsetLimitMs: limitMs,
                onOpenPlayer: () => calls.add('openPlayer'),
                onOffset: offsets.add,
                onPrevious: () => calls.add('previous'),
                onPlayPause: () => calls.add('playPause'),
                onNext: () => calls.add('next'),
                onOpenSettings: () => calls.add('settings'),
                onLock: () => calls.add('lock'),
                onClose: () => calls.add('close'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder button(String id) => find.byKey(TTDesktopLyricsToolbar.buttonKey(id));

  Size toolbarSize(WidgetTester tester) =>
      tester.getSize(find.byType(TTDesktopLyricsToolbar));

  setUp(() {
    calls = <String>[];
    offsets = <int>[];
  });

  group('布局', () {
    testWidgets('按图一顺序排列：播放器、-0.5s、+0.5s、上一首、播放、下一首、设置、锁、关闭', (
      tester,
    ) async {
      await tester.pumpWidget(harness());
      const List<String> order = <String>[
        'openPlayer',
        'offsetBack',
        'offsetForward',
        'previous',
        'playPause',
        'next',
        'settings',
        'lock',
        'close',
      ];
      double lastX = -double.infinity;
      for (final String id in order) {
        expect(button(id), findsOneWidget, reason: id);
        final double x = tester.getCenter(button(id)).dx;
        expect(x, greaterThan(lastX), reason: '$id 顺序错位');
        lastX = x;
      }
      // 图一没有置顶按钮，也不再有液态玻璃底衬。
      expect(find.byIcon(TTIcons.pushpinFill), findsNothing);
      expect(find.byIcon(TTIcons.pushpinLine), findsNothing);
      expect(find.text('-0.5s'), findsOneWidget);
      expect(find.text('+0.5s'), findsOneWidget);
    });

    testWidgets('图标全部来自 TTIcons 且为纯白带投影', (tester) async {
      await tester.pumpWidget(harness());
      final Iterable<Icon> icons = tester.widgetList<Icon>(find.byType(Icon));
      expect(icons.length, 7);
      for (final Icon icon in icons) {
        expect(icon.icon!.fontFamily, TTIcons.playFill.fontFamily);
        expect(icon.color, TTDesktopLyricsToolbar.foreground);
        expect(icon.shadows, isNotEmpty);
      }
    });

    testWidgets('偏移文字继承主题字体族', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'SpotifyMix'),
          home: TTDesktopLyricsToolbar(
            playing: false,
            offsetMs: 0,
            offsetLimitMs: 3000,
            onOpenPlayer: () {},
            onOffset: (_) {},
            onPrevious: () {},
            onPlayPause: () {},
            onNext: () {},
            onOpenSettings: () {},
            onLock: () {},
            onClose: () {},
          ),
        ),
      );
      final Text label = tester.widget<Text>(find.text('-0.5s'));
      expect(label.style!.fontFamily, 'SpotifyMix');
    });
  });

  group('交互', () {
    testWidgets('每枚按钮只触发自己的回调', (tester) async {
      await tester.pumpWidget(harness());
      const List<String> ids = <String>[
        'openPlayer',
        'previous',
        'playPause',
        'next',
        'settings',
        'lock',
        'close',
      ];
      for (final String id in ids) {
        calls.clear();
        await tester.tap(button(id));
        await tester.pump(const Duration(milliseconds: 300));
        expect(calls, <String>[id], reason: '点 $id');
      }
      expect(offsets, isEmpty);
    });

    testWidgets('偏移按钮按 500ms 步长输出累计值', (tester) async {
      await tester.pumpWidget(harness(offsetMs: 1000));
      await tester.tap(button('offsetBack'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(button('offsetForward'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(offsets, <int>[500, 1500]);
      expect(calls, isEmpty);
    });

    testWidgets('到达上限的一侧被禁用，另一侧仍可用', (tester) async {
      await tester.pumpWidget(harness(offsetMs: 3000, limitMs: 3000));
      await tester.tap(button('offsetForward'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(offsets, isEmpty);

      final Text forward = tester.widget<Text>(find.text('+0.5s'));
      expect(forward.style!.color, TTDesktopLyricsToolbar.disabledForeground);

      await tester.tap(button('offsetBack'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(offsets, <int>[2500]);
    });

    testWidgets('输出值被钳在上限内', (tester) async {
      await tester.pumpWidget(harness(offsetMs: -2800, limitMs: 3000));
      await tester.tap(button('offsetBack'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(offsets, <int>[-3000]);
    });

    testWidgets('播放态决定播放键图标与提示', (tester) async {
      await tester.pumpWidget(harness(playing: false));
      expect(find.byIcon(TTIcons.playFill), findsOneWidget);
      expect(find.bySemanticsLabel('播放'), findsWidgets);

      await tester.pumpWidget(harness(playing: true));
      expect(find.byIcon(TTIcons.pauseFill), findsOneWidget);
      expect(find.byIcon(TTIcons.playFill), findsNothing);
      expect(find.bySemanticsLabel('暂停'), findsWidgets);
    });

    testWidgets('悬浮高亮且原位放大，移开后完全复位', (tester) async {
      await tester.pumpWidget(harness());
      final Offset center = tester.getCenter(button('settings'));
      final Rect before = tester.getRect(find.byIcon(TTIcons.settings3Line));

      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(center);
      await tester.pumpAndSettle();

      final Rect hovered = tester.getRect(find.byIcon(TTIcons.settings3Line));
      expect(hovered.center.dx, moreOrLessEquals(before.center.dx, epsilon: 0.01));
      expect(hovered.center.dy, moreOrLessEquals(before.center.dy, epsilon: 0.01));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      final Rect after = tester.getRect(find.byIcon(TTIcons.settings3Line));
      expect(after, before);
      await mouse.removePointer();
    });
  });

  group('稳定性', () {
    testWidgets('播放态与偏移上限切换不改变整条尺寸', (tester) async {
      await tester.pumpWidget(harness(playing: false));
      final Size base = toolbarSize(tester);
      final Map<String, Rect> baseRects = <String, Rect>{
        for (final String id in <String>['next', 'settings', 'close'])
          id: tester.getRect(button(id)),
      };

      for (final (bool playing, int offset) in <(bool, int)>[
        (true, 0),
        (false, 3000),
        (true, -3000),
        (false, 1500),
      ]) {
        await tester.pumpWidget(harness(playing: playing, offsetMs: offset));
        expect(toolbarSize(tester), base, reason: '$playing/$offset');
        for (final MapEntry<String, Rect> e in baseRects.entries) {
          expect(tester.getRect(button(e.key)), e.value, reason: e.key);
        }
      }
    });

    testWidgets('窄窗口下整体等比缩小，不溢出', (tester) async {
      for (final double width in <double>[600, 320, 200, 120, 60]) {
        await tester.pumpWidget(harness(width: width));
        expect(tester.takeException(), isNull, reason: 'width=$width');
        final Rect bar = tester.getRect(find.byType(TTDesktopLyricsToolbar));
        expect(bar.width, lessThanOrEqualTo(width + 0.01));
        // 缩小后按钮仍可点。
        calls.clear();
        await tester.tap(button('playPause'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(calls, <String>['playPause'], reason: 'width=$width');
      }
    });

    testWidgets('快速连点每次都恰好触发一次，不丢不重', (tester) async {
      await tester.pumpWidget(harness());
      for (int i = 0; i < 40; i++) {
        await tester.tap(button(i.isEven ? 'next' : 'previous'));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(calls.where((c) => c == 'next').length, 20);
      expect(calls.where((c) => c == 'previous').length, 20);
      expect(calls.length, 40);
    });

    testWidgets('高频重建（60Hz 配置帧）不抛错且无残留动画', (tester) async {
      for (int frame = 0; frame < 120; frame++) {
        await tester.pumpWidget(
          harness(
            playing: frame % 7 < 3,
            offsetMs: ((frame * 500) % 7000) - 3500,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('卸载时不留下定时器或异常', (tester) async {
      await tester.pumpWidget(harness());
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: tester.getCenter(button('lock')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await mouse.removePointer();
    });
  });

  group('解锁按钮', () {
    testWidgets('与控制条按钮同尺寸、同规格', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: TTDesktopLyricsIconButton(
              key: TTDesktopLyricsToolbar.buttonKey('unlock'),
              icon: TTIcons.lockUnlockLine,
              tooltip: '解锁桌面歌词',
              onTap: () => taps++,
            ),
          ),
        ),
      );
      expect(
        tester.getSize(button('unlock')),
        const Size.square(TTDesktopLyricsToolbar.buttonExtent),
      );
      await tester.tap(button('unlock'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(taps, 1);
    });
  });
}
