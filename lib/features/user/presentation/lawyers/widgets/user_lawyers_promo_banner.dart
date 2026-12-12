import 'package:ashlar_lawyer_hub/core/layout/figma_scale.dart';
import 'package:ashlar_lawyer_hub/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Promo card — Figma `7125:2328` (326×163).
class UserLawyersPromoBanner extends StatelessWidget {
  const UserLawyersPromoBanner({
    super.key,
    required this.scale,
    required this.category,
    required this.lawyerCount,
  });

  final FigmaScale scale;
  final String category;
  final int lawyerCount;

  String get _title {
    if (category == 'All') {
      return 'Legal Experts';
    }
    if (category == 'Criminal Law') {
      return 'Criminal Defense';
    }
    return category.replaceAll(' Law', '');
  }

  String get _subtitle {
    if (category == 'All') {
      return 'Find trusted lawyers for your legal needs';
    }
    return 'Find trusted lawyers for ${category.toLowerCase()} cases';
  }

  @override
  Widget build(BuildContext context) {
    final s = scale;
  return Container(
      height: s.s(163),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s.s(20)),
        border: Border.all(color: const Color(0xFFDBDBDB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: s.s(18),
            top: s.s(11),
            width: s.s(110),
            height: s.s(134),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(s.s(12)),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE8E8E8), Color(0xFFD0D0D0)],
                  ),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: s.s(56),
                  color: Colors.black26,
                ),
              ),
            ),
          ),
          Positioned(
            left: s.s(130),
            right: s.s(16),
            top: s.s(15),
            child: Text(
              _title,
              textAlign: TextAlign.right,
              style: AppTypography.inter(
                fontSize: s.fs(20),
                fontWeight: FontWeight.w500,
                color: Colors.black,
                height: 1.2,
              ),
            ),
          ),
          Positioned(
            left: s.s(142),
            right: s.s(16),
            top: s.s(45),
            child: Text(
              _subtitle,
              textAlign: TextAlign.right,
              style: AppTypography.inter(
                fontSize: s.fs(14),
                color: Colors.black.withValues(alpha: 0.5),
                height: 1.2,
              ),
            ),
          ),
          Positioned(
            right: s.s(24),
            top: s.s(88),
            child: Text(
              lawyerCount > 0 ? '$lawyerCount+' : '72+',
              style: AppTypography.inter(
                fontSize: s.fs(22),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0262EC),
              ),
            ),
          ),
          Positioned(
            right: s.s(24),
            top: s.s(115),
            child: Text(
              'Expert lawyers',
              style: AppTypography.inter(
                fontSize: s.fs(12),
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: s.s(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _dot(s, 8, active: true),
                SizedBox(width: s.s(6)),
                _dot(s, 6, active: false),
                SizedBox(width: s.s(6)),
                _dot(s, 6, active: false),
                SizedBox(width: s.s(6)),
                _dot(s, 6, active: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(FigmaScale s, double size, {required bool active}) {
    return Container(
      width: s.s(size),
      height: s.s(size),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? Colors.black : Colors.black.withValues(alpha: 0.2),
      ),
    );
  }
}