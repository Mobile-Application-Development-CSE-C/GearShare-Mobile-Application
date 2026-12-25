import '../data/sample_tools.dart';
import '../models/tool_model.dart';
import '../utils/api_config.dart';
import 'api_service.dart';

class ToolService {
  static Future<List<ToolModel>> fetchTools({
    String search = '',
    String category = 'All',
  }) async {
    final queryParams = <String, String>{};
    if (search.trim().isNotEmpty) queryParams['search'] = search.trim();
    if (category.isNotEmpty && category != 'All') {
      queryParams['category'] = category;
    }

    final uri = Uri.parse(ApiConfig.toolsEndpoint)
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final res = await ApiService.get(uri.toString());
    final rawList = (res['data'] as List<dynamic>? ?? []);
    return rawList
        .map((item) => ToolModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static List<ToolModel> filterFallbackTools({
    String search = '',
    String category = 'All',
  }) {
    return sampleTools.where((tool) {
      final matchesCategory = category == 'All' ||
          tool.category.toLowerCase() == category.toLowerCase();
      final q = search.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          tool.name.toLowerCase().contains(q) ||
          tool.category.toLowerCase().contains(q) ||
          tool.location.toLowerCase().contains(q);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  static Future<ToolModel> getToolById(String id) async {
    final res = await ApiService.get('${ApiConfig.toolsEndpoint}/$id');
    return ToolModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  static Future<ToolModel> createTool(ToolModel tool) async {
    final res = await ApiService.post(ApiConfig.toolsEndpoint, tool.toJson());
    return ToolModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  static Future<ToolModel> updateTool(String id, Map<String, dynamic> updates) async {
    final res = await ApiService.put('${ApiConfig.toolsEndpoint}/$id', updates);
    return ToolModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  static Future<void> deleteTool(String id) async {
    await ApiService.delete('${ApiConfig.toolsEndpoint}/$id');
  }
}
