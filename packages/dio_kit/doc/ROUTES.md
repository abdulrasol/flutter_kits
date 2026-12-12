# Keeping routes in one place

This package deliberately has no routes. In each app, create one constants class per domain, in its own file:

```dart
// lib/core/network/apis/brands_api.dart
abstract final class BrandsApi {
  static const String list = '/v1/brands';
  static String byId(String id) => '/v1/brands/$id';
}
```

Why:

* A path string typed twice will be typed wrong once. One definition means one place to fix.
* Grep "who calls this route" is a single search.
* A script can compare these constants with the backend's `openapi.yaml` and fail when they drift
  (the Watt app does this; the package does not force it).

Rules: no path literal outside these files; ids go through functions, never string concatenation at the call site;
query names (`limit`, `cursor`) are built by `pageQuery`.
