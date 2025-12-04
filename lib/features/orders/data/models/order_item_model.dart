import '../../domain/entities/order_item.dart';

/// Modelo de datos para items individuales de una orden
///
/// Esta clase extiende [OrderItem] (entidad del dominio) y agrega
/// la capacidad de serialización/deserialización para Firebase.
///
/// **¿Por qué existe esta clase?**
/// - La entidad [OrderItem] es pura (domain layer) y no sabe nada de Firebase
/// - Este modelo (data layer) actúa como ADAPTADOR entre Firebase y el dominio
/// - Convierte JSON de Firebase → Objeto Dart y viceversa
class OrderItemModel extends OrderItem {
  const OrderItemModel({
    required super.productId,
    required super.name,
    required super.quantity,
    required super.price,
    super.notes,
  });

  /// Factory constructor: Convierte JSON de Firebase → OrderItemModel
  ///
  /// **¿Cuándo se usa?**
  /// Cuando obtenemos datos de Firebase, nos llegan en formato JSON.
  /// Este método toma ese JSON y crea un objeto [OrderItemModel].
  ///
  /// **Validaciones:**
  /// - Usa `?? ''` o `?? 0` para proporcionar valores por defecto
  /// - Previene errores si Firebase devuelve null
  /// - Convierte explícitamente price a double para evitar problemas de tipo
  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      notes: json['notes'] ?? '',
    );
  }

  /// Convierte OrderItemModel → JSON para Firebase
  ///
  /// **¿Cuándo se usa?**
  /// Cuando necesitamos guardar o actualizar datos en Firebase.
  /// Firebase requiere datos en formato `Map<String, dynamic>` (JSON).
  ///
  /// **Nota:** No incluimos el ID aquí porque Firebase lo maneja automáticamente
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'quantity': quantity,
      'price': price,
      'notes': notes,
    };
  }
}
