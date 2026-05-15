import 'dart:convert';

/// Decodes JWT payload (no signature verification — for display / client routing only).
Map<String, dynamic>? decodeJwtPayload(String token) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final bytes = _decodeBase64Url(parts[1]);
    final jsonStr = utf8.decode(bytes);
    final decoded = jsonDecode(jsonStr);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return null;
  } catch (_) {
    return null;
  }
}

List<int> _decodeBase64Url(String input) {
  var output = input.replaceAll('-', '+').replaceAll('_', '/');
  switch (output.length % 4) {
    case 0:
      break;
    case 2:
      output += '==';
      break;
    case 3:
      output += '=';
      break;
    default:
      throw FormatException('Invalid JWT payload segment');
  }
  return base64.decode(output);
}

String? userIdFromClaims(Map<String, dynamic> claims) {
  final v = claims['userId'] ?? claims['sub'] ?? claims['id'] ?? claims['user_id'];
  if (v == null) return null;
  return v.toString();
}

String? roleFromClaims(Map<String, dynamic> claims) {
  final v = claims['role'] ?? claims['roles'];
  if (v == null) return null;
  if (v is List && v.isNotEmpty) return v.first.toString();
  return v.toString();
}
