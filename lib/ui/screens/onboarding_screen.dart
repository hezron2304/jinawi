import 'package:flutter/material.dart' hide Text;
import '../../data/jinawi_storage.dart';
import '../components/image_mappers.dart';
import '../components/localized_text.dart';
import '../theme/jinawi_theme.dart';

class _OnboardingSlide {
  final String title;
  final String subtitle;
  final String imageAsset;

  const _OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
  });
}

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _index = 0;

  static const _slides = [
    _OnboardingSlide(
      title: 'Kelola Keuangan &\nUsaha Lebih Mudah',
      subtitle:
          'Pantau harga bahan harian, catat pesanan, dan jaga keuntungan usahamu bersama Jinawi.',
      imageAsset: JinawiAssets.onboarding1,
    ),
    _OnboardingSlide(
      title: 'Agen AI Tawar Harga\nOtomatis ke Toko',
      subtitle:
          'Cukup tulis pesanan — agen menanyakan stok dan menawar harga lewat Telegram atau WhatsApp.',
      imageAsset: JinawiAssets.onboarding2,
    ),
    _OnboardingSlide(
      title: 'Jaga Margin &\nProfit Setiap Hari',
      subtitle:
          'Hitung modal per porsi secara akurat, bandingkan paket toko, dan amankan margin usahamu.',
      imageAsset: JinawiAssets.onboarding3,
    ),
  ];

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    await JinawiStorage().setOnboardingDone(true);
    if (!mounted) return;
    widget.onFinished();
  }

  void _next() {
    if (_index < _slides.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      _complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF4),
      body: Stack(
        children: [
          // Soft botanical green gradient matching reference design
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFAFDF9),
                    Color(0xFFEDF8E8),
                    Color(0xFFCCEBC2),
                  ],
                  stops: [0.0, 0.56, 1.0],
                ),
              ),
            ),
          ),

          Column(
            children: [
              SizedBox(height: topPad + 14),

              // Top brand header + Lewati pill
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: JinawiColors.emeraldDark,
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [
                              BoxShadow(
                                color: JinawiColors.emeraldDark
                                    .withValues(alpha: 0.18),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Image.asset(
                            JinawiAssets.logo,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Jinawi',
                          style: tt.titleLarge?.copyWith(
                            fontFamily: 'PlusJakartaSans',
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            color: JinawiColors.emeraldDark,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                    Material(
                      color: const Color(0xFFF0F7EE),
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: JinawiColors.emeraldPrimary
                              .withValues(alpha: 0.18),
                        ),
                      ),
                      child: InkWell(
                        key: const Key('onboarding_skip_btn'),
                        onTap: _complete,
                        borderRadius: BorderRadius.circular(50),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Lewati',
                                style: tt.labelLarge?.copyWith(
                                  fontFamily: 'PlusJakartaSans',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: JinawiColors.emeraldDark,
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 17,
                                color: JinawiColors.emeraldDark,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Clean, airy slides with seamless 3D artwork
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final s = _slides[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          Text(
                            s.title,
                            textAlign: TextAlign.center,
                            style: tt.headlineMedium?.copyWith(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.w800,
                              fontSize: 27,
                              height: 1.22,
                              letterSpacing: -0.6,
                              color: JinawiColors.emeraldDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              s.subtitle,
                              textAlign: TextAlign.center,
                              style: tt.bodyMedium?.copyWith(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                height: 1.5,
                                color: const Color(0xFF4F6657),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: 56,
                            height: 4,
                            decoration: BoxDecoration(
                              color: JinawiColors.goldTertiary,
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: Image.asset(
                                s.imageAsset,
                                width: double.infinity,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Bottom rounded white CTA card matching reference design
              Container(
                width: double.infinity,
                margin: EdgeInsets.fromLTRB(20, 0, 20, bottomPad + 20),
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: JinawiColors.emeraldDark.withValues(alpha: 0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active
                                ? JinawiColors.emeraldPrimary
                                : const Color(0xFFD0DEC9),
                            borderRadius: BorderRadius.circular(50),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        key: const Key('onboarding_next_btn'),
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          backgroundColor: JinawiColors.emeraldPrimary,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isLast ? 'Mulai Sekarang' : 'Selanjutnya',
                              style: tt.titleSmall?.copyWith(
                                fontFamily: 'PlusJakartaSans',
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 19),
                          ],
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
    );
  }
}
