class Paged<T> {
  const Paged({
    required this.totalElements,
    required this.totalPages,
    required this.size,
    required this.content,
    required this.number,
    required this.first,
    required this.last,
    required this.numberOfElements,
    required this.empty,
  });

  final int totalElements;
  final int totalPages;
  final int size;
  final List<T> content;
  final int number;
  final bool first;
  final bool last;
  final int numberOfElements;
  final bool empty;

  factory Paged.fromJson(
    Map<String, dynamic> json, {
    required T Function(Map<String, dynamic>) itemFromJson,
  }) {
    final rawContent = json['content'];
    final items = (rawContent is List)
        ? rawContent.whereType<Map<String, dynamic>>().map(itemFromJson).toList(growable: false)
        : List<T>.empty(growable: false);

    return Paged(
      totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 0,
      content: items,
      number: (json['number'] as num?)?.toInt() ?? 0,
      first: (json['first'] as bool?) ?? false,
      last: (json['last'] as bool?) ?? false,
      numberOfElements: (json['numberOfElements'] as num?)?.toInt() ?? items.length,
      empty: (json['empty'] as bool?) ?? items.isEmpty,
    );
  }
}

