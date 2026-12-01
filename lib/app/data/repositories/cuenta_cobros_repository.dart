import '../services/http/api_client.dart';

/// Estado de la cuenta de cobros del usuario que ha iniciado sesion.
class CuentaCobros {
  const CuentaCobros({
    required this.status,
    required this.onboardingRequired,
    required this.saldoDisponible,
    required this.moneda,
  });

  /// MISSING_INFO | PENDING | ACCEPTED | BLOCKED | REJECTED
  final String status;
  final bool onboardingRequired;
  final String saldoDisponible;
  final String moneda;

  bool get activa => status == 'ACCEPTED';
  bool get enRevision => !onboardingRequired && status == 'PENDING';

  factory CuentaCobros.fromJson(Map<String, dynamic> json) => CuentaCobros(
        status: (json['status'] ?? '').toString(),
        onboardingRequired: json['onboarding_required'] == true,
        saldoDisponible: (json['available_balance'] ?? '0.00').toString(),
        moneda: (json['currency'] ?? 'eur').toString().toUpperCase(),
      );
}

/// Cuenta de cobros de la tienda (spec `cuentas-de-cobro-stripe-v2`).
///
/// La verificacion (identidad, condiciones e IBAN) la hace Stripe en su
/// pagina; aqui solo se consulta el estado y se pide el enlace.
class CuentaCobrosRepository {
  CuentaCobrosRepository._();
  static final CuentaCobrosRepository instance = CuentaCobrosRepository._();

  final _dio = ApiClient.instance.dio;

  /// `null` si el usuario aun no tiene cuenta de cobros (el backend da 404).
  Future<CuentaCobros?> fetchCuenta() async {
    try {
      final response = await _dio.get('/credits/earnings/account/');
      return CuentaCobros.fromJson(
          Map<String, dynamic>.from(response.data as Map));
    } catch (e) {
      final error = toApiException(e);
      if (error.statusCode == 404) return null;
      throw error;
    }
  }

  /// Enlace nuevo a la pagina de verificacion de Stripe. Crea la cuenta si
  /// no existe; caduca a los pocos minutos.
  Future<String> pedirEnlace() async {
    try {
      final response = await _dio.post(
        '/credits/earnings/onboarding-link/',
        data: {'country': 'ES'},
      );
      return ((response.data as Map)['url'] ?? '').toString();
    } catch (e) {
      throw toApiException(e);
    }
  }
}
