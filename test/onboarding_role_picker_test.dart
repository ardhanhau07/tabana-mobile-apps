import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabana/core/models/tabana_models.dart';
import 'package:tabana/core/providers/tabana_providers.dart';
import 'package:tabana/main.dart';

void main() {
  testWidgets('Pemilih peran di onboarding mengganti peran tanpa lanjut', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TabanaMobileApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Masuk sebagai'), findsOneWidget);

    await tester.tap(find.text('Petugas'));
    await tester.pump();

    expect(
      container.read(tabanaControllerProvider).activeRole,
      UserRole.petugas,
    );
    expect(
      container.read(tabanaControllerProvider).hasCompletedOnboarding,
      isFalse,
    );
    expect(find.text('Masuk sebagai'), findsOneWidget);
  });
}
