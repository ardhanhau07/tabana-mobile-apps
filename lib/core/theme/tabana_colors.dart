import 'package:flutter/material.dart';

/// Token warna resmi sistem desain Tabana (Koordinasi BNPB)
/// Referensi Figma: Node `20:16085` (01 / Pustaka Komponen: Fondasi yang menenangkan)
abstract final class TabanaColors {
  // ---------------------------------------------------------------------------
  // 1. Merek (Brand)
  // ---------------------------------------------------------------------------
  /// Merek / Primer (`#F97316`) - Aksi utama, tombol primer, penanda aktif
  static const Color brandPrimary = Color(0xFFF97316);

  /// Merek / Hover / Sorot (`#EA580C`) - Keadaan sorot/tekan pada tombol primer
  static const Color brandHover = Color(0xFFEA580C);

  /// Merek / Lembut (`#FFEDD5`) - Latar lembut menu aktif, lencana AI, & sorotan
  static const Color brandSoft = Color(0xFFFFEDD5);

  /// Merek / Teks Gelap (`#9A3412`) - Teks di atas latar `brandSoft`
  static const Color brandDarkText = Color(0xFF9A3412);

  // ---------------------------------------------------------------------------
  // 2. Netral (Neutral Surfaces & Text)
  // ---------------------------------------------------------------------------
  /// Netral / Teks (`#1F2937`) - Teks judul dan isi utama
  static const Color neutralText = Color(0xFF1F2937);

  /// Netral / Teks sangat gelap (`#111827`) - Teks kontras tinggi pada lencana eskalasi
  static const Color neutralTextDarkest = Color(0xFF111827);

  /// Netral / Teks sekunder (`#6B7280`) - Keterangan, waktu, label sekunder
  static const Color neutralTextSecondary = Color(0xFF6B7280);

  /// Netral / Teks nonaktif (`#9CA3AF`) - Placeholder dan kontrol nonaktif
  static const Color neutralTextDisabled = Color(0xFF9CA3AF);

  /// Netral / Border (`#E5E7EB`) - Garis batas kartu, tabel, dan input
  static const Color neutralBorder = Color(0xFFE5E7EB);

  /// Netral / Border kuat (`#D1D5DB`) - Garis batas saat disorot (hover)
  static const Color neutralBorderStrong = Color(0xFFD1D5DB);

  /// Netral / Latar (`#F9FAFB`) - Latar belakang aplikasi / kanvas utama
  static const Color neutralBackground = Color(0xFFF9FAFB);

  /// Netral / Latar redup (`#F3F4F6`) - Latar grup tab, skeleton, tombol nonaktif
  static const Color neutralMuted = Color(0xFFF3F4F6);

  /// Netral / Skeleton bar (`#E5E7EB`) - Bar pemuatan kerangka
  static const Color neutralSkeleton = Color(0xFFE5E7EB);

  /// Netral / Permukaan (`#FFFFFF`) - Permukaan kartu, sidebar, modal, input
  static const Color neutralSurface = Color(0xFFFFFFFF);

  // ---------------------------------------------------------------------------
  // 3. Prioritas & Eskalasi Semantik (Priority & Escalation)
  // ---------------------------------------------------------------------------
  /// Prioritas / Rendah & Siaga 4 (`#16A34A`) - Aman / Terkendali / Tersinkron
  static const Color priorityLow = Color(0xFF16A34A);
  static const Color priorityLowSoft = Color(0xFFF0FDF4);
  static const Color priorityLowBorder = Color(0xFFBBF7D0);
  static const Color priorityLowText = Color(0xFF166534);

  /// Prioritas / Sedang & Siaga 3 (`#EAB308`) - Waspada / Hampir penuh
  static const Color priorityMedium = Color(0xFFEAB308);
  static const Color priorityMediumSoft = Color(0xFFFEFCE8);
  static const Color priorityMediumBorder = Color(0xFFFEF08A);
  static const Color priorityMediumText = Color(0xFF854D0E);

  /// Prioritas / Tinggi & Siaga 2 (`#EA580C`) - Siaga / Offline / Belum tersinkron
  static const Color priorityHigh = Color(0xFFEA580C);
  static const Color priorityHighSoft = Color(0xFFFFEDD5);
  static const Color priorityHighBorder = Color(0xFFFED7AA);
  static const Color priorityHighText = Color(0xFF9A3412);

  /// Prioritas / Kritis & Siaga 1 (`#DC2626`) - Darurat / Bahaya / Destruktif
  static const Color priorityCritical = Color(0xFFDC2626);
  static const Color priorityCriticalHover = Color(0xFFB91C1C);
  static const Color priorityCriticalSoft = Color(0xFFFEF2F2);
  static const Color priorityCriticalBorder = Color(0xFFFECACA);
  static const Color priorityCriticalText = Color(0xFF991B1B);

  // ---------------------------------------------------------------------------
  // 4. Informasi & Sinkronisasi Bluetooth (Information)
  // ---------------------------------------------------------------------------
  /// Informasi / Utama (`#2563EB`) - Diverifikasi, Berlangsung, Bluetooth Relay
  static const Color infoPrimary = Color(0xFF2563EB);
  static const Color infoSoft = Color(0xFFEFF6FF);
  static const Color infoBorder = Color(0xFFBFDBFE);
  static const Color infoText = Color(0xFF1E40AF);

  // ---------------------------------------------------------------------------
  // 5. Peta Situasi (Map Surfaces)
  // ---------------------------------------------------------------------------
  static const Color mapCanvas = Color(0xFFEEF2F6);
  static const Color mapWaterZone = Color(0xFFDBEAFE);
}
