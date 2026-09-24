import 'package:flutter/material.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../components/panel_ui.dart';
import 'backoffice_sidebar.dart';

/// Publicaciones de aparcamiento.
///
/// AVISO: esta pantalla NO esta conectada. Las dos filas que salen estan
/// escritas a mano aqui abajo; no vienen del backend, los filtros solo filtran
/// esas dos, y pulsar una fila no lleva a ningun sitio. Se ha rediseñado para
/// que encaje con el resto del panel, pero por dentro sigue siendo una maqueta.
///
/// Por eso lleva un aviso a la vista. Dejarla con aspecto terminado y datos
/// inventados es peor que dejarla fea: quien la abra se creera que el panel ya
/// gestiona publicaciones, y lo que hay son dos nombres de ejemplo.
class PublicacionesPage extends StatefulWidget {
  const PublicacionesPage({super.key});

  @override
  State<PublicacionesPage> createState() => _PublicacionesPageState();
}

class _PublicacionesPageState extends State<PublicacionesPage> {
  String filtroFuncional = 'Todos';
  String filtroEconomico = 'Todos';
  String filtroGlobal = 'Todas';
  String query = '';
  final TextEditingController searchController = TextEditingController();

  /// Datos de ejemplo. No hay fuente detras.
  final List<Map<String, String>> publicaciones = [
    {
      'modalidad': 'PA-01',
      'funcional': 'Activa',
      'economico': 'Pagado',
      'informador': 'Juan Pérez',
      'solicitante': 'María Gómez',
      'fecha': '2026-07-23 14:30',
      'stripe': 'ch_1ABCDEF'
    },
    {
      'modalidad': 'PA-02',
      'funcional': 'Inactiva',
      'economico': 'Pendiente',
      'informador': 'Carlos Díaz',
      'solicitante': 'Ana López',
      'fecha': '2026-07-22 10:15',
      'stripe': 'ch_1XYZ123'
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  /// El estado, con el tono que le toca.
  ///
  /// Antes eran `Chip` de Material con `Colors.green` al 80% de opacidad y
  /// texto blanco: el verde y el naranja de fabrica, que no estan en la marca,
  /// y un bloque de color por celda que pesaba mas que la fila entera.
  Widget _estado(String estado) {
    final (tono, icono) = switch (estado) {
      'Activa' || 'Pagado' => (TonoEstado.exito, Icons.check_circle_outline),
      'Validada' => (TonoEstado.info, Icons.verified_outlined),
      'Expirada' || 'Pendiente' => (TonoEstado.aviso, Icons.schedule),
      'Reembolsada' => (TonoEstado.error, Icons.undo),
      'Inactiva' => (TonoEstado.neutro, Icons.pause_circle_outline),
      _ => (TonoEstado.neutro, Icons.help_outline),
    };
    return EtiquetaEstado(texto: estado, tono: tono, icono: icono);
  }

  Widget _modalidad(String modalidad) {
    final icono = switch (modalidad) {
      'PA-01' => Icons.local_parking,
      'PA-02' => Icons.directions_car_outlined,
      'PA-03' => Icons.motorcycle_outlined,
      _ => Icons.help_outline,
    };
    final tema = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 17, color: tema.colorScheme.primary),
        SizedBox(width: Hueco.xs),
        Text(modalidad,
            style: tema.textTheme.labelLarge?.copyWith(fontSize: 13)),
      ],
    );
  }

  Widget _desplegable({
    required String valor,
    required List<String> opciones,
    required String Function(String) etiqueta,
    required ValueChanged<String> onChanged,
  }) {
    final tema = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: Hueco.sm),
      decoration: BoxDecoration(
        color: tema.cardColor,
        borderRadius: BorderRadius.circular(Curva.sm),
        border: Border.all(color: tema.dividerColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: valor,
          isDense: true,
          borderRadius: BorderRadius.circular(Curva.sm),
          style: tema.textTheme.bodyMedium,
          icon: Icon(Icons.expand_more, size: 18, color: tema.hintColor),
          items: opciones
              .map((e) => DropdownMenuItem(value: e, child: Text(etiqueta(e))))
              .toList(),
          onChanged: (v) => onChanged(v ?? valor),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final filtradas = publicaciones.where((p) {
      final coincideFuncional =
          filtroFuncional == 'Todos' || p['funcional'] == filtroFuncional;
      final coincideEconomico =
          filtroEconomico == 'Todos' || p['economico'] == filtroEconomico;
      final coincideGlobal =
          filtroGlobal == 'Todas' || p['funcional'] == filtroGlobal;
      final coincideBusqueda = query.isEmpty ||
          p['informador']!.toLowerCase().contains(query.toLowerCase()) ||
          p['solicitante']!.toLowerCase().contains(query.toLowerCase()) ||
          p['stripe']!.toLowerCase().contains(query.toLowerCase());
      return coincideFuncional &&
          coincideEconomico &&
          coincideGlobal &&
          coincideBusqueda;
    }).toList();

    return Scaffold(
      body: Row(
        children: [
          // Faltaba. Sin ella, quien entraba en Publicaciones se quedaba sin
          // menu y sin forma de volver que no fuera el boton del navegador.
          const BackofficeSidebar(current: 'publicaciones'),
          Expanded(
            child: LienzoPanel(
              desplazable: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const CabeceraPanel(
                    titulo: 'Publicaciones de aparcamiento',
                    descripcion:
                        'Plazas publicadas, su estado y el cobro asociado.',
                    icono: Icons.local_parking_outlined,
                  ),
                  const _AvisoDeMaqueta(),
                  SizedBox(height: Hueco.md),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: tema.cardColor,
                        borderRadius: BorderRadius.circular(Curva.md),
                        border: Border.all(color: tema.dividerColor),
                        boxShadow: tema.brightness == Brightness.light
                            ? Sombra.sm
                            : null,
                      ),
                      child: Column(
                        // Sin esto la barra de filtros se queda con su ancho
                        // natural y flota en medio de la tarjeta.
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BarraFiltros(children: [
                            SizedBox(
                              width: 360,
                              child: TextField(
                                controller: searchController,
                                style: tema.textTheme.bodyMedium,
                                decoration: InputDecoration(
                                  hintText:
                                      'Buscar por nombre o referencia',
                                  prefixIcon: Icon(Icons.search,
                                      size: 18, color: tema.hintColor),
                                ),
                                onChanged: (v) => setState(() => query = v),
                              ),
                            ),
                            _desplegable(
                              valor: filtroGlobal,
                              opciones: const [
                                'Todas',
                                'Activas',
                                'Pendientes de resultado',
                                'Disputadas',
                                'Expiradas'
                              ],
                              etiqueta: (e) => e,
                              onChanged: (v) => setState(() => filtroGlobal = v),
                            ),
                            _desplegable(
                              valor: filtroFuncional,
                              opciones: const ['Todos', 'Activa', 'Inactiva'],
                              etiqueta: (e) => 'Funcional: $e',
                              onChanged: (v) =>
                                  setState(() => filtroFuncional = v),
                            ),
                            _desplegable(
                              valor: filtroEconomico,
                              opciones: const ['Todos', 'Pagado', 'Pendiente'],
                              etiqueta: (e) => 'Económico: $e',
                              onChanged: (v) =>
                                  setState(() => filtroEconomico = v),
                            ),
                          ]),
                          Expanded(
                            child: filtradas.isEmpty
                                ? const VacioPanel(
                                    mensaje: 'Ninguna coincidencia',
                                    detalle:
                                        'Prueba a quitar algún filtro o a buscar otra cosa.',
                                    icono: Icons.filter_alt_off_outlined,
                                  )
                                : SingleChildScrollView(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: DataTable(
                                        // El contorno ya lo pone la tarjeta.
                                        decoration: const BoxDecoration(),
                                        columns: const [
                                          DataColumn(label: Text('Modalidad')),
                                          DataColumn(label: Text('Funcional')),
                                          DataColumn(label: Text('Económico')),
                                          DataColumn(label: Text('Informador')),
                                          DataColumn(
                                              label: Text('Solicitante')),
                                          DataColumn(label: Text('Fecha')),
                                          DataColumn(label: Text('Stripe')),
                                        ],
                                        rows: filtradas.map((p) {
                                          return DataRow(
                                            cells: [
                                              DataCell(
                                                  _modalidad(p['modalidad']!)),
                                              DataCell(_estado(p['funcional']!)),
                                              DataCell(_estado(p['economico']!)),
                                              DataCell(Text(p['informador']!)),
                                              DataCell(Text(p['solicitante']!)),
                                              // Fechas y referencias, con
                                              // cifras de ancho fijo: son
                                              // columnas que se leen de arriba
                                              // abajo, no una a una.
                                              DataCell(Text(p['fecha']!,
                                                  style: tema
                                                      .textTheme.bodyMedium
                                                      ?.copyWith(
                                                          fontFeatures: Letra
                                                              .numerosDeTabla))),
                                              DataCell(Text(p['stripe']!,
                                                  style: tema
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                          fontFeatures: Letra
                                                              .numerosDeTabla))),
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El aviso de que lo que se ve no es real.
class _AvisoDeMaqueta extends StatelessWidget {
  const _AvisoDeMaqueta();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;
    final color = claro ? Estado.aviso : Estado.avisoOscuro;

    return Container(
      padding: EdgeInsets.all(Hueco.sm),
      decoration: BoxDecoration(
        color: claro ? Estado.avisoSuave : Estado.avisoSuaveOscuro,
        borderRadius: BorderRadius.circular(Curva.sm),
        border: Border.all(
            color: claro ? Estado.avisoBorde : color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.construction_outlined, size: 18, color: color),
          SizedBox(width: Hueco.xs),
          Expanded(
            child: Text(
              'Pantalla sin conectar: las filas son datos de ejemplo, no '
              'vienen del servidor.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
