final class LineItem {
  const LineItem({this.name = '', this.qty = 1, this.price = 0});

  final String name;
  final num qty;
  final num price;

  num get total => qty * price;

  factory LineItem.fromJson(Map<String, Object?> json) => LineItem(
    name: json['name'] is String ? json['name']! as String : '',
    qty: json['qty'] is num ? json['qty']! as num : 0,
    price: json['price'] is num ? json['price']! as num : 0,
  );

  LineItem copyWith({String? name, num? qty, num? price}) => LineItem(
    name: name ?? this.name,
    qty: qty ?? this.qty,
    price: price ?? this.price,
  );

  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'qty': qty,
    'price': price,
  };
}
