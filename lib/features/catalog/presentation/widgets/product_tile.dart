import 'package:flutter/material.dart';

import 'package:product_catalog/features/catalog/domain/entities/product.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: _Thumbnail(url: product.imageUrl),
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${product.category}\n${product.description}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String url;

  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    const placeholder = SizedBox(
      width: _size,
      height: _size,
      child: Icon(Icons.image_not_supported_outlined),
    );

    if (url.isEmpty) return placeholder;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: _size,
        height: _size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      ),
    );
  }
}
