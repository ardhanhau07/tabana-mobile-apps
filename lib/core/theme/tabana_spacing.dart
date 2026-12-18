import 'package:flutter/material.dart';

/// Token jarak (grid 8px), sudut membulat, dan bayangan sistem desain Tabana
/// Referensi Figma: Node `20:16085` (01 / Pustaka Komponen: Fondasi yang menenangkan)
abstract final class TabanaSpacing {
  // Grid 8px (dengan tambahan 4px, 6px, 10px, 12px untuk kepadatan komponen mikro)
  static const double s4 = 4.0;
  static const double s6 = 6.0;
  static const double s8 = 8.0;
  static const double s10 = 10.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s48 = 48.0;
  static const double s64 = 64.0;

  // Tinggi sentuh standar (Touch Targets)
  /// Tinggi kontrol seluler lapangan (`48px`)
  static const double mobileControlHeight = 48.0;

  /// Tinggi kontrol dasbor pusat komando (`40px`)
  static const double dashboardControlHeight = 40.0;

  /// Tinggi lencana / pil status (`28px`)
  static const double badgeHeight = 28.0;
}

abstract final class TabanaRadius {
  /// Radius / Input (`8px`) - Tombol, input teks, dropdown, item menu
  static const double input = 8.0;

  /// Radius / Kartu (`12px`) - Kartu laporan, tabel, modal, spanduk, kartu AI
  static const double card = 12.0;

  /// Radius / Lencana Pil (`999px`) - Lencana prioritas, status sinkronisasi
  static const double pill = 999.0;

  static const BorderRadius borderInput = BorderRadius.all(
    Radius.circular(input),
  );
  static const BorderRadius borderCard = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius borderPill = BorderRadius.all(
    Radius.circular(pill),
  );
}

abstract final class TabanaShadows {
  /// Bayangan lembut kartu operasional (`0px 2px 8px rgba(17, 24, 39, 0.03)`)
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color.fromRGBO(17, 24, 39, 0.03),
      offset: Offset(0, 2),
      blurRadius: 8,
    ),
  ];

  /// Bayangan mengambang untuk Toast & Modal (`0px 8px 24px rgba(17, 24, 39, 0.08)`)
  static const List<BoxShadow> floatingShadow = [
    BoxShadow(
      color: Color.fromRGBO(17, 24, 39, 0.08),
      offset: Offset(0, 8),
      blurRadius: 24,
    ),
  ];

  /// Bayangan pin peta (`0px 2px 6px rgba(17, 24, 39, 0.18)`)
  static const List<BoxShadow> mapPinShadow = [
    BoxShadow(
      color: Color.fromRGBO(17, 24, 39, 0.18),
      offset: Offset(0, 2),
      blurRadius: 6,
    ),
  ];
}
