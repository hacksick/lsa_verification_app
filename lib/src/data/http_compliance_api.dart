import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/verification_models.dart';
import 'compliance_api.dart';
import 'metadata_factory.dart';

class HttpComplianceApi implements ComplianceApi {
  HttpComplianceApi({
    http.Client? client,
    this.endpoint = 'https://api.habotconnect.com/v1/compliance/verify',
  }) : _client = client ?? http.Client();
  final http.Client _client;
  final String endpoint;
  final MetadataFactory metadataFactory = const MetadataFactory();
  @override
  Future<void> verify(VerificationRequest request) async {
    final response = await _client
        .post(
          Uri.parse(endpoint),
          headers: metadataFactory.headersFor(request),
          body: jsonEncode(request.toJson()),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ComplianceException('Data Quarantined – Compliance Failure');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map || decoded['status'] == null) {
      throw const ComplianceException('Data Quarantined – Compliance Failure');
    }
  }
}
