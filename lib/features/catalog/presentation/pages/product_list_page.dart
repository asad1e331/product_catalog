import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:product_catalog/features/catalog/presentation/providers/product_provider.dart';
import 'package:product_catalog/features/catalog/presentation/widgets/error_view.dart';
import 'package:product_catalog/features/catalog/presentation/widgets/product_tile.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Catalog'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: provider.isLoading ? null : provider.fetchProducts,
          ),
        ],
      ),
      body: switch (provider.status) {
        ProductStatus.initial ||
        ProductStatus.loading =>
          const Center(child: CircularProgressIndicator()),
        ProductStatus.error => ErrorView(
            message: provider.errorMessage ?? 'Something went wrong',
            onRetry: provider.fetchProducts,
          ),
        ProductStatus.success => provider.products.isEmpty
            ? const Center(child: Text('No products found'))
            : ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: provider.products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, index) =>
                    ProductTile(product: provider.products[index]),
              ),
      },
    );
  }
}
