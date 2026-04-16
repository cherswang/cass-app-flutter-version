class AppConfig {
  // static const String baseUrl = 'http://192.168.41.101:82';
  static const String baseUrl = 'http://117.160.150.91:20082';//正式环境地址
  static const String clientId = '428a8310cd442757ae699df5d894f051';
  
  static const String appName = "三晖电气办公管理系统";
  static const String appVersion = "1.0.0";
  static const String siteUrl = "http://www.cnsms.com/";
  
  static const String encryptionKey = '2XNN4K8LC0ELVWN4';
  static const String publicKey = '04576e6160202941c5bc971728d41fa8daeca6e761fa05ab457bb528df6f0f0c44d0a0beb7a4bf5528ac541aa759906dace75a77e96a762d4a20207ee382571c7a';
  
  // 地图服务配置
  static const String amapKey = '8153741a69858f7d927d44fac746b0c4'; // 高德地图Key
  
  static String getBaseUrl() {
    return baseUrl;
  }
  
  static String getApiUrl(String path) {
    return '$baseUrl$path';
  }
}
