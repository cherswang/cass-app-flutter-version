import '../utils/http_util.dart';
import '../utils/config.dart';

class AppMenuApi {
  static Future<dynamic> getAppRouters() async {
    return await HttpUtil().get(
      AppConfig.getApiUrl('/app/module/getAppRouters'),
    );
  }
}