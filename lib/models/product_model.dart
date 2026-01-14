class Product {
  final int? id;
  final String name;
  final double price;
  final String description;
  final String imagePath; 
  final int storeId;  

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imagePath,
    required this.storeId,
  });

  factory Product.fromMap(Map<String, dynamic> json) => Product(
    id: json['id'],
    name: json['name'],
    price: (json['price'] as num).toDouble(), 
    description: json['description'],
    imagePath: json['imagePath'] ?? '',
    storeId: json['storeId'],
  );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'imagePath': imagePath,
      'storeId': storeId,
    };
  }
}