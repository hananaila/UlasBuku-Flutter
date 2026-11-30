import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';

enum MotionStage {
  initialFace,
  risingPeek,
  finalComplete,
}

/// Layar splash sekaligus halaman welcome dengan animasi 3 fase yang mulus.
/// Semua elemen (background, judul, maskot, tombol) hidup dalam satu kanvas.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  MotionStage _stage = MotionStage.initialFace;
  Timer? _timer1;
  Timer? _timer2;

  @override
  void initState() {
    super.initState();
    _timer1 = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() => _stage = MotionStage.risingPeek);
    });
    _timer2 = Timer(const Duration(milliseconds: 2150), () {
      if (!mounted) return;
      setState(() => _stage = MotionStage.finalComplete);
    });
  }

  @override
  void dispose() {
    _timer1?.cancel();
    _timer2?.cancel();
    super.dispose();
  }

  void _skipToComplete() {
    if (_stage != MotionStage.finalComplete) {
      _timer1?.cancel();
      _timer2?.cancel();
      setState(() => _stage = MotionStage.finalComplete);
    }
  }

  @override
  Widget build(BuildContext context) {
    const splash1Blue = AppColors.splashBlue;
    const creamBg = AppColors.warmCreamBg;
    const oldBurgundy = AppColors.oldBurgundy;

    final isInitial = _stage == MotionStage.initialFace;
    final isFinal = _stage == MotionStage.finalComplete;

    final bgColor = isInitial ? splash1Blue : creamBg;
    final titleColor = isInitial ? Colors.white : oldBurgundy;
    final titleOffsetY = isInitial ? 80.0 : -220.0;
    final faceOpacity = isInitial ? 1.0 : 0.0;
    final taglineOpacity = isInitial ? 0.0 : 1.0;

    final double mascotOffsetY;
    switch (_stage) {
      case MotionStage.initialFace:
        mascotOffsetY = 500.0;
      case MotionStage.risingPeek:
        mascotOffsetY = 210.0;
      case MotionStage.finalComplete:
        mascotOffsetY = 10.0;
    }
    final mascotOpacity = isInitial ? 0.0 : 1.0;

    final buttonsOffsetY = isFinal ? 0.0 : 160.0;
    final buttonsOpacity = isFinal ? 1.0 : 0.0;

    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _skipToComplete,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(begin: splash1Blue, end: bgColor),
          duration: const Duration(milliseconds: 850),
          curve: Curves.easeInOutCubic,
          builder: (context, animatedBg, child) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              color: animatedBg ?? bgColor,
              child: child,
            );
          },
          child: Stack(
            children: [
              // ── A. WAJAH MASKOT AWAL ──
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: faceOpacity < 0.01,
                  child: AnimatedOpacity(
                    opacity: faceOpacity,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                    child: Center(
                      child: Transform.translate(
                        offset: const Offset(0, -60),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Image.asset(
                            'assets/images/buki_face.png',
                            width: 270,
                            height: 270,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── B. JUDUL 'UlasBuku' & TAGLINE ──
              Positioned.fill(
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 80.0, end: titleOffsetY),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeOutCubic,
                      builder: (context, offsetY, _) {
                        return Transform.translate(
                          offset: Offset(0, offsetY),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TweenAnimationBuilder<Color?>(
                                tween: ColorTween(
                                  begin: Colors.white,
                                  end: titleColor,
                                ),
                                duration: const Duration(milliseconds: 750),
                                curve: Curves.easeInOutCubic,
                                builder: (context, color, _) {
                                  return Text(
                                    'UlasBuku',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w800,
                                      fontSize: 42,
                                      color: color ?? titleColor,
                                      letterSpacing: -0.5,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              AnimatedOpacity(
                                opacity: taglineOpacity,
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeInOut,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  child: Text(
                                    'Temukan bacaan tepat dari ulasan\npembaca terpercaya',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15,
                                      height: 22 / 15,
                                      color: oldBurgundy.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              // ── C. MASKOT BUKU FULL ──
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: mascotOpacity < 0.01,
                  child: AnimatedOpacity(
                    opacity: mascotOpacity,
                    duration: const Duration(milliseconds: 400),
                    child: Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 500.0, end: mascotOffsetY),
                        duration: const Duration(milliseconds: 850),
                        curve: Curves.easeOutCubic,
                        builder: (context, offsetY, child) {
                          return Transform.translate(
                            offset: Offset(0, offsetY),
                            child: child,
                          );
                        },
                        child: SizedBox(
                          width: screenWidth * 0.85,
                          child: AspectRatio(
                            aspectRatio: 0.95,
                            child: Image.asset(
                              'assets/images/buki_full.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── D. TOMBOL AKSI ──
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !isFinal,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 28,
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: AnimatedOpacity(
                          opacity: buttonsOpacity,
                          duration: const Duration(milliseconds: 500),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 160.0,
                              end: buttonsOffsetY,
                            ),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                            builder: (context, offsetY, child) {
                              return Transform.translate(
                                offset: Offset(0, offsetY),
                                child: child,
                              );
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Button 1: Daftar Akun Baru
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        Get.toNamed(AppRoutes.register),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: oldBurgundy,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(50),
                                        side: const BorderSide(
                                          color: oldBurgundy,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Daftar Akun Baru',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Button 2: Masuk ke Akun
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        Get.toNamed(AppRoutes.login),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: creamBg,
                                      foregroundColor: oldBurgundy,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(50),
                                        side: const BorderSide(
                                          color: oldBurgundy,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Masuk ke Akun',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
