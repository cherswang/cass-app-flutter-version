import 'dart:convert';
import '../utils/http_util.dart';
import '../utils/config.dart';

class LoginApi {
  static Future<dynamic> login({
    required String accountId,
    required String passWord,
    String code = '',
    String encyCode = '',
    String uuid = '',
  }) async {
    return await HttpUtil().post(
      AppConfig.getApiUrl('/get/system/login'),
      data: {
        'accountId': accountId,
        'passWord': passWord,
        'code': code,
        'encyCode': encyCode,
        'uuid': uuid,
      },
      contentType: 'application/x-www-form-urlencoded',
      clientId: AppConfig.clientId,
    );
  }

  static Future<dynamic> getInfo() async {
    return await HttpUtil().get(
      AppConfig.getApiUrl('/capi/get/system/user/getInfo'),
    );
  }

  static Future<dynamic> logout() async {
    return await HttpUtil().post(
      AppConfig.getApiUrl('/auth/logout'),
    );
  }

  static Future<dynamic> getCodeImg() async {
    final response = await HttpUtil().getBinary(
      AppConfig.getApiUrl('/get/file/getVerifyCodeImage'),
    );
    
    if (response.statusCode == 200) {
      return {
        'code': 200,
        'data': {
          'img': base64Encode(response.bodyBytes),
          'captchaEnabled': true,
          'uuid': ''
        }
      };
    } else {
      throw Exception('Failed to load captcha');
    }
  }

  static Future<dynamic> getTenantList() async {
    return await HttpUtil().get(
      AppConfig.getApiUrl('/auth/tenant/list'),
    );
  }

  static Future<dynamic> getEncryptionConfig() async {
    return await HttpUtil().get(
      AppConfig.getApiUrl('/get/system/getEncryptionConfig'),
      clientId: AppConfig.clientId,
    );
  }
}
