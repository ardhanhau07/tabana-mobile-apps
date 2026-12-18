import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../services/real_media_picker_service.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';
import 'tabana_button.dart';

class SelectedIncidentPhoto {
  final String fileName;
  final String fileMeta;
  final String assetPath;
  final String? localFilePath;
  final String? sourceLabel;

  const SelectedIncidentPhoto({
    required this.fileName,
    required this.fileMeta,
    required this.assetPath,
    this.localFilePath,
    this.sourceLabel,
  });
}

/// Input Teks Sistem Desain Tabana (Mendukung Seluler 48px & Dasbor 40px, Fokus & Error)
/// Referensi Figma: Node `20:16257`
class TabanaTextField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final TabanaControlSize size;
  final bool enabled;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Color? fillColor;

  const TabanaTextField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.size = TabanaControlSize.seluler,
    this.enabled = true,
    this.maxLines = 1,
    this.keyboardType,
    this.obscureText = false,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final isMobile = size == TabanaControlSize.seluler;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TabanaTypography.dashboardControl.copyWith(
            color: TabanaColors.neutralText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: TabanaSpacing.s8),
        SizedBox(
          height: maxLines == 1
              ? (isMobile
                    ? TabanaSpacing.mobileControlHeight
                    : TabanaSpacing.dashboardControlHeight)
              : null,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            enabled: enabled,
            maxLines: obscureText ? 1 : maxLines,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style:
                (isMobile
                        ? TabanaTypography.mobileControl
                        : TabanaTypography.dashboardBody)
                    .copyWith(
                      fontWeight: FontWeight.w400,
                      color: enabled
                          ? TabanaColors.neutralText
                          : TabanaColors.neutralTextDisabled,
                    ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle:
                  (isMobile
                          ? TabanaTypography.mobileControl
                          : TabanaTypography.dashboardBody)
                      .copyWith(
                        fontWeight: FontWeight.w400,
                        color: TabanaColors.neutralTextDisabled,
                      ),
              filled: true,
              fillColor: enabled
                  ? (fillColor ?? TabanaColors.neutralSurface)
                  : TabanaColors.neutralMuted,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: maxLines > 1 ? 12 : (isMobile ? 12 : 8),
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(
                      prefixIcon,
                      size: isMobile ? 18 : 16,
                      color: TabanaColors.neutralTextSecondary,
                    )
                  : null,
              suffixIcon: suffixIcon != null
                  ? Icon(
                      suffixIcon,
                      size: isMobile ? 18 : 16,
                      color: TabanaColors.neutralTextSecondary,
                    )
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: TabanaRadius.borderInput,
                borderSide: BorderSide(
                  color: hasError
                      ? TabanaColors.priorityCritical
                      : TabanaColors.neutralBorder,
                  width: hasError ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: TabanaRadius.borderInput,
                borderSide: BorderSide(
                  color: hasError
                      ? TabanaColors.priorityCritical
                      : TabanaColors.brandPrimary,
                  width: 2,
                ),
              ),
              disabledBorder: const OutlineInputBorder(
                borderRadius: TabanaRadius.borderInput,
                borderSide: BorderSide(color: TabanaColors.neutralBorder),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: TabanaSpacing.s6),
          Text(
            errorText!,
            style: TabanaTypography.mobileCaption.copyWith(
              fontSize: 12,
              color: TabanaColors.priorityCritical,
            ),
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: TabanaSpacing.s6),
          Text(
            helperText!,
            style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
          ),
        ],
      ],
    );
  }
}

/// Pilihan Menurun (Dropdown) Sistem Desain Tabana
class TabanaDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? helperText;
  final String? errorText;
  final TabanaControlSize size;

  const TabanaDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.helperText,
    this.errorText,
    this.size = TabanaControlSize.seluler,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final isMobile = size == TabanaControlSize.seluler;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TabanaTypography.dashboardControl.copyWith(
            color: TabanaColors.neutralText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: TabanaSpacing.s8),
        Container(
          height: isMobile
              ? TabanaSpacing.mobileControlHeight
              : TabanaSpacing.dashboardControlHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: onChanged != null
                ? TabanaColors.neutralSurface
                : TabanaColors.neutralMuted,
            borderRadius: TabanaRadius.borderInput,
            border: Border.all(
              color: hasError
                  ? TabanaColors.priorityCritical
                  : TabanaColors.neutralBorder,
              width: hasError ? 2 : 1,
            ),
          ),
          
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              items: items,
              onChanged: onChanged,
              isExpanded: true,
              icon: Icon(
                LucideIcons.chevronDown,
                size: isMobile ? 18 : 16,
                color: TabanaColors.neutralTextSecondary,
              ),
              style: isMobile
                  ? TabanaTypography.mobileControl.copyWith(
                      fontWeight: FontWeight.w400,
                    )
                  : TabanaTypography.dashboardBody,
              dropdownColor: TabanaColors.neutralSurface,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: TabanaSpacing.s6),
          Text(
            errorText!,
            style: TabanaTypography.mobileCaption.copyWith(
              fontSize: 12,
              color: TabanaColors.priorityCritical,
            ),
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: TabanaSpacing.s6),
          Text(
            helperText!,
            style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
          ),
        ],
      ],
    );
  }
}

enum PhotoUploadState { kosong, terunggah, gagal }

/// Hasil Pemilihan Foto (Akses Kamera Asli vs Penyimpanan Internal Asli)
class TabanaPhotoSelectionResult {
  final String fileName;
  final String fileMeta;
  final String assetPath;
  final String sourceLabel;
  final String? localFilePath;
  final int fileSizeBytes;
  final bool exceedsSizeLimit;

  const TabanaPhotoSelectionResult({
    required this.fileName,
    required this.fileMeta,
    required this.assetPath,
    required this.sourceLabel,
    this.localFilePath,
    this.fileSizeBytes = 0,
    this.exceedsSizeLimit = false,
  });
}

class TabanaPhotoPickerModal {
  static Future<TabanaPhotoSelectionResult?> show(
    BuildContext context, {
    String category = 'Banjir',
    String defaultCameraAsset = 'assets/images/foto_banjir.png',
    String defaultStorageAsset = 'assets/images/laporan_banjir_1.png',
    bool showSimulateLargeFileOption = false,
  }) {
    return showModalBottomSheet<TabanaPhotoSelectionResult>(
      context: context,
      backgroundColor: TabanaColors.neutralSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Pilih Sumber Foto',
                  style: TabanaTypography.mobileSubtitle,
                ),
                const SizedBox(height: 4),
                Text(
                  'Buka kamera perangkat asli untuk memotret langsung atau pilih foto dari penyimpanan internal perangkat Anda.',
                  style: TabanaTypography.mobileCaption,
                ),
                const SizedBox(height: 16),
                // Opsi 1: Akses Kamera Asli
                InkWell(
                  borderRadius: TabanaRadius.borderCard,
                  onTap: () async {
                    final result = await RealMediaPickerService.pickFromCamera(
                      category: category,
                      defaultAssetPath: defaultCameraAsset,
                    );
                    if (sheetCtx.mounted) {
                      Navigator.of(sheetCtx).pop(result);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralSurface,
                      borderRadius: TabanaRadius.borderCard,
                      border: Border.all(color: TabanaColors.neutralBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: TabanaColors.brandSoft,
                            borderRadius: BorderRadius.circular(21),
                          ),
                          child: const Icon(
                            LucideIcons.camera,
                            size: 20,
                            color: TabanaColors.brandPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Akses Kamera Perangkat',
                                style: TabanaTypography.dashboardBody.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Ambil foto langsung dari kamera perangkat Anda',
                                style: TabanaTypography.mobileCaption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: TabanaColors.neutralTextSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Opsi 2: Ambil dari Penyimpanan Internal Asli
                InkWell(
                  borderRadius: TabanaRadius.borderCard,
                  onTap: () async {
                    final result =
                        await RealMediaPickerService.pickFromLocalStorage(
                          category: category,
                          defaultAssetPath: defaultStorageAsset,
                        );
                    if (sheetCtx.mounted) {
                      Navigator.of(sheetCtx).pop(result);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralSurface,
                      borderRadius: TabanaRadius.borderCard,
                      border: Border.all(color: TabanaColors.neutralBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: TabanaColors.infoSoft,
                            borderRadius: BorderRadius.circular(21),
                          ),
                          child: const Icon(
                            LucideIcons.folderOpen,
                            size: 20,
                            color: TabanaColors.infoPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ambil dari Penyimpanan Internal',
                                style: TabanaTypography.dashboardBody.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Pilih berkas foto JPG/PNG dari memori internal atau galeri',
                                style: TabanaTypography.mobileCaption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: TabanaColors.neutralTextSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                if (showSimulateLargeFileOption) ...[
                  const SizedBox(height: 10),
                  InkWell(
                    borderRadius: TabanaRadius.borderCard,
                    onTap: () {
                      Navigator.of(sheetCtx).pop(
                        const TabanaPhotoSelectionResult(
                          fileName: 'Foto gagal diunggah',
                          fileMeta: 'Ukuran foto melebihi 10 MB.',
                          assetPath: 'assets/images/ktp_sample.png',
                          sourceLabel: 'Penyimpanan Internal',
                          fileSizeBytes: 12 * 1024 * 1024,
                          exceedsSizeLimit: true,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: TabanaColors.priorityCriticalSoft,
                        borderRadius: TabanaRadius.borderCard,
                        border: Border.all(
                          color: TabanaColors.priorityCritical,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.imageOff,
                            size: 18,
                            color: TabanaColors.priorityCriticalText,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Simulasi Foto > 10 MB (Uji Status Foto Invalid)',
                              style: TabanaTypography.mobileCaption.copyWith(
                                color: TabanaColors.priorityCriticalText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Area Unggah Foto Lapangan Tabana (Kosong, Terunggah, & Gagal Unggah)
/// Referensi Figma: Node `20:16257`, `174:3081`, `174:3181`, `174:3241`
class TabanaPhotoUpload extends StatelessWidget {
  final String label;
  final PhotoUploadState state;
  final String fileName;
  final String fileMeta;
  final String assetPath;
  final String? localFilePath;
  final VoidCallback? onTapAction;
  final ValueChanged<TabanaPhotoSelectionResult>? onPhotoSelected;
  final VoidCallback? onRemove;
  final String categoryHint;
  final String emptyTitle;
  final String emptySubtitle;
  final String errorSubtitle;
  final String? helperText;

  const TabanaPhotoUpload({
    super.key,
    this.label = 'Foto kejadian',
    required this.state,
    this.fileName = 'banjir-dayeuhkolot.jpg',
    this.fileMeta = '2,4 MB • Siap dikirim',
    this.assetPath = 'assets/images/foto_banjir.png',
    this.localFilePath,
    this.onTapAction,
    this.onPhotoSelected,
    this.onRemove,
    this.categoryHint = 'Banjir',
    this.emptyTitle = 'Ambil foto atau pilih dari galeri',
    this.emptySubtitle = 'JPG atau PNG • Maks. 5 MB • Tersimpan luring',
    this.errorSubtitle = 'Ukuran berkas melebihi 5 MB. Pilih foto lain.',
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    final isError = state == PhotoUploadState.gagal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TabanaTypography.dashboardBody.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: TabanaSpacing.s8),
        GestureDetector(
          onTap: () async {
            if (onPhotoSelected != null) {
              final result = await TabanaPhotoPickerModal.show(
                context,
                category: categoryHint,
                defaultCameraAsset: assetPath,
                defaultStorageAsset: assetPath,
              );
              if (result != null) {
                onPhotoSelected!(result);
              }
            } else if (onTapAction != null) {
              onTapAction!();
            }
          },
          child: Container(
            height: 112,
            padding: const EdgeInsets.all(TabanaSpacing.s16),
            decoration: BoxDecoration(
              color: isError
                  ? TabanaColors.priorityCriticalSoft
                  : TabanaColors.neutralSurface,
              borderRadius: TabanaRadius.borderInput,
              border: Border.all(
                color: isError
                    ? TabanaColors.priorityCritical
                    : TabanaColors.neutralBorder,
                width: isError ? 2 : 1,
              ),
            ),
            child: _buildBody(),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: TabanaTypography.mobileCaption.copyWith(
              fontSize: 12,
              color: isError
                  ? TabanaColors.priorityCritical
                  : TabanaColors.neutralTextSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildThumbnail() {
    if (localFilePath != null && localFilePath!.isNotEmpty) {
      final file = File(localFilePath!);
      if (file.existsSync()) {
        return Image.file(file, width: 88, height: 78, fit: BoxFit.cover);
      }
    }
    return Image.asset(assetPath, width: 88, height: 78, fit: BoxFit.cover);
  }

  Widget _buildBody() {
    switch (state) {
      case PhotoUploadState.kosong:
        return Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: TabanaColors.brandSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                LucideIcons.uploadCloud,
                size: 20,
                color: TabanaColors.brandPrimary,
              ),
            ),
            const SizedBox(width: TabanaSpacing.s16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    emptyTitle,
                    style: TabanaTypography.dashboardBody.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    emptySubtitle,
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              LucideIcons.plus,
              size: 18,
              color: TabanaColors.neutralTextSecondary,
            ),
          ],
        );

      case PhotoUploadState.terunggah:
        return Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: _buildThumbnail(),
            ),
            const SizedBox(width: TabanaSpacing.s16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    style: TabanaTypography.dashboardBody.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fileMeta,
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(
                LucideIcons.x,
                size: 18,
                color: TabanaColors.neutralTextSecondary,
              ),
            ),
          ],
        );

      case PhotoUploadState.gagal:
        return Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: TabanaColors.neutralSurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                LucideIcons.imageOff,
                size: 20,
                color: TabanaColors.priorityCriticalText,
              ),
            ),
            const SizedBox(width: TabanaSpacing.s16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    style: TabanaTypography.dashboardBody.copyWith(
                      color: TabanaColors.priorityCriticalText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    errorSubtitle,
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 12,
                      color: TabanaColors.priorityCritical,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              LucideIcons.rotateCw,
              size: 18,
              color: TabanaColors.priorityCriticalText,
            ),
          ],
        );
    }
  }
}

/// Area Unggah Banyak Foto Lapangan Tabana (jumlah foto bebas / tanpa batas).
/// Menampilkan galeri thumbnail, tombol hapus per foto, dan ubin "Tambah foto".
class TabanaMultiPhotoUpload extends StatelessWidget {
  final String label;
  final List<TabanaPhotoSelectionResult> photos;
  final ValueChanged<TabanaPhotoSelectionResult> onPhotoAdded;
  final ValueChanged<int> onPhotoRemoved;
  final String categoryHint;
  final String? helperText;
  final String addLabel;
  final String defaultCameraAsset;
  final String defaultStorageAsset;
  final double tileSize;

  const TabanaMultiPhotoUpload({
    super.key,
    this.label = 'Foto kejadian',
    required this.photos,
    required this.onPhotoAdded,
    required this.onPhotoRemoved,
    this.categoryHint = 'Banjir',
    this.helperText,
    this.addLabel = 'Tambah foto',
    this.defaultCameraAsset = 'assets/images/foto_banjir.png',
    this.defaultStorageAsset = 'assets/images/laporan_banjir_1.png',
    this.tileSize = 104,
  });

  Future<void> _pickPhoto(BuildContext context) async {
    final result = await TabanaPhotoPickerModal.show(
      context,
      category: categoryHint,
      defaultCameraAsset: defaultCameraAsset,
      defaultStorageAsset: defaultStorageAsset,
    );
    if (result != null) {
      onPhotoAdded(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TabanaTypography.dashboardBody.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (photos.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: TabanaColors.brandSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${photos.length} foto',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: TabanaColors.brandDarkText,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: TabanaSpacing.s8),
        Wrap(
          spacing: TabanaSpacing.s10,
          runSpacing: TabanaSpacing.s12,
          children: [
            for (var i = 0; i < photos.length; i++)
              _TabanaPhotoTile(
                key: ValueKey('tabana-photo-tile-$i'),
                photo: photos[i],
                size: tileSize,
                onRemove: () => onPhotoRemoved(i),
              ),
            _TabanaAddPhotoTile(
              size: tileSize,
              label: addLabel,
              onTap: () => _pickPhoto(context),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _TabanaPhotoTile extends StatelessWidget {
  final TabanaPhotoSelectionResult photo;
  final double size;
  final VoidCallback onRemove;

  const _TabanaPhotoTile({
    super.key,
    required this.photo,
    required this.size,
    required this.onRemove,
  });

  Widget _placeholder() {
    return Container(
      color: TabanaColors.neutralMuted,
      child: const Center(
        child: Icon(
          LucideIcons.image,
          size: 24,
          color: TabanaColors.neutralTextSecondary,
        ),
      ),
    );
  }

  Widget _assetFallback() {
    if (photo.assetPath.isEmpty) return _placeholder();
    return Image.asset(
      photo.assetPath,
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: (size * 3).round(),
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _thumbnail() {
    final path = photo.localFilePath;
    if (path == null || path.isEmpty) return _assetFallback();
    return Image.file(
      File(path),
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: (size * 3).round(),
      errorBuilder: (_, _, _) => _assetFallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isError = photo.exceedsSizeLimit;

    return SizedBox(
      width: size,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Container(
                width: size,
                height: size,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: TabanaColors.neutralMuted,
                  borderRadius: TabanaRadius.borderInput,
                  border: Border.all(
                    color: isError
                        ? TabanaColors.priorityCritical
                        : TabanaColors.neutralBorder,
                    width: isError ? 2 : 1,
                  ),
                ),
                child: _thumbnail(),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: TabanaColors.neutralBorder),
                      boxShadow: TabanaShadows.cardShadow,
                    ),
                    child: const Icon(
                      LucideIcons.x,
                      size: 14,
                      color: TabanaColors.neutralTextSecondary,
                    ),
                  ),
                ),
              ),
              if (isError)
                Positioned(
                  left: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: TabanaColors.priorityCritical,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '> 5 MB',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            photo.fileName.isEmpty ? 'Foto kejadian' : photo.fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TabanaTypography.mobileCaption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isError
                  ? TabanaColors.priorityCriticalText
                  : TabanaColors.neutralText,
            ),
          ),
          if (photo.fileMeta.isNotEmpty)
            Text(
              photo.fileMeta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TabanaTypography.mobileCaption.copyWith(
                fontSize: 10,
                color: TabanaColors.neutralTextSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _TabanaAddPhotoTile extends StatelessWidget {
  final double size;
  final String label;
  final VoidCallback onTap;

  const _TabanaAddPhotoTile({
    required this.size,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(TabanaSpacing.s8),
        decoration: BoxDecoration(
          color: TabanaColors.brandSoft,
          borderRadius: TabanaRadius.borderInput,
          border: Border.all(
            color: TabanaColors.brandPrimary.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.plus,
              size: 22,
              color: TabanaColors.brandPrimary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TabanaTypography.mobileCaption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: TabanaColors.brandPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
