/// Mirror of backend `PagedResult<T>` (Pazarbasilar.Core.DTOs.Paging.PagedResult).
/// Backend returns this for any endpoint with `?page=&pageSize=&search=...`
/// query parameters. Use [fromJson] with a per-item deserializer.
class PagedResult<T> {
  final List<T> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPrevious;
  final bool hasNext;

  const PagedResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasPrevious,
    required this.hasNext,
  });

  factory PagedResult.empty({int page = 1, int pageSize = 20}) => PagedResult(
        items: const [],
        page: page,
        pageSize: pageSize,
        totalCount: 0,
        totalPages: 0,
        hasPrevious: false,
        hasNext: false,
      );

  factory PagedResult.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic itemJson) itemFromJson,
  ) {
    final rawItems = (json['Items'] ?? json['items'] ?? const []) as List;
    return PagedResult<T>(
      items: rawItems.map(itemFromJson).toList(),
      page: (json['Page'] ?? json['page'] ?? 1) as int,
      pageSize: (json['PageSize'] ?? json['pageSize'] ?? 20) as int,
      totalCount: (json['TotalCount'] ?? json['totalCount'] ?? 0) as int,
      totalPages: (json['TotalPages'] ?? json['totalPages'] ?? 0) as int,
      hasPrevious: (json['HasPrevious'] ?? json['hasPrevious'] ?? false) as bool,
      hasNext: (json['HasNext'] ?? json['hasNext'] ?? false) as bool,
    );
  }
}
