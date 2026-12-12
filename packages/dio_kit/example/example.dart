// A complete, copyable wiring of dio_kit in an app. Run: dart run example/example.dart
// (it calls a placeholder host, so it ends with an "offline"/error line, which is the point).
import 'package:dio_kit/dio_kit.dart';

/// Routes live in ONE file per domain. No path string appears anywhere else in the app.
abstract final class BrandsApi {
  static const String list = '/v1/brands';
  static String byId(String id) => '/v1/brands/$id';
}

class Brand {
  const Brand(this.id, this.name);
  factory Brand.fromJson(Map<String, dynamic> json) => Brand(json['id'].toString(), json['name'] as String);
  final String id;
  final String name;
}

/// A repository depends on [ApiClient] only, so tests pass a fake.
class BrandsRepository {
  BrandsRepository(this._api);
  final ApiClient _api;

  Future<CursorPage<Brand>> page({String? cursor}) async {
    final response = (await _api.get(BrandsApi.list, query: pageQuery(limit: 20, cursor: cursor))).requireSuccess();
    return CursorPage.fromData(response.data, Brand.fromJson, itemsKey: 'brands');
  }
}

Future<void> main() async {
  final api = DioApiClient(
    ApiConfig(
      baseUrl: 'https://api.example.invalid',
      parser: const DataErrorEnvelopeParser(), // your backend's envelope
      tokenProvider: ({forceRefresh = false}) async => null, // e.g. Firebase getIdToken(forceRefresh)
      headersProvider: () async => {'Accept-Language': 'ar'},
      logger: PrintApiLogger(enabled: true), // pass kDebugMode in Flutter
    ),
  );

  try {
    final page = await BrandsRepository(api).page();
    print('${page.items.length} brands, more: ${page.hasMore}');
  } on Object catch (error) {
    final appError = AppError.from(error, messages: (kind, {serverMessage}) => 'Something went wrong (${kind.name})');
    print(appError.message);
    print(appError.technicalReport());
  }
}
