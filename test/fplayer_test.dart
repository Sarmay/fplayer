import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sarmay_fplayer/fplayer.dart';
import 'package:sarmay_fplayer/fplayer_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FOption', () {
    test('returns a defensive copy of configured values', () {
      final option = FOption()
        ..setHostOption('request-screen-on', 1)
        ..setPlayerOption('reconnect', 20);

      final firstCopy = option.data;
      firstCopy[FOption.hostCategory]!['request-screen-on'] = 0;

      expect(option.data[FOption.hostCategory]!['request-screen-on'], 1);
      expect(option.data[FOption.playerCategory]!['reconnect'], 20);
    });
  });

  group('FVolume', () {
    final channel = MethodChannelFplayer().methodChannel;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
    });

    test('rejects UI modes outside the supported range', () async {
      await expectLater(FVolume.setUIMode(-1), throwsArgumentError);
      await expectLater(FVolume.setUIMode(4), throwsArgumentError);
    });

    test('forwards valid UI modes to the platform channel', () async {
      MethodCall? receivedCall;
      messenger.setMockMethodCallHandler(channel, (call) async {
        receivedCall = call;
        return null;
      });

      await FVolume.setUIMode(FVolume.neverShowUI);

      expect(receivedCall?.method, 'volUiMode');
      expect(receivedCall?.arguments, {'mode': FVolume.neverShowUI});
    });
  });

  group('FPlayer pause resume', () {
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

    test(
      'restores the native position when starting after an explicit pause',
      () async {
        MethodCall? startCall;
        messenger.setMockMethodCallHandler(playerChannel, (call) async {
          if (call.method == 'getCurrentPosition') return 42000;
          if (call.method == 'start') startCall = call;
          return null;
        });

        final player = FPlayer();
        await player.id;
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'prepared',
          'duration': 120000,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.started.index,
          'old': FState.prepared.index,
        });

        await player.pause();
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.paused.index,
          'old': FState.started.index,
        });
        await player.start();

        expect(startCall?.arguments, {'resumePosition': 42000});
        await player.release();
      },
    );

    test('reports Android snapshot as unsupported', () async {
      messenger.setMockMethodCallHandler(playerChannel, (call) async {
        if (call.method == 'snapshot') {
          await messenger.handlePlatformMessage(
            playerChannel.name,
            codec.encodeMethodCall(
              const MethodCall('_onSnapshot', 'not support'),
            ),
            (_) {},
          );
        }
        return null;
      });

      final player = FPlayer();
      await player.id;

      await expectLater(player.takeSnapShot(), throwsA(isA<UnsupportedError>()));
      await player.release();
    });

    test(
      'ignores a delayed prepared state after playback has started',
      () async {
        messenger.setMockMethodCallHandler(playerChannel, (call) async => null);

        final player = FPlayer();
        await player.id;
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'prepared',
          'duration': 120000,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.asyncPreparing.index,
          'old': FState.initialized.index,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.started.index,
          'old': FState.prepared.index,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.prepared.index,
          'old': FState.asyncPreparing.index,
        });

        expect(player.state, FState.started);
        expect(player.value.prepared, isTrue);
        await player.release();
      },
    );

    test(
      'ignores delayed initialized and preparing states after playback starts',
      () async {
        messenger.setMockMethodCallHandler(playerChannel, (call) async => null);

        final player = FPlayer();
        await player.id;
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.initialized.index,
          'old': FState.idle.index,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.asyncPreparing.index,
          'old': FState.initialized.index,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.prepared.index,
          'old': FState.asyncPreparing.index,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.started.index,
          'old': FState.prepared.index,
        });

        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.initialized.index,
          'old': FState.idle.index,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.asyncPreparing.index,
          'old': FState.initialized.index,
        });

        expect(player.state, FState.started);
        expect(player.value.prepared, isTrue);
        await player.release();
      },
    );

    test('does not move async preparing back to initialized', () async {
      messenger.setMockMethodCallHandler(playerChannel, (call) async => null);

      final player = FPlayer();
      await player.id;
      await _emitPlayerEvent(messenger, eventChannelName, codec, {
        'event': 'state_change',
        'new': FState.initialized.index,
        'old': FState.idle.index,
      });
      await _emitPlayerEvent(messenger, eventChannelName, codec, {
        'event': 'state_change',
        'new': FState.asyncPreparing.index,
        'old': FState.initialized.index,
      });
      await _emitPlayerEvent(messenger, eventChannelName, codec, {
        'event': 'state_change',
        'new': FState.initialized.index,
        'old': FState.idle.index,
      });

      expect(player.state, FState.asyncPreparing);
      await player.release();
    });

    testWidgets(
      'keeps a single player view in fullscreen and restores it on back',
      (tester) async {
        const panelKey = Key('test-player-panel');
        final player = FPlayer();
        await player.id;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FView(
                player: player,
                width: 320,
                height: 180,
                panelBuilder: (_, _, _, _, _, _) =>
                    const SizedBox(key: panelKey),
              ),
            ),
          ),
        );

        expect(find.byKey(panelKey, skipOffstage: false), findsOneWidget);

        player.enterFullScreen();
        await _pumpRouteFrames(tester);

        expect(player.value.fullScreen, isTrue);
        expect(find.byKey(panelKey, skipOffstage: false), findsOneWidget);

        await tester.binding.handlePopRoute();
        await _pumpRouteFrames(tester);

        expect(player.value.fullScreen, isFalse);
        expect(find.byKey(panelKey, skipOffstage: false), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpRouteFrames(tester);
        await tester.runAsync(player.release);
      },
    );

    testWidgets('removes the fullscreen route when FView is disposed', (
      tester,
    ) async {
      final player = FPlayer();
      await player.id;
      final showPlayer = ValueNotifier<bool>(true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: showPlayer,
              builder: (context, visible, _) {
                if (!visible) {
                  return const Text('player removed');
                }
                return FView(
                  player: player,
                  width: 320,
                  height: 180,
                  panelBuilder: (_, _, _, _, _, _) => const SizedBox(),
                );
              },
            ),
          ),
        ),
      );

      player.enterFullScreen();
      await _pumpRouteFrames(tester);
      expect(player.value.fullScreen, isTrue);

      showPlayer.value = false;
      await _pumpRouteFrames(tester);

      expect(player.value.fullScreen, isFalse);
      expect(find.text('player removed'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpRouteFrames(tester);
      showPlayer.dispose();
      await tester.runAsync(player.release);
    });

    test(
      'normalizes reconnect options, clamps bufferPercent, and restores persistent options on reset',
      () async {
        final calls = <MethodCall>[];
        messenger.setMockMethodCallHandler(playerChannel, (call) async {
          calls.add(call);
          return null;
        });

        final player = FPlayer();
        await player.id;

        await player.setOption(FOption.playerCategory, 'reconnect', 20);
        await player.setOption(FOption.playerCategory, 'packet-buffering', 0);
        await player.setOption(FOption.playerCategory, 'mediacodec', 1);
        await player.setOption(FOption.playerCategory, 'seek-at-start', 542130);

        final setOptionCalls = calls
            .where((c) => c.method == 'setOption')
            .toList();
        expect(setOptionCalls[0].arguments, {
          'cat': FOption.formatCategory,
          'key': 'reconnect',
          'long': 1,
        });

        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'buffering',
          'head': 541911,
          'percent': 2819,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'pos',
          'pos': 542130,
        });
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'freeze',
          'value': true,
        });

        expect(player.bufferPercent, 100);
        expect(player.bufferPos, const Duration(milliseconds: 541911));
        expect(player.currentPos, const Duration(milliseconds: 542130));
        expect(player.isBuffering, isTrue);

        calls.clear();
        await player.reset();

        expect(player.bufferPercent, 0);
        expect(player.bufferPos, Duration.zero);
        expect(player.currentPos, Duration.zero);
        expect(player.isBuffering, isFalse);

        expect(calls.map((c) => c.method), ['reset', 'applyOptions']);
        final restored =
            calls.last.arguments as Map<Object?, Object?>;
        expect(restored[FOption.formatCategory], {'reconnect': 1});
        expect(restored[FOption.playerCategory], {
          'packet-buffering': 0,
          'mediacodec': 1,
        });

        await player.release();
      },
    );

    test(
      'ignores orphan idle -> error state change without an exception code',
      () async {
        messenger.setMockMethodCallHandler(playerChannel, (call) async => null);
        final player = FPlayer();
        await player.id;

        expect(player.state, FState.idle);
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.error.index,
          'old': FState.idle.index,
        });

        expect(player.state, FState.idle);
        await player.release();
      },
    );

    test(
      'suppresses native error callbacks while reset is in progress',
      () async {
        final resetCompleter = Completer<void>();
        messenger.setMockMethodCallHandler(playerChannel, (call) async {
          if (call.method == 'reset') {
            await resetCompleter.future;
          }
          return null;
        });

        final player = FPlayer();
        await player.id;
        final resetFuture = player.reset();
        await Future<void>.delayed(Duration.zero);

        await messenger.handlePlatformMessage(
          eventChannelName,
          codec.encodeErrorEnvelope(
            code: '-541478725',
            message: 'End of file',
            details: 0,
          ),
          (_) {},
        );
        await _emitPlayerEvent(messenger, eventChannelName, codec, {
          'event': 'state_change',
          'new': FState.error.index,
          'old': FState.idle.index,
        });

        resetCompleter.complete();
        await resetFuture;

        expect(player.state, FState.idle);
        expect(player.value.exception.code, FException.ok);
        await player.release();
      },
    );
  });
}

Future<void> _pumpRouteFrames(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _emitPlayerEvent(
  TestDefaultBinaryMessenger messenger,
  String channel,
  StandardMethodCodec codec,
  Map<String, dynamic> event,
) async {
  await messenger.handlePlatformMessage(
    channel,
    codec.encodeSuccessEnvelope(event),
    (_) {},
  );
  await Future<void>.delayed(Duration.zero);
}
