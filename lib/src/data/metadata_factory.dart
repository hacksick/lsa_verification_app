import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import '../domain/verification_models.dart';

class MetadataFactory {
  const MetadataFactory();
  Map<String, String> headersFor(VerificationRequest request) {
    final canonical = jsonEncode(request.toJson());
    return {
      'Content-Type': 'application/json',
      'x-trace-id': const Uuid().v4(),
      'x-logic-hash': sha256.convert(utf8.encode(canonical)).toString(),
    };
  }
}
