import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:product_catalog/app.dart';
import 'package:product_catalog/features/catalog/data/datasources/product_remote_data_source.dart';
import 'package:product_catalog/features/catalog/data/repositories/product_repository_impl.dart';

/// Composition root: yahan sari dependencies ek jagah wire hoti hain.
void main() {
  final client = http.Client();
  final remoteDataSource = ProductRemoteDataSourceImpl(client: client);
  final repository = ProductRepositoryImpl(remoteDataSource: remoteDataSource);

  runApp(CatalogApp(repository: repository));
}
