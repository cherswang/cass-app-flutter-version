import '../utils/http_util.dart';
import '../utils/user_manager.dart';
import '../utils/config.dart';

class AttendanceApi {
  static Future<Map<String, dynamic>> getTodayStatus() async {
    try {
      final token = await UserManager().getToken();
      
      // 分别获取上班和下班打卡状态
      final morningResponse = await HttpUtil().get(
        AppConfig.getApiUrl('/get/office/getAttendStatusDay'),
        token: token,
      );
      
      final afternoonResponse = await HttpUtil().get(
        AppConfig.getApiUrl('/get/office/getOffWorkAttendStatusDay'),
        token: token,
      );
      
      // 合并两个接口的响应
      final result = <String, dynamic>{};
      
      if (morningResponse is Map<String, dynamic>) {
        if (morningResponse['code'] == 200 && morningResponse['data'] != null) {
          result['morningChecked'] = morningResponse['data']['status'] == 1 || morningResponse['data']['status'] == '1';
          result['morningStatus'] = morningResponse['data']['status'];
          result['morningTime'] = morningResponse['data']['time'];
        }
      }
      
      if (afternoonResponse is Map<String, dynamic>) {
        if (afternoonResponse['code'] == 200 && afternoonResponse['data'] != null) {
          result['afternoonChecked'] = afternoonResponse['data']['status'] == 1 || afternoonResponse['data']['status'] == '1';
          result['afternoonStatus'] = afternoonResponse['data']['status'];
          result['afternoonTime'] = afternoonResponse['data']['time'];
        }
      }
      
      print('合并后的打卡状态: $result');
      
      return result;
    } catch (error) {
      print('获取今日打卡状态失败: $error');
      return {};
    }
  }

  static Future<List<dynamic>> getAttendanceRecords({
    required int page,
    required int pageSize,
    String year = '',
    String month = '',
    String status = '',
    String attendType = '',
  }) async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/get/office/getMyAttendList'),
        params: {
          'page': page,
          'pageSize': pageSize,
          if (year.isNotEmpty) 'year': year,
          if (month.isNotEmpty) 'month': month,
          if (status.isNotEmpty) 'status': status,
          if (attendType.isNotEmpty) 'attendType': attendType,
        },
        token: token,
      );
      if (response is Map<String, dynamic>) {
        // 首先检查 response['data']['list'] 结构（uniapp使用的结构）
        if (response.containsKey('data') && response['data'] is Map<String, dynamic>) {
          final data = response['data'] as Map<String, dynamic>;
          if (data.containsKey('list') && data['list'] is List<dynamic>) {
            return data['list'] as List<dynamic>;
          }
        }
        // 直接检查 response['data'] 是否为列表
        if (response.containsKey('data') && response['data'] is List<dynamic>) {
          return response['data'] as List<dynamic>;
        }
        if (response.containsKey('records') && response['records'] is List<dynamic>) {
          return response['records'] as List<dynamic>;
        }
        if (response.containsKey('list') && response['list'] is List<dynamic>) {
          return response['list'] as List<dynamic>;
        }
        if (response.containsKey('rows') && response['rows'] is List<dynamic>) {
          return response['rows'] as List<dynamic>;
        }
        if (response.values.any((value) => value is List<dynamic>)) {
          return response.values.firstWhere((value) => value is List<dynamic>) as List<dynamic>;
        }
        return [];
      }
      if (response is List<dynamic>) {
        return response;
      }
      return [];
    } catch (error) {
      print('获取打卡记录失败: $error');
      return [];
    }
  }

  static Future<List<int>> getMyAttendYear() async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/get/office/getMyAttendYear'),
        token: token,
      );
      
      if (response is Map<String, dynamic>) {
        if (response['code'] == 200 && response['data'] != null) {
          final data = response['data'];
          if (data is List) {
            return data.map((e) => int.tryParse(e.toString()) ?? DateTime.now().year).toList();
          }
        }
      }
      
      // 如果获取失败，返回当前年份
      return [DateTime.now().year];
    } catch (error) {
      print('获取打卡年份失败: $error');
      return [DateTime.now().year];
    }
  }

  static Future<bool> submitCheckin({
    required String checkinType,
    required String remark,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    try {
      final token = await UserManager().getToken();
      final userInfo = await UserManager().getUserInfo();
      
      // 构建打卡数据，符合uniapp版本的接口要求
      final checkinData = {
        'configId': userInfo?.attend ?? '',
        'address': address,
        'status': checkinType == 'morning' ? '1' : '2',
        'longitude': longitude.toString(),
        'latitude': latitude.toString(),
        'source': 'app',
        'remark': remark,
      };
      
      print('打卡数据: $checkinData');
      
      // 使用application/x-www-form-urlencoded格式提交数据
      final response = await HttpUtil().post(
        AppConfig.getApiUrl('/set/office/insertAttend'),
        data: checkinData,
        contentType: 'application/x-www-form-urlencoded',
        token: token,
      );
      
      print('打卡响应: $response');
      
      // 处理不同的响应格式
      if (response is Map<String, dynamic>) {
        // 如果响应中有code字段且为200，返回成功
        if (response['code'] == 200) {
          return true;
        }
        // 如果响应中有success字段且为true，返回成功
        if (response['success'] == true) {
          return true;
        }
        // 如果响应中有status字段且为success，返回成功
        if (response['status'] == 'success' || response['status'] == 'ok') {
          return true;
        }
        // 如果响应中有data字段且为true，返回成功
        if (response.containsKey('data') && response['data'] == true) {
          return true;
        }
      }
      
      return false;
    } catch (error) {
      print('提交打卡失败: $error');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getAttendConfigById(String configId) async {
    try {
      final token = await UserManager().getToken();
      final response = await HttpUtil().get(
        AppConfig.getApiUrl('/get/system/getAttendConfigById'),
        params: {'configId': configId},
        token: token,
      );
      
      print('获取考勤配置响应: $response');
      
      if (response is Map<String, dynamic>) {
        if (response['code'] == 200 && response['data'] != null) {
          return response['data'] as Map<String, dynamic>;
        }
      }
      
      return null;
    } catch (error) {
      print('获取考勤配置失败: $error');
      return null;
    }
  }
}
