class Product {
  final String id;
  final String barcode;
  final String name;
  final double price;
  int stock; // Cantidad disponible en inventario
  final String? brand; // Marca del producto (opcional)
  final String? details; // Detalles adicionales (opcional)
  final int minStockAlert; // Cantidad mínima para alerta de stock

  Product({
    required this.id,
    required this.barcode,
    required this.name,
    required this.price,
    this.stock = 0, // Valor por defecto
    this.brand,
    this.details,
    this.minStockAlert = 5, // Valor por defecto para alerta
  });

  // Constructor fromJson para crear un Product desde un mapa (JSON)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      barcode: json['barcode'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      stock: json['stock'] as int? ?? 0, // Manejar null si no existe en JSON
      brand: json['brand'] as String?, // Puede ser null
      details: json['details'] as String?, // Puede ser null
      minStockAlert: json['minStockAlert'] as int? ?? 5, // Manejar null
    );
  }

  // Método toJson para convertir un Product a un mapa (JSON)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'barcode': barcode,
      'name': name,
      'price': price,
      'stock': stock,
      'brand': brand,
      'details': details,
      'minStockAlert': minStockAlert,
    };
  }

  Product copyWith({
    String? id,
    String? barcode,
    String? name,
    double? price,
    int? stock,
    String? brand,
    String? details,
    int? minStockAlert,
  }) {
    return Product(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      brand: brand ?? this.brand,
      details: details ?? this.details,
      minStockAlert: minStockAlert ?? this.minStockAlert,
    );
  }
}