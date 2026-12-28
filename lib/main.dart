import 'package:flutter/material.dart';
import 'package:product_explorer/core/di/injection.dart';
import 'package:product_explorer/core/theme/app_theme.dart';
import 'package:product_explorer/features/products/presentation/pages/product_list_page.dart';

void main() {
  setupDependencies();
  runApp(const ProductExplorerApp());
}

class ProductExplorerApp extends StatelessWidget {
  const ProductExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Explorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const ProductListPage(),
    );
  }
}
