import '../utils/http_util.dart';
import '../utils/user_manager.dart';
import '../utils/config.dart';

class ApprovalApi {
  static Future<List<dynamic>> getPendingApprovals() async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/app/approval/getPendingApprovals'),
        token: token,
      );
      if (response is Map<String, dynamic> && response.containsKey('data')) {
        return response['data'] as List<dynamic>;
      }
      return response as List<dynamic>;
    } catch (error) {
      print('获取待审批列表失败: $error');
      return [];
    }
  }

  static Future<List<dynamic>> getProcessedApprovals() async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/app/approval/getProcessedApprovals'),
        token: token,
      );
      if (response is Map<String, dynamic> && response.containsKey('data')) {
        return response['data'] as List<dynamic>;
      }
      return response as List<dynamic>;
    } catch (error) {
      print('获取已处理审批列表失败: $error');
      return [];
    }
  }

  static Future<List<dynamic>> getBpmSortGroup() async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/app/bpm/getBpmSortGroup'),
        token: token,
      );
      if (response is Map<String, dynamic> && response.containsKey('data')) {
        return response['data'] as List<dynamic>;
      }
      return response as List<dynamic>;
    } catch (error) {
      print('获取流程分类失败: $error');
      return [];
    }
  }

  static Future<List<dynamic>> getMyCommonBpmFlowList() async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/app/bpm/getMyCommonBpmFlowList'),
        token: token,
      );
      if (response is Map<String, dynamic> && response.containsKey('data')) {
        return response['data'] as List<dynamic>;
      }
      return response as List<dynamic>;
    } catch (error) {
      print('获取常用流程失败: $error');
      return [];
    }
  }

  static Future<List<dynamic>> getAllBpmFlow() async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/app/bpm/getAllBpmFlow'),
        token: token,
      );
      if (response is Map<String, dynamic> && response.containsKey('data')) {
        return response['data'] as List<dynamic>;
      }
      return response as List<dynamic>;
    } catch (error) {
      print('获取全部流程失败: $error');
      return [];
    }
  }

  static Future<List<dynamic>> getBpmFlowByCategory(String sortId) async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/app/bpm/getBpmFlowByCategory'),
        params: {'sortId': sortId},
        token: token,
      );
      if (response is Map<String, dynamic> && response.containsKey('data')) {
        return response['data'] as List<dynamic>;
      }
      return response as List<dynamic>;
    } catch (error) {
      print('获取分类流程失败: $error');
      return [];
    }
  }

  static Future<List<dynamic>> searchBpmFlow(String keyword) async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/app/bpm/searchBpmFlow'),
        params: {'keyword': keyword},
        token: token,
      );
      if (response is Map<String, dynamic> && response.containsKey('data')) {
        return response['data'] as List<dynamic>;
      }
      return response as List<dynamic>;
    } catch (error) {
      print('搜索流程失败: $error');
      return [];
    }
  }

  static Future<bool> createBpmFlow(String flowId, String remark) async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().post(
        AppConfig.getApiUrl('/app/bpm/createBpmFlow'),
        data: {
          'flowId': flowId,
          'remark': remark,
        },
        token: token,
      );
      return response is Map<String, dynamic> && response['success'] == true;
    } catch (error) {
      print('发起流程失败: $error');
      return false;
    }
  }

  static Future<bool> processApproval(String id, String action) async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().post(
        AppConfig.getApiUrl('/app/approval/processApproval'),
        data: {
          'id': id,
          'action': action,
        },
        token: token,
      );
      return response is Map<String, dynamic> && response['success'] == true;
    } catch (error) {
      print('审批处理失败: $error');
      return false;
    }
  }
}
