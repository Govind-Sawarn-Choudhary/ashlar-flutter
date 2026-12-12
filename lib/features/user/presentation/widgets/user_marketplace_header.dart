import 'package:ashlar_lawyer_hub/core/constants/app_assets.dart';
import 'package:ashlar_lawyer_hub/core/layout/figma_scale.dart';
import 'package:ashlar_lawyer_hub/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Shared top bar — Figma dashboard / lawyers `7125:2287`–`7125:2299`.
class UserMarketplaceHeader extends StatelessWidget {
  const UserMarketplaceHeader({
    super.key,
    required this.scale,
    this.userName,
    this.location,
    this.onWalletTap,
    this.onNotificationsTap,
    this.unreadNotifications = 0,
  });

  final FigmaScale scale;
  final String? userName;
  final String? location;
  final VoidCallback? onWalletTap;
  final VoidCallback? onNotificationsTap;
  final int unreadNotifications;

  String get _heyLine {
    final raw = userName?.trim();
    if (raw == null || raw.isEmpty) {
      return 'Hey, there';
    }
    return 'Hey, ${raw.split(RegExp(r'\s+')).first}';
  }

  String get _locationLine {
    final loc = location?.trim();
    if (loc != null && loc.isNotEmpty) {
      return loc;
    }
    return 'Set your location';
  }

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return SizedBox(
      height: s.s(100),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: s.s(12),
            top: s.s(60),
            width: s.s(38),
            height: s.s(34),
            child: Image.asset(
              AppAssets.userDashboardHeaderLogo,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  Image.asset(AppAssets.splashLogo, fit: BoxFit.contain),
            ),
          ),
          Positioned(
            left: s.s(55),
            top: s.s(62),
            right: s.s(100),
            child: Text(
              _heyLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.inter(
                fontSize: s.fs(14),
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.24,
              ),
            ),
          ),
          Positioned(
            left: s.s(72),
            top: s.s(81),
            right: s.s(100),
            child: Text(
              _locationLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.inter(
                fontSize: s.fs(12),
                fontWeight: FontWeight.w300,
                color: Colors.white,
                letterSpacing: -0.24,
              ),
            ),
          ),
          Positioned(
            left: s.s(264),
            top: s.s(61),
            width: s.s(40),
            height: s.s(40),
            child: _HeaderIconTap(
              icon: Icons.account_balance_wallet_outlined,
              onTap: onWalletTap,
            ),
          ),
          Positioned(
            left: s.s(302),
            top: s.s(61),
            width: s.s(40),
            height: s.s(40),
            child: _HeaderIconTap(
              icon: Icons.notifications_outlined,
              badge: unreadNotifications > 0,
              onTap: onNotificationsTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconTap extends StatelessWidget {
  const _HeaderIconTap({
    required this.icon,
    required this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 26),
            if (badge)
              const Positioned(
                right: 6,
                top: 6,
                child: CircleAvatar(
                  radius: 4,
                  backgroundColor: Color(0xFFF87171),
                ),
              ),
          ],
        ),
      ),
    );
  }
}