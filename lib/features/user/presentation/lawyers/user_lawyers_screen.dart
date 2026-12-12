import 'package:ashlar_lawyer_hub/core/layout/figma_scale.dart';
import 'package:ashlar_lawyer_hub/core/network/api_exception.dart';
import 'package:ashlar_lawyer_hub/core/widgets/app_dark_scaffold.dart';
import 'package:ashlar_lawyer_hub/features/user/data/models/user_marketplace_models.dart';
import 'package:ashlar_lawyer_hub/features/user/data/user_repository.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/home/widgets/user_bottom_nav_bar.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/home/widgets/user_dashboard_glow_background.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/lawyers/widgets/user_lawyers_figma_body.dart';
import 'package:ashlar_lawyer_hub/features/user/user_routes.dart';
import 'package:flutter/material.dart';

/// Lawyers marketplace — Figma `7125:2285`.
class UserLawyersScreen extends StatefulWidget {
  const UserLawyersScreen({super.key, this.embeddedInShell = false});

  final bool embeddedInShell;

  @override
  State<UserLawyersScreen> createState() => _UserLawyersScreenState();
}

class _UserLawyersScreenState extends State<UserLawyersScreen> {
  List<UserLawyerSummary> _lawyers = [];
  String? _userName;
  String? _location;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? q}) async {
    setState(() => _loading = true);
    try {
      final lawyers = await UserRepository.instance.listLawyers(q: q);
      if (!mounted) {
        return;
      }
      setState(() {
        _lawyers = lawyers;
        _loading = false;
      });

      try {
        final me = await UserRepository.instance.getMe();
        if (mounted) {
          setState(() {
            _userName = me.profile.fullName;
            _location = me.profile.location;
          });
        }
      } catch (_) {
        // Header name/location optional — list still shows.
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load lawyers')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = widget.embeddedInShell
        ? UserBottomNavBar.reservedBottomPadding(context)
        : 24.0;

    return AppDarkScaffold(
      showGlow: false,
      useSafeArea: false,
      background: const UserDashboardGlowBackground(),
      body: FigmaScreenCanvas(
        builder: (context, s) {
          return UserLawyersFigmaBody(
            scale: s,
            bottomPadding: bottomPad,
            lawyers: _lawyers,
            loading: _loading,
            userName: _userName,
            location: _location,
            onSearch: (q) => _load(q: q.isEmpty ? null : q),
            onRefresh: () => _load(),
            onWalletTap: () =>
                Navigator.of(context).pushNamed(UserRoutes.wallet),
            onNotificationsTap: () =>
                Navigator.of(context).pushNamed(UserRoutes.notifications),
          );
        },
      ),
    );
  }
}