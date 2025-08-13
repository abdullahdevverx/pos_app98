import '../../../core/models/product.dart';

class ProductRepository {
  final List<Product> products = const [
    Product(id: 'p1', name: 'Notebook', price: 250.0),
    Product(id: 'p2', name: 'Ball Pen', price: 80.0),
    Product(id: 'p3', name: 'USB Cable', price: 450.0),
    Product(id: 'p4', name: 'Power Bank', price: 3200.0),
    Product(id: 'p5', name: 'Earbuds', price: 5200.0),
    Product(id: 'p6', name: 'Charger', price: 1200.0),
  ];
}