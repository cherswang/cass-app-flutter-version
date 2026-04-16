import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/config.dart';

class LocationService {
  static Future<Position> determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('定位服务未启用');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('定位权限被拒绝');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('定位权限永久拒绝，请在系统设置中允许定位权限');
    }

    return await Geolocator.getCurrentPosition();
  }

  static Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      await setLocaleIdentifier('zh_CN');
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String address = '';
        final fields = [
          place.name,
          place.thoroughfare,
          place.subThoroughfare,
          place.subLocality,
          place.locality,
          place.subAdministrativeArea,
          place.administrativeArea,
          place.postalCode,
          place.country,
        ];
        for (final field in fields) {
          if (field != null && field.isNotEmpty) {
            if (address.isNotEmpty) {
              address += ' ';
            }
            address += field;
          }
        }
        if (address.isNotEmpty) {
          return address;
        }
      }
    } catch (e) {
      print('逆地理编码失败: $e');
    }
    return await _reverseGeocodeWithNominatim(latitude, longitude);
  }

  static Future<String> _reverseGeocodeWithNominatim(double latitude, double longitude) async {
    try {
      // 首先尝试高德地图逆地理编码（如果配置了Key）
      if (AppConfig.amapKey.isNotEmpty) {
        final amapResult = await _reverseGeocodeWithAMap(latitude, longitude);
        if (amapResult != null) {
          return amapResult;
        }
      } else {
        print('高德地图Key未配置，跳过高德地图逆地理编码');
      }
    } catch (e) {
      print('高德地图逆地理编码失败: $e');
    }

    try {
      final url = 'https://nominatim.openstreetmap.org/reverse?format=json&lat=$latitude&lon=$longitude&zoom=18&addressdetails=0';
      final response = await http.get(Uri.parse(url), headers: {
        'User-Agent': 'Mozilla/5.0 (compatible; CASSApp/1.0; +https://example.com)',
      });
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final displayName = data['display_name'];
        if (displayName is String && displayName.isNotEmpty) {
          return displayName;
        }
        print('Nominatim 逆地理编码无结果: ${response.body}');
      } else {
        print('Nominatim 逆地理编码状态异常: ${response.statusCode}');
      }
    } catch (e) {
      print('Nominatim 逆地理编码失败: $e');
    }
    // 所有逆地理编码服务都失败，返回友好的提示
    return '位置: ${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)} (网络服务不可用)';
  }

  static Future<String?> _reverseGeocodeWithAMap(double latitude, double longitude) async {
    try {
      // 使用高德地图逆地理编码API
      final key = AppConfig.amapKey;
      final url = 'https://restapi.amap.com/v3/geocode/regeo?key=$key&location=$longitude,$latitude&extensions=base';
      print('高德地图API请求: $url');
      final response = await http.get(Uri.parse(url));

      print('高德地图API响应状态: ${response.statusCode}');
      print('高德地图API响应内容: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == '1' && data['regeocode'] != null) {
          final regeocode = data['regeocode'];
          final formattedAddress = regeocode['formatted_address'];
          if (formattedAddress is String && formattedAddress.isNotEmpty) {
            return formattedAddress;
          }
        } else if (data['status'] == '0') {
          print('高德地图API返回错误: ${data['info']} (错误码: ${data['infocode']})');
          if (data['infocode'] == '10009') {
            print('提示: 高德地图Key可能与当前应用包名不匹配，请在高德地图控制台检查Key配置');
          }
        }
        print('高德地图逆地理编码无结果: ${response.body}');
      } else {
        print('高德地图逆地理编码状态异常: ${response.statusCode}');
      }
    } catch (e) {
      print('高德地图逆地理编码失败: $e');
    }
    return null;
  }
}
