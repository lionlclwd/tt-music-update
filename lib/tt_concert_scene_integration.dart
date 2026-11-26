/// 演唱会模式 3D 场景集成系统
///
/// 功能：
/// 1. Folia 3D 场景与演唱会模式无缝集成
/// 2. 实时场景配色与演唱会环境同步
/// 3. 音响效果与 3D 空间位置映射
/// 4. 交互式座位选择与 3D 可视化
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'tt_concert_seat_selection.dart';
import 'tt_concert_acoustics_enhanced.dart';
import 'tt_concert_seat_field.dart';

/// 演唱会 3D 场景配置
class TTConcertSceneConfig {
  /// 场景渲染配置
  final int targetFrameRate; // fps
  final bool enablePostProcessing; // 启用后期处理
  final bool enableParticleEffects; // 启用粒子效果
  final bool enableReflections; // 启用反射
  final bool enableAmbientOcclusion; // 启用环境光遮蔽

  /// 灯光配置
  final double stageLightIntensity; // 舞台灯光强度 0-2
  final double ambientLightIntensity; // 环境光强度 0-1
  final double rimLightIntensity; // 轮廓光强度 0-1

  /// 摄像机配置
  final double fov; // 视场角 30-120
  final double defaultDistance; // 默认距离舞台的距离
  final bool allowCameraControl; // 允许用户控制摄像机
  final bool autoFollowSeat; // 自动跟踪座位位置

  const TTConcertSceneConfig({
    this.targetFrameRate = 60,
    this.enablePostProcessing = true,
    this.enableParticleEffects = true,
    this.enableReflections = true,
    this.enableAmbientOcclusion = true,
    this.stageLightIntensity = 1.5,
    this.ambientLightIntensity = 0.4,
    this.rimLightIntensity = 0.8,
    this.fov = 50,
    this.defaultDistance = 50,
    this.allowCameraControl = true,
    this.autoFollowSeat = true,
  });

  /// 根据网络条件调整配置
  TTConcertSceneConfig adaptToNetwork(double networkQuality) {
    // networkQuality: 0-1，1=完美，0=很差
    if (networkQuality > 0.8) {
      return this; // 保持最高质量
    } else if (networkQuality > 0.5) {
      return TTConcertSceneConfig(
        targetFrameRate: 60,
        enablePostProcessing: false,
        enableParticleEffects: true,
        enableReflections: true,
        enableAmbientOcclusion: false,
        stageLightIntensity: stageLightIntensity,
        ambientLightIntensity: ambientLightIntensity,
        rimLightIntensity: rimLightIntensity,
        fov: fov,
        defaultDistance: defaultDistance,
        allowCameraControl: allowCameraControl,
        autoFollowSeat: autoFollowSeat,
      );
    } else if (networkQuality > 0.3) {
      return TTConcertSceneConfig(
        targetFrameRate: 30,
        enablePostProcessing: false,
        enableParticleEffects: false,
        enableReflections: false,
        enableAmbientOcclusion: false,
        stageLightIntensity: stageLightIntensity * 0.8,
        ambientLightIntensity: ambientLightIntensity * 0.8,
        rimLightIntensity: rimLightIntensity * 0.6,
        fov: fov,
        defaultDistance: defaultDistance,
        allowCameraControl: allowCameraControl,
        autoFollowSeat: autoFollowSeat,
      );
    } else {
      return TTConcertSceneConfig(
        targetFrameRate: 24,
        enablePostProcessing: false,
        enableParticleEffects: false,
        enableReflections: false,
        enableAmbientOcclusion: false,
        stageLightIntensity: stageLightIntensity * 0.6,
        ambientLightIntensity: ambientLightIntensity,
        rimLightIntensity: 0,
        fov: fov,
        defaultDistance: defaultDistance,
        allowCameraControl: false,
        autoFollowSeat: true,
      );
    }
  }
}

/// 演唱会场景与播放同步管理
class TTConcertSceneManager extends ChangeNotifier {
  final TTConcertSceneConfig initialConfig;
  late TTConcertSceneConfig _config;

  // 场景状态
  TTConcertSeatSelection.Seat? _selectedSeat;
  late TTConcertAcousticsEnhanced _acoustics;
  Color? _sceneThemeColor;
  double _musicIntensity = 0; // 0-1，根据音频频谱

  // Folia 场景参数
  Map<String, dynamic> _foliaSceneParams = {
    'enabled': true,
    'mode': 'concert',
    'lightingIntensity': 1.0,
    'cameraMode': 'auto', // 'auto' 或 'manual'
    'seatHighlight': false,
  };

  Timer? _sceneUpdateTimer;

  TTConcertSceneManager({
    required this.initialConfig,
    TTConcertSeatSelection.Seat? initialSeat,
  }) {
    _config = initialConfig;
    _selectedSeat = initialSeat;
  }

  /// 选择座位并更新场景
  void selectSeat(TTConcertSeat seat) {
    _selectedSeat = seat;

    // 计算该座位的音响效果
    _updateAcousticsForSeat(seat);

    // 更新摄像机位置和朝向
    _updateCameraForSeat(seat);

    // 通知 Folia 场景更新
    _updateFoliaSceneForSeat(seat);

    notifyListeners();
  }

  /// 更新座位的音响效果
  void _updateAcousticsForSeat(TTConcertSeat seat) {
    // 转换座位位置为声学坐标
    final pose = [
      seat.x, // 东西向位移
      seat.y, // 高度
      seat.z, // 南北向位移
      0.0, // 旋转角度
    ];

    _acoustics = TTConcertAcousticsEnhanced.fromPose(pose) ??
        (TTConcertAcousticsEnhanced.fromPose([50, 0, 15, 0]) ??
            TTConcertAcousticsEnhanced.fromPose([50, 0, 15, 0])!);
  }

  /// 更新摄像机位置
  void _updateCameraForSeat(TTConcertSeat seat) {
    if (!_config.autoFollowSeat) return;

    // 计算从座位看向舞台的相机位置
    // 在实际应用中，这会通过 postMessage 发送给 WebView
    final cameraPos = {
      'x': seat.x,
      'y': seat.y + 1.5, // 视角高度
      'z': seat.z + 20, // 后退以获得更好的视野
      'lookAtX': 0,
      'lookAtY': 10,
      'lookAtZ': -30,
      'fov': _config.fov,
    };

    _updateFoliaSceneCamera(cameraPos);
  }

  /// 更新 Folia 场景摄像机
  void _updateFoliaSceneCamera(Map<String, dynamic> cameraPos) {
    _foliaSceneParams['camera'] = cameraPos;
    _notifyFoliaSceneUpdate();
  }

  /// 更新 Folia 场景座位信息
  void _updateFoliaSceneForSeat(TTConcertSeat seat) {
    _foliaSceneParams['selectedSeat'] = {
      'id': seat.id,
      'zone': seat.zone,
      'row': seat.row,
      'number': seat.number,
      'acousticScore': seat.acousticScore,
      'position': {
        'x': seat.x,
        'y': seat.y,
        'z': seat.z,
      },
    };
    _notifyFoliaSceneUpdate();
  }

  /// 更新场景主题颜色（根据演唱会配色）
  void setThemeColor(Color color) {
    _sceneThemeColor = color;
    _foliaSceneParams['themeColor'] = _colorToHex(color);
    _notifyFoliaSceneUpdate();
    notifyListeners();
  }

  /// 更新音乐强度（用于驱动视觉效果）
  void updateMusicIntensity(double intensity) {
    _musicIntensity = intensity.clamp(0, 1);
    _foliaSceneParams['musicIntensity'] = _musicIntensity;
    _notifyFoliaSceneUpdate();
  }

  /// 适配场景到网络条件
  void adaptToNetworkQuality(double quality) {
    _config = initialConfig.adaptToNetwork(quality);
    _foliaSceneParams['qualityLevel'] = quality;
    _notifyFoliaSceneUpdate();
    notifyListeners();
  }

  /// 通知 Folia 场景参数更新
  void _notifyFoliaSceneUpdate() {
    // 在实际应用中，这会通过 postMessage 发送给 WebView
    if (kDebugMode) {
      print('🎭 Folia 场景更新: $_foliaSceneParams');
    }
  }

  /// 获取当前座位的音响参数
  String? get acousticsFilterGraph => _acoustics.graph;

  /// 获取座位的 MPV 音响配置
  String? get acousticsMpvConfig => _acoustics.mpv;

  String _colorToHex(Color color) {
    return '#${(color.value & 0xffffff).toRadixString(16).padLeft(6, '0')}';
  }

  TTConcertSeat? get selectedSeat => _selectedSeat;
  Color? get themeColor => _sceneThemeColor;
  double get musicIntensity => _musicIntensity;
  TTConcertSceneConfig get config => _config;

  @override
  void dispose() {
    _sceneUpdateTimer?.cancel();
    super.dispose();
  }
}

/// 演唱会场景显示组件
class TTConcertSceneDisplay extends StatefulWidget {
  final TTConcertSceneManager sceneManager;
  final List<TTConcertSeat> availableSeats;
  final Function(TTConcertSeat)? onSeatSelected;
  final String sceneUrl; // Folia 场景 URL

  const TTConcertSceneDisplay({
    Key? key,
    required this.sceneManager,
    required this.availableSeats,
    required this.sceneUrl,
    this.onSeatSelected,
  }) : super(key: key);

  @override
  State<TTConcertSceneDisplay> createState() => _TTConcertSceneDisplayState();
}

class _TTConcertSceneDisplayState extends State<TTConcertSceneDisplay> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.sceneManager,
      builder: (context, _) {
        final selectedSeat = widget.sceneManager.selectedSeat;

        return Column(
          children: [
            // 3D 场景视图
            Expanded(
              child: Stack(
                children: [
                  // WebView 加载 Folia 3D 场景
                  Container(
                    color: Colors.black,
                    child: Center(
                      child: Text(
                        '🎭 3D 演唱会场景\n${widget.sceneUrl}',
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                  // 座位信息悬浮条
                  if (selectedSeat != null)
                    Positioned(
                      bottom: 20,
                      left: 20,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '已选座位: ${selectedSeat.id}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '音响评分: ${(selectedSeat.acousticScore * 100).toStringAsFixed(0)}/100',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Text(
                              '价格: ¥${selectedSeat.price}',
                              style: const TextStyle(color: Colors.orange),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // 场景质量指示器
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${widget.sceneManager.config.targetFrameRate} FPS',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 座位选择面板
            if (selectedSeat == null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '请在下方选择座位',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: widget.availableSeats.isEmpty
                          ? const Center(
                              child: Text('暂无可用座位'),
                            )
                          : TTConcertSeatPicker(
                              seats: widget.availableSeats,
                              onSeatSelected: (seat) {
                                widget.sceneManager.selectSeat(seat);
                                widget.onSeatSelected?.call(seat);
                              },
                            ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
