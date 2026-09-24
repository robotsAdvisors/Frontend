import '../../../utils/api_config.dart';
import '../models/publicacion_model.dart';
import '../services/http/api_client.dart';

/// Las publicaciones de aparcamiento, para el panel del Super Admin.
///
/// Contra `/api/v1/admin/publications/`. Solo el Super Admin entra; el backend
/// responde 403 a cualquier otro.
///
/// No hay respaldo con datos de ejemplo a proposito. Si el servidor falla, la
/// pantalla lo dice; enseñar plazas y cobros inventados cuando la conexion se
/// cae es como se llega a que alguien tome una decision sobre dinero mirando
/// datos que no existen.
class PublicacionesRepository {
  PublicacionesRepository._();
  static final PublicacionesRepository instance = PublicacionesRepository._();

  final _dio = ApiClient.instance.dio;

  /// GET /admin/publications/
  ///
  /// Los filtros vacios no se mandan: `?funcional=` le pediria al backend las
  /// que tienen el estado vacio, que no es lo mismo que no filtrar.
  Future<PublicacionesPagina> listar({
    String? modalidad,
    String? funcional,
    String? economico,
    String? busqueda,
    bool soloCaducadas = false,
    int pagina = 1,
    int porPagina = 50,
  }) async {
    try {
      final respuesta = await _dio.get(
        ApiConfig.adminPublicaciones,
        queryParameters: {
          if (modalidad != null && modalidad.isNotEmpty) 'modalidad': modalidad,
          if (funcional != null && funcional.isNotEmpty) 'funcional': funcional,
          if (economico != null && economico.isNotEmpty) 'economico': economico,
          if (busqueda != null && busqueda.isNotEmpty) 'q': busqueda,
          if (soloCaducadas) 'caducadas': 'true',
          'pagina': pagina,
          'por_pagina': porPagina,
        },
      );
      final datos = respuesta.data;
      if (datos is! Map) return PublicacionesPagina.vacia;
      return PublicacionesPagina.fromJson(Map<String, dynamic>.from(datos));
    } catch (e) {
      throw toApiException(e);
    }
  }

  /// GET /admin/publications/{id}/
  Future<PublicacionDetalle?> detalle(String id) async {
    try {
      final respuesta = await _dio.get(ApiConfig.adminPublicacion(id));
      final datos = respuesta.data;
      if (datos is! Map) return null;
      return PublicacionDetalle.fromJson(Map<String, dynamic>.from(datos));
    } catch (e) {
      throw toApiException(e);
    }
  }
}
