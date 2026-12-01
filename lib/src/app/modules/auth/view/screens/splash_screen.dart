import 'package:argiot/src/core/app_colors.dart';
import 'package:argiot/src/core/app_images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/splash_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;

  late Animation<double> _bgFade;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _node1Scale;
  late Animation<double> _node2Scale;
  late Animation<double> _node3Scale;
  late Animation<double> _node4Scale;
  late Animation<double> _node5Scale;
  late Animation<double> _node6Scale;
  late Animation<double> _nodesFade;
  late Animation<double> _textFade;
  late Animation<double> _textSlide;

  @override
  void initState() {
    super.initState();
    Get.find<SplashController>();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _bgFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.1, 0.5, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.1, 0.4, curve: Curves.easeIn),
      ),
    );

    // Staggered node pop-ins
    _node1Scale = _nodeAnim(0.40);
    _node2Scale = _nodeAnim(0.48);
    _node3Scale = _nodeAnim(0.56);
    _node4Scale = _nodeAnim(0.56);
    _node5Scale = _nodeAnim(0.64);
    _node6Scale = _nodeAnim(0.64);

    _nodesFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.4, 0.6, curve: Curves.easeIn),
      ),
    );

    _textSlide = Tween<double>(begin: 28.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOutQuart),
      ),
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.7, 0.95, curve: Curves.easeIn),
      ),
    );

    _mainController.forward();
  }

  Animation<double> _nodeAnim(double start) =>
      Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _mainController,
          curve: Interval(start, start + 0.25, curve: Curves.easeOutBack),
        ),
      );

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    // Logo center: horizontally centered, 42% down the screen
    final lx = w / 2; // logo center X
    final ly = h * 0.42; // logo center Y
    const double logoR = 45.0; // logo radius = 130/2

    // Node orbit radius
    const double orbitX = 100.0; // horizontal spread
    const double orbitY = 110.0; // vertical spread
    const double nw = 68.0; // node widget width estimate
    const double nh = 82.0; // node widget height estimate

    return Scaffold(
      backgroundColor:  AppColors.background,
      body: AnimatedBuilder(
        animation: Listenable.merge([_mainController, _pulseController]),
        builder: (context, child) => Stack(
          children: [
            // ── BG orbs ──
            FadeTransition(
              opacity: _bgFade,
              child: Stack(
                children: [
                  Positioned(
                    top: -w * 0.25,
                    left: -w * 0.25,
                    child: _circle(
                      w * 0.7,
                      AppColors.primary.withValues(alpha: 0.08),
                    ),
                  ),
                  Positioned(
                    top: -w * 0.04,
                    left: -w * 0.04,
                    child: _circle(
                      w * 0.3,
                      AppColors.primary.withValues(alpha: 0.12),
                    ),
                  ),
                  Positioned(
                    bottom: -w * 0.3,
                    right: -w * 0.3,
                    child: _circle(
                      w * 0.75,
                      AppColors.primary.withValues(alpha: 0.11),
                    ),
                  ),
                  Positioned(
                    bottom: -w * 0.04,
                    right: -w * 0.04,
                    child: _circle(
                      w * 0.32,
                      AppColors.primary.withValues(alpha: 0.18),
                    ),
                  ),
                  // Dot grids
                  Positioned(
                    top: 48,
                    left: 28,
                    child: _dotGrid(AppColors.primary.withValues(alpha: 0.18)),
                  ),
                  Positioned(
                    bottom: 48,
                    right: 28,
                    child: _dotGrid(AppColors.primary.withValues(alpha: 0.18)),
                  ),
                ],
              ),
            ),

            // ── Pulsing orbit ring (behind logo) ──
            Positioned(
              left: lx - logoR - 16,
              top: ly - logoR - 16,
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 1.0,
                  end: 1.12,
                ).animate(_pulseController),
                child: _circle(
                  (logoR + 16) * 2,
                  Colors.transparent,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    width: 2,
                  ),
                ),
              ),
            ),

            // ══ 6 IoT Nodes ══
            // Row 1 — top-left: FIELD MGMT
            _nodeAt(
              left: lx - orbitX - nw / 2,
              top: ly - orbitY - nh / 2,
              scale: _node1Scale,
              fade: _nodesFade,
              icon: Icons.grass_outlined,
              label: 'FIELD MGMT',
              iconColor: const Color(0xFF16A34A),
              bgColor: const Color(0xFFDCFCE7),
            ),

            // Row 1 — top-right: CROP MGMT
            _nodeAt(
              left: lx + orbitX - nw / 2,
              top: ly - orbitY - nh / 2,
              scale: _node2Scale,
              fade: _nodesFade,
              icon: Icons.eco_outlined,
              label: 'CROP MGMT',
              iconColor: const Color(0xFF10B981),
              bgColor: const Color(0xFFD1FAE5),
            ),

            // Row 2 — mid-left: INVENTORY
            _nodeAt(
              left: lx - orbitX * 1.4 - nw / 2,
              top: ly - nh / 2,
              scale: _node3Scale,
              fade: _nodesFade,
              icon: Icons.inventory_2_outlined,
              label: 'INVENTORY',
              iconColor: const Color(0xFF3B82F6),
              bgColor: const Color(0xFFEFF6FF),
            ),

            // Row 2 — mid-right: FINANCE
            _nodeAt(
              left: lx + orbitX * 1.4 - nw / 2,
              top: ly - nh / 2,
              scale: _node4Scale,
              fade: _nodesFade,
              icon: Icons.account_balance_wallet_outlined,
              label: 'FINANCE',
              iconColor: AppColors.primary,
              bgColor: const Color(0xFFFFF7ED),
            ),

            // Row 3 — bottom-left: WORKFORCE
            _nodeAt(
              left: lx - orbitX - nw / 2,
              top: ly + orbitY - nh / 2,
              scale: _node5Scale,
              fade: _nodesFade,
              icon: Icons.people_outline,
              label: 'WORKFORCE',
              iconColor: const Color(0xFF8B5CF6),
              bgColor: const Color(0xFFF3E8FF),
            ),

            // Row 3 — bottom-right: SALES
            _nodeAt(
              left: lx + orbitX - nw / 2,
              top: ly + orbitY - nh / 2,
              scale: _node6Scale,
              fade: _nodesFade,
              icon: Icons.bar_chart_outlined,
              label: 'SALES',
              iconColor: const Color(0xFFF59E0B),
              bgColor: const Color(0xFFFFFBEB),
            ),

            // ── Central Logo ──
            Positioned(
              left: lx - logoR,
              top: ly - logoR,
              child: Transform.scale(
                scale: _logoScale.value,
                child: Opacity(
                  opacity: _logoFade.value,
                  child: Container(
                    width: logoR * 2,
                    height: logoR * 2,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 28,
                          spreadRadius: 8,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(22.0),
                      child: Image.asset(AppImages.logo),
                    ),
                  ),
                ),
              ),
            ),

            // ── Bottom Text ──
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Transform.translate(
                offset: Offset(0, _textSlide.value),
                child: Opacity(
                  opacity: _textFade.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'AGRIOT',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          letterSpacing: 10.0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 28,
                            height: 2,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'SMART FARMING',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              letterSpacing: 4.0,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 28,
                            height: 2,
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Node widget positioned at exact screen coordinates ──
  Widget _nodeAt({
    required double left,
    required double top,
    required Animation<double> scale,
    required Animation<double> fade,
    required IconData icon,
    required String label,
    required Color iconColor,
    required Color bgColor,
  }) => Positioned(
    left: left,
    top: top,
    child: ScaleTransition(
      scale: scale,
      child: FadeTransition(
        opacity: fade,
        child: SizedBox(
          width: 68,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withValues(alpha: 0.22),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 7.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _circle(double size, Color color, {Border? border}) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: border,
    ),
  );

  Widget _dotGrid(Color color) => Column(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(
      4,
      (row) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            4,
            (col) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
