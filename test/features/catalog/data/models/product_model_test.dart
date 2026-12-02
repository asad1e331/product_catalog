import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:product_catalog/core/error/exceptions.dart';
import 'package:product_catalog/features/catalog/data/models/product_model.dart';

void main() {
  const validJson = {
    'id': 1,
    'title': 'Wireless Headphones',
    'description': 'Bluetooth headphones',
    'price': 89.99,
    'category': 'Electronics',
    'imageUrl': 'https://example.com/1.png',
  };

  group('ProductModel.fromJson', () {
    test('parses a valid JSON map into a ProductModel', () {
      final model = ProductModel.fromJson(validJson);

      expect(model.id, 1);
      expect(model.title, 'Wireless Headphones');
      expect(model.description, 'Bluetooth headphones');
      expect(model.price, 89.99);
      expect(model.category, 'Electronics');
      expect(model.imageUrl, 'https://example.com/1.png');
    });

    test('converts an integer price into a double', () {
      final model = ProductModel.fromJson({...validJson, 'price': 64});

      expect(model.price, isA<double>());
      expect(model.price, 64.0);
    });

    test('uses defaults for optional fields that are missing', () {
      final model = ProductModel.fromJson({
        'id': 2,
        'title': 'Minimal',
        'price': 10,
      });

      expect(model.description, '');
      expect(model.category, 'Uncategorized');
      expect(model.imageUrl, '');
    });

    test('throws ParsingException when a required field is missing', () {
      final json = Map<String, dynamic>.from(validJson)..remove('title');

      expect(() => ProductModel.fromJson(json), throwsA(isA<ParsingException>()));
    });

    test('throws ParsingException when a field has the wrong type', () {
      expect(
        () => ProductModel.fromJson({...validJson, 'price': 'free'}),
        throwsA(isA<ParsingException>()),
      );
    });

    test('toJson returns the same data that was parsed', () {
      final model = ProductModel.fromJson(validJson);

      expect(model.toJson(), validJson);
    });
  });

  group('ProductModel.listFromJsonString', () {
    test('parses a JSON array into a list of models', () {
      final source = jsonEncode([
        validJson,
        {...validJson, 'id': 2, 'title': 'Second'},
      ]);

      final models = ProductModel.listFromJsonString(source);

      expect(models, hasLength(2));
      expect(models.last.id, 2);
      expect(models.last.title, 'Second');
    });

    test('returns an empty list for an empty JSON array', () {
      expect(ProductModel.listFromJsonString('[]'), isEmpty);
    });

    test('throws ParsingException for malformed JSON', () {
      expect(
        () => ProductModel.listFromJsonString('{not json'),
        throwsA(isA<ParsingException>()),
      );
    });

    test('throws ParsingException when the root is not an array', () {
      expect(
        () => ProductModel.listFromJsonString('{"products": []}'),
        throwsA(isA<ParsingException>()),
      );
    });

    test('throws ParsingException when an item is not an object', () {
      expect(
        () => ProductModel.listFromJsonString('[1, 2, 3]'),
        throwsA(isA<ParsingException>()),
      );
    });

    test('mock_api/db.json parses into at least 10 products', () {
      final file = File('mock_api/db.json');
      final root = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final productsJson = jsonEncode(root['products']);

      final models = ProductModel.listFromJsonString(productsJson);

      expect(models.length, greaterThanOrEqualTo(10));
      expect(models.every((m) => m.title.isNotEmpty && m.price > 0), isTrue);
    });
  });
}
