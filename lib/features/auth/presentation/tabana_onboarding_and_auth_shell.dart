import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/models/tabana_models.dart';
import '../../../core/providers/tabana_providers.dart';
import '../../../core/services/real_media_picker_service.dart';
import '../../../core/theme/tabana_colors.dart';
import '../../../core/theme/tabana_spacing.dart';
import '../../../core/theme/tabana_typography.dart';
import '../../../core/widgets/tabana_button.dart';
import '../../../core/widgets/tabana_inputs.dart';

/// Alur Onboarding, Login, Sign Up, Unggah Foto KTP & Deteksi Wajah Tabana
/// Mencakup seluruh 14 frame Figma yang diminta:
/// 1. Onboarding (`43:2683`)
/// 2. Login Masyarakat (`43:2633`) & Login Invalid (`43:2772`)
/// 3. Sign Up Masyarakat (`130:2174`) & Sign Up Error (`130:2258`)
/// 4. Login Petugas & Relawan (`43:2885`) & Login Failed (`171:2967`)
/// 5. Sign Up Petugas & Relawan (`174:3081`), Foto Invalid > 10 MB (`174:3181`), Akun Tidak Valid + KTP Terunggah (`174:3241`)
/// 6. Sign Up Petugas Deteksi Wajah (`174:3307`), Deteksi Wajah Gagal (`174:3439`), & Sign Up Berhasil (`174:3382`)
/// 7. Login Pengelola Tempat Evakuasi (`188:2609`)
class TabanaOnboardingAndAuthShell extends ConsumerStatefulWidget {
  final UserRole role;

  const TabanaOnboardingAndAuthShell({super.key, required this.role});

  @override
  ConsumerState<TabanaOnboardingAndAuthShell> createState() =>
      _TabanaOnboardingAndAuthShellState();
}

enum _AuthSubPage { login, signUp, faceDetection, signUpSuccess }

class _TabanaOnboardingAndAuthShellState
    extends ConsumerState<TabanaOnboardingAndAuthShell> {
  _AuthSubPage _subPage = _AuthSubPage.login;

  // Progress Onboarding (Node `43:2683`)
  double _onboardingProgress = 0.72;
  Timer? _onboardingTimer;

  // State Login Masyarakat (`43:2633` & `43:2772`)
  final _wargaLoginIdentityCtrl = TextEditingController();
  final _wargaLoginPasswordCtrl = TextEditingController();
  bool _wargaLoginInvalid = false;

  // State Sign Up Masyarakat (`130:2174` & `130:2258`)
  final _wargaSignUpIdentityCtrl = TextEditingController();
  final _wargaSignUpPassCtrl = TextEditingController();
  final _wargaSignUpConfirmPassCtrl = TextEditingController();
  bool _wargaSignUpInvalid = false;

  // State Login Petugas & Relawan (`43:2885` & `171:2967`)
  final _petugasLoginIdCtrl = TextEditingController();
  final _petugasLoginPasswordCtrl = TextEditingController();
  bool _petugasLoginFailed = false;

  // State Sign Up Petugas & Relawan (`174:3081`, `174:3181`, `174:3241`)
  final _petugasSignUpIdentityCtrl = TextEditingController();
  final _petugasSignUpPasswordCtrl = TextEditingController();
  bool _petugasSignUpAccountInvalid = false;
  PhotoUploadState _ktpPhotoState = PhotoUploadState.kosong;
  String _ktpFileName = 'ktp-ohim.jpg';
  String _ktpFileMeta = '2,4 MB • Berhasil diunggah';
  String _ktpAssetPath = 'assets/images/ktp_sample.png';
  String? _ktpLocalFilePath;

  // State Deteksi Wajah Petugas (`174:3307`, `174:3439`, `174:3382`)
  bool _faceDetectionFailed = false;
  double _faceScanProgress = 0.68;
  String? _faceScanLocalFilePath;
  Timer? _faceScanTimer;

  // State Login Pengelola Tempat Evakuasi (`188:2609`)
  final _pengelolaLoginIdCtrl = TextEditingController();
  final _pengelolaLoginPasswordCtrl = TextEditingController();
  bool _pengelolaLoginInvalid = false;

  @override
  void initState() {
    super.initState();
    _startOnboardingAnimationIfNeeded();
  }

  @override
  void didUpdateWidget(covariant TabanaOnboardingAndAuthShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role) {
      setState(() {
        _subPage = _AuthSubPage.login;
        _wargaLoginInvalid = false;
        _wargaSignUpInvalid = false;
        _petugasLoginFailed = false;
        _petugasSignUpAccountInvalid = false;
        _faceDetectionFailed = false;
        _pengelolaLoginInvalid = false;
      });
    }
    _startOnboardingAnimationIfNeeded();
  }

  void _startOnboardingAnimationIfNeeded() {
    _onboardingTimer?.cancel();
    final hasCompleted = ref
        .read(tabanaControllerProvider)
        .hasCompletedOnboarding;
    if (!hasCompleted) {
      _onboardingProgress = 0.25;
      _onboardingTimer = Timer.periodic(const Duration(milliseconds: 180), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        setState(() {
          _onboardingProgress = (_onboardingProgress + 0.15).clamp(0.0, 1.0);
        });
        if (_onboardingProgress >= 1.0) {
          t.cancel();
        }
      });
    }
  }

  void _startFaceScanSimulation() {
    _faceScanTimer?.cancel();
    setState(() {
      _faceScanProgress = 0.25;
    });
    _faceScanTimer = Timer.periodic(const Duration(milliseconds: 220), (timer) {
      if (!mounted ||
          _subPage != _AuthSubPage.faceDetection ||
          _faceDetectionFailed) {
        timer.cancel();
        return;
      }
      setState(() {
        _faceScanProgress = (_faceScanProgress + 0.18).clamp(0.0, 1.0);
      });
      if (_faceScanProgress >= 1.0) {
        timer.cancel();
        Future<void>.delayed(const Duration(milliseconds: 260), () {
          if (mounted &&
              _subPage == _AuthSubPage.faceDetection &&
              !_faceDetectionFailed) {
            setState(() => _subPage = _AuthSubPage.signUpSuccess);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _onboardingTimer?.cancel();
    _faceScanTimer?.cancel();
    _wargaLoginIdentityCtrl.dispose();
    _wargaLoginPasswordCtrl.dispose();
    _wargaSignUpIdentityCtrl.dispose();
    _wargaSignUpPassCtrl.dispose();
    _wargaSignUpConfirmPassCtrl.dispose();
    _petugasLoginIdCtrl.dispose();
    _petugasLoginPasswordCtrl.dispose();
    _petugasSignUpIdentityCtrl.dispose();
    _petugasSignUpPasswordCtrl.dispose();
    _pengelolaLoginIdCtrl.dispose();
    _pengelolaLoginPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(tabanaControllerProvider);

    // 1. Tampilkan Onboarding (`43:2683`) saat aplikasi baru dibuka
    if (!appState.hasCompletedOnboarding) {
      return _buildOnboardingScreen();
    }

    // 2. Tampilkan Alur Auth sesuai peran yang dipilih
    return switch (widget.role) {
      UserRole.warga => _buildWargaAuthFlow(),
      UserRole.petugas => _buildPetugasAuthFlow(),
      UserRole.pengelola => _buildPengelolaAuthFlow(),
      UserRole.designSystem => const SizedBox.shrink(),
    };
  }

  // ===========================================================================
  // 1. ONBOARDING SCREEN (`43:2683` — On Boarding 3)
  // ===========================================================================
  Widget _buildOnboardingScreen() {
    final controller = ref.read(tabanaControllerProvider.notifier);

    return Container(
      color: Colors.white,
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(),
          // Node 43:2684 — Frame 222px wide centered
          // Ketuk area ini untuk lanjut; pemilih peran punya area sentuh sendiri.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _onboardingTimer?.cancel();
              controller.completeOnboarding();
            },
            child: SizedBox(
              width: 222,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/logo_tabana.png',
                    width: 222,
                    height: 222,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'tabana',
                    textAlign: TextAlign.center,
                    style: TabanaTypography.dashboardTitle.copyWith(
                      fontSize: 32,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      color: TabanaColors.neutralText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Sistem Tanggap Bencana',
                    textAlign: TextAlign.center,
                    style: TabanaTypography.mobileSubtitle.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: TabanaColors.neutralText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Node 43:2689 & 43:2690 — Progress bar (#AAAEBB track, #46F080 fill)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 221,
                      height: 8,
                      color: const Color(0xFFAAAEBB),
                      alignment: Alignment.centerLeft,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 221 * _onboardingProgress,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFF46F080),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                Text(
                  'Masuk sebagai',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: TabanaColors.neutralTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                // Ketuk area pemilih peran tidak boleh ikut menyelesaikan onboarding.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: _buildRolePicker(),
                ),
                const SizedBox(height: 16),
                Text(
                  'Ketuk logo Tabana untuk lanjut ke halaman masuk ${widget.role.label}',
                  textAlign: TextAlign.center,
                  style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // PEMILIH PERAN KECIL DI LAYAR ONBOARDING
  // ===========================================================================
  Widget _buildRolePicker() {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final roles = <({UserRole role, String label, IconData icon})>[
      (role: UserRole.warga, label: 'Warga', icon: LucideIcons.user),
      (role: UserRole.petugas, label: 'Petugas', icon: LucideIcons.hardHat),
      (
        role: UserRole.pengelola,
        label: 'Pengelola',
        icon: LucideIcons.building2,
      ),
    ];

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: TabanaColors.neutralMuted,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: TabanaColors.neutralBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in roles)
              GestureDetector(
                onTap: () => controller.setRole(entry.role),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: widget.role == entry.role
                        ? TabanaColors.neutralSurface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: widget.role == entry.role
                        ? TabanaShadows.cardShadow
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        entry.icon,
                        size: 14,
                        color: widget.role == entry.role
                            ? TabanaColors.brandDarkText
                            : TabanaColors.neutralTextSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        entry.label,
                        style: TabanaTypography.mobileCaption.copyWith(
                          fontSize: 12,
                          fontWeight: widget.role == entry.role
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: widget.role == entry.role
                              ? TabanaColors.brandDarkText
                              : TabanaColors.neutralTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // HEADER ILUSTRASI RESCUE BERSAMA (Masyarakat & Petugas)
  // ===========================================================================
  Widget _buildRescueHeroHeader() {
    return SizedBox(
      height: 258,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/auth_bg_rescue.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 32,
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: Image.asset(
                'assets/images/auth_hero_rescuer.png',
                width: 229,
                height: 226,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // KOTAK PERINGATAN ERROR MERAH (`#FEF2F2` bg, `#991B1B` teks & ikon)
  // ===========================================================================
  Widget _buildRedInvalidAlert({
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.xCircle, size: 20, color: Color(0xFF991B1B)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TabanaTypography.dashboardBody.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF991B1B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TabanaTypography.mobileCaption.copyWith(
                    color: const Color(0xFF991B1B),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 2 & 3. ALUR AUTH MASYARAKAT: LOGIN (`43:2633`, `43:2772`) & SIGN UP (`130:2174`, `130:2258`)
  // ===========================================================================
  Widget _buildWargaAuthFlow() {
    if (_subPage == _AuthSubPage.signUp) {
      return _buildWargaSignUpScreen();
    }
    return _buildWargaLoginScreen();
  }

  Widget _buildWargaLoginScreen() {
    final controller = ref.read(tabanaControllerProvider.notifier);

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                _buildRescueHeroHeader(),
                Container(
                  margin: const EdgeInsets.only(top: 235),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang kembali',
                        style: TabanaTypography.dashboardSection.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: TabanaColors.neutralText,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (_wargaLoginInvalid) ...[
                        _buildRedInvalidAlert(
                          title: 'Akun tidak valid',
                          subtitle: 'Periksa nomor HP/ID dan kata sandi Anda.',
                        ),
                        const SizedBox(height: 18),
                      ],
                      TabanaTextField(
                        label: 'Nomor HP / KTP',
                        controller: _wargaLoginIdentityCtrl,
                        hintText: 'Masukkan nomor HP atau ID',
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 18),
                      TabanaTextField(
                        label: 'Kata sandi',
                        controller: _wargaLoginPasswordCtrl,
                        hintText: 'Masukkan kata sandi',
                        obscureText: true,
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: TabanaButton(
                          label: 'Masuk',
                          fullWidth: true,
                          onPressed: () {
                            final idText = _wargaLoginIdentityCtrl.text.trim();
                            final passText = _wargaLoginPasswordCtrl.text
                                .trim();
                            if (idText.toLowerCase() == 'invalid' ||
                                passText.toLowerCase() == 'salah' ||
                                (idText.isEmpty && _wargaLoginInvalid)) {
                              setState(() => _wargaLoginInvalid = true);
                              return;
                            }
                            setState(() => _wargaLoginInvalid = false);
                            controller.markRoleAuthenticated(UserRole.warga);
                            controller.showToast(
                              'Berhasil masuk sebagai Masyarakat (${idText.isEmpty ? "0812-3456-7890" : idText}).',
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _wargaSignUpInvalid = false;
                              _subPage = _AuthSubPage.signUp;
                            });
                          },
                          child: RichText(
                            text: TextSpan(
                              style: TabanaTypography.mobileCaption.copyWith(
                                color: TabanaColors.neutralTextSecondary,
                              ),
                              children: const [
                                TextSpan(text: 'Belum punya akun? '),
                                TextSpan(
                                  text: 'Daftar',
                                  style: TextStyle(
                                    color: TabanaColors.brandDarkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWargaSignUpScreen() {
    final controller = ref.read(tabanaControllerProvider.notifier);

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                _buildRescueHeroHeader(),
                Container(
                  margin: const EdgeInsets.only(top: 235),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hallo, baru di Tabana?',
                        style: TabanaTypography.dashboardSection.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: TabanaColors.neutralText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Silahkan membuat akun baru.',
                        style: TabanaTypography.mobileCaption.copyWith(
                          color: TabanaColors.neutralTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (_wargaSignUpInvalid) ...[
                        _buildRedInvalidAlert(
                          title: 'Data tidak valid.',
                          subtitle: 'Periksa nomor HP/KTP dan kata sandi Anda.',
                        ),
                        const SizedBox(height: 18),
                      ],
                      TabanaTextField(
                        label: 'Nomor HP / KTP',
                        controller: _wargaSignUpIdentityCtrl,
                        hintText: 'Masukkan nomor HP atau ID',
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 18),
                      TabanaTextField(
                        label: 'Kata sandi',
                        controller: _wargaSignUpPassCtrl,
                        hintText: 'Masukkan kata sandi',
                        obscureText: true,
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 18),
                      TabanaTextField(
                        label: 'Ulangi Kata sandi',
                        controller: _wargaSignUpConfirmPassCtrl,
                        hintText: 'Masukkan kata sandi',
                        obscureText: true,
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: TabanaButton(
                          label: 'Daftar Akun',
                          fullWidth: true,
                          onPressed: () {
                            final idText = _wargaSignUpIdentityCtrl.text.trim();
                            final pass1 = _wargaSignUpPassCtrl.text.trim();
                            final pass2 = _wargaSignUpConfirmPassCtrl.text
                                .trim();
                            if ((pass1.isNotEmpty &&
                                    pass2.isNotEmpty &&
                                    pass1 != pass2) ||
                                idText.toLowerCase() == 'invalid') {
                              setState(() => _wargaSignUpInvalid = true);
                              return;
                            }
                            setState(() => _wargaSignUpInvalid = false);
                            controller.markRoleAuthenticated(UserRole.warga);
                            controller.showToast(
                              'Akun masyarakat berhasil didaftarkan.',
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _wargaLoginInvalid = false;
                              _subPage = _AuthSubPage.login;
                            });
                          },
                          child: RichText(
                            text: TextSpan(
                              style: TabanaTypography.mobileCaption.copyWith(
                                color: TabanaColors.neutralTextSecondary,
                              ),
                              children: const [
                                TextSpan(text: 'Sudah punya akun? '),
                                TextSpan(
                                  text: 'Login',
                                  style: TextStyle(
                                    color: TabanaColors.brandDarkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 4, 5, 6. ALUR AUTH PETUGAS & RELAWAN:
  // - Login (`43:2885`) & Login Failed (`171:2967`)
  // - Sign Up (`174:3081`), Foto Invalid (`174:3181`), Akun Tidak Valid (`174:3241`)
  // - Face Detection (`174:3307`), Face Detection Gagal (`174:3439`), Sign Up Berhasil (`174:3382`)
  // ===========================================================================
  Widget _buildPetugasAuthFlow() {
    return switch (_subPage) {
      _AuthSubPage.login => _buildPetugasLoginScreen(),
      _AuthSubPage.signUp => _buildPetugasSignUpScreen(),
      _AuthSubPage.faceDetection => _buildPetugasFaceDetectionScreen(),
      _AuthSubPage.signUpSuccess => _buildPetugasSignUpSuccessScreen(),
    };
  }

  Widget _buildPetugasLoginScreen() {
    final controller = ref.read(tabanaControllerProvider.notifier);

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                _buildRescueHeroHeader(),
                Container(
                  margin: const EdgeInsets.only(top: 235),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hallo, Pahlawan!',
                        style: TabanaTypography.dashboardSection.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: TabanaColors.neutralText,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (_petugasLoginFailed) ...[
                        _buildRedInvalidAlert(
                          title: 'Akun tidak valid',
                          subtitle: 'Periksa nomor ID dan kata sandi Anda.',
                        ),
                        const SizedBox(height: 18),
                      ],
                      TabanaTextField(
                        label: 'ID Petugas / Relawan',
                        controller: _petugasLoginIdCtrl,
                        hintText: 'ID Petugas',
                        helperText:
                            'Gunakan akun yang telah didaftarkan oleh PKD.',
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 18),
                      TabanaTextField(
                        label: 'Kata sandi',
                        controller: _petugasLoginPasswordCtrl,
                        hintText: 'Masukkan kata sandi',
                        obscureText: true,
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: TabanaButton(
                          label: 'Masuk',
                          fullWidth: true,
                          onPressed: () {
                            final idText = _petugasLoginIdCtrl.text.trim();
                            final passText = _petugasLoginPasswordCtrl.text
                                .trim();
                            if (idText.toLowerCase() == 'invalid' ||
                                passText.toLowerCase() == 'salah') {
                              setState(() => _petugasLoginFailed = true);
                              return;
                            }
                            setState(() => _petugasLoginFailed = false);
                            controller.completeOfficerLogin(idText);
                            controller.showToast(
                              'Selamat bertugas, ${idText.isEmpty ? "TRC-BDG-014" : idText}!',
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _petugasSignUpAccountInvalid = false;
                              _subPage = _AuthSubPage.signUp;
                            });
                          },
                          child: RichText(
                            text: TextSpan(
                              style: TabanaTypography.mobileCaption.copyWith(
                                color: TabanaColors.neutralTextSecondary,
                              ),
                              children: const [
                                TextSpan(text: 'Ingin menjadi volunteer? '),
                                TextSpan(
                                  text: 'Daftar',
                                  style: TextStyle(
                                    color: TabanaColors.brandDarkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPetugasSignUpScreen() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                _buildRescueHeroHeader(),
                Container(
                  margin: const EdgeInsets.only(top: 235),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_petugasSignUpAccountInvalid) ...[
                        // Node `174:3241` — Judul berubah menjadi "Oopss..." + Kotak Error Akun Tidak Valid
                        Text(
                          'Oopss...',
                          style: TabanaTypography.dashboardSection.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: TabanaColors.neutralText,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildRedInvalidAlert(
                          title: 'Akun tidak valid',
                          subtitle:
                              'Pastikan Nomor KTP dan Kata Sandi Benar ya.',
                        ),
                      ] else ...[
                        // Node `174:3081` & `174:3181`
                        Text(
                          'Hallo,\nsudah punya akun relawan?',
                          style: TabanaTypography.dashboardSection.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: TabanaColors.neutralText,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Silahkan membuat akun baru.',
                          style: TabanaTypography.mobileCaption.copyWith(
                            color: TabanaColors.neutralTextSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      TabanaTextField(
                        label: 'Nomor HP / KTP',
                        controller: _petugasSignUpIdentityCtrl,
                        hintText: 'Masukkan nomor HP atau ID',
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 18),
                      TabanaTextField(
                        label: 'Kata sandi akun Tabana',
                        controller: _petugasSignUpPasswordCtrl,
                        hintText: 'Masukkan kata sandi',
                        obscureText: true,
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 18),
                      // Foto KTP Upload (Mendukung Akses Kamera Asli & Penyimpanan Internal Asli)
                      GestureDetector(
                        onTap: () async {
                          final picked = await TabanaPhotoPickerModal.show(
                            context,
                            category: 'KTP-Relawan',
                            defaultCameraAsset: 'assets/images/ktp_sample.png',
                            defaultStorageAsset: 'assets/images/ktp_sample.png',
                            showSimulateLargeFileOption: true,
                          );
                          if (picked != null) {
                            setState(() {
                              if (picked.exceedsSizeLimit ||
                                  picked.fileSizeBytes > 10 * 1024 * 1024) {
                                _ktpPhotoState = PhotoUploadState.gagal;
                                _ktpFileName = 'Foto gagal diunggah';
                                _ktpFileMeta = 'Ukuran foto melebihi 10 MB.';
                                _ktpLocalFilePath = null;
                              } else {
                                _ktpPhotoState = PhotoUploadState.terunggah;
                                _ktpFileName = picked.fileName.isEmpty
                                    ? 'ktp-ohim.jpg'
                                    : picked.fileName;
                                _ktpFileMeta = picked.fileMeta;
                                _ktpAssetPath = picked.assetPath;
                                _ktpLocalFilePath = picked.localFilePath;
                              }
                            });
                          }
                        },
                        child: AbsorbPointer(
                          child: TabanaPhotoUpload(
                            label: 'Foto KTP',
                            state: _ktpPhotoState,
                            fileName: _ktpFileName,
                            fileMeta: _ktpFileMeta,
                            assetPath: _ktpAssetPath,
                            localFilePath: _ktpLocalFilePath,
                            emptyTitle: 'Pilih atau ambil foto',
                            emptySubtitle: 'JPG, PNG • Maksimal 10 MB',
                            errorSubtitle: 'Ukuran foto melebihi 10 MB.',
                            helperText: 'Pastikan foto KTP terlihat jelas.',
                            onRemove: () {
                              setState(() {
                                _ktpPhotoState = PhotoUploadState.kosong;
                                _ktpLocalFilePath = null;
                              });
                            },
                          ),
                        ),
                      ),
                      if (_ktpPhotoState == PhotoUploadState.terunggah) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _ktpPhotoState = PhotoUploadState.kosong;
                                _ktpLocalFilePath = null;
                              });
                            },
                            child: Text(
                              'Hapus / Ganti Foto KTP',
                              style: TabanaTypography.mobileCaption.copyWith(
                                fontSize: 12,
                                color: TabanaColors.brandDarkText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: TabanaButton(
                          label: 'Daftar Akun',
                          fullWidth: true,
                          onPressed: () {
                            if (_ktpPhotoState == PhotoUploadState.gagal) {
                              return;
                            }
                            if (_petugasSignUpIdentityCtrl.text
                                    .trim()
                                    .toLowerCase() ==
                                'invalid') {
                              setState(() {
                                _petugasSignUpAccountInvalid = true;
                                _ktpPhotoState = PhotoUploadState.terunggah;
                              });
                              return;
                            }
                            setState(() {
                              _faceDetectionFailed = false;
                              _subPage = _AuthSubPage.faceDetection;
                            });
                            _startFaceScanSimulation();
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _petugasLoginFailed = false;
                              _subPage = _AuthSubPage.login;
                            });
                          },
                          child: RichText(
                            text: TextSpan(
                              style: TabanaTypography.mobileCaption.copyWith(
                                color: TabanaColors.neutralTextSecondary,
                              ),
                              children: const [
                                TextSpan(text: 'Sudah punya akun? '),
                                TextSpan(
                                  text: 'Login',
                                  style: TextStyle(
                                    color: TabanaColors.brandDarkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 6A. SIGN UP PETUGAS — FACE DETECTION (`174:3307` & `174:3439`)
  // ===========================================================================
  Widget _buildPetugasFaceDetectionScreen() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                _buildRescueHeroHeader(),
                Container(
                  margin: const EdgeInsets.only(top: 235),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              _faceScanTimer?.cancel();
                              setState(() => _subPage = _AuthSubPage.signUp);
                            },
                            child: const Padding(
                              padding: EdgeInsets.only(right: 10),
                              child: Icon(LucideIcons.arrowLeft, size: 20),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Satu langkah lagi....\nDeteksi Wajah',
                              style: TabanaTypography.dashboardSection.copyWith(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: TabanaColors.neutralText,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      if (_faceDetectionFailed) ...[
                        // Node `174:3439` — Deteksi tidak berhasil
                        _buildRedInvalidAlert(
                          title: 'Deteksi tidak berhasil',
                          subtitle:
                              'Pastikan wajah kamu sudah berada di tengah garis hijau ya!',
                        ),
                        const SizedBox(height: 18),
                      ],
                      // Bingkai Kamera Wajah dengan 4 sudut hijau `#46F080` (Node `174:3370`)
                      Center(
                        child: GestureDetector(
                          onTap: () async {
                            final captured =
                                await RealMediaPickerService.pickFromCamera(
                                  category: 'Wajah-Relawan',
                                  defaultAssetPath:
                                      'assets/images/face_scan_sample.png',
                                );
                            if (captured != null && mounted) {
                              setState(() {
                                _faceScanLocalFilePath = captured.localFilePath;
                                _faceDetectionFailed = false;
                              });
                              _startFaceScanSimulation();
                            }
                          },
                          child: SizedBox(
                            width: 327,
                            height: 336,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child:
                                      (_faceScanLocalFilePath != null &&
                                          File(
                                            _faceScanLocalFilePath!,
                                          ).existsSync())
                                      ? Image.file(
                                          File(_faceScanLocalFilePath!),
                                          width: 300,
                                          height: 312,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          'assets/images/face_scan_sample.png',
                                          width: 300,
                                          height: 312,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                // 4 Sudut Hijau (#46F080)
                                const Positioned.fill(
                                  child: CustomPaint(
                                    painter: _GreenFaceCornerBracketsPainter(
                                      color: Color(0xFF46F080),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 16,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          LucideIcons.camera,
                                          size: 13,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Ketuk untuk ambil foto kamera asli',
                                          style: TabanaTypography.mobileCaption
                                              .copyWith(
                                                color: Colors.white,
                                                fontSize: 11,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Status scan & progress bar (`174:3375`)
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'Sedang scan wajahmu',
                              style: TabanaTypography.mobileSubtitle.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF393C47),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 271,
                                height: 8,
                                color: const Color(0xFFAAAEBB),
                                alignment: Alignment.centerLeft,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 271 * _faceScanProgress,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF46F080),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                'Tolong pastikan agar wajahmu ada di tengah layar dan menghadap depan ya!',
                                textAlign: TextAlign.center,
                                style: TabanaTypography.mobileCaption.copyWith(
                                  fontSize: 12,
                                  color: const Color(0xFF121212),
                                  height: 1.5,
                                ),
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
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 6B. SIGN UP PETUGAS — SUCCESSFUL (`174:3382` — "Selamat bergabung, Pahlawan!")
  // ===========================================================================
  Widget _buildPetugasSignUpSuccessScreen() {
    final controller = ref.read(tabanaControllerProvider.notifier);

    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background ilustrasi penuh (`174:3383`)
          Image.asset('assets/images/auth_bg_rescue.png', fit: BoxFit.cover),
          // Karakter Rescuer di tengah (`174:3384`)
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            bottom: 90,
            child: Image.asset(
              'assets/images/auth_hero_rescuer.png',
              fit: BoxFit.contain,
            ),
          ),
          // Badge oranye "Selamat bergabung, Pahlawan!" di kiri atas (`174:3434`)
          Positioned(
            left: 28,
            top: 56,
            child: Container(
              width: 204,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: TabanaColors.brandPrimary,
                borderRadius: BorderRadius.circular(12.4),
                boxShadow: TabanaShadows.cardShadow,
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.messageSquare,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Selamat bergabung,\nPahlawan!',
                      style: TabanaTypography.dashboardBody.copyWith(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Tombol Hijau Muda "Lanjut" (`174:3431` — `#F0FDF4`, 52px height, 24px SemiBold)
          Positioned(
            left: 18,
            right: 18,
            bottom: 48,
            child: GestureDetector(
              onTap: () {
                controller.markRoleAuthenticated(UserRole.petugas);
                controller.showToast(
                  'Verifikasi wajah berhasil! Selamat bergabung di Tim Reaksi Cepat Tabana.',
                );
              },
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: TabanaShadows.cardShadow,
                ),
                alignment: Alignment.center,
                child: Text(
                  'Lanjut',
                  style: TabanaTypography.dashboardSection.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: TabanaColors.neutralText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 7. LOGIN PENGELOLA TEMPAT EVAKUASI (`188:2609`)
  // ===========================================================================
  Widget _buildPengelolaAuthFlow() {
    final controller = ref.read(tabanaControllerProvider.notifier);

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                // Header Ilustrasi Evakuasi EXIT (`188:2610`)
                SizedBox(
                  height: 258,
                  width: double.infinity,
                  child: Image.asset(
                    'assets/images/auth_bg_pengelola.png',
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 235),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang kembali',
                        style: TabanaTypography.dashboardSection.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: TabanaColors.neutralText,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (_pengelolaLoginInvalid) ...[
                        _buildRedInvalidAlert(
                          title: 'Akun tidak valid',
                          subtitle: 'Periksa ID Pengelola dan kata sandi Anda.',
                        ),
                        const SizedBox(height: 18),
                      ],
                      TabanaTextField(
                        label: 'ID Pengelola',
                        controller: _pengelolaLoginIdCtrl,
                        hintText: 'Masukkan ID Pengelola yang kamu miliki...',
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 18),
                      TabanaTextField(
                        label: 'Kata sandi',
                        controller: _pengelolaLoginPasswordCtrl,
                        hintText: 'Masukkan kata sandi',
                        obscureText: true,
                        fillColor: const Color(0xFFF9FAFB),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: TabanaButton(
                          label: 'Masuk',
                          fullWidth: true,
                          onPressed: () {
                            final idText = _pengelolaLoginIdCtrl.text.trim();
                            final passText = _pengelolaLoginPasswordCtrl.text
                                .trim();
                            if (idText.toLowerCase() == 'invalid' ||
                                passText.toLowerCase() == 'salah') {
                              setState(() => _pengelolaLoginInvalid = true);
                              return;
                            }
                            setState(() => _pengelolaLoginInvalid = false);
                            controller.markRoleAuthenticated(
                              UserRole.pengelola,
                            );
                            controller.showToast(
                              'Berhasil masuk sebagai Pengelola Posko (${idText.isEmpty ? "POSKO-DYK-01" : idText}).',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // BILAH PENGUJI CEPAT VARIAN STATE FIGMA (Normal vs Error/Invalid)
  // ===========================================================================
}

/// Painter untuk 4 siku sudut hijau `#46F080` pada pemindai Deteksi Wajah (`174:3370`)
class _GreenFaceCornerBracketsPainter extends CustomPainter {
  final Color color;

  const _GreenFaceCornerBracketsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    const double cornerLen = 40.0;
    const double r = 16.0;

    // Kiri Atas
    final topLeft = Path()
      ..moveTo(0, cornerLen)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(cornerLen, 0);
    canvas.drawPath(topLeft, paint);

    // Kanan Atas
    final topRight = Path()
      ..moveTo(size.width - cornerLen, 0)
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(size.width, 0, size.width, r)
      ..lineTo(size.width, cornerLen);
    canvas.drawPath(topRight, paint);

    // Kiri Bawah
    final bottomLeft = Path()
      ..moveTo(0, size.height - cornerLen)
      ..lineTo(0, size.height - r)
      ..quadraticBezierTo(0, size.height, r, size.height)
      ..lineTo(cornerLen, size.height);
    canvas.drawPath(bottomLeft, paint);

    // Kanan Bawah
    final bottomRight = Path()
      ..moveTo(size.width - cornerLen, size.height)
      ..lineTo(size.width - r, size.height)
      ..quadraticBezierTo(size.width, size.height, size.width, size.height - r)
      ..lineTo(size.width, size.height - cornerLen);
    canvas.drawPath(bottomRight, paint);
  }

  @override
  bool shouldRepaint(covariant _GreenFaceCornerBracketsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
