import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/models/tabana_models.dart';
import '../../../core/providers/tabana_providers.dart';
import '../../../core/theme/tabana_colors.dart';
import '../../../core/theme/tabana_spacing.dart';
import '../../../core/theme/tabana_typography.dart';
import '../../../core/widgets/tabana_badges.dart';
import '../../../core/widgets/tabana_button.dart';
import '../../../core/widgets/tabana_feedback.dart';

/// Layar Mobile Status Sinkronisasi (Internet vs Bluetooth Mesh Queue)
/// Referensi Figma: Node `24:30106` (Mobile - Status Sinkronisasi)
class MobileSyncStatusScreen extends ConsumerWidget {
  final VoidCallback? onBack;

  const MobileSyncStatusScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(tabanaControllerProvider);
    final controller = ref.read(tabanaControllerProvider.notifier);

    final isBluetooth = appState.connectionMode == ConnectionMode.bluetooth;
    final isOffline = appState.connectionMode == ConnectionMode.offline;
    final pendingCount = appState.pendingSyncCount;

    return Column(
      children: [
        // Kepala halaman (AppBar Mobile)
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              if (onBack != null) ...[
                GestureDetector(
                  onTap: onBack,
                  child: const Icon(
                    LucideIcons.arrowLeft,
                    size: 20,
                    color: TabanaColors.neutralText,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  'Status Sinkronisasi',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
              TabanaConnectionChip(
                mode: appState.connectionMode,
                onTap: () {
                  final nextMode = switch (appState.connectionMode) {
                    ConnectionMode.online => ConnectionMode.offline,
                    ConnectionMode.offline => ConnectionMode.bluetooth,
                    ConnectionMode.bluetooth => ConnectionMode.online,
                  };
                  controller.setConnectionMode(nextMode);
                },
              ),
            ],
          ),
        ),
        // Isi Halaman
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              // Spanduk Status Offline / Online
              if (pendingCount > 0 || isOffline || isBluetooth)
                TabanaBanner(
                  type: TabanaBannerType.offline,
                  title: isOffline
                      ? 'Offline • $pendingCount laporan dalam antrean SQLite'
                      : isBluetooth
                      ? 'Estafet Bluetooth • $pendingCount laporan siap diteruskan'
                      : 'Tersedia $pendingCount antrean siap disinkronkan',
                  subtitle:
                      'Data aman tersimpan di SQLite/Drift perangkat ini.',
                )
              else
                const TabanaBanner(
                  type: TabanaBannerType.peringatanDini,
                  title: 'Semua data tersinkron ke Supabase',
                  subtitle:
                      'Tidak ada laporan tertunda. Realtime & AI Triage aktif.',
                ),
              const SizedBox(height: 16),
              Text(
                'Jalur sinkronisasi',
                style: TabanaTypography.mobileSubtitle,
              ),
              const SizedBox(height: 12),
              // Pilihan Jalur: Internet vs Bluetooth (Node 24:30126)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.setConnectionMode(
                        isOffline
                            ? ConnectionMode.online
                            : ConnectionMode.offline,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: !isBluetooth
                              ? TabanaColors.brandSoft
                              : TabanaColors.neutralSurface,
                          borderRadius: TabanaRadius.borderInput,
                          border: Border.all(
                            color: !isBluetooth
                                ? TabanaColors.brandPrimary
                                : TabanaColors.neutralBorder,
                            width: !isBluetooth ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isOffline
                                      ? LucideIcons.wifiOff
                                      : LucideIcons.wifi,
                                  size: 18,
                                  color: TabanaColors.neutralText,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Internet',
                                    style: TabanaTypography.mobileBody.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (!isBluetooth)
                                  const Icon(
                                    LucideIcons.checkCircle2,
                                    size: 16,
                                    color: TabanaColors.brandPrimary,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isOffline
                                  ? 'Belum terhubung'
                                  : 'Terhubung ke Supabase',
                              style: TabanaTypography.mobileCaption.copyWith(
                                color: TabanaColors.neutralText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.setConnectionMode(
                        ConnectionMode.bluetooth,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isBluetooth
                              ? TabanaColors.brandSoft
                              : TabanaColors.neutralSurface,
                          borderRadius: TabanaRadius.borderInput,
                          border: Border.all(
                            color: isBluetooth
                                ? TabanaColors.brandPrimary
                                : TabanaColors.neutralBorder,
                            width: isBluetooth ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  LucideIcons.bluetooth,
                                  size: 18,
                                  color: TabanaColors.neutralText,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Bluetooth',
                                    style: TabanaTypography.mobileBody.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (isBluetooth)
                                  const Icon(
                                    LucideIcons.checkCircle2,
                                    size: 16,
                                    color: TabanaColors.brandPrimary,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Ke perangkat sekitar',
                              style: TabanaTypography.mobileCaption.copyWith(
                                color: TabanaColors.neutralText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Antrean laporan Anda (${appState.syncQueue.length})',
                style: TabanaTypography.mobileSubtitle,
              ),
              const SizedBox(height: 12),
              for (final item in appState.syncQueue) ...[
                Container(
                  padding: const EdgeInsets.all(TabanaSpacing.s16),
                  decoration: BoxDecoration(
                    color: TabanaColors.neutralSurface,
                    borderRadius: TabanaRadius.borderCard,
                    border: Border.all(color: TabanaColors.neutralBorder),
                    boxShadow: TabanaShadows.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                item.code,
                                style: TabanaTypography.escalationLabel,
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: item.channel == 'bluetooth'
                                      ? TabanaColors.infoSoft
                                      : TabanaColors.neutralMuted,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.channel == 'bluetooth'
                                      ? 'Bluetooth'
                                      : 'SQLite / Internet',
                                  style: TabanaTypography.mobileCaption
                                      .copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: item.channel == 'bluetooth'
                                            ? TabanaColors.infoText
                                            : TabanaColors.neutralTextSecondary,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          TabanaSyncBadge(state: item.state),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${item.title} • ${item.timestampLabel}',
                        style: TabanaTypography.mobileCaption.copyWith(
                          color: TabanaColors.neutralText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.payloadSummary,
                        style: TabanaTypography.mobileCaption.copyWith(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        // Tombol Bawah: Sinkronkan sekarang (Node 24:30163)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(top: BorderSide(color: TabanaColors.neutralBorder)),
          ),
          child: TabanaButton(
            label: appState.isSyncing
                ? 'Menyinkronkan ke Supabase...'
                : 'Sinkronkan sekarang',
            leadingIcon: LucideIcons.refreshCw,
            fullWidth: true,
            onPressed: appState.isSyncing
                ? null
                : () async {
                    if (appState.connectionMode != ConnectionMode.online) {
                      await controller.setConnectionMode(ConnectionMode.online);
                    } else {
                      await controller.flushSyncQueue();
                    }
                  },
          ),
        ),
      ],
    );
  }
}
