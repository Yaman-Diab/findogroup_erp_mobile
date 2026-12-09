final class RecordAttachment {
  const RecordAttachment({
    required this.id,
    required this.name,
    required this.size,
    required this.mime,
    this.url,
    this.image = false,
  });

  final String id;
  final String name;
  final int size;
  final String mime;
  final String? url;
  final bool image;

  static RecordAttachment? fromValue(Object? value) {
    if (value is! Map<String, Object?>) return null;
    final id = value['id'];
    final name = value['name'];
    if (id is! String || name is! String) return null;
    final size = value['size'];
    final mime = value['mime'];
    final url = value['url'];
    return RecordAttachment(
      id: id,
      name: name,
      size: size is int ? size : 0,
      mime: mime is String ? mime : 'application/octet-stream',
      url: url is String ? url : null,
      image: value['image'] == true,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'size': size,
    'mime': mime,
    'url': url,
    'image': image,
  };
}
