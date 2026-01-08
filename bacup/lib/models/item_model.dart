// lib/models/item.dart
class ItemModel {
  final Map<String, dynamic> data;
  ItemModel(this.data);

  bool get isEmpty => data.isEmpty;
  dynamic operator [](String key) => data[key] ?? "";
}
