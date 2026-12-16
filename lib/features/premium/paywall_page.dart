import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/premium/premium_cubit.dart';
import '../../core/premium/premium_state.dart';
import '../../core/premium/purchase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/sudoku_colors.dart';
import '../../l10n/app_localizations.dart';

/// Opens the paywall. Resolves to true when Premium is (now) unlocked.
Future<bool> showPaywall(BuildContext context) async {
  final result = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      fullscreenDialog: true,
      builder: (_) => const PaywallPage(),
    ),
  );
  return result ?? false;
}

class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key});

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  bool _busy = false;
  String? _message;

  Future<void> _run(Future<bool> Function() action, String? failure) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final ok = await action();
    if (!mounted) return;
    // On success the PremiumCubit flips to premium and the listener below
    // closes this page, so only the failure case needs handling here.
    if (!ok) {
      setState(() {
        _busy = false;
        _message = failure;
      });
    }
  }

  /// Test builds use a fake store; make that obvious before unlocking.
  Future<bool> _confirmFakePurchase() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test purchase'),
        content: const Text(
          'This is a test build with no real store. '
          'Premium will be unlocked for free.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<bool> _buy(PremiumCubit premium) async {
    if (premium.service is FakePurchaseService &&
        !await _confirmFakePurchase()) {
      return false;
    }
    return premium.buy();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = SudokuColors.of(context);
    final premium = context.read<PremiumCubit>();
    final available = premium.service.isAvailable;
    final price = premium.service.priceLabel;

    Widget feature(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 16, color: colors.givenDigit),
            ),
          ),
        ],
      ),
    );

    return BlocListener<PremiumCubit, PremiumState>(
      listenWhen: (previous, current) =>
          !previous.isPremium && current.isPremium,
      listener: (context, _) => Navigator.of(context).pop(true),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: l10n.premiumNotNow,
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppColors.primary),
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.workspace_premium_rounded,
                  size: 84,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.premiumTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 28),
                feature(l10n.premiumFeatureFalling),
                feature(l10n.premiumFeaturePlace),
                feature(l10n.premiumFeatureOnce),
                const Spacer(),
                if (!available)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      l10n.premiumUnavailable,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.givenDigit.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                if (_message != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.givenDigit.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _busy || !available
                        ? null
                        : () => _run(() => _buy(premium), null),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(
                      price == null
                          ? l10n.premiumBuy
                          : '${l10n.premiumBuy} · $price',
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: _busy || !available
                      ? null
                      : () => _run(premium.restore, l10n.premiumRestoreNothing),
                  child: Text(l10n.premiumRestore),
                ),
                if (premium.service.canRedeemCode)
                  TextButton(
                    onPressed: _busy ? null : premium.service.redeemCode,
                    child: Text(l10n.premiumRedeem),
                  ),
                TextButton(
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  child: Text(l10n.premiumNotNow),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Short note shown on a mode card about the free allowance.
String? placeCardNote(AppLocalizations l10n, PremiumState state) {
  if (state.isPremium) return null;
  return state.freeGamesLeft > 0
      ? l10n.premiumFreeLeft(state.freeGamesLeft)
      : l10n.premiumBadge;
}
