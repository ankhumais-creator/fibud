import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Glowing goal card for 100% completion celebration
class GlowingGoalCard extends StatefulWidget {
  final bool isDark;
  final String goalName;
  final double goalTarget;
  final double goalSaved;
  final double progress;
  final VoidCallback onTap;
  final VoidCallback onCelebrate;
  final String Function(double) formatCurrency;

  const GlowingGoalCard({
    super.key,
    required this.isDark,
    required this.goalName,
    required this.goalTarget,
    required this.goalSaved,
    required this.progress,
    required this.onTap,
    required this.onCelebrate,
    required this.formatCurrency,
  });

  @override
  State<GlowingGoalCard> createState() => _GlowingGoalCardState();
}

class _GlowingGoalCardState extends State<GlowingGoalCard>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  AnimationController? _celebrationController;
  Animation<double>? _explodeAnimation;
  Animation<double>? _fadeAnimation;

  bool _isCelebrating = false;
  List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    _glowController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    _celebrationController?.dispose();
    super.dispose();
  }

  void _startCelebration() {
    if (_isCelebrating) return;

    setState(() {
      _isCelebrating = true;
      _particles = _generateParticles();
    });

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _explodeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _celebrationController!,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _celebrationController!,
        curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
      ),
    );

    _celebrationController!.addListener(() {
      setState(() {});
    });

    _celebrationController!.forward().then((_) {
      widget.onCelebrate();
    });
  }

  List<_Particle> _generateParticles() {
    final random = Random();
    final colors = [
      AppColors.goalGold,
      AppColors.goalOrange,
      AppColors.error,
      AppColors.success,
      AppColors.primary,
      const Color(0xFF74B9FF),
      const Color(0xFFFF85C0),
      const Color(0xFFFFEB3B),
    ];

    return List.generate(80, (index) {
      final angle = (index * 4.5) * 3.14159 / 180;
      final speed = 150.0 + random.nextDouble() * 250;
      final randomFactor = 0.7 + random.nextDouble() * 0.6;
      return _Particle(
        x: (random.nextDouble() - 0.5) * 40,
        y: (random.nextDouble() - 0.5) * 20,
        vx: cos(angle) * speed * randomFactor,
        vy: sin(angle) * speed * randomFactor - 100,
        color: colors[random.nextInt(colors.length)],
        size: 4.0 + random.nextDouble() * 10.0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCelebrating) {
      return _buildCelebrationView();
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          final pulseValue = _glowAnimation.value;

          return GestureDetector(
            onTap: _startCelebration,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.isDark ? const Color(0xFF2D3436) : Colors.white,
                    widget.isDark
                        ? Color.lerp(const Color(0xFF2D3436),
                            AppColors.goalGold, pulseValue * 0.2)!
                        : Color.lerp(
                            Colors.white, AppColors.goalGold, pulseValue * 0.15)!,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Color.lerp(
                    AppColors.goalGold.withValues(alpha: 0.4),
                    AppColors.goalGold,
                    pulseValue,
                  )!,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goalGold
                        .withValues(alpha: 0.3 + (pulseValue * 0.4)),
                    blurRadius: 15 + (pulseValue * 20),
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: AppColors.goalOrange
                        .withValues(alpha: 0.2 + (pulseValue * 0.3)),
                    blurRadius: 30 + (pulseValue * 15),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color:
                        const Color(0xFFFFE066).withValues(alpha: pulseValue * 0.3),
                    blurRadius: 40,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: _buildContent(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCelebrationView() {
    final progress = _explodeAnimation?.value ?? 0.0;
    final fade = _fadeAnimation?.value ?? 1.0;
    final screenSize = MediaQuery.of(context).size;
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height * 0.3;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: progress * 0.3),
                  ),
                ),
                ..._particles.map((particle) {
                  final x =
                      centerX + particle.x + particle.vx * progress * 2;
                  final y = centerY +
                      particle.y +
                      particle.vy * progress * 2 +
                      (200 * progress * progress);
                  return Positioned(
                    left: x,
                    top: y,
                    child: Opacity(
                      opacity: ((1.0 - progress * 0.8)).clamp(0.0, 1.0),
                      child: Transform.rotate(
                        angle: progress * 6.28 * (particle.size / 8),
                        child: Container(
                          width: particle.size * (1 + progress * 0.5),
                          height: particle.size * (1 + progress * 0.5),
                          decoration: BoxDecoration(
                            color: particle.color,
                            shape: particle.size > 10
                                ? BoxShape.rectangle
                                : BoxShape.circle,
                            borderRadius:
                                particle.size > 10 ? BorderRadius.circular(2) : null,
                            boxShadow: [
                              BoxShadow(
                                color: particle.color.withValues(alpha: 0.7),
                                blurRadius: 8 + (progress * 10),
                                spreadRadius: progress * 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          child: Opacity(
            opacity: fade,
            child: Transform.scale(
              scale: 1.0 + (progress * 0.5),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.goalGold,
                      AppColors.goalOrange,
                      AppColors.error,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.goalGold.withValues(alpha: 0.6),
                      blurRadius: 40 * progress,
                      spreadRadius: 20 * progress,
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "🎉🎊🏆🎊🎉",
                        style: TextStyle(fontSize: 24 + (progress * 8)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "TARGET TERCAPAI!",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AnimatedBuilder(
              animation: _glowAnimation,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        AppColors.goalGold
                            .withValues(alpha: 0.3 + (_glowAnimation.value * 0.2)),
                        AppColors.goalGold.withValues(alpha: 0.1),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.goalGold
                            .withValues(alpha: _glowAnimation.value * 0.5),
                        blurRadius: 10,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.emoji_events,
                    color: AppColors.goalGold,
                    size: 22,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Text(
                      "🎉 TARGET TERCAPAI!",
                      style: TextStyle(
                        fontSize: 10,
                        color: Color.lerp(AppColors.goalGold, AppColors.goalOrange,
                            _glowAnimation.value),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        shadows: [
                          Shadow(
                            color: AppColors.goalGold
                                .withValues(alpha: _glowAnimation.value * 0.5),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 2),
                Text(
                  widget.goalName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : const Color(0xFF2D3436),
                  ),
                ),
              ],
            ),
            const Spacer(),
            AnimatedBuilder(
              animation: _glowAnimation,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.goalGold.withValues(
                            alpha: 0.2 + (_glowAnimation.value * 0.15)),
                        AppColors.goalOrange.withValues(
                            alpha: 0.2 + (_glowAnimation.value * 0.1)),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.goalGold.withValues(
                          alpha: 0.5 + (_glowAnimation.value * 0.5)),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.goalGold
                            .withValues(alpha: _glowAnimation.value * 0.4),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    "100%",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goalGold,
                      shadows: [
                        Shadow(
                          color: AppColors.goalGold
                              .withValues(alpha: _glowAnimation.value * 0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildProgressBar(),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Terkumpul: ${widget.formatCurrency(widget.goalSaved)}",
              style: TextStyle(
                fontSize: 10,
                color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              "Target: ${widget.formatCurrency(widget.goalTarget)}",
              style: TextStyle(
                fontSize: 10,
                color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Stack(
      children: [
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: widget.isDark ? Colors.grey[700] : Colors.grey[200],
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              height: 8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.goalGold,
                    Color.lerp(
                        AppColors.goalGold, AppColors.goalOrange, _glowAnimation.value)!,
                    AppColors.goalGold,
                  ],
                ),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goalGold
                        .withValues(alpha: 0.5 + (_glowAnimation.value * 0.3)),
                    blurRadius: 8 + (_glowAnimation.value * 8),
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            );
          },
        ),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: -1.0, end: 2.0),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.linear,
          builder: (context, shimmerPos, child) {
            return Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  begin: Alignment(shimmerPos - 1, 0),
                  end: Alignment(shimmerPos, 0),
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            );
          },
          onEnd: () {
            if (mounted) setState(() {});
          },
        ),
      ],
    );
  }
}

/// Particle class for celebration animation
class _Particle {
  final double x;
  final double y;
  final double vx;
  final double vy;
  final Color color;
  final double size;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
  });
}
