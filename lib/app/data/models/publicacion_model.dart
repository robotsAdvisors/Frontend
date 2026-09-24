/// Una publicación de aparcamiento vista desde el panel.
///
/// Sustituye a las dos filas que estaban escritas a mano en la propia pantalla
/// ("Juan Pérez", "María Gómez"). Todo lo que hay aquí viene del servidor.
///
/// Los dos estados van por separado a propósito y no fundidos en uno:
///
/// - El **funcional** es lo que le pasa a la plaza: se publicó, se validó, se
///   rechazó, caducó.
/// - El **económico** es lo que le pasa al dinero: se reservó, se pagó, se
///   canceló, se devolvió.
///
/// Una plaza puede estar validada y su cobro en disputa, o caducada con el pago
/// ya capturado. Con un solo estado, la mitad del caso se pierde.
class PublicacionModel {
  final String id;

  /// PA_01 (vi un sitio libre) | PA_02 (dejo mi sitio) | PA_03 (espero).
  final String modalidad;

  /// `free` | `paid`.
  final String tipo;

  final String direccion;
  final DateTime? creada;
  final DateTime? caduca;

  /// Que haya caducado es un hecho aparte del estado de validación: una plaza
  /// puede estar validada Y caducada, y hay que poder ver las dos cosas.
  final bool caducada;

  /// El estado crudo, para filtrar y para elegir el color.
  final String funcional;

  /// El mismo estado en castellano, tal y como lo manda el servidor. No se
  /// traduce aquí: si el backend añade un estado, la app lo enseña sin tener
  /// que tocarla.
  final String funcionalTexto;

  /// Por qué está en revisión o rechazada, si lo está.
  final String motivo;

  final String economico;
  final String economicoTexto;

  final PersonaModel? informador;
  final PersonaModel? solicitante;

  /// La referencia de Stripe. Vacía cuando no hubo cobro — y eso es un dato,
  /// no un hueco.
  final String referenciaPago;

  final String importe;

  const PublicacionModel({
    required this.id,
    required this.modalidad,
    required this.tipo,
    required this.direccion,
    required this.creada,
    required this.caduca,
    required this.caducada,
    required this.funcional,
    required this.funcionalTexto,
    required this.motivo,
    required this.economico,
    required this.economicoTexto,
    required this.informador,
    required this.solicitante,
    required this.referenciaPago,
    required this.importe,
  });

  factory PublicacionModel.fromJson(Map<String, dynamic> json) {
    return PublicacionModel(
      id: (json['id'] ?? '').toString(),
      modalidad: (json['modalidad'] ?? '').toString(),
      tipo: (json['tipo'] ?? '').toString(),
      direccion: (json['direccion'] ?? '').toString(),
      creada: DateTime.tryParse('${json['creada']}')?.toLocal(),
      caduca: DateTime.tryParse('${json['caduca']}')?.toLocal(),
      caducada: json['caducada'] == true,
      funcional: (json['funcional'] ?? '').toString(),
      funcionalTexto: (json['funcional_texto'] ?? '').toString(),
      motivo: (json['motivo'] ?? '').toString(),
      economico: (json['economico'] ?? '').toString(),
      economicoTexto: (json['economico_texto'] ?? '').toString(),
      informador: PersonaModel.desde(json['informador']),
      solicitante: PersonaModel.desde(json['solicitante']),
      referenciaPago: (json['referencia_pago'] ?? '').toString(),
      importe: (json['importe'] ?? '').toString(),
    );
  }

  /// Si no hay dinero de por medio no hay nada que auditar en ese eje.
  bool get esGratuita => tipo == 'free';
}

/// Quién publicó o quién reservó.
class PersonaModel {
  final int id;

  /// Puede venir vacío: no todo el mundo rellena su nombre. En ese caso se
  /// enseña el correo, que es lo que identifica de verdad a alguien, en vez de
  /// inventarse un "Usuario 42".
  final String nombre;
  final String email;

  const PersonaModel({
    required this.id,
    required this.nombre,
    required this.email,
  });

  static PersonaModel? desde(dynamic json) {
    if (json is! Map) return null;
    return PersonaModel(
      id: int.tryParse('${json['id']}') ?? 0,
      nombre: (json['nombre'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }

  /// Lo que se enseña en la tabla.
  String get comoSeLlama => nombre.isNotEmpty ? nombre : email;
}

/// Una opción de filtro, tal y como la manda el servidor.
///
/// Los desplegables se pintan con esto y no con una lista escrita en la app:
/// así, cuando el backend añade un estado, el filtro aparece solo en vez de
/// quedarse viejo sin que nadie se entere.
class OpcionFiltro {
  final String valor;
  final String texto;

  const OpcionFiltro({required this.valor, required this.texto});

  factory OpcionFiltro.fromJson(Map<String, dynamic> json) => OpcionFiltro(
        valor: (json['valor'] ?? '').toString(),
        texto: (json['texto'] ?? '').toString(),
      );
}

/// La respuesta completa del listado.
class PublicacionesPagina {
  final int total;
  final int pagina;
  final int porPagina;
  final List<PublicacionModel> publicaciones;
  final List<OpcionFiltro> estadosFuncionales;
  final List<OpcionFiltro> estadosEconomicos;
  final List<OpcionFiltro> modalidades;

  const PublicacionesPagina({
    required this.total,
    required this.pagina,
    required this.porPagina,
    required this.publicaciones,
    required this.estadosFuncionales,
    required this.estadosEconomicos,
    required this.modalidades,
  });

  factory PublicacionesPagina.fromJson(Map<String, dynamic> json) {
    List<OpcionFiltro> opciones(String clave) =>
        ((json[clave] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => OpcionFiltro.fromJson(Map<String, dynamic>.from(e)))
            .toList();

    return PublicacionesPagina(
      total: int.tryParse('${json['count']}') ?? 0,
      pagina: int.tryParse('${json['pagina']}') ?? 1,
      porPagina: int.tryParse('${json['por_pagina']}') ?? 50,
      publicaciones: ((json['results'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => PublicacionModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      estadosFuncionales: opciones('estados_funcionales'),
      estadosEconomicos: opciones('estados_economicos'),
      modalidades: opciones('modalidades'),
    );
  }

  static const vacia = PublicacionesPagina(
    total: 0,
    pagina: 1,
    porPagina: 50,
    publicaciones: [],
    estadosFuncionales: [],
    estadosEconomicos: [],
    modalidades: [],
  );
}

/// Un hito de la trazabilidad de una publicación.
///
/// Se construye con lo que de verdad pasó —cuándo se publicó, cuándo se
/// revisó, cada reserva y en qué acabó—, no con una lista fija. Una
/// trazabilidad inventada es exactamente lo contrario de una trazabilidad.
class HitoPublicacion {
  final DateTime? fecha;

  /// `funcional` | `economico`.
  final String eje;
  final String estado;
  final String texto;
  final String detalle;

  const HitoPublicacion({
    required this.fecha,
    required this.eje,
    required this.estado,
    required this.texto,
    required this.detalle,
  });

  factory HitoPublicacion.fromJson(Map<String, dynamic> json) =>
      HitoPublicacion(
        fecha: DateTime.tryParse('${json['fecha']}')?.toLocal(),
        eje: (json['eje'] ?? '').toString(),
        estado: (json['estado'] ?? '').toString(),
        texto: (json['texto'] ?? '').toString(),
        detalle: (json['detalle'] ?? '').toString(),
      );
}

/// Una publicación con todo su historial.
class PublicacionDetalle {
  final PublicacionModel publicacion;
  final List<HitoPublicacion> cronologia;
  final List<ReservaModel> reservas;
  final PersonaModel? revisadaPor;
  final DateTime? revisadaEl;

  /// Señales antifraude. Son internas: el usuario nunca las ve, pero quien
  /// modera las necesita para decidir.
  final List<String> senales;

  const PublicacionDetalle({
    required this.publicacion,
    required this.cronologia,
    required this.reservas,
    required this.revisadaPor,
    required this.revisadaEl,
    required this.senales,
  });

  factory PublicacionDetalle.fromJson(Map<String, dynamic> json) {
    return PublicacionDetalle(
      publicacion: PublicacionModel.fromJson(json),
      cronologia: ((json['cronologia'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => HitoPublicacion.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      reservas: ((json['reservas'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ReservaModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      revisadaPor: PersonaModel.desde(json['revisada_por']),
      revisadaEl: DateTime.tryParse('${json['revisada_el']}')?.toLocal(),
      senales: ((json['señales'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

/// Una reserva concreta de una plaza.
class ReservaModel {
  final String id;
  final String estado;
  final String estadoTexto;
  final DateTime? creada;
  final PersonaModel? solicitante;
  final String referenciaPago;

  const ReservaModel({
    required this.id,
    required this.estado,
    required this.estadoTexto,
    required this.creada,
    required this.solicitante,
    required this.referenciaPago,
  });

  factory ReservaModel.fromJson(Map<String, dynamic> json) => ReservaModel(
        id: (json['id'] ?? '').toString(),
        estado: (json['estado'] ?? '').toString(),
        estadoTexto: (json['estado_texto'] ?? '').toString(),
        creada: DateTime.tryParse('${json['creada']}')?.toLocal(),
        solicitante: PersonaModel.desde(json['solicitante']),
        referenciaPago: (json['referencia_pago'] ?? '').toString(),
      );
}
