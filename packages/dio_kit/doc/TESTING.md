# Testing code that uses the package

* Repositories take `ApiClient`: extend it in tests and implement only `request`, returning `ApiResponse(...)` values.
* To test the client itself use a fake `HttpClientAdapter` (see `test/helpers.dart`) passed as `DioApiClient(config, adapter: ...)`.
* Cache tests: `MemoryKeyValueStore` plus `CachedFetcher(store, now: () => fakeClock)`.
