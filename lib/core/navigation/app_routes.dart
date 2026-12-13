import 'package:flutter/material.dart';
import '../adaptive/adaptive_navigation.dart';

typedef PortfolioDashboardBuilder = Widget Function(BuildContext context);
typedef ShopSetupBuilder = Widget Function(
  BuildContext context, {
  bool isAdditionalShop,
});

/// Central route registry that keeps feature modules 100% decoupled.
/// Only the composition root (`main.dart`) registers concrete screen builders.
class AppRoutes {
  static const String home = '/';
  static const String shopSetup = '/shop-setup';
  static const String portfolioDashboard = '/portfolio-dashboard';

  static PortfolioDashboardBuilder? _portfolioBuilder;
  static ShopSetupBuilder? _shopSetupBuilder;

  static void registerRoutes({
    required PortfolioDashboardBuilder portfolioBuilder,
    required ShopSetupBuilder shopSetupBuilder,
  }) {
    _portfolioBuilder = portfolioBuilder;
    _shopSetupBuilder = shopSetupBuilder;
  }

  static Future<void> openPortfolioDashboard(BuildContext context) async {
    final builder = _portfolioBuilder;
    if (builder == null) return;
    await adaptivePush<void>(context, builder(context));
  }

  static Future<void> openShopSetup(
    BuildContext context, {
    bool isAdditionalShop = false,
  }) async {
    final builder = _shopSetupBuilder;
    if (builder == null) return;
    await adaptivePush<void>(
      context,
      builder(context, isAdditionalShop: isAdditionalShop),
    );
  }
}
