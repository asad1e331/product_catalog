/// Pure Dart entity: Flutter ya JSON ka koi dependency nahi.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
}
