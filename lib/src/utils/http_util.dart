import 'dart:convert';
import 'package:http/http.dart' as http;

class HttpUtil {
  static final HttpUtil _instance = HttpUtil._internal();
  factory HttpUtil() => _instance;
  HttpUtil._internal();

  final Map<String, String> _cookies = {};

  void _updateCookie(http.Response response) {
    final rawCookie = response.headers['set-cookie'];
    if (rawCookie == null || rawCookie.isEmpty) {
      return;
    }

    final cookies = rawCookie.split(RegExp(r', (?=[^ ]+=)'));
    for (final cookie in cookies) {
      final cookieParts = cookie.split(';');
      if (cookieParts.isEmpty) {
        continue;
      }
      final nameValue = cookieParts[0];
      final index = nameValue.indexOf('=');
      if (index <= 0) {
        continue;
      }
      final name = nameValue.substring(0, index).trim();
      final value = nameValue.substring(index + 1).trim();
      if (name.isNotEmpty) {
        _cookies[name] = value;
      }
    }
  }

  String? get _cookieHeader {
    if (_cookies.isEmpty) {
      return null;
    }
    return _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }

  Future<dynamic> get(String url, {Map<String, dynamic>? params, String? token, String? clientId}) async {
    if (params != null) {
      url += '?' + params.entries.map((e) => '${e.key}=${e.value}').join('&');
    }
    
    // 构建请求头
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (clientId != null) {
      headers['clientid'] = clientId;
    }
    final cookieHeader = _cookieHeader;
    if (cookieHeader != null) {
      headers['Cookie'] = cookieHeader;
    }
    
    print('🚀 ====== 请求开始 ======');
    print('📌 请求地址: `$url`');
    print('📌 请求方法: GET');
    print('📌 请求参数(params): ${params ?? 'undefined'}');
    print('📌 请求头: $headers');
    print('📌 Cookies sent: ${cookieHeader ?? 'none'}');
    print('🚀 ====== 请求结束 ======');
    
    try {
      final response = await http.get(Uri.parse(url), headers: headers);
      _updateCookie(response);
      
      print('📥 完整响应对象: ${response.body}');
      print('📥 ====== 响应开始 ======');
      print('📥 请求地址: `$url`');
      print('📥 响应状态码: ${response.statusCode}');
      print('📥 响应数据: ${response.body}');
      print('📥 Cookies received: ${_cookies.isNotEmpty ? _cookies : 'none'}');
      print('📥 ====== 响应结束 ======');
      
      return jsonDecode(response.body);
    } catch (error) {
      print('请求失败: $error');
      rethrow;
    }
  }

  Future<http.Response> getBinary(String url, {String? token, String? clientId}) async {
    // 构建请求头
    Map<String, String> headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (clientId != null) {
      headers['clientid'] = clientId;
    }
    final cookieHeader = _cookieHeader;
    if (cookieHeader != null) {
      headers['Cookie'] = cookieHeader;
    }
    
    print('🚀 ====== 请求开始 ======');
    print('📌 请求地址: `$url`');
    print('📌 请求方法: GET');
    print('📌 请求参数(params): undefined');
    print('📌 请求头: $headers');
    print('📌 Cookies sent: ${cookieHeader ?? 'none'}');
    print('🚀 ====== 请求结束 ======');
    
    final response = await http.get(Uri.parse(url), headers: headers);
    _updateCookie(response);
    
    print('📥 完整响应对象: Binary data (${response.bodyBytes.length} bytes)');
    print('📥 ====== 响应开始 ======');
    print('📥 请求地址: `$url`');
    print('📥 响应状态码: ${response.statusCode}');
    print('📥 响应数据: Binary data (${response.bodyBytes.length} bytes)');
    print('📥 Cookies received: ${_cookies.isNotEmpty ? _cookies : 'none'}');
    print('📥 ====== 响应结束 ======');
    
    return response;
  }

  Future<dynamic> post(String url, {Map<String, dynamic>? data, String contentType = 'application/json', String? token, String? clientId}) async {
    http.Response response;
    
    // 构建请求头
    Map<String, String> headers = {
      'Content-Type': contentType,
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (clientId != null) {
      headers['clientid'] = clientId;
    }
    final cookieHeader = _cookieHeader;
    if (cookieHeader != null) {
      headers['Cookie'] = cookieHeader;
    }
    
    print('🚀 ====== 请求开始 ======');
    print('📌 请求地址: `$url`');
    print('📌 请求方法: POST');
    print('📌 请求参数(data): $data');
    print('📌 请求参数(params): undefined');
    print('📌 请求头: $headers');
    print('📌 Cookies sent: ${cookieHeader ?? 'none'}');
    print('🚀 ====== 请求结束 ======');
    
    try {
      if (contentType == 'application/x-www-form-urlencoded') {
        response = await http.post(
          Uri.parse(url),
          headers: headers,
          body: data?.entries.map((e) => '${e.key}=${e.value}').join('&'),
        );
      } else {
        response = await http.post(
          Uri.parse(url),
          headers: headers,
          body: jsonEncode(data),
        );
      }
      _updateCookie(response);
      
      print('📥 完整响应对象: ${response.body}');
      print('📥 ====== 响应开始 ======');
      print('📥 请求地址: `$url`');
      print('📥 响应状态码: ${response.statusCode}');
      print('📥 响应数据: ${response.body}');
      print('📥 Cookies received: ${_cookies.isNotEmpty ? _cookies : 'none'}');
      print('📥 ====== 响应结束 ======');
      
      return jsonDecode(response.body);
    } catch (error) {
      print('POST请求失败: $error');
      rethrow;
    }
  }
}

