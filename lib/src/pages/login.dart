import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../api/login_api.dart';
import '../utils/user_manager.dart';
import '../utils/toast_util.dart';
import '../components/loading_dialog.dart';
import '../utils/config.dart';
import '../utils/encryption_util.dart';
import 'home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;
  bool _rememberMe = false;
  bool _captchaEnabled = false;
  String? _errorMessage;
  String? _verifyCodeUrl;
  Uint8List? _captchaImage;
  String? _uuid;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
    _initEncryption();
    _loadVerifyCode();
  }

  Future<void> _initEncryption() async {
    try {
      print('正在初始化加密配置...');
      final response = await LoginApi.getEncryptionConfig();
      print('加密配置初始化结果: $response');
      
      if (response['code'] == 200 && response['data'] != null) {
        final data = response['data'];
        final encryptionType = data['encryptionType'];
        final publicKey = data['publicKey'];
        
        if (encryptionType != null && publicKey != null) {
          EncryptionUtil.setEncryptionConfig(encryptionType, publicKey);
          print('加密配置已保存');
        }
      }
    } catch (e) {
      print('加密配置初始化失败: $e');
    }
  }

  Future<void> _loadSavedCredentials() async {
    final rememberMe = await UserManager().getRememberMe();
    if (rememberMe) {
      final accountId = await UserManager().getSavedAccountId();
      final password = await UserManager().getSavedPassword();
      setState(() {
        _rememberMe = true;
        _usernameController.text = accountId ?? '';
        _passwordController.text = password ?? '';
      });
    }
  }

  Future<void> _loadVerifyCode() async {
    try {
      final response = await LoginApi.getCodeImg();
      if (response['code'] == 200) {
        final data = response['data'];
        setState(() {
          _captchaEnabled = data['captchaEnabled'] != false;
          if (_captchaEnabled && data['img'] != null) {
            _verifyCodeUrl = data['img'];
            _captchaImage = base64Decode(data['img']);
            _uuid = data['uuid'];
          }
        });
      }
    } catch (e) {
      print('加载验证码失败: $e');
    }
  }

  Future<void> _login() async {
    setState(() {
      _errorMessage = null;
    });

    if (_usernameController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = '请输入用户名';
      });
      return;
    }
    if (_passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = '请输入密码';
      });
      return;
    }
    if (_captchaEnabled && _codeController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = '请输入验证码';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });
    LoadingDialog.show(context, message: '登录中...');

    try {
      // 加密账号和密码
      final encryptedData = EncryptionUtil.encryptLoginData(
        _usernameController.text,
        _passwordController.text,
      );
      
      print('加密前账号: ${_usernameController.text}');
      print('加密后账号: ${encryptedData['accountId']}');
      print('加密前密码: ${_passwordController.text}');
      print('加密后密码: ${encryptedData['passWord']}');

      final response = await LoginApi.login(
        accountId: encryptedData['accountId']!,
        passWord: encryptedData['passWord']!,
        code: _codeController.text,
        encyCode: '', // 添加encyCode参数
        uuid: _uuid ?? '', // 添加uuid参数
      );

      if (response['code'] == 200) {
        // 从登录接口的响应中获取用户信息
        // 响应结构为: { code: 200, data: { userInfo: {...}, ... } }
        final loginData = response['data'] as Map<String, dynamic>?;
        final userInfoData = loginData?['userInfo'] as Map<String, dynamic>?;
        
        if (userInfoData != null) {
          final userInfo = UserInfo.fromJson(userInfoData);
          await UserManager().saveUserInfo(userInfo);
          print('登录成功，保存用户信息: $userInfo');
        }
        
        // 调用getInfo接口获取完整的用户信息（包括attend字段）
        try {
          final infoResponse = await LoginApi.getInfo();
          print('获取用户信息响应: $infoResponse');
          
          if (infoResponse['code'] == 200 && infoResponse['data'] != null) {
            final fullUserInfo = UserInfo.fromJson(infoResponse['data']);
            // 更新用户信息
            await UserManager().saveUserInfo(fullUserInfo);
            print('完整用户信息已保存: $fullUserInfo');
          }
        } catch (e) {
          print('获取用户信息失败: $e');
        }
        
        if (_rememberMe) {
          await UserManager().saveRememberMe(true);
          await UserManager().saveAccountId(_usernameController.text);
          await UserManager().savePassword(_passwordController.text);
        } else {
          await UserManager().saveRememberMe(false);
          await UserManager().clearSavedCredentials();
        }
        
        ToastUtil.showSuccess('登录成功');
        
        if (mounted) {
          LoadingDialog.hide();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        }
      } else {
        setState(() {
          _errorMessage = response['msg'] ?? '登录失败';
        });
        _loadVerifyCode();
        ToastUtil.showError(response['msg'] ?? '登录失败');
      }
    } catch (e) {
      setState(() {
        _errorMessage = '登录失败: $e';
      });
      _loadVerifyCode();
      ToastUtil.showError('登录失败: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        LoadingDialog.hide();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue[400] ?? Colors.blue,
              Colors.blue[600] ?? Colors.blue,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 60),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.business,
                          size: 50,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        AppConfig.appName,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '安全可靠的数字化工作空间',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '账号登录',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: '用户名',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: !_showPassword,
                        decoration: InputDecoration(
                          labelText: '密码',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showPassword ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _showPassword = !_showPassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                      if (_captchaEnabled) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _codeController,
                                decoration: InputDecoration(
                                  labelText: '验证码',
                                  prefixIcon: const Icon(Icons.verified_user),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: _loadVerifyCode,
                              child: Container(
                                width: 120,
                                height: 50,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: _captchaImage != null
                                    ? Image.memory(
                                        _captchaImage!,
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(Icons.refresh);
                                        },
                                      )
                                    : const Icon(Icons.refresh),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            border: Border.all(color: Colors.red[200]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error, color: Colors.red[700], size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(color: Colors.red[700]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (value) {
                              setState(() {
                                _rememberMe = value ?? false;
                              });
                            },
                            activeColor: Colors.blue,
                          ),
                          const Text('记住我'),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 2,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text(
                                  '登录',
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  '技术支持：中科凯思 v${AppConfig.appVersion}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }
}
