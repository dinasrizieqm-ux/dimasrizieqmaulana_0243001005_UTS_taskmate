import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_pertama/main.dart';

const _storageChannel = MethodChannel(
  'plugins.it_nomads.com/flutter_secure_storage',
);

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_storageChannel, (call) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_storageChannel, null);
  });

  testWidgets('email login opens the Taskmate dashboard', (tester) async {
    await tester.pumpWidget(const TaskmateApp());
    await tester.pumpAndSettle();

    expect(find.text('Manajemen Tugas Anda'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'dimas@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password-demo');
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('Halo Dimas!'), findsOneWidget);
    expect(find.text('Total Tugas'), findsOneWidget);
  });
}
