import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sarmay_fplayer/fplayer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pluginChannel = MethodChannel('befovy.com/fijk');
  const playerChannel = MethodChannel('befovy.com/fijkplayer/7');
  const eventChannelName = 'befovy.com/fijkplayer/event/7';
  const codec = StandardMethodCodec();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<MethodCall> recordedCalls;

  setUp(() {
    recordedCalls = <MethodCall>[];
    messenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    messenger.setMockMethodCallHandler(pluginChannel, (call) async {
      if (call.method == 'createPlayer') return 7;
      return null;
    });
    messenger.setMockMethodCallHandler(playerChannel, (call) async {
      recordedCalls.add(call);
      return null;
    });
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

  Future<void> emitPlayingState(
    WidgetTester tester, {
    int durationMs = 120000,
    int positionMs = 30000,
  }) async {
    Future<void> send(Map<String, dynamic> event) async {
      await messenger.handlePlatformMessage(
        eventChannelName,
        codec.encodeSuccessEnvelope(event),
        (_) {},
      );
    }

    await send({
      'event': 'prepared',
      'duration': durationMs,
    });
    await send({
      'event': 'state_change',
      'new': FState.started.index,
      'old': FState.prepared.index,
    });
    await send({'event': 'rendering_start', 'type': 'video'});
    await send({'event': 'rendering_start', 'type': 'audio'});
    await send({'event': 'pos', 'pos': positionMs});
    await tester.pump();
  }

  testWidgets('hidePanel hides all panel overlays and loading indicators', (
    tester,
  ) async {
    final player = FPlayer();
    await player.id;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FView(
            player: player,
            width: 320,
            height: 180,
            panelBuilder: fPanelBuilder(
              hidePanel: true,
              labels: const FPanelLabels(loading: 'CUSTOM_LOAD'),
            ),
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

    expect(find.text('CUSTOM_LOAD'), findsNothing);
    expect(find.byType(GestureDetector), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.runAsync(player.release);
  });

  testWidgets(
    'three-zone double-tap seeks left/right 15s and toggles playback in center',
    (tester) async {
      final player = FPlayer();
      await player.id;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: FView(
                player: player,
                width: 300,
                height: 180,
                panelBuilder: fPanelBuilder(
                  doubleTapSeekSeconds: 15,
                  labels: const FPanelLabels(
                    rewindHint: '-15s',
                    forwardHint: '+15s',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await emitPlayingState(tester, durationMs: 60000, positionMs: 25000);

      final rect = tester.getRect(find.byType(FView));

      // Double tap left third -> 25000 - 15000 = 10000
      final leftTap = Offset(rect.left + 30, rect.center.dy);
      await tester.tapAt(leftTap);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(leftTap);
      await tester.pump();
      expect(find.text('-15s'), findsOneWidget);
      final leftSeek = recordedCalls.lastWhere((c) => c.method == 'seekTo');
      expect((leftSeek.arguments as Map)['msec'], 10000);

      // Wait out kDoubleTapMinTime & hint timer (800ms)
      await tester.pump(const Duration(milliseconds: 900));

      // Double tap right third -> current updated to 10000 -> + 15000 = 25000
      final rightTap = Offset(rect.right - 30, rect.center.dy);
      await tester.tapAt(rightTap);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(rightTap);
      await tester.pump();
      expect(find.text('+15s'), findsOneWidget);
      final rightSeek = recordedCalls.lastWhere((c) => c.method == 'seekTo');
      expect((rightSeek.arguments as Map)['msec'], 25000);

      await tester.pump(const Duration(milliseconds: 900));

      // Double tap center -> pause
      final centerTap = rect.center;
      await tester.tapAt(centerTap);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(centerTap);
      await tester.pump(const Duration(milliseconds: 500));
      expect(recordedCalls.any((c) => c.method == 'pause'), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.runAsync(player.release);
    },
  );

  testWidgets('onVideoEnd fires even without internal auto-next video list', (
    tester,
  ) async {
    var endedCount = 0;
    final player = FPlayer();
    await player.id;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FView(
            player: player,
            width: 320,
            height: 180,
            panelBuilder: fPanelBuilder(onVideoEnd: () => endedCount++),
          ),
        ),
      ),
    );
    await tester.pump();
    await emitPlayingState(tester);

    await messenger.handlePlatformMessage(
      eventChannelName,
      codec.encodeSuccessEnvelope({
        'event': 'state_change',
        'new': FState.completed.index,
        'old': FState.started.index,
      }),
      (_) {},
    );
    await tester.pump();

    expect(endedCount, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.runAsync(player.release);
  });

  testWidgets(
    'fullscreen episode drawer delegates to onSelectVideo without direct reset',
    (tester) async {
      int? selectedIndex;
      final player = FPlayer();
      await player.id;
      player.enterFullScreen();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FView(
              player: player,
              fs: false,
              width: 640,
              height: 360,
              panelBuilder: fPanelBuilder(
                isVideos: true,
                videoIndex: 0,
                labels: const FPanelLabels(episodes: 'EP_LIST'),
                topActions: const [Icon(Icons.aspect_ratio, key: Key('ratio'))],
                videoList: [
                  VideoItem(url: '', title: 'Ep 1', subTitle: ''),
                  VideoItem(url: '', title: 'Ep 2', subTitle: ''),
                ],
                onSelectVideo: (idx) => selectedIndex = idx,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await emitPlayingState(tester);

      // Tap panel to show controls (kDoubleTapTimeout is 300ms)
      await tester.tap(find.byType(FView));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      expect(find.byKey(const Key('ratio')), findsOneWidget);
      expect(find.text('EP_LIST'), findsOneWidget);

      await tester.tap(find.text('EP_LIST'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      expect(find.text('Ep 2'), findsOneWidget);
      await tester.tap(find.text('Ep 2'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      expect(selectedIndex, 1);
      expect(recordedCalls.any((c) => c.method == 'reset'), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.runAsync(player.release);
    },
  );
}
