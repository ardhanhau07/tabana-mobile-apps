import 'dart:io';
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
import '../../../core/widgets/tabana_inputs.dart';
import '../../../core/widgets/tabana_navigation.dart';
import '../../../core/widgets/tabana_patterns.dart';
import 'pengelola_profile_screen.dart';

/// Alur Lengkap Mobile Pengelola Tempat Evakuasi sesuai Figma:
/// - Beranda (`28:14097`): Informasi posko, tombol Riwayat Perubahan, Perbarui Data, Lapor Kondisi, Catat Warga, & daftar warga
/// - Laporan Tempat Evakuasi (`28:14262`): OpenStreetMap lokasi posko, Kondisi (Kerusakan/Kekurangan/Kelebihan), Jenis kebutuhan (SDM/SDA/Fasilitas/Kapasitas), Foto, Deskripsi
/// - Catat Warga (`28:14791`): Kartu kapasitas 87 / 120, konfirmasi pencatatan, tombol `Tambah Warga`, pencarian warga, & daftar keluar/masuk
/// - Tambah Warga Baru / Warga Evakuasi (`196:3626`): Isian warga (Nama lengkap, Nomor KTP, Foto warga), tombol `Tambah warga` ke daftar sementara (`2 warga ditambahkan`), dan `Simpan data`
/// - Peringatan & Sinkron (`28:14606`): Kartu peringatan dini `Potensi banjir meningkat` (`Siaga 3`), `Status sinkronisasi` (`2 menunggu`), daftar belum tersinkron, & tombol `Sinkronkan sekarang`
/// - Riwayat Perubahan (`28:14527`): Ringkasan data terakhir & linimasa perubahan posko dengan indikator ceklis hijau
class PengelolaMobileShell extends ConsumerStatefulWidget {
  const PengelolaMobileShell({super.key});

  @override
  ConsumerState<PengelolaMobileShell> createState() =>
      _PengelolaMobileShellState();
}

class _PengelolaMobileShellState extends ConsumerState<PengelolaMobileShell> {
  int _bottomNavIndex =
      0; // 0: Beranda, 1: Tempat, 2: Catat Warga, 3: Peringatan, 4: Profil
  String _activeSubPage =
      'beranda'; // 'beranda' | 'perbarui_data' | 'lapor_kondisi' | 'catat_warga' | 'tambah_warga_baru' | 'riwayat_perubahan'

  String _berandaSearchQuery = '';
  String _catatWargaSearchQuery = '';

  // State untuk Laporan Tempat Evakuasi (Node 28:14262)
  String _selectedConditionType =
      'Kekurangan'; // 'Kerusakan' | 'Kekurangan' | 'Kelebihan'
  String _selectedNeedCategory =
      'SDA'; // 'SDM' | 'SDA' | 'Fasilitas' | 'Kapasitas'
  final _shelterReportDescCtrl = TextEditingController(
    text: 'Persediaan air bersih menipis.',
  );
  TabanaPhotoSelectionResult? _shelterReportPhoto;

  // State untuk Tambah Warga Baru / Warga Evakuasi (Node 196:3626)
  final _newResidentNameCtrl = TextEditingController();
  final _newResidentNikCtrl = TextEditingController();
  TabanaPhotoSelectionResult? _newResidentPhoto;
  List<({String fullName, String nik, String ageGroup, String condition})>
  _stagedNewResidents = [
    (
      fullName: 'Budi Santoso',
      nik: '3204120901880002',
      ageGroup: 'Dewasa',
      condition: 'Sehat',
    ),
    (
      fullName: 'Rina Wati',
      nik: '3204124506930004',
      ageGroup: 'Dewasa',
      condition: 'Sehat',
    ),
  ];

  @override
  void dispose() {
    _shelterReportDescCtrl.dispose();
    _newResidentNameCtrl.dispose();
    _newResidentNikCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(tabanaControllerProvider);

    Widget body;
    if (_activeSubPage == 'perbarui_data') {
      body = _buildUpdateShelterDataScreen(appState);
    } else if (_activeSubPage == 'lapor_kondisi') {
      body = _buildReportShelterConditionScreen(appState);
    } else if (_activeSubPage == 'tambah_warga_baru') {
      body = _buildTambahWargaBaruScreen(appState);
    } else if (_activeSubPage == 'riwayat_perubahan') {
      body = _buildRiwayatPerubahanScreen(appState);
    } else {
      body = switch (_bottomNavIndex) {
        0 => _buildPengelolaBeranda(appState),
        1 => _buildShelterFacilitiesDetail(appState),
        2 => _buildCatatWargaScreen(appState),
        3 => _buildPeringatanDanSinkronScreen(appState),
        _ => PengelolaProfileScreen(
          onOpenShelters: () => setState(() => _bottomNavIndex = 1),
          onOpenHistory: () =>
              setState(() => _activeSubPage = 'riwayat_perubahan'),
          onOpenSync: () => setState(() => _bottomNavIndex = 3),
        ),
      };
    }

    return Column(
      children: [
        Expanded(child: body),
        if (_activeSubPage == 'beranda')
          TabanaBottomNav(
            currentIndex: _bottomNavIndex,
            onTap: (index) => setState(() => _bottomNavIndex = index),
            items: [
              const TabanaBottomNavItem(
                label: 'Beranda',
                icon: LucideIcons.home,
              ),
              const TabanaBottomNavItem(
                label: 'Tempat',
                icon: LucideIcons.clipboardList,
              ),
              const TabanaBottomNavItem(
                label: 'Catat Warga',
                icon: LucideIcons.users,
                isCenterAction: true,
              ),
              const TabanaBottomNavItem(
                label: 'Peringatan',
                icon: LucideIcons.bell,
              ),
              const TabanaBottomNavItem(
                label: 'Profil',
                icon: LucideIcons.user,
              ),
            ],
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. BERANDA PENGELOLA TEMPAT EVAKUASI (Node `28:14097` + Tombol Riwayat Perubahan)
  // ---------------------------------------------------------------------------
  Widget _buildPengelolaBeranda(TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final shelter = appState.shelters.first;
    final filteredResidents = appState.residents.where((r) {
      if (_berandaSearchQuery.isEmpty) return true;
      return r.fullName.toLowerCase().contains(
        _berandaSearchQuery.toLowerCase(),
      );
    }).toList();

    return Column(
      children: [
        // Kepala Aplikasi (Node 28:14104) — Dirapikan dari ClipRRect sampai Column
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/logo_tabana.png',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'tabana',
                      style: TabanaTypography.mobileSubtitle.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'PENGELOLA EVAKUASI • ${appState.formattedCurrentDate}',
                      style: TabanaTypography.overlineSection.copyWith(
                        fontSize: 9.5,
                        letterSpacing: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TabanaConnectionChip(
                mode: appState.connectionMode,
                onTap: () {
                  final next = switch (appState.connectionMode) {
                    ConnectionMode.online => ConnectionMode.offline,
                    ConnectionMode.offline => ConnectionMode.bluetooth,
                    ConnectionMode.bluetooth => ConnectionMode.online,
                  };
                  controller.setConnectionMode(next);
                },
              ),
            ],
          ),
        ),
        // Konten Utama (Node 28:14111)
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Area kelola Anda',
                          style: TabanaTypography.mobileTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Data tersimpan terakhir · 09.30 WIB (${shelter.syncState.label})',
                          style: TabanaTypography.mobileCaption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Tombol Riwayat Perubahan di Beranda Pengelola (Permintaan #11)
                  GestureDetector(
                    onTap: () =>
                        setState(() => _activeSubPage = 'riwayat_perubahan'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: TabanaColors.brandSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: TabanaColors.brandPrimary.withValues(
                            alpha: 0.35,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.history,
                            size: 14,
                            color: TabanaColors.brandDarkText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Riwayat perubahan',
                            style: TabanaTypography.mobileCaption.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: TabanaColors.brandDarkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Kartu Informasi Tempat Evakuasi SDN Dayeuhkolot (Node 196:3486)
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
                        const Icon(
                          LucideIcons.home,
                          size: 20,
                          color: TabanaColors.brandPrimary,
                        ),
                        TabanaShelterStatusBadge(status: shelter.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(shelter.name, style: TabanaTypography.mobileSubtitle),
                    const SizedBox(height: 4),
                    Text(
                      '${shelter.distanceLabel} • ${shelter.currentOccupancy} / ${shelter.capacity} penghuni (${shelter.vulnerableCount} rentan)',
                      style: TabanaTypography.mobileCaption,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.droplets,
                          size: 16,
                          color: TabanaColors.infoPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Air bersih • Toilet • Pos medis • Dapur umum',
                            style: TabanaTypography.mobileCaption.copyWith(
                              color: TabanaColors.neutralText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3 Tombol Aksi Cepat: Perbarui Data | Lapor Kondisi | Catat Warga (Node 28:14166)
              Row(
                children: [
                  Expanded(
                    child: _buildQuickActionTile(
                      icon: LucideIcons.edit3,
                      label: 'Perbarui Data',
                      onTap: () =>
                          setState(() => _activeSubPage = 'perbarui_data'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildQuickActionTile(
                      icon: LucideIcons.clipboardCheck,
                      label: 'Lapor Kondisi',
                      onTap: () =>
                          setState(() => _activeSubPage = 'lapor_kondisi'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildQuickActionTile(
                      icon: LucideIcons.users,
                      label: 'Catat Warga',
                      onTap: () => setState(() => _bottomNavIndex = 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Kepala Daftar Warga di Beranda (tanpa tombol Tambah Warga di sini karena berada di halaman Catat Warga sesuai Permintaan #8)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Daftar warga (${appState.residents.length})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TabanaTypography.dashboardSubsection,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _bottomNavIndex = 2),
                    child: Text(
                      'Kelola di Catat Warga →',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TabanaTypography.mobileCaption.copyWith(
                        color: TabanaColors.brandDarkText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TabanaTextField(
                label: 'Cari warga terdaftar',
                hintText: 'Ketik nama warga (mis. Rina, Budi)...',
                prefixIcon: LucideIcons.search,
                onChanged: (v) => setState(() => _berandaSearchQuery = v),
              ),
              const SizedBox(height: 12),

              // Baris Warga Keluar / Masuk
              for (final resident in filteredResidents) ...[
                _buildResidentListRow(resident, controller),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 74,
        decoration: BoxDecoration(
          color: TabanaColors.neutralSurface,
          borderRadius: TabanaRadius.borderInput,
          border: Border.all(color: TabanaColors.neutralBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: TabanaColors.brandPrimary),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TabanaTypography.escalationLabel.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResidentListRow(
    ShelterResident resident,
    TabanaController controller, {
    bool highlightFirst = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderInput,
        border: Border.all(
          color: highlightFirst
              ? TabanaColors.priorityLow
              : TabanaColors.neutralBorder,
          width: highlightFirst ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: highlightFirst
                  ? TabanaColors.priorityLowSoft
                  : TabanaColors.neutralBackground,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              resident.initials,
              style: TabanaTypography.mobileCaption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: highlightFirst
                    ? TabanaColors.priorityLowText
                    : TabanaColors.neutralTextSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resident.fullName,
                  style: TabanaTypography.dashboardBody.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  resident.lastUpdatedLabel.isNotEmpty
                      ? resident.lastUpdatedLabel
                      : (resident.isInside ? 'Di dalam' : 'Sudah keluar'),
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 12,
                    color: resident.isInside
                        ? TabanaColors.priorityLowText
                        : TabanaColors.neutralTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 86,
            height: 44,
            child: TabanaButton(
              label: resident.isInside ? 'Keluar' : 'Masuk',
              variant: resident.isInside
                  ? TabanaButtonVariant.sekunder
                  : TabanaButtonVariant.primer,
              size: TabanaControlSize.seluler,
              onPressed: () {
                controller.toggleResidentCheckIn(resident.id);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. HALAMAN PELAPORAN TEMPAT PENGELOLA EVAKUASI (Node `28:14262`) — Permintaan #7
  // ---------------------------------------------------------------------------
  Widget _buildReportShelterConditionScreen(TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final shelter = appState.shelters.first;

    return Column(
      children: [
        // Kepala halaman (Node 28:14269)
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _activeSubPage = 'beranda'),
                child: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Laporan tempat',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
              TabanaConnectionChip(
                mode: appState.connectionMode,
                onTap: () {
                  final next = switch (appState.connectionMode) {
                    ConnectionMode.online => ConnectionMode.offline,
                    ConnectionMode.offline => ConnectionMode.bluetooth,
                    ConnectionMode.bluetooth => ConnectionMode.online,
                  };
                  controller.setConnectionMode(next);
                },
              ),
            ],
          ),
        ),
        // Isi Formulir Laporan Tempat (Node 28:14276)
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            children: [
              // Konteks tempat (Node 28:14277)
              Text(
                'Area kelola Anda · Dayeuhkolot',
                style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text('SDN Dayeuhkolot 08', style: TabanaTypography.mobileSubtitle),
              const SizedBox(height: 12),

              // Bagian Lokasi * dengan OpenMaps API (Node 28:14280)
              Text(
                'Lokasi *',
                style: TabanaTypography.dashboardBody.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              TabanaSituationMap(
                reports: const [],
                shelters: [shelter],
                height: 112,
                centerLat: shelter.latitude,
                centerLng: shelter.longitude,
                initialZoom: 15.0,
                showIncidentPins: false,
              ),
              const SizedBox(height: 6),
              Text(
                'Jl. Raya Dayeuhkolot No. 12 · lokasi terisi',
                style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 14),

              // Bagian Kondisi * (Node 28:14292): Kerusakan | Kekurangan | Kelebihan
              Text(
                'Kondisi *',
                style: TabanaTypography.dashboardBody.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final item in [
                    'Kerusakan',
                    'Kekurangan',
                    'Kelebihan',
                  ]) ...[
                    if (item != 'Kerusakan') const SizedBox(width: 8),
                    Expanded(
                      child: _buildSelectableOptionChip(
                        label: item,
                        isSelected: _selectedConditionType == item,
                        onTap: () =>
                            setState(() => _selectedConditionType = item),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              // Bagian Jenis kebutuhan * (Node 28:14301): SDM | SDA | Fasilitas | Kapasitas
              Text(
                'Jenis kebutuhan *',
                style: TabanaTypography.dashboardBody.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final need in [
                    'SDM',
                    'SDA',
                    'Fasilitas',
                    'Kapasitas',
                  ]) ...[
                    if (need != 'SDM') const SizedBox(width: 8),
                    Expanded(
                      child: _buildSelectableOptionChip(
                        label: need,
                        isSelected: _selectedNeedCategory == need,
                        onTap: () =>
                            setState(() => _selectedNeedCategory = need),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              // Bagian Foto (opsional) (Node 28:14312)
              Text(
                'Foto (opsional)',
                style: TabanaTypography.dashboardBody.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () async {
                  final picked = await TabanaPhotoPickerModal.show(
                    context,
                    category: 'Posko-$_selectedConditionType',
                  );
                  if (picked != null) {
                    setState(() => _shelterReportPhoto = picked);
                  }
                },
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: TabanaColors.neutralSurface,
                    borderRadius: TabanaRadius.borderInput,
                    border: Border.all(
                      color: _shelterReportPhoto != null
                          ? TabanaColors.brandPrimary
                          : TabanaColors.neutralBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _shelterReportPhoto != null
                            ? LucideIcons.checkCircle2
                            : LucideIcons.camera,
                        size: 18,
                        color: _shelterReportPhoto != null
                            ? TabanaColors.brandPrimary
                            : TabanaColors.neutralTextSecondary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _shelterReportPhoto != null
                              ? '${_shelterReportPhoto!.fileName} (${_shelterReportPhoto!.sourceLabel})'
                              : 'Pilih atau ambil foto',
                          style: TabanaTypography.dashboardBody.copyWith(
                            color: _shelterReportPhoto != null
                                ? TabanaColors.neutralText
                                : TabanaColors.neutralTextSecondary,
                            fontWeight: _shelterReportPhoto != null
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Bagian Deskripsi (opsional) (Node 28:14317)
              TabanaTextField(
                label: 'Deskripsi (opsional)',
                controller: _shelterReportDescCtrl,
                hintText: 'Persediaan air bersih menipis.',
                maxLines: 2,
              ),
            ],
          ),
        ),
        // Aksi Bawah: Kirim laporan (Node 28:14321)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(top: BorderSide(color: TabanaColors.neutralBorder)),
          ),
          child: TabanaButton(
            label: 'Kirim laporan',
            fullWidth: true,
            onPressed: () async {
              await controller.submitShelterConditionReport(
                conditionType: _selectedConditionType,
                needCategory: _selectedNeedCategory,
                description: _shelterReportDescCtrl.text.trim(),
              );
              if (mounted) {
                setState(() => _activeSubPage = 'beranda');
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSelectableOptionChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? TabanaColors.brandSoft
              : TabanaColors.neutralSurface,
          borderRadius: TabanaRadius.borderInput,
          border: Border.all(
            color: isSelected
                ? TabanaColors.brandPrimary
                : TabanaColors.neutralBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TabanaTypography.mobileCaption.copyWith(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? TabanaColors.brandDarkText
                : TabanaColors.neutralText,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. HALAMAN CATAT WARGA (Node `28:14791`) — Permintaan #8
  //    Di sini terdapat button `Tambah Warga` sesuai desain Figma!
  // ---------------------------------------------------------------------------
  Widget _buildCatatWargaScreen(TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final shelter = appState.shelters.first;
    final filteredResidents = appState.residents.where((r) {
      if (_catatWargaSearchQuery.isEmpty) return true;
      return r.fullName.toLowerCase().contains(
        _catatWargaSearchQuery.toLowerCase(),
      );
    }).toList();

    return Column(
      children: [
        // Kepala halaman (Node 28:14798)
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _activeSubPage = 'beranda';
                  _bottomNavIndex = 0;
                }),
                child: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Catat warga', style: TabanaTypography.mobileTitle),
              ),
            ],
          ),
        ),
        // Isi Halaman (Node 28:14802)
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            children: [
              // Kartu Kapasitas 87 / 120 penghuni + Tersedia + Progress Bar (Node 28:14803)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TabanaColors.neutralSurface,
                  borderRadius: TabanaRadius.borderCard,
                  border: Border.all(color: TabanaColors.neutralBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${shelter.currentOccupancy} / ${shelter.capacity} penghuni',
                          style: TabanaTypography.mobileSubtitle,
                        ),
                        TabanaShelterStatusBadge(status: shelter.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (shelter.currentOccupancy / shelter.capacity)
                            .clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: TabanaColors.neutralMuted,
                        color: TabanaColors.priorityLow,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tersimpan di perangkat · ${appState.formattedCurrentTimeWib}',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Banner Konfirmasi Pencatatan Hijau (Node 28:14812)
              if (appState.lastResidentActionBanner != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: TabanaColors.priorityLowSoft,
                    borderRadius: TabanaRadius.borderInput,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        LucideIcons.checkCircle2,
                        size: 18,
                        color: TabanaColors.priorityLow,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          appState.lastResidentActionBanner!,
                          style: TabanaTypography.mobileCaption.copyWith(
                            color: TabanaColors.priorityLowText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Header Daftar warga + Button `Tambah Warga` (Node 196:3509 & 196:3501)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daftar warga',
                    style: TabanaTypography.dashboardBody.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        setState(() => _activeSubPage = 'tambah_warga_baru'),
                    child: Container(
                      height: 43,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: TabanaColors.brandSoft,
                        borderRadius: TabanaRadius.borderInput,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Tambah Warga',
                        style: TabanaTypography.escalationLabel.copyWith(
                          color: TabanaColors.brandDarkText,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Input Cari Warga (Node 28:14816)
              SizedBox(
                height: 48,
                child: TextField(
                  onChanged: (v) => setState(() => _catatWargaSearchQuery = v),
                  style: TabanaTypography.dashboardBody,
                  decoration: InputDecoration(
                    hintText: 'Cari Warga',
                    hintStyle: TabanaTypography.dashboardBody.copyWith(
                      color: TabanaColors.neutralTextDisabled,
                    ),
                    prefixIcon: const Icon(
                      LucideIcons.search,
                      size: 18,
                      color: TabanaColors.neutralTextSecondary,
                    ),
                    filled: true,
                    fillColor: TabanaColors.neutralSurface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: TabanaRadius.borderInput,
                      borderSide: BorderSide(color: TabanaColors.neutralBorder),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: TabanaRadius.borderInput,
                      borderSide: BorderSide(
                        color: TabanaColors.brandPrimary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Daftar warga keluar / masuk (Node 28:14819..14849)
              for (var i = 0; i < filteredResidents.length; i++) ...[
                _buildResidentListRow(
                  filteredResidents[i],
                  controller,
                  highlightFirst: i == 0,
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. HALAMAN TAMBAH WARGA BARU / WARGA EVAKUASI (Node `196:3626`) — Permintaan #10
  // ---------------------------------------------------------------------------
  Widget _buildTambahWargaBaruScreen(TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final shelter = appState.shelters.first;

    return Column(
      children: [
        // Kepala halaman (Node 196:3633)
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _activeSubPage = 'beranda';
                  _bottomNavIndex = 2;
                }),
                child: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Warga evakuasi',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
            ],
          ),
        ),
        // Konten Utama (Node 196:3637)
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              // 87 dari 120 warga + Tersedia (Node 196:3638)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${shelter.currentOccupancy} dari ${shelter.capacity} warga',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 12,
                    ),
                  ),
                  TabanaShelterStatusBadge(status: shelter.status),
                ],
              ),
              const SizedBox(height: 12),
              Text('Tambah warga', style: TabanaTypography.mobileSubtitle),
              const SizedBox(height: 12),

              // Kartu Isian Warga (Node 196:3644)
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
                    TabanaTextField(
                      label: 'Nama lengkap *',
                      controller: _newResidentNameCtrl,
                      hintText: 'Masukkan nama lengkap',
                    ),
                    const SizedBox(height: 14),
                    TabanaTextField(
                      label: 'Nomor KTP',
                      controller: _newResidentNikCtrl,
                      hintText: 'Masukkan 16 digit NIK',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Foto warga',
                      style: TabanaTypography.dashboardBody.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () async {
                        final picked = await TabanaPhotoPickerModal.show(
                          context,
                          category: 'Warga-Evakuasi',
                        );
                        if (picked != null) {
                          setState(() => _newResidentPhoto = picked);
                        }
                      },
                      child: Container(
                        height: 112,
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: TabanaRadius.borderInput,
                          border: Border.all(
                            color: _newResidentPhoto != null
                                ? TabanaColors.brandPrimary
                                : TabanaColors.neutralBorder,
                          ),
                        ),
                        child: _newResidentPhoto != null
                            ? Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child:
                                        (_newResidentPhoto!.localFilePath !=
                                                null &&
                                            File(
                                              _newResidentPhoto!.localFilePath!,
                                            ).existsSync())
                                        ? Image.file(
                                            File(
                                              _newResidentPhoto!.localFilePath!,
                                            ),
                                            width: 76,
                                            height: 76,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.asset(
                                            _newResidentPhoto!.assetPath,
                                            width: 76,
                                            height: 76,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _newResidentPhoto!.fileName,
                                          style: TabanaTypography.dashboardBody
                                              .copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _newResidentPhoto!.fileMeta,
                                          style: TabanaTypography.mobileCaption
                                              .copyWith(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() => _newResidentPhoto = null);
                                    },
                                    icon: const Icon(
                                      LucideIcons.x,
                                      size: 18,
                                      color: TabanaColors.neutralTextSecondary,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: TabanaColors.brandSoft,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      LucideIcons.camera,
                                      size: 18,
                                      color: TabanaColors.brandPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Ambil foto',
                                    style: TabanaTypography.dashboardBody
                                        .copyWith(fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'JPG, PNG • Maksimal 10 MB',
                                    style: TabanaTypography.mobileCaption
                                        .copyWith(fontSize: 12),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pastikan foto warga terlihat jelas.',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Tombol Sekunder: Tambah warga (Node 196:3660)
              TabanaButton(
                label: 'Tambah warga',
                variant: TabanaButtonVariant.sekunder,
                fullWidth: true,
                onPressed: () {
                  final rawName = _newResidentNameCtrl.text.trim();
                  final nameToAdd = rawName.isEmpty ? 'Siti Aminah' : rawName;
                  final nikToAdd = _newResidentNikCtrl.text.trim();
                  setState(() {
                    _stagedNewResidents = [
                      ..._stagedNewResidents,
                      (
                        fullName: nameToAdd,
                        nik: nikToAdd.isEmpty
                            ? 'RT 03 / RW 04 Citeureup'
                            : 'NIK $nikToAdd',
                        ageGroup: 'Dewasa',
                        condition: 'Sehat',
                      ),
                    ];
                    _newResidentNameCtrl.clear();
                    _newResidentNikCtrl.clear();
                    _newResidentPhoto = null;
                  });
                  controller.showToast(
                    '$nameToAdd ditambahkan ke daftar sementara.',
                    type: 'info',
                  );
                },
              ),
              const SizedBox(height: 16),

              // Daftar warga ditambahkan (Node 196:3662)
              Text(
                '${_stagedNewResidents.length} warga ditambahkan',
                style: TabanaTypography.mobileCaption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < _stagedNewResidents.length; i++) ...[
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: TabanaColors.neutralSurface,
                    borderRadius: TabanaRadius.borderInput,
                    border: Border.all(color: TabanaColors.neutralBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _stagedNewResidents[i].fullName,
                        style: TabanaTypography.dashboardBody.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _stagedNewResidents.removeAt(i);
                          });
                        },
                        child: const Icon(
                          LucideIcons.x,
                          size: 16,
                          color: TabanaColors.neutralTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        // Aksi Bawah: Simpan data (Node 196:3668)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(top: BorderSide(color: TabanaColors.neutralBorder)),
          ),
          child: TabanaButton(
            label: 'Simpan data',
            fullWidth: true,
            onPressed: () {
              final pendingInputName = _newResidentNameCtrl.text.trim();
              final batch = [..._stagedNewResidents];
              if (pendingInputName.isNotEmpty) {
                batch.add((
                  fullName: pendingInputName,
                  nik: _newResidentNikCtrl.text.trim(),
                  ageGroup: 'Dewasa',
                  condition: 'Sehat',
                ));
              }
              controller.addShelterResidentsBatch(batch);
              _newResidentNameCtrl.clear();
              _newResidentNikCtrl.clear();
              setState(() {
                _activeSubPage = 'beranda';
                _bottomNavIndex = 2;
              });
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 5. HALAMAN PERINGATAN & SINKRON PENGELOLA (Node `28:14606`) — Permintaan #9
  // ---------------------------------------------------------------------------
  Widget _buildPeringatanDanSinkronScreen(TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final shelter = appState.shelters.first;
    final pendingPoskoItems = appState.syncQueue
        .where((item) => item.state != SyncState.tersinkron)
        .toList();
    final isOnline = appState.connectionMode == ConnectionMode.online;

    return Column(
      children: [
        // Kepala halaman (Node 28:14613)
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _bottomNavIndex = 0),
                child: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Peringatan & sinkron',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
              TabanaConnectionChip(
                mode: appState.connectionMode,
                onTap: () {
                  final next = switch (appState.connectionMode) {
                    ConnectionMode.online => ConnectionMode.offline,
                    ConnectionMode.offline => ConnectionMode.bluetooth,
                    ConnectionMode.bluetooth => ConnectionMode.online,
                  };
                  controller.setConnectionMode(next);
                },
              ),
            ],
          ),
        ),
        // Konten Utama (Node 28:14620)
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            children: [
              // Konteks tempat (Node 28:14621)
              Text(
                'Area kelola Anda · Dayeuhkolot',
                style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text('SDN Dayeuhkolot 08', style: TabanaTypography.mobileSubtitle),
              const SizedBox(height: 12),

              // Kartu Peringatan Dini: Potensi banjir meningkat + Siaga 3 (Node 28:14624)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TabanaColors.brandSoft,
                  borderRadius: TabanaRadius.borderCard,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Potensi banjir meningkat',
                            style: TabanaTypography.dashboardBody.copyWith(
                              fontWeight: FontWeight.w600,
                              color: TabanaColors.brandDarkText,
                            ),
                          ),
                        ),
                        const TabanaEscalationBadge(
                          level: EscalationLevel.siaga3,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Dayeuhkolot · BPBD, 09.20 WIB\nBerlaku hingga 18.00 WIB.',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 12,
                        color: TabanaColors.neutralText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Siapkan ruang aman, cek jalur keluar, dan amankan stok air bersih.',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: TabanaColors.brandDarkText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Kepala bagian Status sinkronisasi + 2 menunggu (Node 28:14632)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Status sinkronisasi',
                    style: TabanaTypography.dashboardBody.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${pendingPoskoItems.length} menunggu',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: TabanaColors.brandDarkText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Kartu Data lokal belum terkirim (Node 28:14635)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TabanaColors.neutralSurface,
                  borderRadius: TabanaRadius.borderCard,
                  border: Border.all(color: TabanaColors.neutralBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const TabanaSyncBadge(state: SyncState.belumTersinkron),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (pendingPoskoItems.isEmpty)
                      Text(
                        'Tidak ada laporan tertunda di perangkat.',
                        style: TabanaTypography.mobileCaption,
                      )
                    else
                      for (var i = 0; i < pendingPoskoItems.length; i++) ...[
                        if (i > 0) const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                pendingPoskoItems[i].title,
                                style: TabanaTypography.mobileCaption.copyWith(
                                  color: TabanaColors.neutralText,
                                ),
                              ),
                            ),
                            Text(
                              pendingPoskoItems[i].timestampLabel
                                  .split('•')
                                  .first
                                  .trim(),
                              style: TabanaTypography.mobileCaption.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    const SizedBox(height: 8),
                    Text(
                      'Tersimpan di perangkat; belum diterima server.',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Kartu Data sudah tersinkron (Node 28:14648)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TabanaColors.neutralSurface,
                  borderRadius: TabanaRadius.borderCard,
                  border: Border.all(color: TabanaColors.neutralBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Data tempat',
                          style: TabanaTypography.dashboardBody.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const TabanaSyncBadge(state: SyncState.tersinkron),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${shelter.currentOccupancy} / ${shelter.capacity} penghuni · diterima server 09.30 WIB via Internet.',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Aksi Bawah: Sinkronkan sekarang (Node 28:14655)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(top: BorderSide(color: TabanaColors.neutralBorder)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () {
                  controller.flushSyncQueue();
                },
                child: Container(
                  height: 48,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isOnline
                        ? TabanaColors.brandPrimary
                        : TabanaColors.neutralMuted,
                    borderRadius: TabanaRadius.borderInput,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    appState.isSyncing
                        ? 'Menyinkronkan...'
                        : 'Sinkronkan sekarang',
                    style: TabanaTypography.mobileBody.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isOnline
                          ? Colors.white
                          : TabanaColors.neutralTextDisabled,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isOnline
                    ? 'Terhubung ke Internet. Ketuk untuk mengirim antrean ke server.'
                    : 'Internet terputus. Bluetooth aktif, menunggu koneksi.',
                textAlign: TextAlign.center,
                style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 6. HALAMAN RIWAYAT PERUBAHAN PENGELOLA (Node `28:14527`) — Permintaan #11
  // ---------------------------------------------------------------------------
  Widget _buildRiwayatPerubahanScreen(TabanaAppState appState) {
    final shelter = appState.shelters.first;

    return Column(
      children: [
        // Kepala halaman (Node 28:14534)
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _activeSubPage = 'beranda'),
                child: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Riwayat perubahan',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
            ],
          ),
        ),
        // Isi Halaman (Node 28:14538)
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            children: [
              // Konteks tempat (Node 28:14539)
              Text(
                'Area kelola Anda · Dayeuhkolot',
                style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text('SDN Dayeuhkolot 08', style: TabanaTypography.mobileSubtitle),
              const SizedBox(height: 12),

              // Ringkasan data terakhir (Node 28:14542)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TabanaColors.neutralSurface,
                  borderRadius: TabanaRadius.borderCard,
                  border: Border.all(color: TabanaColors.neutralBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Data terakhir: ${shelter.currentOccupancy} / ${shelter.capacity} penghuni',
                          style: TabanaTypography.dashboardBody.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TabanaSyncBadge(state: SyncState.tersinkron),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Diterima server · 09.30 WIB via Internet',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Kepala tanggal (Node 28:14549)
              Text(
                'Hari ini · ${appState.formattedCurrentDate}',
                style: TabanaTypography.mobileCaption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),

              // Linimasa perubahan dengan ceklis hijau 28px (Node 28:14550)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TabanaColors.neutralSurface,
                  borderRadius: TabanaRadius.borderCard,
                  border: Border.all(color: TabanaColors.neutralBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (
                      var i = 0;
                      i < appState.shelterChangeLogs.length;
                      i++
                    ) ...[
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: 28,
                              child: Column(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: const BoxDecoration(
                                      color: TabanaColors.priorityLow,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      LucideIcons.check,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (i < appState.shelterChangeLogs.length - 1)
                                    Expanded(
                                      child: Container(
                                        width: 2,
                                        color: TabanaColors.priorityLow,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      i < appState.shelterChangeLogs.length - 1
                                      ? 16
                                      : 0,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      appState.shelterChangeLogs[i].title,
                                      style: TabanaTypography.dashboardBody
                                          .copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      appState
                                          .shelterChangeLogs[i]
                                          .timeAndActor,
                                      style: TabanaTypography.mobileCaption
                                          .copyWith(fontSize: 12),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      appState.shelterChangeLogs[i].detail,
                                      style: TabanaTypography.mobileCaption
                                          .copyWith(
                                            fontSize: 12,
                                            color: TabanaColors.neutralText,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 7. SUB-LAYAR: PERBARUI DATA FASILITAS & KAPASITAS POSKO
  // ---------------------------------------------------------------------------
  Widget _buildUpdateShelterDataScreen(TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final shelter = appState.shelters.first;

    return Column(
      children: [
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _activeSubPage = 'beranda'),
                child: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Perbarui Data Posko',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TabanaTextField(
                label: 'Nama Tempat Evakuasi',
                hintText: shelter.name,
              ),
              const SizedBox(height: 16),
              TabanaTextField(
                label: 'Kapasitas Maksimum (Jiwa)',
                hintText: '${shelter.capacity}',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              const TabanaTextField(
                label: 'Kebutuhan Logistik Mendesak',
                hintText:
                    'Air bersih 500 liter, selimut tambahan (20 buah), makanan bayi',
                maxLines: 3,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(top: BorderSide(color: TabanaColors.neutralBorder)),
          ),
          child: TabanaButton(
            label: 'Simpan Pembaruan Posko',
            leadingIcon: LucideIcons.check,
            fullWidth: true,
            onPressed: () {
              controller.showToast(
                'Data kapasitas & fasilitas ${shelter.name} berhasil diperbarui.',
              );
              setState(() => _activeSubPage = 'beranda');
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShelterFacilitiesDetail(TabanaAppState appState) {
    final shelter = appState.shelters.first;

    return Column(
      children: [
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Detail Fasilitas & Logistik',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
              TabanaShelterStatusBadge(status: shelter.status),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(shelter.name, style: TabanaTypography.mobileTitle),
              const SizedBox(height: 4),
              Text(shelter.address, style: TabanaTypography.mobileCaption),
              const SizedBox(height: 16),
              for (final entry in shelter.facilities.entries) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: TabanaColors.neutralSurface,
                    borderRadius: TabanaRadius.borderInput,
                    border: Border.all(color: TabanaColors.neutralBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style: TabanaTypography.dashboardBody.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        entry.value,
                        style: TabanaTypography.mobileCaption.copyWith(
                          color: TabanaColors.priorityLowText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 16),
              Text(
                'Kebutuhan Logistik Mendesak',
                style: TabanaTypography.mobileSubtitle,
              ),
              const SizedBox(height: 8),
              for (final item in shelter.logisticsNeeds) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: TabanaColors.brandSoft,
                    borderRadius: TabanaRadius.borderInput,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.package,
                        size: 16,
                        color: TabanaColors.brandDarkText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item,
                          style: TabanaTypography.mobileCaption.copyWith(
                            color: TabanaColors.brandDarkText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
