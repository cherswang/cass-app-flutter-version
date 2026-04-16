import '../utils/http_util.dart';
import '../utils/config.dart';

class SystemApi {
  static Future<dynamic> getMyMenus() async {
    return await HttpUtil().get(
      AppConfig.getApiUrl('/get/system/getSysMenuInRole'),
    );
  }

  static Future<dynamic> getMyShortcutMenu() async {
    return await HttpUtil().get(
      AppConfig.getApiUrl('/get/system/getMyShortcutMenu'),
    );
  }

  static Future<dynamic> setMyShortMenu(Map<String, dynamic> data) async {
    return await HttpUtil().post(
      AppConfig.getApiUrl('/set/system/setMyShortMenu'),
      data: data,
    );
  }

  static Future<dynamic> getUserInfoById(Map<String, dynamic> params) async {
    return await HttpUtil().get(
      AppConfig.getApiUrl('/get/system/getUserInfoById'),
      params: params,
    );
  }

  static Future<dynamic> updateUser(Map<String, dynamic> data) async {
    return await HttpUtil().post(
      AppConfig.getApiUrl('/set/system/updateUser'),
      data: data,
    );
  }

  static Future<dynamic> updatePassWord(Map<String, dynamic> data) async {
    return await HttpUtil().post(
      AppConfig.getApiUrl('/set/system/updatePassWord'),
      data: data,
    );
  }
}
