import 'package:equatable/equatable.dart';

/// Entidad de dominio que representa un Producto.
///
/// Esta entidad es compartida entre todos los módulos (products, admin, orders, etc.)
/// para evitar duplicación de código y mantener consistencia.
///
/// **Por qué en Core:**
/// En Clean Architecture, las entidades de dominio que son usadas por múltiples
/// features deben estar en una capa compartida (core) para evitar dependencias
/// circulares y duplicación.
class Product extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String category;
  final String? imageUrl;
  final bool isAvailable;
  final int stock;

  const Product({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.category,
    this.imageUrl,
    this.isAvailable = true,
    this.stock = 0,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    price,
    category,
    imageUrl,
    isAvailable,
    stock,
  ];

  /// Método copyWith para facilitar la inmutabilidad.
  ///
  /// **Por qué es importante:**
  /// Las entidades en Clean Architecture deben ser inmutables. Este método
  /// permite crear copias modificadas sin mutar el objeto original.
  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? category,
    String? imageUrl,
    bool? isAvailable,
    int? stock,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      stock: stock ?? this.stock,
    );
  }

  /// Conversión a Map para Firebase/Firestore.
  ///
  /// **Por qué aquí:**
  /// Aunque normalmente la serialización estaría en la capa de datos (Model),
  /// tener estos métodos en la entidad facilita la interoperabilidad cuando
  /// diferentes módulos necesitan serializar sin crear múltiples Models.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'stock': stock,
    };
  }

  /// Factory constructor desde Map (Firebase/Firestore).
  ///
  /// **Nota sobre el ID:**
  /// Firebase genera IDs automáticamente como document IDs, por eso
  /// el documentId se pasa como parámetro separado.
  factory Product.fromMap(Map<String, dynamic> map, String documentId) {
    return Product(
      id: documentId,
      name: map['name'] ?? '',
      description: map['description'],
      price: (map['price'] ?? 0.0).toDouble(),
      category: map['category'] ?? 'General',
      imageUrl: map['imageUrl'],
      isAvailable: map['isAvailable'] ?? true,
      stock: map['stock'] ?? 0,
    );
  }
}
