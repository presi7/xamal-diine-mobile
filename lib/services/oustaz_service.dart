import 'package:collection/collection.dart';
import '../constants/api_constants.dart';
import '../services/api_service.dart';
import '../models/service_model.dart';
import '../models/oustaz_profile_model.dart';

class OustazServiceApi {
  Future<List<ServiceModel>> fetchServices() async {
    final res = await ApiService.get(ApiConstants.services);
    // Supporte formats {data: [...]} ou liste directe
    final list = (res['data'] as List?) ?? (res as List?);
    if (list == null) return [];
    return list.map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<({List<OustazProfileModel> items, int? currentPage, int? lastPage})> fetchOustazByService(
    int serviceId, {
    String? city,
    String? q,
    int page = 1,
  }) async {
    final params = <String, String>{};
    if (city != null && city.isNotEmpty) params['city'] = city;
    if (q != null && q.isNotEmpty) params['q'] = q;
    if (page > 1) params['page'] = page.toString();

    final url = _withQuery(ApiConstants.oustazByService(serviceId), params);
    final res = await ApiService.get(url);

    // Support pagination Laravel ({data: {data: [...], current_page, last_page}}) ou {data: [...]} simple
    List itemsRaw = [];
    int? currentPage;
    int? lastPage;

    if (res is Map && res['data'] is Map && res['data']['data'] is List) {
      itemsRaw = res['data']['data'];
      currentPage = (res['data']['current_page'] as num?)?.toInt();
      lastPage = (res['data']['last_page'] as num?)?.toInt();
    } else if (res is Map && res['data'] is List) {
      itemsRaw = res['data'];
    } else if (res is List) {
      itemsRaw = res;
    }

    final items = itemsRaw
        .map((e) => OustazProfileModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return (items: items, currentPage: currentPage, lastPage: lastPage);
  }

  String _withQuery(String base, Map<String, String> params) {
    if (params.isEmpty) return base;
    final query = params.entries.map((e) => "${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}").join('&');
    return "$base?$query";
  }
}
