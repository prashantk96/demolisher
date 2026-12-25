import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../configuration/iap_config.dart';
import '../core/logger.dart';

/// In-app purchase service architecture.
/// NOTE: Server-side receipt verification must be wired before granting real-money
/// rewards in production; unverified purchases are NOT auto-granted here.
class IapService {
  IapService({this.onVerifiedPurchase});

  final void Function(String productId)? onVerifiedPurchase;
  InAppPurchase? _iap;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  bool storeAvailable = false;
  List<ProductDetails> products = const [];

  Future<void> init() async {
    try {
      final iap = InAppPurchase.instance;
      _iap = iap;
      storeAvailable = await iap.isAvailable();
      if (!storeAvailable) return;
      _sub = iap.purchaseStream.listen(_handlePurchases, onError: (Object e) {
        AppLogger.warn('IAP', 'Purchase stream error: $e');
      });
      final resp = await iap.queryProductDetails(IapConfig.productIds);
      products = resp.productDetails;
    } catch (e) {
      storeAvailable = false;
      AppLogger.info('IAP', 'Store unavailable (offline/simulator): $e');
    }
  }

  Future<bool> buy(IapProduct product) async {
    final iap = _iap;
    if (!storeAvailable || iap == null) return false;
    final match = products.where((p) => p.id == product.id);
    if (match.isEmpty) return false;
    final param = PurchaseParam(productDetails: match.first);
    return product.nonConsumable
        ? iap.buyNonConsumable(purchaseParam: param)
        : iap.buyConsumable(purchaseParam: param);
  }

  Future<void> restore() async {
    final iap = _iap;
    if (!storeAvailable || iap == null) return;
    await iap.restorePurchases();
  }

  Future<void> _handlePurchases(List<PurchaseDetails> updates) async {
    final iap = _iap;
    for (final p in updates) {
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        final verified = await _verifyReceiptWithBackend(p);
        if (verified) {
          onVerifiedPurchase?.call(p.productID);
        }
      }
      if (p.pendingCompletePurchase && iap != null) {
        await iap.completePurchase(p);
      }
    }
  }

  /// Placeholder verification hook.
  /// Returns `false` intentionally until connected to a real backend verifier
  /// so unverified client purchases never grant rewards.
  Future<bool> _verifyReceiptWithBackend(PurchaseDetails purchase) async {
    AppLogger.warn(
      'IAP',
      'Receipt verification backend not yet configured for ${purchase.productID}.',
    );
    return false;
  }

  void dispose() {
    _sub?.cancel();
  }
}
