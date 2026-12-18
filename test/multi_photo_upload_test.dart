import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:tabana/core/widgets/tabana_inputs.dart';
import 'package:tabana/core/widgets/tabana_three_step_report_form.dart';

TabanaPhotoSelectionResult _photo(int index) {
  return TabanaPhotoSelectionResult(
    fileName: 'foto-$index.jpg',
    fileMeta: '${index + 1},2 MB • Kamera',
    assetPath: 'assets/images/foto_banjir.png',
    sourceLabel: 'Kamera',
  );
}

void main() {
  testWidgets(
    'Unggah foto kejadian mendukung banyak foto & menghapus per foto',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final removedIndexes = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: TabanaMultiPhotoUpload(
                photos: [for (var i = 0; i < 4; i++) _photo(i)],
                onPhotoAdded: (_) {},
                onPhotoRemoved: removedIndexes.add,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Jumlah foto & tombol tambah tetap tersedia tanpa batas jumlah foto.
      expect(find.text('4 foto'), findsOneWidget);
      expect(find.text('Tambah foto'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        expect(find.text('foto-$i.jpg'), findsOneWidget);
      }

      // Hapus foto pertama lewat tombol silang pada thumbnail.
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('tabana-photo-tile-0')),
          matching: find.byIcon(LucideIcons.x),
        ),
      );
      expect(removedIndexes, [0]);
    },
  );

  testWidgets('Formulir lapor membuka pemilih foto untuk menambah foto', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: TabanaThreeStepReportForm(
              onCancelOrBackToHome: () {},
              onReportSubmitted: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Foto kejadian (bisa lebih dari satu)'), findsOneWidget);
    expect(find.text('Tambah foto'), findsOneWidget);

    await tester.tap(find.text('Tambah foto'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Sumber Foto'), findsOneWidget);
  });
}
