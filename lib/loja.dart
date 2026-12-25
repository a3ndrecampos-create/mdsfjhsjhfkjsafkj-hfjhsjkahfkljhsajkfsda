import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

const produtoPro = 'pro_sem_anuncios';

class Loja {
  final pro = ValueNotifier(false);
  ProductDetails? produto;

  Future<void> iniciar() async {
    final prefs = await SharedPreferences.getInstance();
    pro.value = prefs.getBool('pro') ?? false;
    try {
      final iap = InAppPurchase.instance;
      iap.purchaseStream.listen((compras) async {
        for (final c in compras) {
          if (c.productID == produtoPro && (c.status == PurchaseStatus.purchased || c.status == PurchaseStatus.restored)) {
            pro.value = true;
            await prefs.setBool('pro', true);
          }
          if (c.pendingCompletePurchase) await iap.completePurchase(c);
        }
      }, onError: (_) {});
      if (!await iap.isAvailable()) return;
      final r = await iap.queryProductDetails({produtoPro});
      if (r.productDetails.isNotEmpty) produto = r.productDetails.first;
      await iap.restorePurchases();
    } catch (e) {
      debugPrint('Loja indisponível: $e');
    }
  }

  Future<void> comprar() async {
    final p = produto;
    if (p != null) await InAppPurchase.instance.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: p));
  }

  Future<void> restaurar() => InAppPurchase.instance.restorePurchases();
}
