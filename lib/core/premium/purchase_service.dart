import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

/// Product id of the one-time Premium purchase. Create a non-consumable
/// product with this exact id in both App Store Connect and Play Console.
const String premiumProductId = 'sudoblock_premium';

/// Talks to the app store for the one-time Premium purchase.
///
/// Release builds use the real store. The fake, which unlocks Premium for
/// free, is only used in debug builds or with `--dart-define=FAKE_IAP=true`,
/// so a release build can never unlock Premium for free by accident.
abstract class PurchaseService {
  /// Connects to the store. [onPurchased] is called whenever the purchase is
  /// confirmed, including purchases the store delivers at app start.
  Future<void> init(void Function() onPurchased);

  /// Whether purchases can be made at all in this build.
  bool get isAvailable;

  /// Localised price from the store, or null when unknown.
  String? get priceLabel;

  /// Whether the store offers an in-app sheet to redeem a promo / offer code.
  bool get canRedeemCode;

  /// Opens the store's code redemption sheet. The resulting purchase arrives
  /// through [init]'s `onPurchased` callback.
  Future<void> redeemCode();

  /// Starts the purchase. Returns true when Premium was bought.
  Future<bool> buy();

  /// Restores an earlier purchase. Returns true when one was found.
  Future<bool> restore();
}

class FakePurchaseService implements PurchaseService {
  const FakePurchaseService();

  @override
  Future<void> init(void Function() onPurchased) async {}

  @override
  bool get isAvailable => true;

  @override
  bool get canRedeemCode => false;

  @override
  Future<void> redeemCode() async {}

  @override
  String? get priceLabel => null;

  @override
  Future<bool> buy() async => true;

  @override
  Future<bool> restore() async => false;
}

class StorePurchaseService implements PurchaseService {
  StorePurchaseService();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  ProductDetails? _product;
  Completer<bool>? _buying;
  Completer<bool>? _restoring;
  void Function()? _onPurchased;

  @override
  Future<void> init(void Function() onPurchased) async {
    _onPurchased = onPurchased;
    _subscription ??= _iap.purchaseStream.listen(
      _onUpdates,
      onError: (_) => _finish(false),
    );
    if (!await _iap.isAvailable()) return;
    final response = await _iap.queryProductDetails({premiumProductId});
    if (response.productDetails.isNotEmpty) {
      _product = response.productDetails.first;
    }
  }

  Future<void> _onUpdates(List<PurchaseDetails> updates) async {
    for (final purchase in updates) {
      if (purchase.productID != premiumProductId) continue;
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _onPurchased?.call();
          _finish(true);
        case PurchaseStatus.error:
        case PurchaseStatus.canceled:
          _finish(false);
        case PurchaseStatus.pending:
          break;
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  void _finish(bool ok) {
    final buying = _buying;
    if (buying != null && !buying.isCompleted) buying.complete(ok);
    final restoring = _restoring;
    if (restoring != null && !restoring.isCompleted && ok) {
      restoring.complete(true);
    }
  }

  @override
  bool get isAvailable => _product != null;

  // Android has no in-app sheet: codes are redeemed in the Play Store app.
  @override
  bool get canRedeemCode =>
      defaultTargetPlatform == TargetPlatform.iOS && _product != null;

  @override
  Future<void> redeemCode() async {
    final addition = _iap
        .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
    await addition.presentCodeRedemptionSheet();
  }

  @override
  String? get priceLabel => _product?.price;

  @override
  Future<bool> buy() async {
    final product = _product;
    if (product == null) return false;
    _buying = Completer<bool>();
    try {
      final started = await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
      if (!started) return false;
      return await _buying!.future;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> restore() async {
    _restoring = Completer<bool>();
    try {
      await _iap.restorePurchases();
      return await _restoring!.future.timeout(
        const Duration(seconds: 6),
        onTimeout: () => false,
      );
    } catch (_) {
      return false;
    }
  }
}

PurchaseService defaultPurchaseService() {
  const fake = bool.fromEnvironment('FAKE_IAP');
  return fake || kDebugMode
      ? const FakePurchaseService()
      : StorePurchaseService();
}
