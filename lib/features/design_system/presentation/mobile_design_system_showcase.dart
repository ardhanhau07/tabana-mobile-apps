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
import '../../../core/widgets/tabana_inputs.dart';
import '../../../core/widgets/tabana_navigation.dart';
import '../../../core/widgets/tabana_patterns.dart';
import '../../../core/widgets/tabana_report_card.dart';

/// Katalog Interaktif Pustaka Komponen Tabana (Mobile Design System Showcase)
/// Menampilkan seluruh fondasi & komponen dari link Figma:
/// - `20:16085` (01 / Fondasi: Warna, Tipografi, Jarak, Radius)
/// - `20:16257` (02 / Kontrol & Pengisian Data: Tombol, Input, Dropdown, Unggah Foto)
/// - `20:16532` (03 / Status yang Tidak Ambigu: 6 Kelompok Lencana)
/// - `50:4148` & `20:16678` (04 / Kartu Laporan Mobile: Banjir, Kebakaran, Longsor, Gempa Bumi)
/// - `20:16876` (05 / Orientasi & Navigasi)
/// - `20:17002` (06 / Umpan Balik: Spanduk, Toast, Modal)
/// - `20:17109` (07 / Pola Respons Lapangan: Kartu AI, Linimasa, Stepper, Peta, Skeleton)
class MobileDesignSystemShowcase extends ConsumerStatefulWidget {
  const MobileDesignSystemShowcase({super.key});

  @override
  ConsumerState<MobileDesignSystemShowcase> createState() =>
      _MobileDesignSystemShowcaseState();
}

class _MobileDesignSystemShowcaseState
    extends ConsumerState<MobileDesignSystemShowcase> {
  int _selectedSection = 0;

  static const _sections = [
    (label: '01 Fondasi', count: 4),
    (label: '02 Kontrol', count: 5),
    (label: '03 Status', count: 6),
    (label: '04 Kartu Mobile', count: 5),
    (label: '05 Navigasi', count: 2),
    (label: '06 Umpan Balik', count: 3),
    (label: '07 Pola & AI', count: 6),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(tabanaControllerProvider);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pustaka Komponen Tabana',
                      style: TabanaTypography.mobileSubtitle,
                    ),
                  ),
                  Text('v1.0 / 2026', style: TabanaTypography.mobileCaption),
                ],
              ),
              const SizedBox(height: 10),
              TabanaTabGroup(
                tabs: _sections,
                selectedIndex: _selectedSection,
                onTabSelected: (index) =>
                    setState(() => _selectedSection = index),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              switch (_selectedSection) {
                0 => _build01FondasiSection(),
                1 => _build02KontrolSection(),
                2 => _build03StatusSection(),
                3 => _build04KartuMobileSection(),
                4 => _build05NavigasiSection(),
                5 => _build06UmpanBalikSection(),
                _ => _build07PolaLapanganSection(appState),
              },
            ],
          ),
        ),
      ],
    );
  }

  // 01 / Fondasi (`20:16085`)
  Widget _build01FondasiSection() {
    final swatches = [
      ('Merek / Primer', '#F97316', TabanaColors.brandPrimary),
      ('Merek / Hover', '#EA580C', TabanaColors.brandHover),
      ('Merek / Lembut', '#FFEDD5', TabanaColors.brandSoft),
      ('Netral / Teks', '#1F2937', TabanaColors.neutralText),
      ('Netral / Sekunder', '#6B7280', TabanaColors.neutralTextSecondary),
      ('Prioritas / Rendah', '#16A34A', TabanaColors.priorityLow),
      ('Prioritas / Sedang', '#EAB308', TabanaColors.priorityMedium),
      ('Prioritas / Tinggi', '#EA580C', TabanaColors.priorityHigh),
      ('Prioritas / Kritis', '#DC2626', TabanaColors.priorityCritical),
      ('Informasi / Utama', '#2563EB', TabanaColors.infoPrimary),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '01 / Fondasi yang menenangkan',
          style: TabanaTypography.mobileTitle,
        ),
        const SizedBox(height: 6),
        Text(
          'Palet warna semantik, skala tipografi Inter Seluler, dan grid jarak 8px (Node 20:16085).',
          style: TabanaTypography.mobileCaption,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final s in swatches)
              Container(
                width: 158,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: TabanaColors.neutralSurface,
                  borderRadius: TabanaRadius.borderInput,
                  border: Border.all(color: TabanaColors.neutralBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: s.$3,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: TabanaColors.neutralBorder),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.$1,
                            style: TabanaTypography.mobileCaption.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: TabanaColors.neutralText,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            s.$2,
                            style: TabanaTypography.mobileCaption.copyWith(
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: TabanaColors.neutralSurface,
            borderRadius: TabanaRadius.borderCard,
            border: Border.all(color: TabanaColors.neutralBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Skala Tipografi Seluler (Inter)',
                style: TabanaTypography.overlineSection,
              ),
              const SizedBox(height: 10),
              Text(
                'Judul Seluler 24px SemiBold',
                style: TabanaTypography.mobileTitle,
              ),
              const SizedBox(height: 6),
              Text(
                'Subjudul Bagian 18px SemiBold',
                style: TabanaTypography.mobileSubtitle,
              ),
              const SizedBox(height: 6),
              Text(
                'Teks Isi Seluler 16px Regular — Dirancang agar tetap terbaca jelas di bawah terik matahari saat tanggap darurat.',
                style: TabanaTypography.mobileBody,
              ),
              const SizedBox(height: 6),
              Text(
                'Keterangan / Caption 13px Regular',
                style: TabanaTypography.mobileCaption,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 02 / Kontrol & Pengisian Data (`20:16257`)
  Widget _build02KontrolSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '02 / Kontrol & pengisian data',
          style: TabanaTypography.mobileTitle,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            TabanaButton(
              label: 'Kirim laporan (Primer)',
              leadingIcon: LucideIcons.send,
              onPressed: () {},
            ),
            TabanaButton(
              label: 'Simpan draf (Sekunder)',
              variant: TabanaButtonVariant.sekunder,
              onPressed: () {},
            ),
            TabanaButton(
              label: 'Lewati (Transparan)',
              variant: TabanaButtonVariant.transparan,
              onPressed: () {},
            ),
            TabanaButton(
              label: 'Hapus laporan (Destruktif)',
              variant: TabanaButtonVariant.destruktif,
              leadingIcon: LucideIcons.trash2,
              onPressed: () {},
            ),
            const TabanaButton(label: 'Nonaktif', onPressed: null),
          ],
        ),
        const SizedBox(height: 20),
        const TabanaTextField(
          label: 'Lokasi kejadian (Bawaan)',
          hintText: 'Contoh: Desa Sukamaju, RT 04 / RW 02',
          prefixIcon: LucideIcons.mapPin,
          helperText: 'Gunakan nama jalan, desa, atau patokan terdekat.',
        ),
        const SizedBox(height: 14),
        const TabanaTextField(
          label: 'Lokasi kejadian (Error Validasi)',
          errorText: 'Lokasi kejadian wajib diisi sebelum mengirim laporan.',
          prefixIcon: LucideIcons.mapPin,
        ),
        const SizedBox(height: 16),
        const TabanaPhotoUpload(
          label: 'Unggah Foto (Keadaan Kosong)',
          state: PhotoUploadState.kosong,
        ),
        const SizedBox(height: 12),
        const TabanaPhotoUpload(
          label: 'Unggah Foto (Keadaan Terunggah)',
          state: PhotoUploadState.terunggah,
        ),
        const SizedBox(height: 12),
        const TabanaPhotoUpload(
          label: 'Unggah Foto (Keadaan Gagal)',
          state: PhotoUploadState.gagal,
        ),
      ],
    );
  }

  // 03 / Status (`20:16532`)
  Widget _build03StatusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '03 / Status yang tidak ambigu',
          style: TabanaTypography.mobileTitle,
        ),
        const SizedBox(height: 16),
        Text(
          '1. Tingkat Prioritas',
          style: TabanaTypography.dashboardSubsection,
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TabanaPriorityBadge(priority: PriorityLevel.rendah),
            TabanaPriorityBadge(priority: PriorityLevel.sedang),
            TabanaPriorityBadge(priority: PriorityLevel.tinggi),
            TabanaPriorityBadge(priority: PriorityLevel.kritis),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '2. Tingkat Eskalasi Bencana',
          style: TabanaTypography.dashboardSubsection,
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TabanaEscalationBadge(level: EscalationLevel.siaga4),
            TabanaEscalationBadge(level: EscalationLevel.siaga3),
            TabanaEscalationBadge(level: EscalationLevel.siaga2),
            TabanaEscalationBadge(level: EscalationLevel.siaga1),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '3. Status Laporan & Deteksi Duplikat AI',
          style: TabanaTypography.dashboardSubsection,
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TabanaReportStatusBadge(status: ReportStatus.menungguTinjauan),
            TabanaReportStatusBadge(status: ReportStatus.diverifikasi),
            TabanaReportStatusBadge(status: ReportStatus.terindikasiDuplikat),
            TabanaReportStatusBadge(status: ReportStatus.ditindaklanjuti),
            TabanaReportStatusBadge(status: ReportStatus.selesai),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '4. Status Sinkronisasi & Koneksi',
          style: TabanaTypography.dashboardSubsection,
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TabanaSyncBadge(state: SyncState.tersinkron),
            TabanaSyncBadge(state: SyncState.belumTersinkron),
            TabanaConnectionChip(mode: ConnectionMode.online),
            TabanaConnectionChip(mode: ConnectionMode.offline),
            TabanaConnectionChip(mode: ConnectionMode.bluetooth),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '5. Status Tugas & 6. Kapasitas Tempat Evakuasi',
          style: TabanaTypography.dashboardSubsection,
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TabanaTaskStatusBadge(status: TaskStatus.menunggu),
            TabanaTaskStatusBadge(status: TaskStatus.berlangsung),
            TabanaTaskStatusBadge(status: TaskStatus.selesai),
            TabanaShelterStatusBadge(status: ShelterCapacityStatus.tersedia),
            TabanaShelterStatusBadge(status: ShelterCapacityStatus.hampirPenuh),
            TabanaShelterStatusBadge(status: ShelterCapacityStatus.penuh),
          ],
        ),
      ],
    );
  }

  // 04 / Varian Kartu Laporan Mobile (`50:4148`)
  Widget _build04KartuMobileSection() {
    const variants = [
      DisasterReport(
        id: 'v-1',
        code: 'LP-0248',
        category: 'Banjir',
        title: 'Banjir Dayeuhkolot (Sorotan)',
        description:
            'Air setinggi 80–120 cm menggenangi permukiman. Warga membutuhkan bantuan evakuasi.',
        district: 'Dayeuhkolot, Kabupaten Bandung',
        addressDetail: 'RW 04',
        affectedCount: 120,
        priority: PriorityLevel.kritis,
        status: ReportStatus.menungguTinjauan,
        timeLabel: '09.42 WIB',
        isHighlighted: true,
      ),
      DisasterReport(
        id: 'v-2',
        code: 'LP-0248',
        category: 'Banjir',
        title: 'Banjir Dayeuhkolot (Unhighlighted)',
        description:
            'Air setinggi 80–120 cm menggenangi permukiman. Warga membutuhkan bantuan evakuasi.',
        district: 'Dayeuhkolot, Kabupaten Bandung',
        addressDetail: 'RW 04',
        affectedCount: 20,
        priority: PriorityLevel.rendah,
        status: ReportStatus.diverifikasi,
        timeLabel: '09.42 WIB',
        isHighlighted: false,
      ),
      DisasterReport(
        id: 'v-3',
        code: 'LP-0249',
        category: 'Kebakaran',
        title: 'Kebakaran Hutan',
        description:
            'Titik api terpantau meluas akibat angin kencang, dibutuhkan pemadaman segera.',
        district: 'Dayeuhkolot, Kabupaten Bandung',
        addressDetail: 'Sektor Timur',
        affectedCount: 45,
        priority: PriorityLevel.kritis,
        status: ReportStatus.ditindaklanjuti,
        timeLabel: '09.42 WIB',
        isHighlighted: true,
      ),
      DisasterReport(
        id: 'v-4',
        code: 'LP-0250',
        category: 'Tanah Longsor',
        title: 'Tanah Longsor',
        description:
            'Material longsor menutup akses jalan desa. Warga membutuhkan bantuan evakuasi.',
        district: 'Cimenyan, Kabupaten Bandung',
        addressDetail: 'KM 4',
        affectedCount: 35,
        priority: PriorityLevel.kritis,
        status: ReportStatus.menungguTinjauan,
        timeLabel: '09.42 WIB',
        isHighlighted: true,
      ),
      DisasterReport(
        id: 'v-5',
        code: 'LP-0251',
        category: 'Gempa Bumi',
        title: 'Gempa Bumi',
        description:
            'Guncangan pada permukaan bumi yang diakibatkan oleh pergerakan lempeng tektonik.',
        district: 'Kabupaten Bandung',
        addressDetail: 'Pusat Kecamatan',
        affectedCount: 90,
        priority: PriorityLevel.kritis,
        status: ReportStatus.menungguTinjauan,
        timeLabel: '09.42 WIB',
        isHighlighted: true,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '04 / Varian Kartu Laporan Mobile (Node 50:4148)',
          style: TabanaTypography.mobileTitle,
        ),
        const SizedBox(height: 12),
        for (final report in variants) ...[
          TabanaMobileReportCard(report: report),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  // 05 / Navigasi (`20:16876`)
  Widget _build05NavigasiSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '05 / Orientasi yang konsisten',
          style: TabanaTypography.mobileTitle,
        ),
        const SizedBox(height: 14),
        TabanaTabGroup(
          tabs: const [
            (label: 'Semua laporan', count: 42),
            (label: 'Perlu verifikasi', count: 14),
            (label: 'Prioritas kritis', count: 4),
            (label: 'Selesai', count: 24),
          ],
          selectedIndex: 0,
          onTabSelected: (_) {},
        ),
        const SizedBox(height: 20),
        Text(
          'Bilah Navigasi Bawah Seluler',
          style: TabanaTypography.dashboardSubsection,
        ),
        const SizedBox(height: 10),
        TabanaBottomNav(
          currentIndex: 0,
          onTap: (_) {},
          items: const [
            TabanaBottomNavItem(label: 'Beranda', icon: LucideIcons.home),
            TabanaBottomNavItem(label: 'Peta', icon: LucideIcons.map),
            TabanaBottomNavItem(
              label: 'Lapor',
              icon: LucideIcons.plusCircle,
              isCenterAction: true,
            ),
            TabanaBottomNavItem(
              label: 'Tugas',
              icon: LucideIcons.clipboardList,
              badgeCount: 3,
            ),
            TabanaBottomNavItem(label: 'Profil', icon: LucideIcons.user),
          ],
        ),
      ],
    );
  }

  // 06 / Umpan Balik (`20:17002`)
  Widget _build06UmpanBalikSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '06 / Umpan balik & keputusan',
          style: TabanaTypography.mobileTitle,
        ),
        const SizedBox(height: 12),
        const TabanaBanner(
          type: TabanaBannerType.offline,
          title: 'Mode Luring (Offline) • 3 laporan dalam antrean',
          subtitle: 'Data tersimpan aman di perangkat dan dikirim otomatis.',
        ),
        const SizedBox(height: 10),
        const TabanaBanner(
          type: TabanaBannerType.peringatanDini,
          title: 'Peringatan Dini BMKG • Siaga 2 Banjir',
          subtitle:
              'Curah hujan ekstrem diprediksi berlangsung hingga 15.00 WIB.',
        ),
        const SizedBox(height: 10),
        const TabanaBanner(
          type: TabanaBannerType.errorSinkronisasi,
          title: 'Gagal menyinkronkan 2 foto lapangan',
          subtitle: 'Koneksi terputus saat mengunggah lampiran LP-0244.',
        ),
        const SizedBox(height: 16),
        const TabanaToast(
          title: 'Laporan berhasil dikirim',
          message: 'LP-0248 telah masuk ke antrean verifikasi Pusdalops.',
          type: 'success',
        ),
        const SizedBox(height: 16),
        TabanaConfirmationModal(
          title: 'Kirim penugasan tim evakuasi?',
          description:
              'Tim Reaksi Cepat Alpha (6 personel) akan menerima notifikasi darurat beserta titik koordinat.',
          summaryTitle: 'Sasaran: Banjir RW 04 Desa Citeureup (LP-0248)',
          summarySubtitle: 'Peralatan wajib: 2 Perahu karet, 25 pelampung',
          confirmLabel: 'Ya, tugaskan tim',
          onConfirm: () {},
          onCancel: () {},
        ),
      ],
    );
  }

  // 07 / Pola Respons Lapangan (`20:17109`)
  Widget _build07PolaLapanganSection(TabanaAppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('07 / Pola respons lapangan', style: TabanaTypography.mobileTitle),
        const SizedBox(height: 12),
        if (appState.aiRecommendations.isNotEmpty)
          TabanaAiRecommendationCard(
            recommendation: appState.aiRecommendations.first,
            onApprove: () {
              ref
                  .read(tabanaControllerProvider.notifier)
                  .decideAiRecommendation(
                    appState.aiRecommendations.first.id,
                    approved: true,
                  );
            },
            onModify: () {
              ref
                  .read(tabanaControllerProvider.notifier)
                  .decideAiRecommendation(
                    appState.aiRecommendations.first.id,
                    approved: false,
                    manualPriority: PriorityLevel.tinggi,
                  );
            },
          ),
        const SizedBox(height: 16),
        const TabanaReportStepper(currentStep: 1),
        const SizedBox(height: 16),
        TabanaSituationMap(
          reports: appState.reports,
          shelters: appState.shelters,
        ),
        const SizedBox(height: 16),
        const TabanaEmptyState(),
        const SizedBox(height: 16),
        const TabanaSkeletonCard(),
      ],
    );
  }
}
