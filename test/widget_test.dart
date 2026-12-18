import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabana/core/models/tabana_models.dart';
import 'package:tabana/core/providers/tabana_providers.dart';
import 'package:tabana/main.dart';

void main() {
  testWidgets('Tabana Mobile renders Onboarding, Login/SignUp Auth & Role Shells', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1200);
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
    await tester.pump(const Duration(milliseconds: 100));

    // 1. Saat aplikasi dibuka pertama kali, tampil halaman Onboarding (Node 43:2683)
    expect(find.text('tabana'), findsOneWidget);
    expect(find.text('Sistem Tanggap Bencana'), findsOneWidget);

    // Selesaikan onboarding -> masuk ke halaman Login Masyarakat (Node 43:2633)
    container.read(tabanaControllerProvider.notifier).completeOnboarding();
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang kembali'), findsOneWidget);
    expect(find.text('Nomor HP / KTP'), findsOneWidget);

    // Masuk sebagai Masyarakat -> tampil Beranda Warga
    container
        .read(tabanaControllerProvider.notifier)
        .markRoleAuthenticated(UserRole.warga);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Lapor Kejadian'), findsOneWidget);
    expect(find.text('Tempat evakuasi terdekat'), findsOneWidget);

    // 2. Beralih ke peran Petugas Lapangan -> tampil Login Petugas (Node 43:2885)
    container.read(tabanaControllerProvider.notifier).setRole(UserRole.petugas);
    await tester.pumpAndSettle();
    expect(find.text('Hallo, Pahlawan!'), findsOneWidget);
    expect(find.text('ID Petugas / Relawan'), findsOneWidget);

    // Masuk sebagai Petugas -> tampil Beranda Petugas
    container
        .read(tabanaControllerProvider.notifier)
        .markRoleAuthenticated(UserRole.petugas);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Siap membantu, Andi.'), findsOneWidget);
    expect(find.text('Daftar Tugas'), findsOneWidget);

    // 3. Beralih ke peran Pengelola Tempat Evakuasi -> tampil Login Pengelola (Node 188:2609)
    container
        .read(tabanaControllerProvider.notifier)
        .setRole(UserRole.pengelola);
    await tester.pumpAndSettle();
    expect(find.text('ID Pengelola'), findsOneWidget);

    // Masuk sebagai Pengelola -> tampil Beranda Pengelola
    container
        .read(tabanaControllerProvider.notifier)
        .markRoleAuthenticated(UserRole.pengelola);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Area kelola Anda'), findsOneWidget);
    expect(find.text('SDN Dayeuhkolot 08'), findsOneWidget);
    expect(find.text('Riwayat perubahan'), findsOneWidget);

    // 4. Beralih ke Pustaka Komponen Mobile
    container
        .read(tabanaControllerProvider.notifier)
        .setRole(UserRole.designSystem);
    await tester.pumpAndSettle();
    expect(find.text('Pustaka Komponen Tabana'), findsOneWidget);
  });
}
