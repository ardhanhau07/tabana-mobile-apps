import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'core/models/tabana_models.dart';
import 'core/providers/tabana_providers.dart';
import 'core/theme/tabana_colors.dart';
import 'core/theme/tabana_theme.dart';
import 'core/theme/tabana_typography.dart';
import 'core/widgets/tabana_feedback.dart';
import 'features/auth/presentation/tabana_onboarding_and_auth_shell.dart';
import 'features/design_system/presentation/mobile_design_system_showcase.dart';
import 'features/pengelola/presentation/pengelola_mobile_shell.dart';
import 'features/petugas/presentation/petugas_mobile_shell.dart';
import 'features/warga/presentation/warga_mobile_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: TabanaMobileApp(),
    ),
  );
}

class TabanaNoStretchScrollBehavior extends MaterialScrollBehavior {
  const TabanaNoStretchScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class TabanaMobileApp extends ConsumerWidget {
  const TabanaMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Tabana Mobile - Koordinasi BNPB',
      debugShowCheckedModeBanner: false,
      theme: TabanaTheme.lightTheme,
      scrollBehavior: const TabanaNoStretchScrollBehavior(),
      home: const TabanaMobileRootScaffold(),
    );
  }
}

class TabanaMobileRootScaffold extends ConsumerWidget {
  const TabanaMobileRootScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(tabanaControllerProvider);
    final controller = ref.read(tabanaControllerProvider.notifier);

    final bool shouldShowAuthOrOnboarding =
        appState.activeRole != UserRole.designSystem &&
            (!appState.hasCompletedOnboarding ||
                !appState.isActiveRoleAuthenticated);

    final activeMobileScreen = shouldShowAuthOrOnboarding
        ? TabanaOnboardingAndAuthShell(role: appState.activeRole)
        : switch (appState.activeRole) {
            UserRole.warga => const WargaMobileShell(),
            UserRole.petugas => const PetugasMobileShell(),
            UserRole.pengelola => const PengelolaMobileShell(),
            UserRole.designSystem => const MobileDesignSystemShowcase(),
          };

    return Scaffold(
      backgroundColor: const Color(0xFFE5E7EB),
      body: SafeArea(
        child: Column(
          children: [
            // Bilah Pengalih Peran Mobile, Auth/Onboarding & Simulasi Offline/Bluetooth
            _buildTopRoleAndNetworkSwitcher(appState, controller),
            // Viewport Mobile (Lebar 393px seperti iPhone / Android di Figma, atau penuh di layar HP)
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Container(
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralBackground,
                      border: Border.symmetric(
                        vertical: BorderSide(
                          color: TabanaColors.neutralBorder,
                        ),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            Expanded(child: activeMobileScreen),
                          ],
                        ),
                        if (appState.activeToastMessage != null)
                          Positioned(
                            left: 16,
                            right: 16,
                            top: 12,
                            child: TabanaToast(
                              title: appState.activeToastType == 'info'
                                  ? 'Status Sistem'
                                  : 'Pembaruan Berhasil',
                              message: appState.activeToastMessage!,
                              type: appState.activeToastType,
                              onClose: controller.clearToast,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRoleAndNetworkSwitcher(
    TabanaAppState appState,
    TabanaController controller,
  ) {
    final isAuthRole = appState.activeRole != UserRole.designSystem;
    final isAuthenticated = appState.isActiveRoleAuthenticated;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: TabanaColors.neutralTextDarkest,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const Icon(
              LucideIcons.smartphone,
              size: 15,
              color: TabanaColors.brandPrimary,
            ),
            const SizedBox(width: 6),
            Text(
              'Peran Mobile:',
              style: TabanaTypography.mobileCaption.copyWith(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            for (final role in UserRole.values) ...[
              GestureDetector(
                onTap: () => controller.setRole(role),
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: appState.activeRole == role
                        ? TabanaColors.brandPrimary
                        : Colors.white12,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    role.label,
                    style: TabanaTypography.mobileCaption.copyWith(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: appState.activeRole == role
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
            if (isAuthRole) ...[
              const SizedBox(width: 4),
              Container(width: 1, height: 18, color: Colors.white24),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  if (isAuthenticated) {
                    controller.logoutActiveRole(showOnboardingAgain: false);
                  } else {
                    controller.markRoleAuthenticated(appState.activeRole);
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isAuthenticated
                        ? Colors.white12
                        : const Color(0xFF46F080).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isAuthenticated
                          ? Colors.white24
                          : const Color(0xFF46F080),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAuthenticated
                            ? LucideIcons.logOut
                            : LucideIcons.logIn,
                        size: 12,
                        color: isAuthenticated
                            ? Colors.white70
                            : const Color(0xFF46F080),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isAuthenticated ? 'Keluar / Auth' : 'Lewati Login',
                        style: TabanaTypography.mobileCaption.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isAuthenticated
                              ? Colors.white
                              : const Color(0xFF46F080),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => controller.logoutActiveRole(
                  showOnboardingAgain: true,
                ),
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: !appState.hasCompletedOnboarding
                        ? Colors.white
                        : Colors.white10,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Onboarding',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: !appState.hasCompletedOnboarding
                          ? TabanaColors.neutralTextDarkest
                          : Colors.white70,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 4),
            Container(width: 1, height: 18, color: Colors.white24),
            const SizedBox(width: 8),
            for (final mode in ConnectionMode.values)
              GestureDetector(
                onTap: () => controller.setConnectionMode(mode),
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: appState.connectionMode == mode
                        ? Colors.white
                        : Colors.white10,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    mode.label,
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: appState.connectionMode == mode
                          ? TabanaColors.neutralTextDarkest
                          : Colors.white70,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
