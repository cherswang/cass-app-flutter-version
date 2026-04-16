import 'dart:convert';
import 'package:dart_sm/dart_sm.dart';

class EncryptionUtil {
  static String? _publicKey;
  static String? _encryptionType;

  static void setEncryptionConfig(String encryptionType, String publicKey) {
    _encryptionType = encryptionType;
    _publicKey = publicKey;
  }

  static String encrypt(String plaintext) {
    if (_encryptionType == '1' && _publicKey != null) {
      try {
        // 确保公钥格式正确（04开头）
        String formattedPk = _publicKey!;
        if (!formattedPk.startsWith('04')) {
          formattedPk = '04' + formattedPk;
        }

        // 使用SM2加密，C1C3C2模式（默认模式）
        final encrypted = SM2.encrypt(plaintext, formattedPk);
        return encrypted;
      } catch (e) {
        print('SM2加密失败: $e');
        return plaintext;
      }
    }
    return plaintext;
  }

  static Map<String, String> encryptLoginData(String accountId, String passWord) {
    return {
      'accountId': encrypt(accountId),
      'passWord': encrypt(passWord),
    };
  }
}