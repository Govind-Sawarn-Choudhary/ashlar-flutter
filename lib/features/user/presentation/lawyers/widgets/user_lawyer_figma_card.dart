import 'package:ashlar_lawyer_hub/core/layout/figma_scale.dart';
import 'package:ashlar_lawyer_hub/core/theme/app_typography.dart';
import 'package:ashlar_lawyer_hub/features/user/data/models/user_booking_context.dart';
import 'package:ashlar_lawyer_hub/features/user/data/models/user_marketplace_models.dart';
import 'package:ashlar_lawyer_hub/features/user/user_routes.dart';
import 'package:flutter/material.dart';

/// Lawyer list card — Figma `7125:2380` (243px) / `7125:2426` (213px).
class UserLawyerFigmaCard extends StatelessWidget {
  const UserLawyerFigmaCard({
    super.key,
    required this.scale,
    required this.lawyer,
    required this.onOpenProfile,
    this.compact = false,
  });

  final FigmaScale scale;
  final UserLawyerSummary lawyer;
  final VoidCallback onOpenProfile;
  final bool compact;

  static String maskName(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return 'Lawyer';
    }
    return parts
        .map((part) {
          if (part.length <= 2) {
            return part;
          }
          return '${part.substring(0, 2)}${'*' * (part.length - 2)}';
        })
        .join(' ');
  }

  String _feeLabel(String type, {bool short = false}) {
    final amount = lawyer.feeAmountFor(type);
    if (amount == null) {
      return short ? '—' : 'Rs. —';
    }
    if (short) {
      return 'Rs. ${amount.toStringAsFixed(0)}/min.';
    }
    return 'Rs. ${amount.toStringAsFixed(0)}/min.';
  }

  void _book(BuildContext context, {required String mode, required String type}) {
    Navigator.of(context).pushNamed(
      UserRoutes.lawyerDetail,
      arguments: UserBookingContext(
        lawyerId: lawyer.id,
        lawyerName: lawyer.fullName,
        mode: mode,
        consultationType: type,
      ),
    );
  }

  void _bookOnline(BuildContext context, String type) {
    _book(context, mode: 'online', type: type);
  }

  @override
  Widget build(BuildContext context) {
    final s = scale;
    const gold = Color(0xFFBA8220);
    final cardH = compact ? 213.0 : 243.0;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(s.s(20)),
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onOpenProfile,
        child: SizedBox(
          height: s.s(cardH),
          width: s.s(329),
          child: Stack(
            children: [
              Positioned(
                left: s.s(15),
                top: s.s(compact ? 24 : 34),
                child: Text(
                  maskName(lawyer.fullName),
                  style: AppTypography.inter(
                    fontSize: s.fs(24),
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                    height: 1.35,
                  ),
                ),
              ),
              if (compact)
                Positioned(
                  left: s.s(16),
                  top: s.s(62),
                  right: s.s(140),
                  child: _MetaRow(
                    scale: s,
                    icon: Icons.schedule,
                    text: '30-40 min',
                  ),
                ),
              Positioned(
                left: s.s(compact ? 16 : 14),
                top: s.s(compact ? 92 : 76),
                right: s.s(140),
                child: _MetaRow(
                  scale: s,
                  icon: Icons.location_on_outlined,
                  text: lawyer.location ?? 'New Delhi, Noida',
                ),
              ),
              Positioned(
                left: s.s(compact ? 17 : 15),
                top: s.s(compact ? 126 : 110),
                right: s.s(140),
                child: _MetaRow(
                  scale: s,
                  icon: Icons.language,
                  text: lawyer.experienceYears?.isNotEmpty == true
                      ? lawyer.experienceYears!
                      : 'Hindi, Tamil',
                ),
              ),
              Positioned(
                right: s.s(14),
                top: s.s(20),
                width: s.s(121),
                height: s.s(138),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(s.s(20)),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFE0E0E0), Color(0xFFBDBDBD)],
                      ),
                    ),
                    child: Icon(
                      Icons.person,
                      size: s.s(64),
                      color: Colors.black26,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: s.s(28),
                top: s.s(28),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: s.s(6),
                    vertical: s.s(2),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(s.s(8)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, color: gold, size: s.s(12)),
                      Text(
                        '4.5',
                        style: AppTypography.inter(
                          fontSize: s.fs(12),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: s.s(13),
                right: s.s(13),
                bottom: s.s(14),
                child: compact ? _compactActions(context, s) : _fullActions(context, s),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fullActions(BuildContext context, FigmaScale s) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: s.s(117),
              child: _ActionPill(
                scale: s,
                borderColor: const Color(0xFF6FB74E),
                icon: Icons.call,
                label: 'Call | ${_feeLabel('audio')}',
                onTap: () => _bookOnline(context, 'audio'),
              ),
            ),
            SizedBox(width: s.s(8)),
            Expanded(
              child: _ActionPill(
                scale: s,
                borderColor: const Color(0xFF1E88E5),
                icon: Icons.videocam_outlined,
                label: 'Video Call | ${_feeLabel('video')}',
                onTap: () => _bookOnline(context, 'video'),
              ),
            ),
          ],
        ),
        SizedBox(height: s.s(10)),
        Row(
          children: [
            SizedBox(
              width: s.s(116),
              child: _ActionPill(
                scale: s,
                borderColor: const Color(0xFF8AE9B8),
                icon: Icons.chat_bubble_outline,
                label: 'Chat | ${_feeLabel('chat')}',
                onTap: () => _bookOnline(context, 'chat'),
              ),
            ),
            SizedBox(width: s.s(10)),
            SizedBox(
              width: s.s(123),
              child: _ActionPill(
                scale: s,
                borderColor: const Color(0xFFBD2222),
                icon: Icons.calendar_today_outlined,
                label: 'Schedule Meet',
                onTap: () => _book(context, mode: 'offline', type: 'physical'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _compactActions(BuildContext context, FigmaScale s) {
    return Row(
      children: [
        SizedBox(
          width: s.s(74),
          child: _ActionPill(
            scale: s,
            borderColor: const Color(0xFF6FB74E),
            icon: Icons.call,
            label: 'Call',
            onTap: () => _bookOnline(context, 'audio'),
          ),
        ),
        SizedBox(width: s.s(8)),
        SizedBox(
          width: s.s(88),
          child: _ActionPill(
            scale: s,
            borderColor: const Color(0xFF1E88E5),
            icon: Icons.videocam_outlined,
            label: 'Video Call',
            onTap: () => _bookOnline(context, 'video'),
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.scale,
    required this.icon,
    required this.text,
  });

  final FigmaScale scale;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      children: [
        Container(
          width: s.s(24),
          height: s.s(24),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(s.s(9.6)),
            border: Border.all(color: const Color(0xFFDBDBDB), width: 0.5),
          ),
          child: Icon(icon, size: s.s(14), color: Colors.black45),
        ),
        SizedBox(width: s.s(6)),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.inter(
              fontSize: s.fs(12),
              color: Colors.black.withValues(alpha: 0.5),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.scale,
    required this.borderColor,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final FigmaScale scale;
  final Color borderColor;
  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(s.s(16)),
        child: Container(
          height: s.s(24),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: s.s(4)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s.s(16)),
            border: Border.all(color: borderColor, width: 0.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: s.s(14), color: Colors.black87),
                SizedBox(width: s.s(2)),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.inter(
                    fontSize: s.fs(9),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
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