class ProductDto {
  final int id;
  final String name;
  final String sku;
  final String? description;
  final String? imageUrl;
  final double? price;
  final int? stockQuantity;
  final int? categoryId;

  ProductDto({
    required this.id,
    required this.name,
    required this.sku,
    this.description,
    this.imageUrl,
    this.price,
    this.stockQuantity,
    this.categoryId,
  });

  factory ProductDto.fromJson(Map<String, dynamic> json) {
    return ProductDto(
      id: (json['id'] ?? json['productId']) as int,
      name: json['name'] as String,
      sku: json['sku'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      stockQuantity: json['stockQuantity'] as int?,
      categoryId: json['categoryId'] as int?,
    );
  }
}

class CategoryDto {
  final int id;
  final String name;
  CategoryDto({required this.id, required this.name});
  factory CategoryDto.fromJson(Map<String, dynamic> json) =>
      CategoryDto(id: json['id'] as int, name: json['name'] as String);
}

class SupplierDto {
  final int id;
  final String name;
  final String contactInfo;
  SupplierDto({required this.id, required this.name, required this.contactInfo});
  factory SupplierDto.fromJson(Map<String, dynamic> json) => SupplierDto(
        id: json['id'] as int,
        name: json['name'] as String,
        contactInfo: (json['contactInfo'] ?? '') as String,
      );
}


