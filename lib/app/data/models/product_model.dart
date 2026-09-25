/// Modelo de producto / premio del marketplace Letdem.
class ProductModel {
  String id;
  String image;
  String name;
  String description;
  String category;
  int? categoryId;     // el backend escribe por id, no por nombre
  String sku;
  int quantity;
  double originalPrice;
  double discountPrice;
  double discountPercent;
  int stock;
  double rating;
  int reviewCount;
  int pointsRequired;
  String storeId;
  String? storeName;
  DateTime? expiryDate;
  bool isPublished;    // false → "Pausado" (el backend lo llama `is_active`)
  /// Cómo admite puntos este producto: FULL | PARTIAL | NONE.
  /// El modelo leía un `is_redeemable` que el backend no manda, así que el
  /// formulario mostraba "canjeable" siempre y guardar no cambiaba nada.
  String redemptionMode;
  double monetaryPrice; // precio vía Stripe (€), 0 si no aplica
  String type;         // "beneficio" | "descuento" | "carta"
  int salesCount;      // ventas totales (anotado por el backend)

  ProductModel({
    required this.id,
    required this.image,
    required this.name,
    required this.description,
    required this.category,
    required this.sku,
    required this.quantity,
    required this.originalPrice,
    required this.discountPrice,
    required this.storeId,
    this.discountPercent = 0,
    this.stock = 0,
    this.rating = 0,
    this.reviewCount = 0,
    this.pointsRequired = 0,
    this.storeName,
    this.expiryDate,
    this.isPublished = true,
    this.redemptionMode = 'PARTIAL',
    this.categoryId,
    this.monetaryPrice = 0,
    this.type = 'descuento',
    this.salesCount = 0,
  });

  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final days30 = DateTime.now().add(const Duration(days: 30));
    return !isExpired && expiryDate!.isBefore(days30);
  }

  double get price => discountPrice;

  /// Si admite puntos de alguna forma.
  bool get isRedeemable => redemptionMode != 'NONE';

  /// Estado derivado para mostrar en tablas de la UI.
  String get statusLabel {
    if (quantity == 0) return 'Sin Stock';
    if (!isPublished) return 'Pausado';
    return 'Activo';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final price = _toDouble(json['price']);
    final discount = _toDouble(json['discount']);
    final finalPrice =
        json.containsKey('final_price') && json['final_price'] != null
            ? _toDouble(json['final_price'])
            : (discount > 0 ? price * (1 - discount / 100) : price);

    return ProductModel(
      id: json['id']?.toString() ?? '',
      image: (json['image_url'] ?? json['image'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: _nombreAnidado(json['category']) ??
          (json['category_name'] ?? '').toString(),
      categoryId: _idAnidado(json['category']) ??
          (json['category_id'] is int ? json['category_id'] as int : null),
      sku: (json['sku'] ?? '').toString(),
      stock: json['stock'] is int
          ? json['stock'] as int
          : int.tryParse('${json['stock']}') ?? 0,
      quantity: json['stock'] is int
          ? json['stock'] as int
          : int.tryParse('${json['stock']}') ?? 0,
      originalPrice: price,
      discountPrice: finalPrice,
      discountPercent: discount,
      rating: _toDouble(json['rating']),
      reviewCount: json['review_count'] is int
          ? json['review_count'] as int
          : int.tryParse('${json['review_count']}') ?? 0,
      pointsRequired: json['points_required'] is int
          ? json['points_required'] as int
          : int.tryParse(
                  '${json['points_required'] ?? json['points_value']}') ??
              0,
      // `store` llega anidado ({id, name, ...}); pasarlo por `toString()`
      // dejaba el id como "{id: 1, name: ...}".
      storeId: (json['store_id'] ?? _idAnidado(json['store']) ?? json['store'] ?? '')
          .toString(),
      storeName: json['store_name']?.toString(),
      expiryDate: _parseDate(json['expiry_date'] ?? json['expires_at']),
      isPublished: (json['is_active'] ?? json['is_published']) as bool? ?? true,
      redemptionMode:
          (json['redemption_mode'] ?? 'PARTIAL').toString().toUpperCase(),
      // El backend llama a esto `price`. Leyendo `monetary_price` -que no
      // existe en su contrato- el campo salia siempre a 0,00 en el
      // formulario de edicion aunque el producto tuviera precio.
      monetaryPrice: _toDouble(
          json['price'] ?? json['monetary_price'] ?? json['stripe_price']),
      type: (json['type'] ?? 'descuento').toString(),
      salesCount: json['sales_count'] is int
          ? json['sales_count'] as int
          : int.tryParse('${json['sales_count'] ?? 0}') ?? 0,
    );
  }

  /// El serializer de administración devuelve `category` y `store` como
  /// objetos. Estos dos sacan el nombre y el id sin reventar si llega plano.
  static String? _nombreAnidado(dynamic v) {
    if (v is Map) {
      return (v['display_name'] ?? v['name'] ?? '').toString();
    }
    return v == null ? null : v.toString();
  }

  static int? _idAnidado(dynamic v) {
    if (v is Map) return v['id'] is int ? v['id'] as int : int.tryParse('${v['id']}');
    return null;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'image_url': image,
        // `price` es el campo que acepta el backend al crear y editar.
        'price': originalPrice,
        'discount': discountPercent,
        'final_price': discountPrice,
        'stock': stock,
        'rating': rating,
        'review_count': reviewCount,
        'store_id': storeId,
        'store_name': storeName,
        'is_active': isPublished,
        'redemption_mode': redemptionMode,
        if (categoryId != null) 'category_id': categoryId,
        'type': type,
        if (expiryDate != null) 'expiry_date': expiryDate!.toIso8601String(),
      };

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}
