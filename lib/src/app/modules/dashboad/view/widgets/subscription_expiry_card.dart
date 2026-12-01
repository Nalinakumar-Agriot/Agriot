import 'package:flutter/material.dart';
import '../../../subscription/model/subscription_alert_logic.dart';

class SubscriptionExpiryCard extends StatefulWidget {
  final String packageName;
  final String expiryDate;
  final int daysRemaining;
  final VoidCallback onRenew;

  const SubscriptionExpiryCard({
    super.key,
    required this.packageName,
    required this.expiryDate,
    required this.daysRemaining,
    required this.onRenew,
  });

  @override
  State<SubscriptionExpiryCard> createState() => _SubscriptionExpiryCardState();
}

class _SubscriptionExpiryCardState extends State<SubscriptionExpiryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    // Setup smooth breathing/pulsing animation loop (1.5 seconds)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.012,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _glowAnimation = Tween<double>(
      begin: 0.2,
      end: 0.55,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isExpired = widget.daysRemaining < 0;
    final countdownProgress = finalWeekExpiryProgress(widget.daysRemaining);

    // Modern High-Contrast Color Palettes
    // Expired: Modern Crimson Gradient (#EF4444 -> #B91C1C)
    // Warning: Vibrant Amber Gold Gradient (#F59E0B -> #D97706)
    final List<Color> gradientColors = isExpired
        ? [const Color(0xFFEF4444), const Color(0xFFB91C1C)]
        : [Colors.deepOrange, Colors.orange];

    final String statusText = isExpired
        ? 'Subscription Expired'
        : widget.daysRemaining == 0
        ? 'Expires today'
        : 'Expires in ${widget.daysRemaining} day${widget.daysRemaining == 1 ? '' : 's'}';

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withValues(
                  alpha: _glowAnimation.value,
                ),
                blurRadius: 22,
                spreadRadius: 1,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Background Watermark Icon with soft opacity
              Positioned(
                right: -10,
                top: -10,
                child: Icon(
                  isExpired ? Icons.restore : Icons.hourglass_bottom_rounded,
                  size: 120,
                  color: Colors.white.withAlpha(50),
                ),
              ),

              // Card Content
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row: Status Badge & Package Name
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white30, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isExpired
                                    ? Icons.error_rounded
                                    : Icons.access_alarm_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                statusText.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          widget.packageName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Title & Message
                    Text(
                      isExpired ? 'Access Suspended!' : 'Action Required!',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                        color: Colors.white,
                      ),
                    ),
                    // const SizedBox(height: 3),
                    Text(
                      isExpired
                          ? 'Your subscription has ended. Renew now to restore full access to your data and features.'
                          : 'Your active plan is ending on ${widget.expiryDate}. Renew now to avoid any service interruption.',
                      textAlign: TextAlign.justify,
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: countdownProgress,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.3),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Final-week expiry countdown',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // High-Contrast Action Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: widget.onRenew,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: gradientColors.first,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              size: 18,
                              color: gradientColors.first,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Renew Subscription Now',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
