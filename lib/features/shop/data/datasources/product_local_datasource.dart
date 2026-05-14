import '../../domain/entities/product.dart';

class ProductLocalDataSource {
  Future<List<Product>> getProducts() async {
    // Mock data - replace with API call later
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      const Product(
        id: '1',
        name: 'Wireless Headphones',
        price: 99.99,
        category: 'Electronics',
        group: 'Audio',
        imagePath: null,
      ),
      const Product(
        id: '2',
        name: 'Running Shoes',
        price: 129.99,
        category: 'Sports',
        group: 'Footwear',
        imagePath: null,
      ),
      const Product(
        id: '3',
        name: 'Coffee Maker',
        price: 79.99,
        category: 'Home',
        group: 'Kitchen',
        imagePath: null,
      ),
      const Product(
        id: '4',
        name: 'Smartphone',
        price: 699.99,
        category: 'Electronics',
        group: 'Mobile',
        imagePath: null,
      ),
      const Product(
        id: '5',
        name: 'Backpack',
        price: 49.99,
        category: 'Fashion',
        group: 'Bags',
        imagePath: null,
      ),
    ];
  }

  Future<Product?> getProductById(String id) async {
    final products = await getProducts();
    try {
      return products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }
}