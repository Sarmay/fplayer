part of fplayer;

/// 可配置的播放器面板文本标签（默认中文，保持向后兼容）。
class FPanelLabels {
  final String subtitle;
  final String subtitleOn;
  final String subtitleOff;
  final String speed;
  final String screenshotSaved;
  final String doubleSpeedPlaying;
  final String bufferingPrefix;
  final String loading;
  final String playError;
  final String refresh;
  final String trialEndedTitle;
  final String trialEndedSubtitle;
  final String episodes;
  final String rewindHint;
  final String forwardHint;

  const FPanelLabels({
    this.subtitle = '字幕',
    this.subtitleOn = '开',
    this.subtitleOff = '关',
    this.speed = '倍速',
    this.screenshotSaved = '截图成功',
    this.doubleSpeedPlaying = '2倍速播放中',
    this.bufferingPrefix = '缓冲中',
    this.loading = '加载中...',
    this.playError = '播放异常！',
    this.refresh = '刷新',
    this.trialEndedTitle = '试看已结束',
    this.trialEndedSubtitle = '购买后可观看完整视频',
    this.episodes = '选集',
    this.rewindHint = '-15s',
    this.forwardHint = '+15s',
  });
}

FPanelWidgetBuilder fPanelBuilder({
  Key? key,
  final bool fill = false,

  /// 是否展示视频列表
  final bool isVideos = false,

  /// 视频列表
  final List<VideoItem>? videoList,
  final int videoIndex = 0,

  /// 全屏点击下一集按钮事件
  final void Function()? playNextVideoFun,

  /// 视频标题
  final String title = '',

  /// 视频副标题
  final String subTitle = '',
  final int duration = 5000,
  final bool doubleTap = true,

  /// 中间区域右上方按钮是否展示
  final bool isRightButton = false,

  /// 中间区域右上方按钮Widget集合
  final List<Widget>? rightButtonList,

  /// 截屏按钮是否展示
  final bool isSnapShot = false,

  /// 字幕按钮是否展示
  final bool isCaption = false,

  /// 倍速列表,注意这里一定要包含1倍速
  final Map<String, double>? speedList,

  /// 清晰度按钮是否展示
  final bool isResolution = false,

  /// 清晰度列表
  final Map<String, ResolutionItem>? resolutionList,

  /// 设置图标
  final IconData settingIcon = Icons.settings,

  /// 设置点击事件
  final void Function()? settingFun,

  /// 视频错误点击刷新
  final void Function()? onError,

  /// 视频结束
  final void Function()? onVideoEnd,

  /// 视频完成后台任务到稳定期
  final void Function()? onVideoPrepared,

  /// 视频时间更新
  final void Function(Duration)? onVideoTimeChange,

  /// 视频时间更新回调触发间隔（单位：次，每多少次位置更新触发一次回调）
  /// 默认值为50，即每50次位置更新触发一次回调
  /// 值越小回调越频繁，但会增加性能消耗
  final int onVideoTimeChangeInterval = 50,

  /// 视频状态变更
  final void Function(FState, bool)? onVideoStateChange,

  /// 试看时间（秒），0表示无需试看，-1表示免费（无限制），大于0表示试看秒数
  final int tipTime = -1,

  /// 试看结束提示Widget
  final Widget? tipWidget,

  /// 试看结束回调
  final void Function()? onTipShow,

  /// 可选面板文案配置
  final FPanelLabels labels = const FPanelLabels(),

  /// 全屏选集回调（传入时仅回传选中索引，由宿主接管切集）
  final void Function(int index)? onSelectVideo,

  /// 顶部控制栏扩展操作按钮（插入到 setting 按钮前）
  final List<Widget>? topActions,

  /// 左右三分屏双击快进/快退秒数（<= 0 时关闭）
  final int doubleTapSeekSeconds = 15,

  /// 是否隐藏整个控制面板（例如 Android 画中画模式）
  final bool hidePanel = false,
}) {
  return (
    FPlayer player,
    FData data,
    BuildContext context,
    Size viewSize,
    Rect texturePos,
    Color color,
  ) {
    return _FPanel2(
      key: key,
      player: player,
      data: data,
      isVideos: isVideos,
      title: title,
      subTitle: subTitle,
      videoList: videoList,
      videoIndex: videoIndex,
      playNextVideoFun: playNextVideoFun,
      isRightButton: isRightButton,
      rightButtonList: rightButtonList,
      viewSize: viewSize,
      texPos: texturePos,
      fill: fill,
      color: color,
      doubleTap: doubleTap,
      isSnapShot: isSnapShot,
      hideDuration: duration,
      isCaption: isCaption,
      speedList: speedList,
      isResolution: isResolution,
      resolutionList: resolutionList,
      settingIcon: settingIcon,
      settingFun: settingFun,
      onError: onError,
      onVideoEnd: onVideoEnd,
      onVideoPrepared: onVideoPrepared,
      onVideoTimeChange: onVideoTimeChange,
      onVideoTimeChangeInterval: max(1, onVideoTimeChangeInterval),
      onVideoStateChange: onVideoStateChange,
      tipTime: tipTime,
      tipWidget: tipWidget,
      onTipShow: onTipShow,
      labels: labels,
      onSelectVideo: onSelectVideo,
      topActions: topActions,
      doubleTapSeekSeconds: doubleTapSeekSeconds,
      hidePanel: hidePanel,
    );
  };
}

class VideoItem {
  String url;
  String title;
  String subTitle;
  VideoItem({required this.url, required this.title, required this.subTitle});
}

class ResolutionItem {
  int value;
  String url;
  ResolutionItem({required this.value, required this.url});
}

class _FPanel2 extends StatefulWidget {
  final FPlayer player;
  final FData data;
  final bool isVideos;
  final String title;
  final String subTitle;
  final List<VideoItem>? videoList;
  final int videoIndex;
  final void Function()? playNextVideoFun;
  final bool isRightButton;
  final List<Widget>? rightButtonList;
  final Size viewSize;
  final Rect texPos;
  final bool fill;
  final Color color;
  final bool doubleTap;
  final bool isSnapShot;
  final int hideDuration;
  final bool isCaption;
  final Map<String, double>? speedList;
  final bool isResolution;
  final IconData settingIcon;
  final Map<String, ResolutionItem>? resolutionList;
  final void Function()? settingFun;
  final void Function()? onError;
  final void Function()? onVideoEnd;
  final void Function()? onVideoPrepared;
  final void Function(Duration)? onVideoTimeChange;
  final int onVideoTimeChangeInterval;
  final void Function(FState, bool)? onVideoStateChange;
  final int tipTime;
  final Widget? tipWidget;
  final void Function()? onTipShow;
  final FPanelLabels labels;
  final void Function(int index)? onSelectVideo;
  final List<Widget>? topActions;
  final int doubleTapSeekSeconds;
  final bool hidePanel;

  const _FPanel2({
    Key? key,
    required this.player,
    required this.data,
    this.fill = false,
    required this.color,
    required this.viewSize,
    this.hideDuration = 5000,
    this.doubleTap = false,
    this.isSnapShot = false,
    required this.texPos,
    this.isVideos = false,
    this.title = '',
    this.subTitle = '',
    this.videoList,
    this.rightButtonList,
    this.isRightButton = false,
    this.isCaption = false,
    this.isResolution = false,
    this.settingFun,
    this.settingIcon = Icons.settings,
    this.videoIndex = 0,
    this.playNextVideoFun,
    this.resolutionList,
    this.speedList,
    this.onError,
    this.onVideoEnd,
    this.onVideoPrepared,
    this.onVideoTimeChange,
    this.onVideoTimeChangeInterval = 50,
    this.onVideoStateChange,
    this.tipTime = -1,
    this.tipWidget,
    this.onTipShow,
    this.labels = const FPanelLabels(),
    this.onSelectVideo,
    this.topActions,
    this.doubleTapSeekSeconds = 15,
    this.hidePanel = false,
  }) : assert(hideDuration > 0 && hideDuration < 10000),
       super(key: key);

  @override
  __FPanel2State createState() => __FPanel2State();
}

class __FPanel2State extends State<_FPanel2> {
  FPlayer get player => widget.player;
  Color get _color => widget.color;
  VideoItem? get _currentVideoItem {
    final items = widget.videoList;
    if (!widget.isVideos ||
        items == null ||
        widget.videoIndex < 0 ||
        widget.videoIndex >= items.length) {
      return null;
    }
    return items[widget.videoIndex];
  }

  Timer? _hideTimer;
  bool _hideStuff = true;

  bool _prepared = false;
  bool _playing = false;
  bool _dragLeft = false;
  double? _volume;
  double? _brightness;

  double _seekPos = -1.0;
  Duration _duration = const Duration();
  Duration _currentPos = const Duration();
  Duration _bufferPos = const Duration();

  bool lock = false;
  bool hideSpeed = true;
  double speed = 1.0;

  bool hideCaption = true;
  bool caption = false;

  bool hideResolution = true;
  int resolution = 0;

  bool hideVideos = true;

  double? _lastDoubleTapDx;
  String? _doubleTapSeekHint;
  bool _doubleTapSeekLeft = false;
  Timer? _doubleTapHintTimer;

  bool longPress = false;

  /// 视频错误
  bool _isPlayError = false;

  /// 是否播放完成
  bool _isPlayCompleted = false;

  /// 视频状态是否执行完成成为稳定状态与_prepared不一致
  bool _playStatePrepared = false;

  /// 上一次播放器状态
  FState _lastState = FState.idle;

  /// 是否在加载中
  bool _buffering = false;
  int _bufferingPro = 0;
  late StreamSubscription _bufferingSubs;

  int sendCount = 0;

  /// 试看功能相关
  bool _tipShowing = false;
  bool _tipTriggered = false;

  Map<String, double> speedList = {"2.0": 2.0, "1.5": 1.5, "1.0": 1.0};

  Map<String, bool> get captionList => {
    widget.labels.subtitleOn: true,
    widget.labels.subtitleOff: false,
  };

  Map<String, ResolutionItem> resolutionList = {
    "1080P": ResolutionItem(
      value: 1080,
      url: "https://www.runoob.com/try/demo_source/mov_bbb.mp4",
    ),
    "720P": ResolutionItem(
      value: 720,
      url: "http://player.alicdn.com/video/aliyunmedia.mp4",
    ),
    "480P": ResolutionItem(
      value: 480,
      url: "https://www.runoob.com/try/demo_source/mov_bbb.mp4",
    ),
    "360P": ResolutionItem(
      value: 360,
      url: "http://player.alicdn.com/video/aliyunmedia.mp4",
    ),
  };

  StreamSubscription? _currentPosSubs;
  StreamSubscription? _bufferPosSubs;
  late StreamSubscription<int> _bufferPercunt;

  late StreamController<double> _valController;

  // snapshot
  bool screenshot = false;
  Timer? _screenshotTimer;

  // Is it needed to clear seek data in FData (widget.data)
  bool _needClearSeekData = true;

  // StreamSubscription? connectTypeListener;
  // ConnectivityResult? connectivityResult;

  final Battery battery = Battery();

  StreamSubscription? batteryStateListener;
  BatteryState? batteryState;
  int batteryLevel = 0;
  late Timer batteryTimer;

  @override
  void initState() {
    super.initState();

    // 初始化resolution
    Map<String, ResolutionItem> obj = widget.resolutionList ?? resolutionList;

    if (obj.isNotEmpty) {
      resolution = obj.values.first.value;
    }

    // connectTypeListener = Connectivity()
    //     .onConnectivityChanged
    //     .listen((ConnectivityResult result) {
    //   setState(() {
    //     connectivityResult = result;
    //   });
    // });

    batteryStateListener = battery.onBatteryStateChanged.listen((
      BatteryState state,
    ) {
      if (batteryState == state) return;
      if (!mounted) return;
      setState(() {
        batteryState = state;
      });
    });

    getBatteryLevel();

    batteryTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      getBatteryLevel();
    });

    _valController = StreamController.broadcast();

    var playerState = player.state;
    _lastState = playerState;
    _prepared = player.value.prepared;
    _duration = player.value.duration;
    _currentPos = player.currentPos;
    _bufferPos = player.bufferPos;
    _buffering = player.isBuffering;
    _playing = playerState == FState.started;
    _isPlayError = playerState == FState.error;
    _isPlayCompleted = playerState == FState.completed;

    /// 初始化试看状态，确保全屏退出后状态同步
    if (player.isTipShown) {
      _tipShowing = true;
      _tipTriggered = true;
    }

    /// 当前进度
    _currentPosSubs = player.onCurrentPosUpdate.listen((v) {
      if (!mounted) return;
      setState(() {
        _currentPos = v;
        if (_buffering == true) {
          _buffering = false; // 避免有可能出现已经播放时还在显示缓冲中
        }
      });
      if (_needClearSeekData) {
        widget.data.clearValue(FData._fViewPanelSeekto);
      }
      _needClearSeekData = false;
      if (sendCount % widget.onVideoTimeChangeInterval == 0) {
        widget.onVideoTimeChange?.call(v);
      }
      sendCount++;

      /// 试看功能：检查是否到达试看时间
      _checkTipTime(v);
    });

    if (widget.data.contains(FData._fViewPanelSeekto)) {
      var pos = widget.data.getValue(FData._fViewPanelSeekto) as double;
      _currentPos = Duration(milliseconds: pos.toInt());
    }

    /// 视频加载进度
    _bufferPosSubs = player.onBufferPosUpdate.listen((v) {
      if (!mounted) return;
      if (_hideStuff == false) {
        setState(() {
          _bufferPos = v;
        });
      } else {
        _bufferPos = v;
      }
    });

    /// 视频卡顿回调
    _bufferingSubs = player.onBufferStateUpdate.listen((value) {
      if (!mounted) return;
      setState(() {
        _buffering = value;
      });

      /// 缓冲状态变化时触发回调
      widget.onVideoStateChange?.call(player.state, value);
    });

    /// 视频卡顿当缓冲量回调
    _bufferPercunt = player.onBufferPercentUpdate.listen((value) {
      if (!mounted) return;
      setState(() {
        _bufferingPro = value;
      });
    });

    player.addListener(_playerValueChanged);
  }

  @override
  void dispose() {
    batteryTimer.cancel();
    _screenshotTimer?.cancel();
    _doubleTapHintTimer?.cancel();
    _valController.close();
    _hideTimer?.cancel();
    _currentPosSubs?.cancel();
    _bufferPosSubs?.cancel();
    _bufferPercunt.cancel();
    _bufferingSubs.cancel();
    // connectTypeListener?.cancel();
    batteryStateListener?.cancel();
    player.removeListener(_playerValueChanged);
    super.dispose();
  }

  FSliderColors sliderColors(context) {
    FSliderColors sliderColorsItem = FSliderColors(
      cursorColor: _color,
      playedColor: _color,
      baselineColor: const Color(0xFFD8D8D8),
      bufferedColor: const Color(0xFF787878),
    );
    return sliderColorsItem;
  }

  getBatteryLevel() async {
    try {
      final level = await battery.batteryLevel;
      if (mounted) {
        setState(() {
          batteryLevel = level;
        });
      }
    } catch (e) {
      print("电池报错:$e");
    }
  }

  double dura2double(Duration d) {
    return d.inMilliseconds.toDouble();
  }

  void _playerValueChanged() {
    if (!mounted) return;
    FValue value = player.value;

    if (value.duration != _duration) {
      setState(() {
        _duration = value.duration;
      });
    }

    var valueState = value.state;
    bool playing = valueState == FState.started;
    bool prepared = value.prepared;
    bool isPlayError = valueState == FState.error;
    bool completed = valueState == FState.completed;
    if (isPlayError != _isPlayError ||
        playing != _playing ||
        prepared != _prepared ||
        completed != _isPlayCompleted) {
      setState(() {
        _isPlayError = isPlayError;
        _playing = playing;
        _prepared = prepared;
        _isPlayCompleted = completed;
      });
    }

    /// 视频初始化完毕后回调
    bool playStatePrepared = valueState == FState.prepared;
    if (_playStatePrepared != playStatePrepared) {
      if (playStatePrepared) {
        widget.onVideoPrepared?.call();
        // 视频准备就绪时，检查是否需要立即显示试看提示
        if (widget.tipTime == 0 && !_tipTriggered) {
          _checkTipTime(Duration.zero);
        }
      }
      _playStatePrepared = playStatePrepared;
    }

    /// 当播放器状态变化时（如从全屏退出），保持试看提示状态
    if (player.isTipShown && !_tipShowing) {
      setState(() {
        _tipShowing = true;
        _tipTriggered = true;
      });
    }

    /// 当数据源变化时（切换视频），重置试看状态
    if (valueState == FState.idle || valueState == FState.initialized) {
      _resetTipState();
    }

    /// 播放器状态变更回调
    final stateChanged = _lastState != valueState;
    if (stateChanged) {
      _lastState = valueState;
      widget.onVideoStateChange?.call(valueState, _buffering);
    }

    /// 播放完成回调
    final isPlayCompleted = valueState == FState.completed;
    if (stateChanged && isPlayCompleted) {
      widget.onVideoEnd?.call();
      final items = widget.videoList;
      if (!(widget.isVideos &&
          items != null &&
          items.length - 1 > widget.videoIndex)) {
        _isPlayCompleted = isPlayCompleted;
      }
    }
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(Duration(milliseconds: widget.hideDuration), () {
      if (!mounted) return;
      setState(() {
        _hideStuff = true;
        hideSpeed = true;
        hideCaption = true;
        hideVideos = true;
      });
    });
  }

  void onTapFun() {
    if (_hideStuff == true) {
      _restartHideTimer();
    }
    setState(() {
      _hideStuff = !_hideStuff;
      if (_hideStuff == true) {
        hideSpeed = true;
        hideCaption = true;
        hideVideos = true;
      }
    });
  }

  void playOrPause() {
    if (player.isPlayable() || player.state == FState.asyncPreparing) {
      if (player.state == FState.started) {
        player.pause();
      } else {
        player.start();
      }
    } else if (player.state == FState.initialized) {
      player.start();
    } else {
      FLog.w("Invalid state ${player.state} ,can't perform play or pause");
    }
  }

  /// 检查是否到达试看时间
  void _checkTipTime(Duration currentPos) {
    // tipTime > 0: 试看模式，到达指定秒数后暂停并显示提示
    // tipTime == 0: 需要购买，立即显示提示
    // tipTime == -1: 免费视频，无限制
    if (widget.tipTime == -1) return; // 免费视频，无限制
    if (_tipTriggered) {
      // 暂停视频
      _pauseVideo();
      return;
    }

    if (widget.tipTime == 0) {
      // 需要购买，立即显示提示
      _tipTriggered = true;
      _showTip();
    } else {
      // 试看模式，到达指定秒数后显示提示
      final tipDuration = Duration(seconds: widget.tipTime);
      if (currentPos >= tipDuration) {
        _tipTriggered = true;
        _showTip();
      }
    }
  }

  /// 显示试看提示
  void _showTip() {
    if (!mounted) return;

    // 暂停视频
    _pauseVideo();

    // 注册关闭回调
    player._setOnCloseTipCallback(() {
      if (mounted) {
        setState(() {
          _tipShowing = false;
        });
      }
    });

    setState(() {
      _tipShowing = true;
      _tipTriggered = true;
    });

    // 触发回调
    widget.onTipShow?.call();
  }

  /// 暂停视频，确保暂停成功
  void _pauseVideo() {
    player._setTipShown(true);

    // 立即尝试暂停
    _tryPause();

    // 如果视频仍在播放，持续尝试暂停直到成功
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 50));
      if (player.state == FState.started && mounted) {
        _tryPause();
        return true;
      }
      return false;
    });
  }

  void _tryPause() {
    try {
      if (player.isPlayable()) {
        player.pause();
      }
    } catch (e) {
      print("暂停视频失败: $e");
    }
  }

  /// 关闭试看提示并继续播放（供外部调用）
  void closeTip() {
    if (_tipShowing) {
      _tipShowing = false;
      player._setTipShown(false);
      player._setOnCloseTipCallback(null);
      player.start();
    }
  }

  /// 重置试看状态（切换视频时调用）
  void _resetTipState() {
    _tipShowing = false;
    _tipTriggered = false;
    player._setTipShown(false);
    player._setOnCloseTipCallback(null);
  }

  Future<void> playNextVideo() async {
    if (widget.playNextVideoFun != null) {
      widget.playNextVideoFun!.call();
      return;
    }
    final items = widget.videoList;
    if (items == null || widget.videoIndex + 1 >= items.length) {
      return;
    }
    await player.reset();
    try {
      await player.setDataSource(
        items[widget.videoIndex + 1].url,
        autoPlay: true,
        showCover: true,
      );
    } catch (error) {
      print("播放-异常: $error");
      return;
    }
  }

  void _seekBySeconds(int deltaSeconds) {
    final durMs = _duration.inMilliseconds;
    if (durMs <= 0) return;
    final target = (_currentPos.inMilliseconds + deltaSeconds * 1000).clamp(
      0,
      durMs,
    );
    setState(() {
      _currentPos = Duration(milliseconds: target);
      _doubleTapSeekLeft = deltaSeconds < 0;
      _doubleTapSeekHint = deltaSeconds < 0
          ? widget.labels.rewindHint
          : widget.labels.forwardHint;
    });
    player.seekTo(target);
    _doubleTapHintTimer?.cancel();
    _doubleTapHintTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        _doubleTapSeekHint = null;
      });
    });
  }

  void onDoubleTapFun() {
    final durMs = _duration.inMilliseconds;
    final width = panelWidth();
    final dx = _lastDoubleTapDx;
    _lastDoubleTapDx = null;
    if (widget.doubleTapSeekSeconds > 0 &&
        durMs > 0 &&
        dx != null &&
        width > 0) {
      if (dx < width / 3) {
        _seekBySeconds(-widget.doubleTapSeekSeconds);
        return;
      }
      if (dx > width * 2 / 3) {
        _seekBySeconds(widget.doubleTapSeekSeconds);
        return;
      }
    }
    playOrPause();
  }

  void onLongPressFun() {
    player.setSpeed(2.0);
    setState(() {
      longPress = true;
    });
  }

  void onLongPressUpFun() {
    player.setSpeed(speed);
    setState(() {
      longPress = false;
    });
  }

  void onVerticalDragStartFun(DragStartDetails d) {
    // 唤起菜单栏防止误触
    if (d.localPosition.dy > 40 &&
        d.localPosition.dy < widget.viewSize.height - 40) {
      if (d.localPosition.dx > panelWidth() / 2) {
        // right, volume
        _dragLeft = false;
        FVolume.setUIMode(FVolume.neverShowUI);
        FVolume.getVol().then((v) {
          if (!mounted) return;
          if (!widget.data.contains(FData._fViewPanelVolume)) {
            widget.data.setValue(FData._fViewPanelVolume, v);
          }
          setState(() {
            _volume = v;
            // _valController.add(v);
          });
        });
      } else {
        // left, brightness
        _dragLeft = true;
        FPlugin.screenBrightness().then((v) {
          if (!mounted) return;
          if (!widget.data.contains(FData._fViewPanelBrightness)) {
            widget.data.setValue(FData._fViewPanelBrightness, v);
          }
          setState(() {
            _brightness = v;
            _valController.add(v);
          });
        });
      }
    }
  }

  void onVerticalDragUpdateFun(DragUpdateDetails d) {
    double delta = d.primaryDelta! / panelHeight();
    delta = -delta.clamp(-1.0, 1.0);
    if (_dragLeft == false) {
      var volume = _volume;
      if (volume != null) {
        volume += delta;
        volume = volume.clamp(0.0, 1.0);
        _volume = volume;
        FVolume.setVol(volume);
        setState(() {
          _valController.add(volume!);
        });
      }
    } else if (_dragLeft == true) {
      var brightness = _brightness;
      if (brightness != null) {
        brightness += delta;
        brightness = brightness.clamp(0.0, 1.0);
        _brightness = brightness;
        FPlugin.setScreenBrightness(brightness);
        setState(() {
          _valController.add(brightness!);
        });
      }
    }
  }

  void onVerticalDragEndFun(DragEndDetails e) {
    FVolume.setUIMode(FVolume.alwaysShowUI);
    _volume = null;
    _brightness = null;
  }

  /// 快进视频时间
  void onVideoTimeChangeUpdate(double value) {
    print('value:$value');
    print('_duration.inMilliseconds:${_duration.inMilliseconds}');
    if (_duration.inMilliseconds < 0 ||
        value < 0 ||
        value > _duration.inMilliseconds) {
      return;
    }
    _restartHideTimer();
    setState(() {
      _seekPos = value;
    });
  }

  /// 快进视频松手开始跳时间
  void onVideoTimeChangeEnd(double value) {
    if (_seekPos < 0 || !player.isPlayable()) {
      if (mounted && _seekPos != -1) {
        setState(() {
          _seekPos = -1;
        });
      }
      return;
    }
    final maxMs = _duration.inMilliseconds;
    final rawTime = _seekPos.toInt();
    final time = maxMs > 0 ? rawTime.clamp(0, maxMs) : max(0, rawTime);
    _currentPos = Duration(milliseconds: time);
    player
        .seekTo(time)
        .then((_) {
          if (!mounted) return;
          if (!_playing) {
            player.start();
          }
        })
        .catchError((_) {});
    if (mounted) {
      setState(() {
        _seekPos = -1;
      });
    }
  }

  /// 获取视频当前时间, 如拖动快进时间则显示快进的时间
  double getCurrentVideoValue() {
    double duration = _duration.inMilliseconds.toDouble();
    double currentValue;
    if (_seekPos > 0) {
      currentValue = _seekPos;
    } else {
      currentValue = _currentPos.inMilliseconds.toDouble();
    }
    currentValue = min(currentValue, duration);
    currentValue = max(currentValue, 0);
    return currentValue;
  }

  // 播放与暂停图标
  Widget buildPlayButton(BuildContext context, double height) {
    Widget icon = (player.state == FState.started)
        ? Icon(Icons.pause_rounded, color: _color)
        : Icon(Icons.play_arrow_rounded, color: _color);
    bool fullScreen = player.value.fullScreen;
    return IconButton(
      padding: EdgeInsets.zero,
      iconSize: fullScreen ? height : height * 0.8,
      icon: icon,
      onPressed: playOrPause,
    );
  }

  // 下一集图标
  Widget buildPlayNextButton(BuildContext context, double height) {
    bool fullScreen = player.value.fullScreen;
    return IconButton(
      padding: EdgeInsets.zero,
      iconSize: fullScreen ? height : height * 0.8,
      icon: Icon(Icons.skip_next_rounded, color: _color),
      onPressed: playNextVideo,
    );
  }

  Widget buildOptTextButton(BuildContext context, double height) {
    final fullScreen = player.value.fullScreen;
    final hasEpisodes =
        fullScreen && widget.isVideos && (widget.videoList?.isNotEmpty ?? false);
    return Row(
      children: [
        if (hasEpisodes)
          TextButton(
            onPressed: () {
              _restartHideTimer();
              setState(() {
                hideCaption = true;
                hideSpeed = true;
                hideResolution = true;
                hideVideos = !hideVideos;
              });
            },
            child: Text(
              widget.labels.episodes,
              style: TextStyle(color: _color),
            ),
          ),
        if (widget.isCaption)
          TextButton(
            onPressed: () {
              setState(() {
                if (hideSpeed == false) {
                  hideSpeed = true;
                }
                if (hideResolution == false) {
                  hideResolution = true;
                }
                hideVideos = true;
                hideCaption = !hideCaption;
              });
            },
            child: Text(
              widget.labels.subtitle,
              style: TextStyle(color: _color),
            ),
          ),
        TextButton(
          onPressed: () {
            setState(() {
              if (hideCaption == false) {
                hideCaption = true;
              }
              if (hideResolution == false) {
                hideResolution = true;
              }
              hideVideos = true;
              hideSpeed = !hideSpeed;
            });
          },
          child: Text(widget.labels.speed, style: TextStyle(color: _color)),
        ),
        if (widget.isResolution)
          TextButton(
            onPressed: () {
              if (hideCaption == false) {
                hideCaption = true;
              }
              if (hideSpeed == false) {
                hideSpeed = true;
              }
              hideVideos = true;
              hideResolution = !hideResolution;
            },
            child: Text('${resolution}P', style: TextStyle(color: _color)),
          ),
      ],
    );
  }

  // 字幕开关
  List<Widget> buildCaptionListWidget() {
    List<Widget> columnChild = [];
    captionList.forEach((String mapKey, bool captionVals) {
      columnChild.add(
        Ink(
          child: InkWell(
            onTap: () {
              if (caption == captionVals) return;
              setState(() {
                caption = captionVals;
                hideCaption = true;
                // player.setCaption(captionVals);
              });
            },
            child: Container(
              alignment: Alignment.center,
              width: 50,
              height: 30,
              child: Text(
                mapKey,
                style: TextStyle(
                  color: caption == captionVals ? _color : Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      );
      columnChild.add(
        Padding(
          padding: const EdgeInsets.only(top: 5, bottom: 5),
          child: Container(width: 50, height: 1, color: Colors.white54),
        ),
      );
    });
    columnChild.removeAt(columnChild.length - 1);
    return columnChild;
  }

  // 倍速选择
  List<Widget> buildSpeedListWidget() {
    List<Widget> columnChild = [];
    Map<String, double> obj = widget.speedList ?? speedList;
    obj.forEach((String mapKey, double speedVals) {
      columnChild.add(
        Ink(
          child: InkWell(
            onTap: () {
              if (speed == speedVals) return;
              setState(() {
                speed = speedVals;
                hideSpeed = true;
                player.setSpeed(speedVals);
              });
            },
            child: Container(
              alignment: Alignment.center,
              width: 50,
              height: 30,
              child: Text(
                "${mapKey}X",
                style: TextStyle(
                  color: speed == speedVals ? _color : Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      );
      columnChild.add(
        Padding(
          padding: const EdgeInsets.only(top: 5, bottom: 5),
          child: Container(width: 50, height: 1, color: Colors.white54),
        ),
      );
    });
    columnChild.removeAt(columnChild.length - 1);
    return columnChild;
  }

  // 清晰度选择
  List<Widget> buildResolutionListWidget() {
    List<Widget> columnChild = [];
    Map<String, ResolutionItem> obj = widget.resolutionList ?? resolutionList;
    obj.forEach((String mapKey, ResolutionItem resolutionItem) {
      columnChild.add(
        Ink(
          child: InkWell(
            onTap: () async {
              if (resolution == resolutionItem.value) return;
              await player.reset();
              try {
                await player.setDataSource(
                  resolutionItem.url,
                  autoPlay: true,
                  showCover: true,
                );
                setState(() {
                  resolution = resolutionItem.value;
                  hideResolution = true;
                });
              } catch (error) {
                print("播放-异常: $error");
                return;
              }
            },
            child: Container(
              alignment: Alignment.center,
              width: 50,
              height: 30,
              child: Text(
                mapKey,
                style: TextStyle(
                  color: resolution == resolutionItem.value
                      ? _color
                      : Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      );
      columnChild.add(
        Padding(
          padding: const EdgeInsets.only(top: 5, bottom: 5),
          child: Container(width: 50, height: 1, color: Colors.white54),
        ),
      );
    });
    columnChild.removeAt(columnChild.length - 1);
    return columnChild;
  }

  // 全屏与退出全屏图标
  Widget buildFullScreenButton(BuildContext context, double height) {
    Icon icon = player.value.fullScreen
        ? Icon(Icons.fullscreen_exit_rounded, color: _color)
        : Icon(Icons.fullscreen_rounded, color: _color);
    bool fullScreen = player.value.fullScreen;
    return IconButton(
      padding: EdgeInsets.zero,
      iconSize: fullScreen ? height : height * 0.8,
      color: _color,
      icon: icon,
      onPressed: () {
        player.value.fullScreen
            ? player.exitFullScreen()
            : player.enterFullScreen();
      },
    );
  }

  // 时间进度
  Widget buildTimeText(BuildContext context, double height) {
    String text =
        "${_duration2String(_currentPos)}/${_duration2String(_duration)}";
    return Text(text, style: TextStyle(fontSize: 12, color: _color));
  }

  // 进度条
  Widget buildSlider(BuildContext context) {
    double duration = dura2double(_duration);

    double currentValue = _seekPos > 0 ? _seekPos : dura2double(_currentPos);
    currentValue = currentValue.clamp(0.0, duration);

    double bufferPos = dura2double(_bufferPos);
    bufferPos = bufferPos.clamp(0.0, duration);

    return Padding(
      padding: const EdgeInsets.only(left: 3),
      child: FSlider(
        colors: sliderColors(context),
        value: currentValue,
        cacheValue: bufferPos,
        min: 0.0,
        max: duration,
        onChanged: (v) {
          _restartHideTimer();
          setState(() {
            _seekPos = v;
          });
        },
        onChangeEnd: (v) {
          setState(() {
            player.seekTo(v.toInt());
            _currentPos = Duration(milliseconds: _seekPos.toInt());
            widget.data.setValue(FData._fViewPanelSeekto, _seekPos);
            _needClearSeekData = true;
            _seekPos = -1.0;
          });
        },
      ),
    );
  }

  // 播放器顶部菜单栏
  Widget buildTop(BuildContext context, double height) {
    if (player.value.fullScreen) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Row(
              children: <Widget>[
                buildBack(context),
                Expanded(child: buildTitle()),
                const SizedBox(width: 8),
                buildTimeNow(),
                buildPower(),
                // buildNetConnect(),
                ...?widget.topActions,
                buildSetting(context),
              ],
            ),
          ),
          buildSubTitle(),
        ],
      );
    } else {
      return Row(
        children: <Widget>[
          // buildBack(context),
          Expanded(child: Container()),
          ...?widget.topActions,
          buildSetting(context),
        ],
      );
    }
  }

  // 播放器底部菜单栏
  Widget buildBottom(BuildContext context, double height) {
    if (_duration.inMilliseconds > 0) {
      if (player.value.fullScreen) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Row(
                children: <Widget>[
                  Text(
                    _duration2String(_currentPos),
                    style: TextStyle(fontSize: 12, color: _color),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: buildSlider(context),
                    ),
                  ),
                  Text(
                    _duration2String(_duration),
                    style: TextStyle(fontSize: 12, color: _color),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: <Widget>[
                  buildPlayButton(context, height),
                  if (widget.isVideos &&
                      (widget.videoList?.length ?? 0) - 1 > widget.videoIndex)
                    buildPlayNextButton(context, height),
                  if (widget.doubleTapSeekSeconds > 0) ...[
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 36,
                      ),
                      iconSize: height * 0.72,
                      icon: Icon(Icons.fast_rewind_rounded, color: _color),
                      onPressed: () =>
                          _seekBySeconds(-widget.doubleTapSeekSeconds),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 36,
                      ),
                      iconSize: height * 0.72,
                      icon: Icon(Icons.fast_forward_rounded, color: _color),
                      onPressed: () =>
                          _seekBySeconds(widget.doubleTapSeekSeconds),
                    ),
                  ],
                  const Spacer(),
                  buildOptTextButton(context, height),
                  buildFullScreenButton(context, height),
                ],
              ),
            ),
          ],
        );
      } else {
        return Row(
          children: <Widget>[
            buildPlayButton(context, height),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(right: 10),
                child: buildSlider(context),
              ),
            ),
            buildTimeText(context, height),
            buildFullScreenButton(context, height),
          ],
        );
      }
    } else {
      return Row(
        children: <Widget>[
          buildPlayButton(context, height),
          Expanded(child: Container()),
          buildFullScreenButton(context, height),
        ],
      );
    }
  }

  void takeSnapshot() {
    player
        .takeSnapShot()
        .then((v) {
          var provider = MemoryImage(v);
          precacheImage(provider, context).then((_) {
            if (!mounted) return;
            setState(() {
              screenshot = true;
            });
            _screenshotTimer?.cancel();
            _screenshotTimer = Timer(const Duration(seconds: 2), () {
              if (!mounted) return;
              setState(() => screenshot = false);
            });
          });
          FLog.d("get snapshot succeed");
        })
        .catchError((e) {
          FLog.d("get snapshot failed");
        });
  }

  Widget screenshotMsg() {
    return Offstage(
      offstage: !screenshot,
      child: Container(
        margin: const EdgeInsets.only(top: 20),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(0, 0, 0, .2),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          widget.labels.screenshotSaved,
          style: const TextStyle(
            color: Color.fromRGBO(255, 255, 255, .8),
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildVideosDrawerWidget() {
    final items = widget.videoList;
    if (items == null || items.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, color: Colors.white12),
        itemBuilder: (BuildContext context, int index) {
          final item = items[index];
          final selected = index == widget.videoIndex;
          final label = item.title.isNotEmpty ? item.title : '${index + 1}';
          return InkWell(
            onTap: () async {
              setState(() {
                hideVideos = true;
              });
              _restartHideTimer();
              if (widget.onSelectVideo != null) {
                widget.onSelectVideo!(index);
                return;
              }
              if (item.url.isEmpty) return;
              await player.reset();
              try {
                await player.setDataSource(
                  item.url,
                  autoPlay: true,
                  showCover: true,
                );
              } catch (error) {
                print("播放-异常: $error");
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: selected
                    ? _color.withValues(alpha: 0.18)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? _color : Colors.white,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDoubleTapSeekHint() {
    final hint = _doubleTapSeekHint;
    if (hint == null || hint.isEmpty) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: Align(
        alignment: _doubleTapSeekLeft
            ? const Alignment(-0.55, 0)
            : const Alignment(0.55, 0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(0, 0, 0, 0.55),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_doubleTapSeekLeft)
                const Icon(Icons.fast_rewind_rounded, color: Colors.white, size: 18),
              if (_doubleTapSeekLeft) const SizedBox(width: 4),
              Text(
                hint,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!_doubleTapSeekLeft) const SizedBox(width: 4),
              if (!_doubleTapSeekLeft)
                const Icon(Icons.fast_forward_rounded, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildPanel(BuildContext context) {
    double height = panelHeight();

    bool fullScreen = player.value.fullScreen;
    Widget leftWidget = Container(color: const Color(0x00000000));
    Widget rightWidget = Container(color: const Color(0x00000000));

    if (fullScreen) {
      rightWidget = Padding(
        padding: const EdgeInsets.only(left: 10, right: 25, top: 8, bottom: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Visibility(
              visible: widget.isRightButton,
              child: Column(children: widget.rightButtonList ?? []),
            ),
            Visibility(
              visible: widget.isRightButton,
              child: const SizedBox(height: 20),
            ),
            if (widget.isSnapShot &&
                (player.value.videoRenderStart &&
                    player.value.audioRenderStart))
              InkWell(
                onTap: () {
                  takeSnapshot();
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(0, 0, 0, 0.2),
                    borderRadius: BorderRadius.all(Radius.circular(5)),
                  ),
                  child: Icon(Icons.camera_alt, color: _color),
                ),
              ),
          ],
        ),
      );
      leftWidget = Padding(
        padding: const EdgeInsets.only(left: 25, right: 10, top: 8, bottom: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            InkWell(
              onTap: () {
                setState(() {
                  lock = !lock;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color.fromRGBO(0, 0, 0, 0.2),
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                ),
                child: Visibility(
                  visible: lock,
                  replacement: Icon(Icons.lock_open, color: _color),
                  child: Icon(Icons.lock, color: _color),
                ),
              ),
            ),
          ],
        ),
      );
    }
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (!lock)
          Container(
            height: height > 200 ? 80 : height / 5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x88000000), Color(0x00000000)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            alignment: Alignment.topCenter,
            child: Container(
              height: height > 80
                  ? fullScreen
                        ? 80
                        : 45
                  : height / 2,
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 5),
              child: buildTop(context, height > 80 ? 40 : height / 2),
            ),
          ),
        // 中间按钮
        Expanded(
          child: Stack(
            children: <Widget>[
              Align(alignment: Alignment.centerLeft, child: leftWidget),
              // 字幕开关
              Positioned(
                right: 170,
                bottom: 0,
                child: Visibility(
                  visible: !hideCaption,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(children: buildCaptionListWidget()),
                    ),
                  ),
                ),
              ),
              // 倍数选择
              Positioned(
                right: 105,
                bottom: 0,
                child: Visibility(
                  visible: !hideSpeed,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(children: buildSpeedListWidget()),
                    ),
                  ),
                ),
              ),
              // 清晰度选择
              Positioned(
                right: 50,
                bottom: 0,
                child: Visibility(
                  visible: !hideResolution,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(children: buildResolutionListWidget()),
                    ),
                  ),
                ),
              ),
              if (fullScreen &&
                  !hideVideos &&
                  (widget.videoList?.isNotEmpty ?? false))
                Positioned(
                  right: 12,
                  top: 8,
                  bottom: 8,
                  child: _buildVideosDrawerWidget(),
                ),
              if (!lock)
                Align(alignment: Alignment.centerRight, child: rightWidget),
            ],
          ),
        ),
        if (!lock)
          Container(
            height: height > 80 ? 80 : height / 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x88000000), Color(0x00000000)],
                end: Alignment.topCenter,
                begin: Alignment.bottomCenter,
              ),
            ),
            alignment: Alignment.bottomCenter,
            child: Container(
              height: height > 80
                  ? fullScreen
                        ? 80
                        : 45
                  : height / 2,
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 5),
              child: buildBottom(context, height > 80 ? 40 : height / 2),
            ),
          ),
      ],
    );
    if (!fullScreen) return panel;

    return Padding(padding: MediaQuery.of(context).viewPadding, child: panel);
  }

  Widget buildLongPress() {
    return Offstage(
      offstage: !longPress,
      child: Container(
        margin: const EdgeInsets.only(top: 20),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(0, 0, 0, .2),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          widget.labels.doubleSpeedPlaying,
          style: const TextStyle(
            color: Color.fromRGBO(255, 255, 255, .8),
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget buildDragProgressTime() {
    return Offstage(
      offstage: _seekPos == -1,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(0, 0, 0, .5),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            "${_duration2String(Duration(milliseconds: _seekPos.toInt()))} / ${_duration2String(_duration)}",
            style: TextStyle(color: _color, fontSize: 20),
          ),
        ),
      ),
    );
  }

  GestureDetector buildGestureDetector(BuildContext context) {
    double currentValue = getCurrentVideoValue();
    Widget videoLoading = Container();
    if (_buffering) {
      videoLoading = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(_color),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "${widget.labels.bufferingPrefix} $_bufferingPro %",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }
    return GestureDetector(
      onTap: onTapFun,
      behavior: HitTestBehavior.opaque,
      onDoubleTapDown: widget.doubleTap && !lock
          ? (TapDownDetails d) {
              _lastDoubleTapDx = d.localPosition.dx;
            }
          : null,
      onDoubleTap: widget.doubleTap && !lock ? onDoubleTapFun : null,
      onLongPressUp: _playing && !lock ? onLongPressUpFun : null,
      onLongPress: _playing && !lock ? onLongPressFun : null,
      onVerticalDragUpdate: !lock ? onVerticalDragUpdateFun : null,
      onVerticalDragStart: !lock ? onVerticalDragStartFun : null,
      onVerticalDragEnd: !lock ? onVerticalDragEndFun : null,
      onHorizontalDragStart: (d) =>
          !lock ? onVideoTimeChangeUpdate.call(currentValue) : null,
      onHorizontalDragUpdate: (d) {
        double deltaDx = d.delta.dx;
        if (deltaDx == 0) {
          return; // 避免某些手机会返回0.0
        }
        var dragValue = (deltaDx * 4000) + currentValue;
        !lock ? onVideoTimeChangeUpdate.call(dragValue) : null;
      },
      onHorizontalDragEnd: (d) =>
          !lock ? onVideoTimeChangeEnd.call(currentValue) : null,
      child: Stack(
        children: <Widget>[
          AbsorbPointer(
            absorbing: _hideStuff,
            child: AnimatedOpacity(
              opacity: _hideStuff ? 0 : 1,
              duration: const Duration(milliseconds: 300),
              child: buildPanel(context),
            ),
          ),
          Align(alignment: Alignment.topCenter, child: buildLongPress()),
          Align(alignment: Alignment.center, child: videoLoading),
          Align(alignment: Alignment.center, child: screenshotMsg()),
          Align(alignment: Alignment.center, child: buildDragProgressTime()),
          _buildDoubleTapSeekHint(),
        ],
      ),
    );
  }

  Rect panelRect() {
    Rect rect = Rect.fromLTWH(
      0,
      0,
      widget.viewSize.width,
      widget.viewSize.height,
    );
    return rect;
  }

  double panelHeight() {
    return widget.viewSize.height;
  }

  double panelWidth() {
    return widget.viewSize.width;
  }

  // 返回
  Widget buildBack(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      icon: Icon(Icons.arrow_back_ios_rounded, color: _color),
      onPressed: () {
        player.value.fullScreen
            ? player.exitFullScreen()
            : Navigator.of(context).pop();
      },
    );
  }

  Widget buildTitle() {
    final videoTitle = _currentVideoItem?.title ?? '';
    final title = widget.title.trim().isNotEmpty ? widget.title : videoTitle;
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Color(0xFFF7F8FA),
        shadows: [
          Shadow(color: Color(0xB3000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
    );
  }

  Widget buildSubTitle() {
    final videoItem = _currentVideoItem;
    var subTitle = widget.subTitle.trim();
    if (subTitle.isEmpty) {
      subTitle = videoItem?.subTitle.trim() ?? '';
    }
    if (subTitle.isEmpty) {
      subTitle = videoItem?.title ?? '';
    }
    if (subTitle.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 56, right: 8),
      child: Text(
        subTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xCCFFFFFF),
          shadows: [
            Shadow(
              color: Color(0x99000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
      ),
    );
  }

  // 当前时间显示
  Widget buildTimeNow() {
    return Container(
      padding: const EdgeInsets.only(right: 10),
      child: Text(
        '${DateTime.now().hour}:${DateTime.now().minute}',
        style: TextStyle(color: _color, fontSize: 12),
      ),
    );
  }

  // 电量显示
  Widget buildPower() {
    if (batteryState == BatteryState.charging) {
      return Row(
        children: [
          Text('$batteryLevel%', style: TextStyle(color: _color, fontSize: 10)),
          Icon(Icons.battery_charging_full_rounded, color: _color),
        ],
      );
    } else {
      return Row(
        children: [
          Text('$batteryLevel%', style: TextStyle(color: _color, fontSize: 10)),
          if (batteryLevel < 14)
            Icon(Icons.battery_1_bar_rounded, color: _color)
          else if (batteryLevel < 28)
            Icon(Icons.battery_2_bar_rounded, color: _color)
          else if (batteryLevel < 42)
            Icon(Icons.battery_3_bar_rounded, color: _color)
          else if (batteryLevel < 56)
            Icon(Icons.battery_4_bar_rounded, color: _color)
          else if (batteryLevel < 70)
            Icon(Icons.battery_5_bar_rounded, color: _color)
          else if (batteryLevel < 84)
            Icon(Icons.battery_6_bar_rounded, color: _color)
          else
            Icon(Icons.battery_full_rounded, color: _color),
        ],
      );
    }
  }

  // 5G、WIFI、无网络
  // Widget buildNetConnect() {
  //   return IconButton(
  //     padding: EdgeInsets.zero,
  //     icon: Visibility(
  //       visible: connectivityResult == ConnectivityResult.none,
  //       replacement: Visibility(
  //         visible: connectivityResult == ConnectivityResult.mobile,
  //         replacement: const Text(
  //           'WIFI',
  //           style: TextStyle(color: Color(0xFF07B9B9)),
  //         ),
  //         child: const Text(
  //           '5G',
  //           style: TextStyle(color: Color(0xFF07B9B9)),
  //         ),
  //       ),
  //       child: const Icon(
  //         Icons.signal_cellular_connected_no_internet_4_bar_rounded,
  //         color: Color(0xFF07B9B9),
  //       ),
  //     ),
  //     onPressed: null,
  //   );
  // }

  // 设置
  Widget buildSetting(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      icon: Icon(widget.settingIcon, color: _color),
      onPressed: widget.settingFun,
    );
  }

  Widget buildStateless() {
    bool fullScreen = player.value.fullScreen;
    final viewPadding = fullScreen
        ? MediaQuery.of(context).viewPadding
        : EdgeInsets.zero;

    Widget buildTopBar() {
      if (!fullScreen) return Container();
      return Container(
        height: 80 + viewPadding.top,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0x88000000), Color(0x00000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            viewPadding.left + 8,
            viewPadding.top + 20,
            viewPadding.right + 8,
            0,
          ),
          child: Row(
            children: [
              buildBack(context),
              Expanded(child: buildTitle()),
            ],
          ),
        ),
      );
    }

    if (player.state == FState.asyncPreparing) {
      return Stack(
        children: [
          buildTopBar(),
          Container(
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation(_color),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.labels.loading,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (_isPlayError) {
      return Stack(
        children: [
          buildTopBar(),
          Container(
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.only(bottom: 15),
                  child: Icon(
                    Icons.error_rounded,
                    color: Colors.white70,
                    size: 70,
                  ),
                ),
                RichText(
                  text: TextSpan(
                    text: widget.labels.playError,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    children: <InlineSpan>[
                      TextSpan(
                        text: widget.labels.refresh,
                        style: TextStyle(color: _color),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            widget.onError?.call();
                          },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (!player.value.audioRenderStart &&
        !player.value.videoRenderStart) {
      return Stack(
        children: [
          buildTopBar(),
          Container(
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation(_color),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.labels.loading,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hidePanel) {
      return const SizedBox.shrink();
    }
    Rect rect = panelRect();

    List<Widget> ws = [];

    if (player.state == FState.asyncPreparing) {
      ws.add(buildStateless());
    } else if (player.state == FState.error) {
      ws.add(buildStateless());
    } else if (!player.value.audioRenderStart &&
        !player.value.videoRenderStart) {
      ws.add(buildStateless());
    } else {
      var volume = _volume;
      var brightness = _brightness;
      if (volume != null || brightness != null) {
        Widget toast = volume == null
            ? defaultFBrightnessToast(
                brightness!,
                _valController.stream,
                _color,
              )
            : defaultFVolumeToast(volume, _valController.stream, _color);
        ws.add(
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: 1,
              duration: const Duration(milliseconds: 500),
              child: toast,
            ),
          ),
        );
      }
      ws.add(buildGestureDetector(context));

      // 试看提示
      if (_tipShowing) {
        ws.add(_buildTipWidget());
      }
    }

    return Positioned.fromRect(
      rect: rect,
      child: Stack(children: ws),
    );
  }

  /// 构建试看提示Widget
  Widget _buildTipWidget() {
    Widget tipContent =
        widget.tipWidget ??
        Container(
          color: Colors.black87,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      color: Colors.white,
                      size: 64,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.labels.trialEndedTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.labels.trialEndedSubtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    if (player.value.fullScreen) {
      final viewPadding = MediaQuery.of(context).viewPadding;
      return Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: tipContent,
          ),
          Positioned(
            top: viewPadding.top,
            left: viewPadding.left,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                player.exitFullScreen();
              },
            ),
          ),
        ],
      );
    }

    return Container(
      color: Colors.black54,
      width: double.infinity,
      height: double.infinity,
      child: tipContent,
    );
  }
}
