import 'package:flutter/material.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';

/// Grup Tab dengan Penghitung (Tabs with Counters)
/// Referensi Figma: Node `20:16876` (05 / Pustaka Komponen: Orientasi yang konsisten)
class TabanaTabGroup extends StatelessWidget {
  final List<({String label, int? count})> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const TabanaTabGroup({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: TabanaColors.neutralMuted,
        borderRadius: TabanaRadius.borderInput,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < tabs.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              GestureDetector(
                onTap: () => onTabSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: i == selectedIndex
                        ? TabanaColors.neutralSurface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: i == selectedIndex
                        ? TabanaShadows.cardShadow
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tabs[i].label,
                        style: TabanaTypography.mobileCaption.copyWith(
                          color: i == selectedIndex
                              ? TabanaColors.neutralText
                              : TabanaColors.neutralTextSecondary,
                          fontWeight: i == selectedIndex
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                      if (tabs[i].count != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: i == selectedIndex
                                ? TabanaColors.brandSoft
                                : TabanaColors.neutralBorder,
                            borderRadius: TabanaRadius.borderPill,
                          ),
                          child: Text(
                            '${tabs[i].count}',
                            style: TabanaTypography.mobileCaption.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: i == selectedIndex
                                  ? TabanaColors.brandDarkText
                                  : TabanaColors.neutralTextSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bilah Navigasi Bawah Seluler (Mobile Bottom Navigation)
/// Referensi Figma: Node `20:16876`, `130:2310`, `174:3632`, `28:14097`
class TabanaBottomNavItem {
  final String label;
  final IconData icon;
  final IconData? overlayIcon;
  final bool isCenterAction;
  final int? badgeCount;

  const TabanaBottomNavItem({
    required this.label,
    required this.icon,
    this.overlayIcon,
    this.isCenterAction = false,
    this.badgeCount,
  });
}

/// Lokasi FloatingActionButton yang ter-dock mengikuti index menu yang dipilih (1 sampai 5 / index 0..N-1)
class TabanaIndexedDockedFabLocation extends FloatingActionButtonLocation {
  final int activeIndex;
  final int itemCount;

  const TabanaIndexedDockedFabLocation({
    required this.activeIndex,
    required this.itemCount,
  });

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final totalWidth = scaffoldGeometry.scaffoldSize.width;
    final safeCount = itemCount <= 0 ? 1 : itemCount;
    final clampedIndex = activeIndex.clamp(0, safeCount - 1);
    final slotWidth = totalWidth / safeCount;
    final centerX = (clampedIndex + 0.5) * slotWidth;
    final fabSize = scaffoldGeometry.floatingActionButtonSize;
    final fabX = (centerX - fabSize.width / 2).clamp(
      8.0,
      totalWidth - fabSize.width - 8.0,
    );
    final fabY = scaffoldGeometry.contentBottom - (fabSize.height * 0.56);
    return Offset(fabX, fabY);
  }
}

/// Bilah Navigasi Bawah Seluler (Mobile Bottom Navigation menggunakan `animated_bottom_navigation_bar: ^1.4.1`)
/// dengan FloatingActionButton yang ter-dock sesuai index yang dipilih (1 sampai 5).

/// Bilah Navigasi Bawah Seluler berbentuk pil mengambang (rounded floating pill)
/// dengan aksi utama "Lapor" sebagai tombol lingkaran di tengah.
/// Referensi Figma: Node `20:16876`, `130:2310`, `174:3632`, `28:14097`
class TabanaBottomNav extends StatelessWidget {
  final List<TabanaBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const TabanaBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final safeIndex = currentIndex.clamp(0, items.length - 1);
    final centerIndex = items.indexWhere((item) => item.isCenterAction);
    const circleSize = 58.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: SizedBox(
        height: 82,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = constraints.maxWidth / items.length;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 66,
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralSurface,
                      borderRadius: BorderRadius.circular(33),
                      border: Border.all(color: TabanaColors.neutralBorder),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(17, 24, 39, 0.08),
                          offset: Offset(0, 6),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(
                            child: _buildNavItem(
                              index: i,
                              isActive: i == safeIndex,
                              isCenter: i == centerIndex,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (centerIndex >= 0)
                  Positioned(
                    left: (centerIndex + 0.5) * slotWidth - circleSize / 2,
                    top: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(centerIndex),
                      child: Container(
                        width: circleSize,
                        height: circleSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: TabanaColors.brandPrimary,
                          border: Border.all(
                            color: TabanaColors.neutralSurface,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: TabanaColors.brandPrimary.withValues(
                                alpha: 0.30,
                              ),
                              offset: const Offset(0, 6),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              items[centerIndex].icon,
                              size: 24,
                              color: Colors.white,
                            ),
                            if (items[centerIndex].badgeCount != null &&
                                items[centerIndex].badgeCount! > 0)
                              Positioned(
                                right: 12,
                                top: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: TabanaColors.neutralSurface,
                                    borderRadius: TabanaRadius.borderPill,
                                  ),
                                  child: Text(
                                    '${items[centerIndex].badgeCount}',
                                    style: TabanaTypography.mobileCaption
                                        .copyWith(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: TabanaColors.brandDarkText,
                                        ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required bool isActive,
    required bool isCenter,
  }) {
    final item = items[index];
    final labelColor = isActive
        ? TabanaColors.brandDarkText
        : TabanaColors.neutralTextSecondary;
    final iconColor = isActive
        ? TabanaColors.brandPrimary
        : TabanaColors.neutralTextSecondary;

    // Slot tengah hanya menampilkan label karena ikonnya berada di lingkaran
    // yang mengambang di atas bilah navigasi.
    if (isCenter) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TabanaTypography.mobileCaption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: labelColor,
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: Padding(
        padding: const EdgeInsets.only(top: 9, bottom: 7),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(item.icon, size: 21, color: iconColor),
                if (item.overlayIcon != null)
                  Positioned(
                    right: -5,
                    bottom: -2,
                    child: Icon(item.overlayIcon, size: 10, color: iconColor),
                  ),
                if (item.badgeCount != null && item.badgeCount! > 0)
                  Positioned(
                    right: -7,
                    top: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: TabanaColors.brandPrimary,
                        borderRadius: TabanaRadius.borderPill,
                      ),
                      child: Text(
                        '${item.badgeCount}',
                        style: TabanaTypography.mobileCaption.copyWith(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TabanaTypography.mobileCaption.copyWith(
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
