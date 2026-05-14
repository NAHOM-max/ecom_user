import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Product>> getProducts() async {
    final response = await remoteDataSource.getProducts();
    return response.data.map((model) => Product(
      id: model.id,
      name: model.name,
      price: model.price,
      category: model.category,
      group: model.group,
      imagePath: model.imagePath != null 
          ? remoteDataSource.getFullImageUrl(model.imagePath)
          : null,
    )).toList();
  }

  @override
  Future<Product?> getProductById(String id) async {
    final model = await remoteDataSource.getProductById(id);
    if (model == null) return null;
    
    return Product(
      id: model.id,
      name: model.name,
      price: model.price,
      category: model.category,
      group: model.group,
      imagePath: model.imagePath != null 
          ? remoteDataSource.getFullImageUrl(model.imagePath)
          : null,
    );
  }
}