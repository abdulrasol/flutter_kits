/// One page of a cursor-paged list: the items and the cursor of the next page (`null` on the last page).
///
/// Named `CursorPage` (not `Page`) so it never clashes with Flutter's navigator `Page`.
class CursorPage<T> {
  /// Creates a page.
  const CursorPage({required this.items, this.nextCursor});

  /// Reads a page out of a payload like `{ "brands": [ ... ], "next_cursor": "42" }`.
  ///
  /// [itemsKey] is the name of the list inside [data]. Throws a [FormatException] when the shape is wrong,
  /// so a changed backend fails loudly instead of showing an empty screen.
  factory CursorPage.fromData(
    Object? data,
    T Function(Map<String, dynamic> json) parse, {
    required String itemsKey,
    String cursorKey = 'next_cursor',
  }) {
    if (data is! Map) throw FormatException('A page needs an object, got ${data.runtimeType}');
    final list = data[itemsKey];
    if (list is! List) throw FormatException('"$itemsKey" is not a list');
    final cursor = data[cursorKey];
    return CursorPage<T>(
      items: [
        for (final item in list)
          if (item is Map) parse(Map<String, dynamic>.from(item)) else throw FormatException('An item of "$itemsKey" is not an object'),
      ],
      nextCursor: cursor == null || cursor.toString().isEmpty ? null : cursor.toString(),
    );
  }

  /// The items of this page, in server order.
  final List<T> items;

  /// Send this as the cursor of the next request; `null` means this was the last page.
  final String? nextCursor;

  /// Whether another page exists.
  bool get hasMore => nextCursor != null;
}

/// Query parameters for a cursor-paged request. Null values are left out, so the first page
/// (no cursor) and a default limit need no special case. [extra] is merged last.
Map<String, dynamic> pageQuery({int? limit, String? cursor, Map<String, dynamic>? extra}) => {
  if (limit != null) 'limit': limit,
  if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
  if (extra != null)
    for (final entry in extra.entries)
      if (entry.value != null) entry.key: entry.value,
};
