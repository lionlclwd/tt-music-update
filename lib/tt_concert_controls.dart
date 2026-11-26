import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'tt_concert_video.dart';
import 'tt_dropdown.dart';
import 'tt_global_switch.dart';
import 'tt_settings_action_button.dart';
import 'tt_slider.dart';
import 'tt_wallpaper_color_controls.dart';

class TTConcertControls extends StatefulWidget {
  const TTConcertControls({
    super.key,
    required this.values,
    required this.enabled,
    required this.onChanged,
    this.initialVenue = 'kaiTak',
    this.audition = false,
    this.onAudition,
    this.auditionMessage,
  });
  final Map<String, Object?> values;
  final bool enabled;
  final String initialVenue;
  final bool audition;
  final VoidCallback? onAudition;
  final String? auditionMessage;
  final ValueChanged<Map<String, Object?>> onChanged;
  @override
  State<TTConcertControls> createState() => _ControlsState();
}

class _ControlsState extends State<TTConcertControls> {
  static final catalog = rootBundle
      .loadString('assets/folia_stage/kai_tak_controls.json')
      .then((source) {
        final data = jsonDecode(source) as Map<String, dynamic>;
        final seatLists = [
          for (final spans in (data['seatRuns'] as List).cast<List>())
            [
              for (var index = 0; index < spans.length; index += 2)
                for (
                  var seat = spans[index] as int;
                  seat <= spans[index + 1];
                  seat++
                )
                  seat,
            ],
        ];
        for (final section in (data['sections'] as Map).values) {
          final rows = section['rows'] as Map<String, dynamic>;
          rows.updateAll((_, index) => seatLists[index as int]);
        }
        return data;
      });
  late final slot = TextEditingController(text: slotText);
  final aisleInput = TextEditingController();
  String? slotError, aisleError, videoError;
  bool picking = false;
  String selectedVenue(TTConcertControls controls) {
    final venue = controls.values['venue'];
    return const {'kaiTak', 'hangzhouLotus', 'msgSphere'}.contains(venue)
        ? venue as String : controls.initialVenue;
  }

  String seatText(TTConcertControls controls) {
    final number = controls.values[selectedVenue(controls) == 'msgSphere' ? 'sphereSeat' : 'sceneSeat'];
    return number is int && number > 0 ? '$number' : '';
  }
  String get slotText => seatText(widget);
  @override
  void didUpdateWidget(TTConcertControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (selectedVenue(oldWidget) != selectedVenue(widget) || seatText(oldWidget) != slotText) {
      slot.text = slotText;
      slotError = null;
    }
  }

  @override
  void dispose() {
    slot.dispose();
    aisleInput.dispose();
    super.dispose();
  }

  void change(Map<String, Object?> patch) {
    if (widget.enabled) {
      widget.onChanged(
        {...widget.values, ...patch}
          ..removeWhere((key, value) => value == null),
      );
    }
  }

  Future<void> chooseVideo() async {
    if (picking || !widget.enabled) return;
    setState(() {
      picking = true;
      videoError = null;
    });
    try {
      final selected = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['mp4', 'm4v', 'webm', 'ogv', 'mov'],
        withData: false,
      );
      final file = selected?.files.single.path;
      if (file == null) return;
      final clip = await TTConcertVideo.fromSong({'localMvPath': file});
      if (!mounted) return;
      if (clip == null) {
        setState(() => videoError = '请选择 4 GiB 以内的本地视频。');
        return;
      }
      change({'localMvFile': file, 'screen': 'mv'});
    } catch (_) {
      if (mounted) setState(() => videoError = '文件未能打开，请重新选择。');
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Widget select(
    String key,
    String title,
    String value,
    Map<String, String> labels,
    ValueChanged<String> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title),
        const SizedBox(height: 4),
        TTDropdown<String>(
          key: ValueKey('concert-$key'),
          label: title,
          value: value,
          expanded: true,
          showCheckmark: true,
          options: [
            for (final entry in labels.entries)
              TTDropdownOption(value: entry.key, label: entry.value),
          ],
          onChanged: widget.enabled ? onChanged : null,
        ),
      ],
    ),
  );

  List<Widget> seats(
    Map<String, dynamic> sections,
    String defaultTicket,
    int capacity,
    int sceneIndexVersion,
  ) {
    final saved = widget.values['ticket'] ?? defaultTicket;
    final parts = saved is String ? saved.split('/') : const <String>[];
    final storedNumber = parts.length == 3 ? int.tryParse(parts.last) : null;
    final valid =
        storedNumber != null &&
        '$storedNumber' == parts.last &&
        (sections[parts.first]?['rows']?[parts[1]] as List?)?.contains(
              storedNumber,
            ) ==
            true;
    final current = valid ? parts : defaultTicket.split('/');
    final section = current.first,
        row = current[1],
        number = int.parse(current[2]);
    final rows = sections[section]['rows'] as Map<String, dynamic>;
    final numbers = (rows[row] as List).cast<int>();
    final aisles = (sections[section]['aisles'] as List).join(' / ');
    final wheels = sections[section]['wheelchair'] as List;
    final limit = MaterialLocalizations.of(context).formatDecimal(capacity);
    final storedScene = widget.values['sceneSeat'];
    final invalidScene =
        storedScene != null &&
        (storedScene is! int ||
            storedScene < 0 ||
            storedScene > capacity ||
            (storedScene > 0 &&
                widget.values['sceneIndexVersion'] != sceneIndexVersion));
    void ticket(String zone, String label, [int? seat]) {
      final options = (sections[zone]['rows'][label] as List).cast<int>();
      setState(() {
        slot.clear();
        slotError = null;
        aisleError = null;
      });
      change({
        'ticket': '$zone/$label/${seat ?? options[(options.length - 1) ~/ 2]}',
        'sceneSeat': 0,
        'sceneIndexVersion': null,
        'view': 'home',
      });
    }

    void locateAisle() {
      if (!widget.enabled) return;
      final input = RegExp(
        r'^(\d{3})\s*/\s*([A-Z]{1,2})\s*/\s*([1-9]\d{0,2})$',
      ).firstMatch(aisleInput.text.trim().toUpperCase());
      if (input == null) {
        setState(() => aisleError = '请输入通道 / 排 / 座，例如 218/C/423。');
        return;
      }
      final aisle = int.parse(input[1]!),
          label = input[2]!,
          seat = int.parse(input[3]!);
      final matches = sections.entries
          .where(
            (item) =>
                (item.value['aisles'] as List).contains(aisle) &&
                (item.value['rows'][label] as List?)?.contains(seat) == true,
          )
          .toList();
      if (matches.length != 1) {
        setState(
          () => aisleError = matches.isEmpty
              ? '此通道两侧未查到该排座号。'
              : '通道两侧均有此号，请按座区选择。',
        );
        return;
      }
      ticket(matches.single.key, label, seat);
    }

    void jump() {
      if (!widget.enabled) return;
      final value = int.tryParse(slot.text.trim());
      if (slot.text.isNotEmpty &&
          (value == null || value < 1 || value > capacity)) {
        setState(() => slotError = '请输入 1–$limit，或清空以按座区定位。');
        return;
      }
      setState(() => slotError = null);
      change({
        'sceneSeat': value ?? 0,
        'sceneIndexVersion': value == null ? null : sceneIndexVersion,
        'view': 'home',
      });
    }

    return [
      if (!valid) ...[
        const Text('原座位未能核对。当前预览默认座，原设置未被改写。'),
        Align(
          alignment: Alignment.centerLeft,
          child: TTSettingsActionButton(
            label: '采用默认座位',
            onPressed: widget.enabled
                ? () => ticket(section, row, number)
                : null,
          ),
        ),
      ],
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: select(
              'section',
              '看台座区',
              section,
              {
                for (final entry in sections.entries)
                  entry.key: entry.value['label'] as String,
              },
              (zone) => ticket(
                zone,
                (sections[zone]['rows'] as Map).keys.first as String,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: select('row', '排', row, {
              for (final item in rows.keys) item: item == 'WX' ? '无障碍区' : item,
            }, (label) => ticket(section, label)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: select('seat', '座号', '$number', {
              for (final seat in numbers) '$seat': '$seat',
            }, (seat) => ticket(section, row, int.parse(seat))),
          ),
        ],
      ),
      Text(
        '相邻通道：$aisles${row == 'WX' ? ' · ${wheels.contains(number) ? '轮椅位' : '陪同席'}' : ''}',
      ),
      const Text('固定看台按座位图核对；舞台与视角为模拟，实际开放范围以该场主办方为准。'),
      ExpansionTile(
        key: const PageStorageKey('concert-ticket-lookup'),
        title: const Text('按票面通道查座'),
        tilePadding: EdgeInsets.zero,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const PageStorageKey('concert-aisle'),
                  controller: aisleInput,
                  enabled: widget.enabled,
                  decoration: InputDecoration(
                    labelText: '通道 / 排 / 座',
                    hintText: '218/C/423',
                    errorText: aisleError,
                    isDense: true,
                  ),
                  onSubmitted: (_) => locateAisle(),
                ),
              ),
              const SizedBox(width: 8),
              TTSettingsActionButton(
                key: const ValueKey('concert-find-aisle'),
                label: '查座',
                onPressed: widget.enabled ? locateAisle : null,
              ),
            ],
          ),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('concert-sceneSeat'),
              controller: slot,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              decoration: InputDecoration(
                labelText: '场景编号（非票号）',
                hintText: '1–$limit',
                errorText:
                    slotError ?? (invalidScene ? '原场景编号无效，当前按座区定位。' : null),
                isDense: true,
              ),
              onSubmitted: (_) => jump(),
            ),
          ),
          const SizedBox(width: 8),
          TTSettingsActionButton(
            key: const ValueKey('concert-locate'),
            label: '定位',
            onPressed: widget.enabled ? jump : null,
          ),
        ],
      ),
      const SizedBox(height: 16),
    ];
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: catalog,
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return Text(snapshot.hasError ? '现场控制数据未能加载。' : '正在读取场馆设置…');
      }
      final fields = List<Map>.from(snapshot.data!['fields'] as List),
          items = <Widget>[];
      final venue = selectedVenue(widget), lotus = venue == 'hangzhouLotus', sphere = venue == 'msgSphere';
      for (final field in fields) {
        final key = field['key'] as String,
            label = field['label'] as String,
            fallback = key == 'venue' ? widget.initialVenue : field['defaultValue'],
            raw = widget.values[key] ?? fallback;
        if (!lotus && (key == 'lotusSection' || key == 'lotusSports')) continue;
        if (!sphere && key.startsWith('sphere')) continue;
        if (sphere && const {'stageLayout','floorCount','sideScreen','arenaFloorLight'}.contains(key)) continue;
        if (key == 'sphereSeat') {
          final capacity = field['max'] as int;
          void locate() {
            final text = slot.text.trim(), number = int.tryParse(slot.text.trim());
            if (text.isNotEmpty && (number == null || number < 1 || number > capacity)) {
              setState(() => slotError = '请输入 1–$capacity，或清空以按分区定位。');
              return;
            }
            setState(() => slotError = null);
            change({'sphereSeat': number ?? 0, 'view': 'home'});
          }
          items.add(Row(children: [Expanded(child: TextField(
            key: const ValueKey('concert-sphereSeat'), controller: slot, enabled: widget.enabled,
            keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly,LengthLimitingTextInputFormatter(5)],
            decoration: InputDecoration(labelText: label,hintText: '1–$capacity',errorText: slotError),onSubmitted: (_) => locate(),
          )),const SizedBox(width: 8),TTSettingsActionButton(key: const ValueKey('concert-sphereLocate'),label: '定位',onPressed: widget.enabled ? locate : null)]));
          items.add(const Padding(padding: EdgeInsets.only(bottom: 12),child: Text('四层看台与外壳按公开尺度建模；排距、座号与本场端台为模拟，不对应售票图。')));
          continue;
        }
        if (key == 'ticket') {
          if (lotus || sphere) continue;
          items.addAll(
            seats(
              snapshot.data!['sections'] as Map<String, dynamic>,
              fallback as String,
              snapshot.data!['capacity'] as int,
              snapshot.data!['sceneIndexVersion'] as int,
            ),
          );
          continue;
        }
        if (key == 'sceneSeat') continue;
        if (key == 'venue') {
          final regions = (snapshot.data!['venueRegions'] as List).cast<Map>();
          Map<String, String> venues(Map region) => {
            for (final pair in region['venues'] as List) pair[0] as String: pair[1] as String,
          };
          final region = regions.firstWhere((entry) => venues(entry).containsKey(venue));
          items.add(select('region', '演唱会地区', region['id'] as String, {
            for (final entry in regions) entry['id'] as String: entry['label'] as String,
          }, (id) => change({'venue': venues(regions.firstWhere((entry) => entry['id'] == id)).keys.first})));
          items.add(select(key, label, venue, venues(region), (id) => change({'venue': id})));
          continue;
        }
        if (field['type'] == 'select') {
          final labels = {
            for (final option in field['options'] as List)
              option['value'] as String: option['label'] as String,
          };
          if (key == 'view' && (widget.values['stageLayout'] != 'arena' ||
              (lotus && widget.values['lotusSports'] == true))) {
            labels.remove('plan');
          }
          if (key == 'view' && lotus) {
            labels['home'] = '所选杭州看台分区';
            labels['entry'] = '莲瓣桁架近景';
          }
          if (sphere && key == 'view') {
            labels..clear()..addAll(Map<String,String>.from(snapshot.data!['sphereViews'] as Map));
          }
          if (sphere && key == 'screen') {
            labels['auto'] = '自动 · 同步视频，缺片回退';
            labels['lyrics'] = '球幕灯光秀 · 同步歌词';
            labels['mv'] = '视频 · 内外球幕同播';
          }
          final value = labels.containsKey(raw)
              ? raw as String
              : fallback as String;
          items.add(
            select(
              key,
              label,
              value,
              labels,
              (choice) => change({key: choice, if (key == 'lotusSection' || key == 'sphereZone') 'view': 'home', if (key == 'sphereZone') 'sphereSeat': 0}),
            ),
          );
          if (sphere && key == 'sphereProjection') {
            items.add(const Padding(padding: EdgeInsets.only(bottom: 12), child: Text('整屏环绕将整幅 MV 展开到球幕，画面随曲面变形；要保留原比例，选定点透视和球幕校准席。全景和鱼眼片请选择对应格式。')));
          }
          if (key == 'view' && sphere) {
            items.add(const Padding(padding: EdgeInsets.only(bottom: 12),child: Text('“进入场内 / 返回场外”切换球幕，不重启视频；外场拖动环绕、滚轮缩放，Home 回座。')));
          } else if (key == 'view') {
            items.add(
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  '首开为场馆鸟瞰。点击画面边缘的按钮直接进出场馆，滚轮或双指只缩放，不会入场。'
                  '拖动环视，右键或 Shift + 拖动平移。'
                  '方向键 / WASD 移动，Q / E 升降，Shift 加速。'
                  '0 全景环绕，9 外观环绕，Home 回座；全景和外观按所选座位收听。',
                ),
              ),
            );
          }
          if (key == 'screen' && (value == 'mv' || (sphere && value == 'auto'))) {
            final file = widget.values['localMvFile'];
            items.add(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file is String
                        ? path.basename(file)
                        : '默认播放当前歌曲关联的 MV；缺片时显示歌词。',
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      TTSettingsActionButton(
                        label: '选择本地 MV',
                        onPressed: widget.enabled && !picking
                            ? chooseVideo
                            : null,
                      ),
                      if (file is String)
                        TTSettingsActionButton(
                          label: '使用歌曲 MV',
                          onPressed: widget.enabled
                              ? () => change({'localMvFile': null})
                              : null,
                        ),
                    ],
                  ),
                  if (videoError != null) Text(videoError!),
                  const SizedBox(height: 10),
                ],
              ),
            );
          }
        } else if (field['type'] == 'number') {
          final low = field['min'] as int,
              high = field['max'] as int,
              step = field['step'] as int,
              value = raw is int && raw >= low && raw <= high
                  ? raw
                  : fallback as int;
          items.add(
            _CountSlider(
              key: ValueKey('concert-count-$key'),
              field: key,
              label: label,
              min: low,
              max: high,
              step: step,
              value: value,
              onPreview: key == 'brightness' && widget.enabled
                  ? (number) => change({key: number})
                  : null,
              onCommit: widget.enabled
                  ? (number) => change({key: number})
                  : null,
            ),
          );
        } else if (field['type'] == 'boolean') {
          items.add(
            Row(
              children: [
                Expanded(child: Text(label)),
                TTSwitch(
                  key: ValueKey('concert-$key'),
                  semanticLabel: label,
                  value: raw is bool ? raw : fallback as bool,
                  onChanged: widget.enabled
                      ? (value) => change({key: value})
                      : null,
                ),
              ],
            ),
          );
          if (key == 'spatial' && widget.onAudition != null) {
            items.add(
              Align(
                alignment: Alignment.centerLeft,
                child: TTSettingsActionButton(
                  key: const ValueKey('concert-audition'),
                  label: widget.audition ? '结束座位试听' : '用当前歌曲试听座位',
                  selected: widget.audition,
                  onPressed: widget.enabled && (raw == true || widget.audition)
                      ? widget.onAudition
                      : null,
                ),
              ),
            );
            items.add(
              Text(
                widget.auditionMessage ??
                    (widget.audition
                        ? '切换座位、移动或转头即可对比；结束后恢复播放器原有音效。'
                        : '播放歌曲后可临时试听，不会改动主题或系统音量。'),
              ),
            );
          }
        } else if (field['type'] == 'color') {
          if ((widget.values['lights'] ?? 'wave') != 'solid') continue;
          final hex =
              raw is String && RegExp(r'^#[a-fA-F0-9]{6}$').hasMatch(raw)
              ? raw
              : fallback as String;
          items.add(
            TTWallpaperColorControls(
              keyPrefix: 'concert-stick',
              semanticLabel: label,
              enabled: widget.enabled,
              value: Color(0xff000000 | int.parse(hex.substring(1), radix: 16)),
              onChanged: (value) => change({
                key:
                    '#${(value.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}',
              }),
            ),
          );
        }
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items,
      );
    },
  );
}

class _CountSlider extends StatefulWidget {
  const _CountSlider({
    super.key,
    required this.field,
    required this.label,
    required this.min,
    required this.max,
    required this.step,
    required this.value,
    required this.onCommit,
    this.onPreview,
  });
  final String field, label;
  final int min, max, step, value;
  final ValueChanged<int>? onCommit;
  final ValueChanged<int>? onPreview;
  @override
  State<_CountSlider> createState() => _CountSliderState();
}

class _CountSliderState extends State<_CountSlider> {
  int? dragging;
  int? beforeDrag;
  @override
  Widget build(BuildContext context) {
    final value = dragging ?? widget.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(widget.label)),
            Text('$value'),
          ],
        ),
        Semantics(
          label: widget.label,
          child: TTSlider(
            key: ValueKey('concert-${widget.field}'),
            min: widget.min.toDouble(),
            max: widget.max.toDouble(),
            divisions: (widget.max - widget.min) ~/ widget.step,
            value: value.toDouble(),
            onChanged: widget.onCommit == null
                ? null
                : (next) {
                    beforeDrag ??= widget.value;
                    setState(() => dragging = next.round());
                    widget.onPreview?.call(next.round());
                  },
            onChangeEnd: widget.onCommit == null
                ? null
                : (next) {
                    setState(() => dragging = null);
                    beforeDrag = null;
                    widget.onCommit!(next.round());
                  },
            onChangeCancel: () {
              final previous = beforeDrag;
              beforeDrag = null;
              setState(() => dragging = null);
              if (previous != null) widget.onPreview?.call(previous);
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
