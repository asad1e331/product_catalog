import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:product_catalog/features/catalog/domain/repositories/product_repository.dart';
import 'package:product_catalog/features/catalog/domain/usecases/get_products.dart';
import 'package:product_catalog/features/catalog/presentation/pages/product_list_page.dart';
import 'package:product_catalog/features/catalog/presentation/providers/product_provider.dart';

class CatalogApp extends StatelessWidget {
  const CatalogApp({super.key, required this.repository});

  /// Repository bahar se inject hoti hai taake tests mein fake use ho sake.
  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductProvider(getProducts: GetProducts(repository))
        ..fetchProducts(),
      child: MaterialApp(
        title: 'Product Catalog',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
        ),
        home: const ProductListPage(),
      ),
    );
  }
}
