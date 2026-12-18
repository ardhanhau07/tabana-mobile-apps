import 'package:flutter/material.dart';
import 'tabana_colors.dart';

/// Skala tipografi ganda sistem desain Tabana (Inter: Seluler & Dasbor)
/// Referensi Figma: Node `20:16085` (01 / Pustaka Komponen: Fondasi yang menenangkan)
abstract final class TabanaTypography {
  static const String fontFamily = 'Inter';
  static const List<String> fontFallback = ['Segoe UI', 'Roboto', 'sans-serif'];

  static TextStyle _inter({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = TabanaColors.neutralText,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Skala Seluler (Mobile - Keterbacaan tinggi di bawah sinar matahari)
  // ---------------------------------------------------------------------------
  /// Seluler / Judul (`24px`, SemiBold 600, tracking `-0.4px`)
  static TextStyle get mobileTitle =>
      _inter(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.4);

  /// Seluler / Subjudul bagian (`18px`, SemiBold 600)
  static TextStyle get mobileSubtitle =>
      _inter(fontSize: 18, fontWeight: FontWeight.w600);

  /// Seluler / Teks isi (`16px`, Regular 400, line-height 24px / 1.5)
  static TextStyle get mobileBody =>
      _inter(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5);

  /// Seluler / Teks isi Medium (`15px`, Medium 500) - untuk tombol & input seluler
  static TextStyle get mobileControl =>
      _inter(fontSize: 15, fontWeight: FontWeight.w500);

  /// Seluler / Keterangan (`13px`, Regular 400)
  static TextStyle get mobileCaption => _inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: TabanaColors.neutralTextSecondary,
  );

  // ---------------------------------------------------------------------------
  // 2. Skala Dasbor (Dashboard - Kepadatan data tinggi untuk Pusdalops BNPB/PKD)
  // ---------------------------------------------------------------------------
  /// Dasbor / Judul (`28px`, SemiBold 600, tracking `-0.5px`)
  static TextStyle get dashboardTitle =>
      _inter(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -0.5);

  /// Dasbor / Bagian (`18px`, SemiBold 600)
  static TextStyle get dashboardSection =>
      _inter(fontSize: 18, fontWeight: FontWeight.w600);

  /// Dasbor / Subbagian (`16px`, SemiBold 600)
  static TextStyle get dashboardSubsection =>
      _inter(fontSize: 16, fontWeight: FontWeight.w600);

  /// Dasbor / Teks isi (`14px`, Regular 400, line-height 21px / 1.5)
  static TextStyle get dashboardBody =>
      _inter(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5);

  /// Dasbor / Teks kontrol (`14px`, Medium 500)
  static TextStyle get dashboardControl =>
      _inter(fontSize: 14, fontWeight: FontWeight.w500);

  /// Dasbor / Keterangan & Tabel (`13px`, Regular 400)
  static TextStyle get dashboardCaption => _inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: TabanaColors.neutralTextSecondary,
  );

  /// Lencana / Label Pil (`13px`, Medium 500)
  static TextStyle get badgeLabel =>
      _inter(fontSize: 13, fontWeight: FontWeight.w500);

  /// Lencana Eskalasi (`13px`, SemiBold 600)
  static TextStyle get escalationLabel =>
      _inter(fontSize: 13, fontWeight: FontWeight.w600);

  /// Label Seksi Huruf Kapital (`11px`, SemiBold 600, tracking `1.0px`)
  static TextStyle get overlineSection => _inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
    color: TabanaColors.neutralTextSecondary,
  );
}
