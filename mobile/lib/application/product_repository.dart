import '../domain/product.dart';

abstract interface class ProductRepository {
  Future<List<Product>> getProducts({int? categoryId});
  Future<Product?> getProduct(int id);
}

abstract interface class AdminCatalogRepository {
  Future<void> updateProduct({
    required int id,
    required String name,
    required String description,
    required double price,
    int? categoryId,
    String? image,
  });
}

class UpdateCatalogProductUseCase {
  const UpdateCatalogProductUseCase(this._repository);
  final AdminCatalogRepository _repository;

  Future<void> call({
    required int id,
    required String name,
    required String description,
    required double price,
    int? categoryId,
    String? image,
  }) => _repository.updateProduct(
    id: id,
    name: name,
    description: description,
    price: price,
    categoryId: categoryId,
    image: image,
  );
}
