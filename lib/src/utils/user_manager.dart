import 'dart:convert';
import 'storage_util.dart';

class UserInfo {
  String? accountId;
  String? userName;
  String? token;
  String? avatar;
  String? deptName;
  String? roleName;
  List<String>? permissions;
  List<String>? roles;
  String? attend;

  UserInfo({
    this.accountId,
    this.userName,
    this.token,
    this.avatar,
    this.deptName,
    this.roleName,
    this.permissions,
    this.roles,
    this.attend,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      accountId: json['accountId']?.toString(),
      userName: json['userName']?.toString(),
      token: json['token']?.toString(),
      avatar: json['avatar']?.toString(),
      deptName: json['deptName']?.toString(),
      roleName: json['roleName']?.toString(),
      permissions: json['permissions'] != null 
          ? List<String>.from(json['permissions']) 
          : null,
      roles: json['roles'] != null 
          ? List<String>.from(json['roles']) 
          : null,
      attend: json['attend']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'userName': userName,
      'token': token,
      'avatar': avatar,
      'deptName': deptName,
      'roleName': roleName,
      'permissions': permissions,
      'roles': roles,
      'attend': attend,
    };
  }
}

class UserManager {
  static final UserManager _instance = UserManager._internal();
  factory UserManager() => _instance;
  UserManager._internal();

  static const String _userInfoKey = 'user_info';
  static const String _tokenKey = 'user_token';
  static const String _isLoginKey = 'is_login';
  static const String _rememberMeKey = 'remember_me';
  static const String _accountIdKey = 'account_id';
  static const String _passwordKey = 'password';

  UserInfo? _currentUser;

  UserInfo? get currentUser => _currentUser;

  bool get isLogin => _currentUser?.token != null;

  Future<void> saveUserInfo(UserInfo userInfo) async {
    _currentUser = userInfo;
    final storage = StorageUtil();
    await storage.setString(_userInfoKey, jsonEncode(userInfo.toJson()));
    if (userInfo.token != null) {
      await storage.setString(_tokenKey, userInfo.token!);
      await storage.setBool(_isLoginKey, true);
    }
  }

  Future<UserInfo?> getUserInfo() async {
    if (_currentUser != null) {
      return _currentUser;
    }
    final storage = StorageUtil();
    final userInfoStr = await storage.getString(_userInfoKey);
    if (userInfoStr != null) {
      _currentUser = UserInfo.fromJson(jsonDecode(userInfoStr));
      return _currentUser;
    }
    return null;
  }

  Future<String?> getToken() async {
    if (_currentUser?.token != null) {
      return _currentUser!.token;
    }
    final storage = StorageUtil();
    return await storage.getString(_tokenKey);
  }

  Future<bool> isLoggedIn() async {
    final storage = StorageUtil();
    return await storage.getBool(_isLoginKey) ?? false;
  }

  Future<void> logout() async {
    _currentUser = null;
    final storage = StorageUtil();
    await storage.remove(_userInfoKey);
    await storage.remove(_tokenKey);
    await storage.setBool(_isLoginKey, false);
  }

  Future<void> clearUserData() async {
    await logout();
  }

  Future<void> saveRememberMe(bool rememberMe) async {
    final storage = StorageUtil();
    await storage.setBool(_rememberMeKey, rememberMe);
  }

  Future<bool> getRememberMe() async {
    final storage = StorageUtil();
    return await storage.getBool(_rememberMeKey) ?? false;
  }

  Future<void> saveAccountId(String accountId) async {
    final storage = StorageUtil();
    await storage.setString(_accountIdKey, accountId);
  }

  Future<String?> getSavedAccountId() async {
    final storage = StorageUtil();
    return await storage.getString(_accountIdKey);
  }

  Future<void> savePassword(String password) async {
    final storage = StorageUtil();
    await storage.setString(_passwordKey, password);
  }

  Future<String?> getSavedPassword() async {
    final storage = StorageUtil();
    return await storage.getString(_passwordKey);
  }

  Future<void> clearSavedCredentials() async {
    final storage = StorageUtil();
    await storage.remove(_accountIdKey);
    await storage.remove(_passwordKey);
  }
}
