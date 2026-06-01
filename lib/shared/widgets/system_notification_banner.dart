import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data
// ─────────────────────────────────────────────────────────────────────────────
class SystemNotification {
  final String icon;
  final String title;
  final String subtitle;

  const SystemNotification({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget
// ─────────────────────────────────────────────────────────────────────────────
class SystemNotificationBanner extends StatefulWidget {
  final SystemNotification notification;
  final VoidCallback? onDismiss;

  const SystemNotificationBanner({
    super.key,
    required this.notification,
    this.onDismiss,
  });

  /// Show a banner using an [OverlayEntry].
  static void show(
    BuildContext context, {
    required SystemNotification notification,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _BannerOverlayWrapper(
        notification: notification,
        onDismiss: entry.remove,
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<SystemNotificationBanner> createState() =>
      _SystemNotificationBannerState();
}

class _SystemNotificationBannerState extends State<SystemNotificationBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _slideAnim = Tween<Offset>(
            begin: const Offset(0, -1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

    _ctrl.forward();
    _scheduleAutoDismiss();
  }

  void _scheduleAutoDismiss() async {
    await Future.delayed(const Duration(milliseconds: 2700));
    if (!mounted) return;
    await _ctrl.reverse();
    widget.onDismiss?.call();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: _buildBanner(),
      ),
    );
  }

  Widget _buildBanner() {
    return Material(
      type: MaterialType.transparency,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: kBgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: const BorderSide(color: kNeonBlue, width: 3),
            top: BorderSide(color: kCardBorder.withOpacity(0.6)),
            right: BorderSide(color: kCardBorder.withOpacity(0.6)),
            bottom: BorderSide(color: kCardBorder.withOpacity(0.6)),
          ),
          boxShadow: [
            BoxShadow(
              color: kNeonBlue.withOpacity(0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(
              widget.notification.icon,
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.notification.title,
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 12,
                      color: kTextPrimary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.notification.subtitle,
                    style: const TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 12,
                      color: kTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.close, color: kTextSecondary, size: 16),
          ],
        ),
      ),
    );
  }
}

// ── Overlay wrapper positions the banner at top of screen ──────────────────
class _BannerOverlayWrapper extends StatelessWidget {
  final SystemNotification notification;
  final VoidCallback onDismiss;

  const _BannerOverlayWrapper({
    required this.notification,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 4,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: SystemNotificationBanner(
          notification: notification,
          onDismiss: onDismiss,
        ),
      ),
    );
  }
}
