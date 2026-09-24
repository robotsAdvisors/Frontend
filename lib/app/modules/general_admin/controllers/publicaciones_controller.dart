import 'dart:async';

import 'package:get/get.dart';

import '../../../data/models/publicacion_model.dart';
import '../../../data/repositories/publicaciones_repository.dart';

/// El estado de la pantalla de Publicaciones.
///
/// Antes no habia controlador: la pantalla llevaba dos filas escritas dentro y
/// los filtros filtraban esas dos. Ahora todo viene del servidor, incluidas las
/// opciones de los desplegables.
class PublicacionesController extends GetxController {
  final _repo = PublicacionesRepository.instance;

  final publicaciones = <PublicacionModel>[].obs;
  final cargando = false.obs;

  /// El fallo real, para poder enseñarlo. Antes un fallo de red se veia igual
  /// que una tabla vacia, y no son lo mismo: una dice "no hay nada" y la otra
  /// "no lo sabemos".
  final error = ''.obs;

  final total = 0.obs;
  final pagina = 1.obs;
  final porPagina = 50;

  // Los filtros. Vacio = sin filtrar.
  final modalidad = ''.obs;
  final funcional = ''.obs;
  final economico = ''.obs;
  final busqueda = ''.obs;
  final soloCaducadas = false.obs;

  /// Las opciones de los desplegables, tal y como las manda el servidor.
  final estadosFuncionales = <OpcionFiltro>[].obs;
  final estadosEconomicos = <OpcionFiltro>[].obs;
  final modalidades = <OpcionFiltro>[].obs;

  Timer? _esperaDeBusqueda;

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  @override
  void onClose() {
    _esperaDeBusqueda?.cancel();
    super.onClose();
  }

  bool get hayFiltros =>
      modalidad.value.isNotEmpty ||
      funcional.value.isNotEmpty ||
      economico.value.isNotEmpty ||
      busqueda.value.isNotEmpty ||
      soloCaducadas.value;

  int get paginas => total.value == 0 ? 1 : (total.value / porPagina).ceil();

  Future<void> cargar() async {
    cargando.value = true;
    error.value = '';
    try {
      final datos = await _repo.listar(
        modalidad: modalidad.value,
        funcional: funcional.value,
        economico: economico.value,
        busqueda: busqueda.value,
        soloCaducadas: soloCaducadas.value,
        pagina: pagina.value,
        porPagina: porPagina,
      );
      publicaciones.assignAll(datos.publicaciones);
      total.value = datos.total;
      // Las opciones solo se refrescan si vienen: un error no puede dejar los
      // desplegables en blanco.
      if (datos.estadosFuncionales.isNotEmpty) {
        estadosFuncionales.assignAll(datos.estadosFuncionales);
        estadosEconomicos.assignAll(datos.estadosEconomicos);
        modalidades.assignAll(datos.modalidades);
      }
    } catch (e) {
      error.value = e.toString();
      publicaciones.clear();
    } finally {
      cargando.value = false;
    }
  }

  /// Al cambiar un filtro se vuelve a la primera pagina: quedarse en la cuatro
  /// de un listado que ahora tiene dos es como se acaba viendo una tabla vacia
  /// creyendo que no hay resultados.
  void filtrar({
    String? porModalidad,
    String? porFuncional,
    String? porEconomico,
    bool? caducadas,
  }) {
    if (porModalidad != null) modalidad.value = porModalidad;
    if (porFuncional != null) funcional.value = porFuncional;
    if (porEconomico != null) economico.value = porEconomico;
    if (caducadas != null) soloCaducadas.value = caducadas;
    pagina.value = 1;
    cargar();
  }

  /// La busqueda espera a que se deje de escribir: sin esto seria una peticion
  /// por tecla.
  void buscar(String texto) {
    busqueda.value = texto.trim();
    _esperaDeBusqueda?.cancel();
    _esperaDeBusqueda = Timer(const Duration(milliseconds: 400), () {
      pagina.value = 1;
      cargar();
    });
  }

  void limpiarFiltros() {
    modalidad.value = '';
    funcional.value = '';
    economico.value = '';
    busqueda.value = '';
    soloCaducadas.value = false;
    pagina.value = 1;
    cargar();
  }

  void irAPagina(int nueva) {
    if (nueva < 1 || nueva > paginas || nueva == pagina.value) return;
    pagina.value = nueva;
    cargar();
  }
}

/// El detalle de una publicación, con su trazabilidad.
class PublicacionDetalleController extends GetxController {
  PublicacionDetalleController(this.id);

  final String id;
  final _repo = PublicacionesRepository.instance;

  final detalle = Rxn<PublicacionDetalle>();
  final cargando = false.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  Future<void> cargar() async {
    cargando.value = true;
    error.value = '';
    try {
      detalle.value = await _repo.detalle(id);
      if (detalle.value == null) {
        error.value = 'No se encontró la publicación.';
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      cargando.value = false;
    }
  }
}
