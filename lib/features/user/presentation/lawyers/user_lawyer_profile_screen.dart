import 'package:ashlar_lawyer_hub/core/consultation/consultation_models.dart';
import 'package:ashlar_lawyer_hub/core/network/api_exception.dart';
import 'package:ashlar_lawyer_hub/core/theme/app_colors.dart';
import 'package:ashlar_lawyer_hub/core/theme/app_typography.dart';
import 'package:ashlar_lawyer_hub/core/widgets/app_dark_scaffold.dart';
import 'package:ashlar_lawyer_hub/features/user/data/models/user_marketplace_models.dart';
import 'package:ashlar_lawyer_hub/features/user/data/user_repository.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/home/widgets/user_dashboard_glow_background.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/lawyers/widgets/user_lawyer_figma_card.dart';
import 'package:ashlar_lawyer_hub/features/user/presentation/widgets/user_design_tokens.dart';
import 'package:flutter/material.dart';

/// Lawyer profile + full consultation history for the user.
class UserLawyerProfileScreen extends StatefulWidget {
  const UserLawyerProfileScreen({
    super.key,
    required this.lawyerId,
    this.initialSummary,
  });

  final int lawyerId;
  final UserLawyerSummary? initialSummary;

  @override
  State<UserLawyerProfileScreen> createState() => _UserLawyerProfileScreenState();
}

class _UserLawyerProfileScreenState extends State<UserLawyerProfileScreen> {
  UserLawyerSummary? _lawyer;
  List<ConsultationAppointment> _history = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _lawyer = widget.initialSummary;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final lawyer = await UserRepository.instance.getLawyer(widget.lawyerId);
      final all = await UserRepository.instance.listAppointments();
      final history = all.where((item) {
        if (item.lawyerId != null) {
          return item.lawyerId == widget.lawyerId;
        }
        return item.lawyerName != null &&
            item.lawyerName!.trim().toLowerCase() ==
                lawyer.fullName.trim().toLowerCase();
      }).toList()
        ..sort((a, b) {
          final ad = a.scheduledAt ?? '';
          final bd = b.scheduledAt ?? '';
          return bd.compareTo(ad);
        });

      if (!mounted) {
        return;
      }
      setState(() {
        _lawyer = lawyer;
        _history = history;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not load lawyer history';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDarkScaffold(
      showGlow: false,
      background: const UserDashboardGlowBackground(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 20),
                  ),
                  Expanded(
                    child: Text(
                      _lawyer?.fullName ?? 'Lawyer profile',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.gold),
                    )
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: AppTypography.inter(color: Colors.white70),
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.gold,
                          onRefresh: _load,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            children: [
                              if (_lawyer != null)
                                Text(
                                  UserLawyerFigmaCard.maskName(_lawyer!.fullName),
                                  style: AppTypography.inter(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              if (_lawyer?.bio?.isNotEmpty == true) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _lawyer!.bio!,
                                  style: AppTypography.inter(
                                    fontSize: 13,
                                    height: 1.45,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              Text(
                                'Your history',
                                style: AppTypography.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFBA8220),
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (_history.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: UserDesignTokens.premiumCard(),
                                  child: Text(
                                    'No consultations with this lawyer yet.',
                                    style: AppTypography.inter(
                                      color: UserDesignTokens.textSecondary,
                                    ),
                                  ),
                                )
                              else
                                ..._history.map(_HistoryTile.new),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile(this.appointment);

  final ConsultationAppointment appointment;

  String _typeLabel() => switch (appointment.consultationType) {
        'audio' => 'Call',
        'video' => 'Video',
        'chat' => 'Chat',
        'physical' => 'In-person',
        _ => appointment.consultationType,
      };

  String _statusLabel() => switch (appointment.status) {
        'pending' => 'Pending',
        'confirmed' => 'Confirmed',
        'completed' => 'Completed',
        'cancelled' => 'Cancelled',
        _ => appointment.status,
      };

  @override
  Widget build(BuildContext context) {
    final when = appointment.scheduledAt;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: UserDesignTokens.premiumCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _typeLabel(),
                  style: AppTypography.inter(
                    fontWeight: FontWeight.w600,
                    color: UserDesignTokens.textPrimary,
                  ),
                ),
              ),
              Text(
                _statusLabel(),
                style: AppTypography.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: UserDesignTokens.gold,
                ),
              ),
            ],
          ),
          if (when != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                when,
                style: AppTypography.inter(
                  fontSize: 12,
                  color: UserDesignTokens.textMuted,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '₹${appointment.amount.toStringAsFixed(0)}'
              '${appointment.billingModel == 'per_minute' ? ' / min' : ''}',
              style: AppTypography.inter(
                fontSize: 13,
                color: UserDesignTokens.textSecondary,
              ),
            ),
          ),
          if (appointment.notes?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                appointment.notes!,
                style: AppTypography.inter(
                  fontSize: 12,
                  color: UserDesignTokens.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}