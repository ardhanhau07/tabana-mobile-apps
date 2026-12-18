import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/tabana_models.dart';
import '../providers/tabana_providers.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';
import 'tabana_badges.dart';
import 'tabana_button.dart';
import 'tabana_inputs.dart';
import 'tabana_patterns.dart';

/// Formulir Lapor Kejadian 3 Langkah (Node `24:29178`)
/// Digunakan bersama oleh peran Warga/Masyarakat maupun Petugas Lapangan.
class TabanaThreeStepReportForm extends ConsumerStatefulWidget {
  final VoidCallback onCancelOrBackToHome;
  final ValueChanged<bool> onReportSubmitted;

  /// Prasetel jenis bencana saat pengguna mengetuk kartu "Lapor cepat".
  final String? initialCategory;

  const TabanaThreeStepReportForm({
    super.key,
    required this.onCancelOrBackToHome,
    required this.onReportSubmitted,
    this.initialCategory,
  });

  @override
  ConsumerState<TabanaThreeStepReportForm> createState() =>
      _TabanaThreeStepReportFormState();
}

class _TabanaThreeStepReportFormState
    extends ConsumerState<TabanaThreeStepReportForm> {
  int _formStep = 0;
  String _selectedCategory = 'Banjir';
  final _titleController = TextEditingController(text: '');
  final _descController = TextEditingController(text: '');
  final _districtController = TextEditingController(text: '');
  final _addressController = TextEditingController(text: '');
  final _affectedController = TextEditingController(text: '');

  // Nilai parameter dampak spesifik sesuai jenis bencana (Banjir, Tanah Longsor, Kebakaran, Gempa Bumi)
  String _impactMetricValue = '';

  /// Daftar foto kejadian yang dilampirkan (jumlah bebas / tanpa batas).
  final List<TabanaPhotoSelectionResult> _photos = [];

  /// Kebutuhan mendesak tambahan yang diisi sendiri oleh pengguna.
  final _customNeedController = TextEditingController(text: '');
  final List<String> _customNeeds = [];

  final Set<String> _selectedNeeds = {};

  // Pesan validasi isian wajib (ditampilkan setelah pengguna menekan Lanjut).
  String? _titleError;
  String? _descError;
  String? _districtError;
  String? _addressError;
  String? _affectedError;

  /// Daftar kebutuhan mendesak bawaan sesuai jenis bencana yang dipilih.
  List<String> get _categoryNeeds {
    switch (_selectedCategory) {
      case 'Tanah Longsor':
        return const [
          'Evakuasi lansia',
          'Tim SAR',
          'Alat berat ekskavator',
          'Selimut & tenda',
          'Makanan siap saji',
          'Air bersih',
          'Tim medis / P3K',
          'Penerangan darurat',
        ];
      case 'Kebakaran':
        return const [
          'Evakuasi lansia',
          'Unit pemadam & masker',
          'Selimut & tenda',
          'Makanan siap saji',
          'Air bersih',
          'Tim medis / P3K',
          'Pakaian layak',
          'Penerangan darurat',
        ];
      case 'Gempa Bumi':
        return const [
          'Tim SAR',
          'Alat berat ekskavator',
          'Selimut & tenda',
          'Makanan siap saji',
          'Air bersih',
          'Tim medis / P3K',
          'Penerangan darurat',
          'Kebutuhan bayi',
        ];
      case 'Banjir':
      default:
        return const [
          'Evakuasi lansia',
          'Perahu karet',
          'Pompa air',
          'Air bersih',
          'Makanan bayi',
          'Selimut & tenda',
          'Tim medis / P3K',
        ];
    }
  }

  /// Konfigurasi label & opsi parameter dampak berdasarkan jenis bencana yang dipilih
  ({String label, List<String> options, String summaryPrefix})
  get _categoryImpactConfig {
    switch (_selectedCategory) {
      case 'Tanah Longsor':
        return (
          label: 'Cakupan material longsor',
          options: const [
            'Menutup sebagian jalan',
            'Menutup akses jalan utama',
            'Menimbun rumah warga',
            'Longsor susulan aktif',
          ],
          summaryPrefix: 'Cakupan longsor',
        );
      case 'Kebakaran':
        return (
          label: 'Skala api & area terdampak',
          options: const [
            'Api lokal (< 1 Ha)',
            'Api meluas (1–5 Ha)',
            'Dekat permukiman warga',
            'Asap tebal ekstrem',
          ],
          summaryPrefix: 'Skala kebakaran',
        );
      case 'Gempa Bumi':
        return (
          label: 'Tingkat guncangan & kerusakan',
          options: const [
            'Getaran ringan (Retak kecil)',
            'Kerusakan sedang',
            'Bangunan roboh sebagian',
            'Kerusakan parah / Kritis',
          ],
          summaryPrefix: 'Dampak gempa',
        );
      case 'Banjir':
      default:
        return (
          label: 'Tinggi genangan',
          options: const ['20–40 cm', '40–80 cm', '80–120 cm', '> 120 cm'],
          summaryPrefix: 'Tinggi air',
        );
    }
  }

  void _onCategoryChanged(String newCategory) {
    final previousNeeds = _categoryNeeds.toSet();
    setState(() {
      _selectedCategory = newCategory;
      final nextNeeds = _categoryNeeds.toSet();
      _selectedNeeds.removeWhere(
        (need) =>
            previousNeeds.contains(need) &&
            !nextNeeds.contains(need) &&
            !_customNeeds.contains(need),
      );
      final options = _categoryImpactConfig.options;
      if (!options.contains(_impactMetricValue)) {
        _impactMetricValue = options[1];
      }
    });
  }

  /// Tambahkan kebutuhan mendesak yang diketik sendiri oleh pengguna.
  void _addCustomNeed() {
    final value = _customNeedController.text.trim();
    if (value.isEmpty) return;
    if (_selectedNeeds.contains(value) || _customNeeds.contains(value)) {
      _customNeedController.clear();
      return;
    }
    setState(() {
      _customNeeds.add(value);
      _selectedNeeds.add(value);
      _customNeedController.clear();
    });
  }

  void _validateEventStep() {
    setState(() {
      _titleError = _titleController.text.trim().isEmpty
          ? 'Judul ringkas kejadian wajib diisi.'
          : null;
      _descError = _descController.text.trim().isEmpty
          ? 'Kondisi saat ini wajib diisi.'
          : null;
    });
  }

  void _validateLocationStep() {
    final affectedText = _affectedController.text.trim();
    final affected = int.tryParse(affectedText);
    setState(() {
      _districtError = _districtController.text.trim().isEmpty
          ? 'Kecamatan / kawasan wajib diisi.'
          : null;
      _addressError = _addressController.text.trim().isEmpty
          ? 'Patokan alamat / RT & RW wajib diisi.'
          : null;
      _affectedError = affectedText.isEmpty
          ? 'Jumlah warga terdampak wajib diisi.'
          : (affected == null || affected <= 0)
          ? 'Masukkan angka lebih dari 0.'
          : null;
    });
  }

  bool get _isEventStepInvalid => _titleError != null || _descError != null;

  bool get _isLocationStepInvalid =>
      _districtError != null || _addressError != null || _affectedError != null;

  /// Isi Kecamatan & Patokan Alamat dari lokasi perangkat (IP + OpenStreetMap).
  Future<void> _useMyLocation() async {
    final controller = ref.read(tabanaControllerProvider.notifier);
    await controller.refreshUserRealLocation();
    if (!mounted) return;
    final locationState = ref.read(tabanaControllerProvider);
    setState(() {
      _districtController.text = locationState.currentUserLocation;
      _addressController.text = locationState.currentUserLocationDetail;
      _districtError = null;
      _addressError = null;
    });
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCategory;
    if (initial != null && initial.isNotEmpty) {
      _selectedCategory = initial;
    }
  }

  @override
  void dispose() {
    _customNeedController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    _affectedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(tabanaControllerProvider);
    final controller = ref.read(tabanaControllerProvider.notifier);
    final impactCfg = _categoryImpactConfig;
    final currentImpactVal = impactCfg.options.contains(_impactMetricValue)
        ? _impactMetricValue
        : impactCfg.options.first;

    return Column(
      children: [
        // Kepala halaman (Node 24:29185)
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
              GestureDetector(
                onTap: () {
                  if (_formStep > 0) {
                    setState(() => _formStep--);
                  } else {
                    widget.onCancelOrBackToHome();
                  }
                },
                child: const Icon(
                  LucideIcons.arrowLeft,
                  size: 20,
                  color: TabanaColors.neutralText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Lapor Kejadian',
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
        // Isi Formulir
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            children: [
              // Stepper 1. Kejadian -> 2. Lokasi -> 3. Tinjau (Node 24:29192)
              TabanaReportStepper(
                currentStep: _formStep,
                onStepTapped: (step) => setState(() => _formStep = step),
              ),
              const SizedBox(height: 16),
              if (_formStep == 0) ...[
                // TAHAP 1: KEJADIAN & FOTO/VIDEO
                TabanaDropdown<String>(
                  label: 'Jenis kejadian *',
                  value: _selectedCategory,
                  items: const [
                    DropdownMenuItem(value: 'Banjir', child: Text('Banjir')),
                    DropdownMenuItem(
                      value: 'Tanah Longsor',
                      child: Text('Tanah Longsor'),
                    ),
                    DropdownMenuItem(
                      value: 'Kebakaran',
                      child: Text('Kebakaran Hutan / Permukiman'),
                    ),
                    DropdownMenuItem(
                      value: 'Gempa Bumi',
                      child: Text('Gempa Bumi'),
                    ),
                    DropdownMenuItem(value: 'Lainnya', child: Text('Lainnya')),
                  ],
                  onChanged: (val) {
                    if (val != null) _onCategoryChanged(val);
                  },
                ),
                const SizedBox(height: 16),
                TabanaTextField(
                  label: 'Judul ringkas kejadian *',
                  controller: _titleController,
                  hintText: 'Contoh: Banjir Dayeuhkolot RW 04',
                  errorText: _titleError,
                  onChanged: (_) {
                    if (_titleError != null) {
                      setState(() => _titleError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TabanaTextField(
                  label: 'Kondisi saat ini *',
                  controller: _descController,
                  maxLines: 3,
                  hintText:
                      'Ceritakan kondisi bencana saat ini dan kebutuhan darurat warga...',
                  errorText: _descError,
                  onChanged: (_) {
                    if (_descError != null) {
                      setState(() => _descError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TabanaMultiPhotoUpload(
                  label: 'Foto kejadian (bisa lebih dari satu)',
                  photos: _photos,
                  categoryHint: _selectedCategory,
                  onPhotoAdded: (selection) {
                    setState(() => _photos.add(selection));
                    controller.showToast(
                      'Foto "${selection.fileName}" ditambahkan (${_photos.length} foto).',
                      type: 'info',
                    );
                  },
                  onPhotoRemoved: (index) {
                    final removed = _photos[index];
                    setState(() => _photos.removeAt(index));
                    controller.showToast(
                      'Foto "${removed.fileName}" dihapus.',
                      type: 'info',
                    );
                  },
                ),
              ] else if (_formStep == 1) ...[
                // TAHAP 2: LOKASI & TERDAMPAK (Kolom ke-2 menyesuaikan Jenis Bencana)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Lokasi kejadian',
                        style: TabanaTypography.dashboardControl.copyWith(
                          color: TabanaColors.neutralText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: appState.isLocating ? null : _useMyLocation,
                      icon: appState.isLocating
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(LucideIcons.locateFixed, size: 16),
                      label: Text(
                        appState.isLocating
                            ? 'Mengambil lokasi...'
                            : 'Ambil lokasi saya',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TabanaTextField(
                  label: 'Kecamatan / Kawasan *',
                  controller: _districtController,
                  prefixIcon: LucideIcons.mapPin,
                  errorText: _districtError,
                  onChanged: (_) {
                    if (_districtError != null) {
                      setState(() => _districtError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TabanaTextField(
                  label: 'Patokan alamat / RT & RW *',
                  controller: _addressController,
                  errorText: _addressError,
                  helperText:
                      'Titik GPS perangkat otomatis dilampirkan (${appState.currentLatitude.toStringAsFixed(4)}, ${appState.currentLongitude.toStringAsFixed(4)})',
                  onChanged: (_) {
                    if (_addressError != null) {
                      setState(() => _addressError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TabanaTextField(
                        label: 'Warga terdampak *',
                        controller: _affectedController,
                        keyboardType: TextInputType.number,
                        errorText: _affectedError,
                        onChanged: (_) {
                          if (_affectedError != null) {
                            setState(() => _affectedError = null);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TabanaDropdown<String>(
                        label: impactCfg.label,
                        value: currentImpactVal,
                        items: [
                          for (final opt in impactCfg.options)
                            DropdownMenuItem(
                              value: opt,
                              child: Text(opt, overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _impactMetricValue = v);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Kebutuhan mendesak di lokasi ($_selectedCategory)',
                  style: TabanaTypography.dashboardControl.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final need in _categoryNeeds)
                      FilterChip(
                        label: Text(need),
                        selected: _selectedNeeds.contains(need),
                        selectedColor: TabanaColors.brandSoft,
                        checkmarkColor: TabanaColors.brandDarkText,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedNeeds.add(need);
                            } else {
                              _selectedNeeds.remove(need);
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TabanaTextField(
                        label: 'Kebutuhan mendesak lainnya',
                        controller: _customNeedController,
                        hintText:
                            'Contoh: genset, obat-obatan khusus, popok bayi...',
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: TabanaSpacing.mobileControlHeight,
                      child: TabanaButton(
                        label: 'Tambah',
                        leadingIcon: LucideIcons.plus,
                        onPressed: _addCustomNeed,
                      ),
                    ),
                  ],
                ),
                if (_customNeeds.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final need in _customNeeds)
                        InputChip(
                          label: Text(need),
                          backgroundColor: TabanaColors.brandSoft,
                          side: BorderSide(
                            color: TabanaColors.brandPrimary.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          deleteIcon: const Icon(
                            LucideIcons.x,
                            size: 14,
                            color: TabanaColors.brandDarkText,
                          ),
                          onDeleted: () {
                            setState(() {
                              _customNeeds.remove(need);
                              _selectedNeeds.remove(need);
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ] else ...[
                // TAHAP 3: TINJAU & PRA-ANALISIS AI GEMINI / ANTREAN OFFLINE
                Container(
                  padding: const EdgeInsets.all(TabanaSpacing.s16),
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
                            'Ringkasan Laporan Anda',
                            style: TabanaTypography.mobileSubtitle,
                          ),
                          TabanaSyncBadge(
                            state:
                                appState.connectionMode == ConnectionMode.online
                                ? SyncState.tersinkron
                                : SyncState.belumTersinkron,
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _buildReviewRow('Jenis Kejadian', _selectedCategory),
                      const SizedBox(height: 8),
                      _buildReviewRow('Judul Laporan', _titleController.text),
                      const SizedBox(height: 8),
                      _buildReviewRow(
                        'Lokasi',
                        '${_districtController.text} (${_addressController.text})',
                      ),
                      const SizedBox(height: 8),
                      _buildReviewRow(
                        'Dampak Lapangan',
                        '${_affectedController.text} warga • ${impactCfg.summaryPrefix}: $currentImpactVal',
                      ),
                      const SizedBox(height: 8),
                      _buildReviewRow(
                        'Foto Lampiran',
                        _photos.isEmpty
                            ? 'Tidak ada foto dilampirkan'
                            : '${_photos.length} foto • ${_photos.map((photo) => photo.fileName).join(', ')}',
                      ),
                      const SizedBox(height: 8),
                      _buildReviewRow('Kebutuhan', _selectedNeeds.join(', ')),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        // Aksi Bawah (Node 24:29253)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(top: BorderSide(color: TabanaColors.neutralBorder)),
          ),
          child: Row(
            children: [
              if (_formStep > 0) ...[
                TabanaButton(
                  label: 'Kembali',
                  variant: TabanaButtonVariant.sekunder,
                  onPressed: () => setState(() => _formStep--),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: TabanaButton(
                  label: _formStep < 2
                      ? 'Lanjut'
                      : (appState.connectionMode == ConnectionMode.online
                            ? 'Kirim laporan sekarang'
                            : 'Simpan ke antrean offline'),
                  leadingIcon: _formStep == 2 ? LucideIcons.send : null,
                  fullWidth: true,
                  onPressed: () async {
                    if (_formStep == 0) {
                      _validateEventStep();
                      if (_isEventStepInvalid) {
                        controller.showToast(
                          'Lengkapi judul dan kondisi kejadian terlebih dahulu.',
                          type: 'error',
                        );
                        return;
                      }
                      setState(() => _formStep = 1);
                      return;
                    }

                    if (_formStep == 1) {
                      _validateLocationStep();
                      if (_isLocationStepInvalid) {
                        controller.showToast(
                          'Lengkapi lokasi dan jumlah warga terdampak terlebih dahulu.',
                          type: 'error',
                        );
                        return;
                      }
                      setState(() => _formStep = 2);
                      return;
                    }

                    // Tahap 3: validasi ulang seluruh isian wajib sebelum dikirim.
                    _validateEventStep();
                    _validateLocationStep();
                    if (_isEventStepInvalid) {
                      setState(() => _formStep = 0);
                      controller.showToast(
                        'Lengkapi isian wajib (*) pada langkah Kejadian.',
                        type: 'error',
                      );
                      return;
                    }
                    if (_isLocationStepInvalid) {
                      setState(() => _formStep = 1);
                      controller.showToast(
                        'Lengkapi isian wajib (*) pada langkah Lokasi.',
                        type: 'error',
                      );
                      return;
                    }

                    final affected =
                        int.tryParse(_affectedController.text.trim()) ?? 0;
                    await controller.submitDisasterReport(
                      category: _selectedCategory,
                      title: _titleController.text.trim(),
                      description: _descController.text.trim(),
                      district: _districtController.text.trim(),
                      addressDetail: _addressController.text.trim(),
                      affectedCount: affected,
                      waterLevelCm: currentImpactVal,
                      urgentNeeds: _selectedNeeds.toList(),
                    );
                    if (mounted) {
                      widget.onReportSubmitted(
                        appState.connectionMode == ConnectionMode.online,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 115,
          child: Text(label, style: TabanaTypography.mobileCaption),
        ),
        Expanded(
          child: Text(
            value,
            style: TabanaTypography.dashboardBody.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
