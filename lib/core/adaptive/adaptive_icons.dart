import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'adaptive_platform.dart';

/// Semantic Icon Set resolving cleanly to Apple SF/Cupertino on iOS and Material 3 on Android
class AdaptiveIcons {
  AdaptiveIcons._();

  static IconData counter(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.cart : Icons.point_of_sale_outlined;
  static IconData counterActive(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.cart_fill : Icons.point_of_sale_rounded;

  static IconData supplies(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.drop : Icons.water_drop_outlined;
  static IconData suppliesActive(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.drop_fill : Icons.water_drop_rounded;

  static IconData bachat(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.chart_bar : Icons.analytics_outlined;
  static IconData bachatActive(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.chart_bar_fill : Icons.analytics_rounded;

  static IconData teamStock(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.person_2 : Icons.groups_outlined;
  static IconData teamStockActive(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.person_2_fill : Icons.groups_rounded;

  static IconData shop(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.bag : Icons.storefront_rounded;

  static IconData add(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.add : Icons.add_rounded;

  static IconData edit(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.pencil : Icons.edit_outlined;

  static IconData delete(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.trash : Icons.delete_outline_rounded;

  static IconData receipt(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.doc_text : Icons.receipt_long_rounded;

  static IconData backup(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.cloud_upload : Icons.backup_rounded;

  static IconData addShop(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.plus_square : Icons.add_business_rounded;

  static IconData check(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.check_mark_circled_solid : Icons.check_circle_rounded;

  static IconData palette(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.paintbrush : Icons.palette_outlined;

  static IconData portfolio(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.layers_alt_fill : Icons.dashboard_customize_rounded;

  static IconData khata(BuildContext context) =>
      AdaptivePlatform.isApple(context) ? CupertinoIcons.book_fill : Icons.menu_book_rounded;
}
