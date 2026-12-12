import 'package:ashlar_lawyer_hub/core/layout/figma_scale.dart';
import 'package:ashlar_lawyer_hub/core/theme/app_typography.dart';
import 'package:ashlar_lawyer_hub/features/user/data/models/user_marketplace_models.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/lawyers/user_lawyer_profile_screen.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/lawyers/widgets/user_lawyer_figma_card.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/lawyers/widgets/user_lawyers_promo_banner.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/widgets/user_marketplace_header.dart';
import 'package:flutter/material.dart';

/// Lawyers tab — Figma `7125:2285`.
class UserLawyersFigmaBody extends StatefulWidget {
  const UserLawyersFigmaBody({
    super.key,
    required this.scale,
    required this.bottomPadding,
    required this.lawyers,
    required this.loading,
    required this.userName,
    required this.location,
    required this.onSearch,
    required this.onRefresh,
    this.onWalletTap,
    this.onNotificationsTap,
  });

  final FigmaScale scale;
  final double bottomPadding;
  final List<UserLawyerSummary> lawyers;
  final bool loading;
  final String? userName;
  final String? location;
  final ValueChanged<String> onSearch;
  final Future<void> Function() onRefresh;
  final VoidCallback? onWalletTap;
  final VoidCallback? onNotificationsTap;

  @override
  State<UserLawyersFigmaBody> createState() => _UserLawyersFigmaBodyState();
}

class _UserLawyersFigmaBodyState extends State<UserLawyersFigmaBody> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  static const _categories = [
    'All',
    'Criminal Law',
    'Family Law',
    'Civil Law',
    'Property Law',
    'Cyber Crime',
    'Consumer Rights',
    'Corporate Law',
    'Tax Law',
    'Immigration Law',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserLawyerSummary> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    return widget.lawyers.where((lawyer) {
      final areas = lawyer.practiceAreas?.toLowerCase() ?? '';
      final name = lawyer.fullName.toLowerCase();
      if (_selectedCategory != 'All') {
        final cat = _selectedCategory.toLowerCase();
        final keyword = cat.split(' ').first;
        final matchesCategory = areas.isEmpty ||
            areas.contains(keyword) ||
            areas.contains(cat);
        if (!matchesCategory) {
          return false;
        }
      }
      if (q.isEmpty) {
        return true;
      }
      return name.contains(q) || areas.contains(q);
    }).toList();
  }

  void _openProfile(UserLawyerSummary lawyer) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserLawyerProfileScreen(
          lawyerId: lawyer.id,
          initialSummary: lawyer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    const gold = Color(0xFFBA8220);

    return RefreshIndicator(
      color: gold,
      onRefresh: widget.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(bottom: widget.bottomPadding),
          child: SizedBox(
            width: s.viewportWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                UserMarketplaceHeader(
                  scale: s,
                  userName: widget.userName,
                  location: widget.location,
                  onWalletTap: widget.onWalletTap,
                  onNotificationsTap: widget.onNotificationsTap,
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(s.s(15), s.s(16), s.s(13), 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: s.s(45),
                          padding: EdgeInsets.symmetric(horizontal: s.s(16)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(s.s(18)),
                            border: Border.all(color: const Color(0xFFDBDBDB)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search,
                                size: s.s(24),
                                color: const Color(0xFF151A2D).withValues(
                                  alpha: 0.7,
                                ),
                              ),
                              SizedBox(width: s.s(8)),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onSubmitted: widget.onSearch,
                                  style: AppTypography.inter(
                                    fontSize: s.fs(14),
                                    color: const Color(0xFF151A2D).withValues(
                                      alpha: 0.85,
                                    ),
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    hintText: 'Search legal topics...',
                                    hintStyle: AppTypography.inter(
                                      fontSize: s.fs(14),
                                      color: const Color(0xFF151A2D)
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: s.s(10)),
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(s.s(18)),
                        child: InkWell(
                          onTap: () => widget.onSearch(
                            _searchController.text.trim(),
                          ),
                          borderRadius: BorderRadius.circular(s.s(18)),
                          child: Container(
                            width: s.s(45),
                            height: s.s(45),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(s.s(18)),
                              border: Border.all(color: const Color(0xFFDBDBDB)),
                            ),
                            child: Icon(
                              Icons.tune,
                              size: s.s(21),
                              color: const Color(0xFF151A2D).withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: s.s(12)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: s.s(16)),
                  child: UserLawyersPromoBanner(
                    scale: s,
                    category: _selectedCategory,
                    lawyerCount: _filtered.length,
                  ),
                ),
                SizedBox(height: s.s(29)),
                SizedBox(
                  height: s.s(35),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: s.s(16)),
                    itemCount: _categories.length,
                    separatorBuilder: (context, index) =>
                        SizedBox(width: s.s(8)),
                    itemBuilder: (context, index) {
                      final label = _categories[index];
                      final selected = label == _selectedCategory;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = label),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFFFFDF9)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(s.s(16)),
                            border: Border.all(
                              color: selected
                                  ? gold
                                  : const Color(0xFFE1E1E1),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: s.s(16),
                              vertical: s.s(8),
                            ),
                            child: Text(
                              label,
                              style: AppTypography.inter(
                                fontSize: s.fs(16),
                                fontWeight: FontWeight.w500,
                                color: selected
                                    ? gold
                                    : const Color(0xFF000020).withValues(
                                        alpha: 0.6,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: s.s(24)),
                if (widget.loading)
                  Padding(
                    padding: EdgeInsets.all(s.s(48)),
                    child: const Center(
                      child: CircularProgressIndicator(color: gold),
                    ),
                  )
                else if (_filtered.isEmpty)
                  Padding(
                    padding: EdgeInsets.all(s.s(24)),
                    child: Text(
                      widget.lawyers.isEmpty
                          ? 'No lawyers available yet.\nPull down to refresh.'
                          : 'No lawyers match this filter.\nTry "All" or another category.',
                      textAlign: TextAlign.center,
                      style: AppTypography.inter(
                        color: Colors.white70,
                        fontSize: s.fs(14),
                        height: 1.4,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: s.s(15)),
                    child: Column(
                      children: [
                        for (var i = 0; i < _filtered.length; i++) ...[
                          UserLawyerFigmaCard(
                            scale: s,
                            lawyer: _filtered[i],
                            compact: i.isOdd,
                            onOpenProfile: () => _openProfile(_filtered[i]),
                          ),
                          if (i < _filtered.length - 1)
                            SizedBox(height: s.s(20)),
                        ],
                      ],
                    ),
                  ),
                SizedBox(height: s.s(24)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}