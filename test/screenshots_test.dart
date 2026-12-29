import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_ai/features/chat/models/chat_message.dart';
import 'package:orbit_ai/features/chat/repository/chat_repository.dart';
import 'package:orbit_ai/main.dart';

class _ScreenshotRepository implements ChatRepository {
  @override
  Future<ChatReply> send(String message) async => const ChatReply(
    text: 'Demo mode: the chat API is ready. Configure a server-side model to enable generated responses.',
    mode: 'demo',
  );
}

Future<void> _loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File('$root/bin/cache/artifacts/material_fonts/$file')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  }
  await loader.load();
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('docs/screenshots/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  final captureEnabled = Platform.environment['CAPTURE_SCREENSHOTS'] == '1';
  testWidgets('capture mobile UI screenshots', (tester) async {
    await tester.runAsync(() async {
      await _loadFont('Roboto', [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
      ]);
      await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
      await Directory('docs/screenshots').create(recursive: true);
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            chatRepositoryProvider.overrideWithValue(_ScreenshotRepository()),
          ],
          child: const OrbitApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _capture(tester, key, 'home');
    await tester.tap(find.text('AI Chat').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Help me plan my next project',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'chat');
  }, skip: !captureEnabled);
}
