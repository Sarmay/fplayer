import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sarmay_fplayer/fplayer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('FPanelLabels preserves legacy Chinese defaults', () {
    const labels = FPanelLabels();
    expect(labels.subtitle, '字幕');
    expect(labels.subtitleOn, '开');
    expect(labels.subtitleOff, '关');
    expect(labels.speed, '倍速');
    expect(labels.screenshotSaved, '截图成功');
    expect(labels.doubleSpeedPlaying, '2倍速播放中');
    expect(labels.bufferingPrefix, '缓冲中');
    expect(labels.loading, '加载中...');
    expect(labels.playError, '播放异常！');
    expect(labels.refresh, '刷新');
    expect(labels.trialEndedTitle, '试看已结束');
    expect(labels.trialEndedSubtitle, '购买后可观看完整视频');
  });

  group('FPanelLabels rendering', () {
    const pluginChannel = MethodChannel('befovy.com/fijk');
    const playerChannel = MethodChannel('befovy.com/fijkplayer/7');
    const eventChannelName = 'befovy.com/fijkplayer/event/7';
    const codec = StandardMethodCodec();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    setUp(() {
      messenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => null,
      );
      messenger.setMockMethodCallHandler(pluginChannel, (call) async {
        if (call.method == 'createPlayer') return 7;
        return null;
      });
      messenger.setMockMethodCallHandler(playerChannel, (call) async => null);
      messenger.setMockMessageHandler(
        eventChannelName,
        (message) async => codec.encodeSuccessEnvelope(null),
      );
    });

    tearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(pluginChannel, null);
      messenger.setMockMethodCallHandler(playerChannel, null);
      messenger.setMockMessageHandler(eventChannelName, null);
    });

    testWidgets('renders custom FPanelLabels in loading and error states', (
      tester,
    ) async {
      const customLabels = FPanelLabels(
        loading: 'اشىلۋدا...',
        playError: 'قويۋ قاتەلىگى! ',
        refresh: 'جاڭالاۋ',
      );
      final player = FPlayer();
      await player.id;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FView(
              player: player,
              width: 320,
              height: 180,
              panelBuilder: fPanelBuilder(labels: customLabels),
            ),
          ),
        ),
      );
      await tester.pump();

      await messenger.handlePlatformMessage(
        eventChannelName,
        codec.encodeSuccessEnvelope({
          'event': 'state_change',
          'new': FState.asyncPreparing.index,
          'old': FState.initialized.index,
        }),
        (_) {},
      );
      await tester.pump();
      expect(find.text('اشىلۋدا...'), findsOneWidget);
      expect(find.text('加载中...'), findsNothing);

      await messenger.handlePlatformMessage(
        eventChannelName,
        codec.encodeSuccessEnvelope({
          'event': 'state_change',
          'new': FState.error.index,
          'old': FState.asyncPreparing.index,
        }),
        (_) {},
      );
      await tester.pump();
      expect(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == 'قويۋ قاتەلىگى! جاڭالاۋ',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('播放异常'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.runAsync(player.release);
    });
  });
}
