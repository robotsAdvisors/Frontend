import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../components/panel_ui.dart';
import '../../../data/models/publicacion_model.dart';
import '../controllers/publicaciones_controller.dart';
import 'backoffice_sidebar.dart';

/// El detalle de una publicación, con su trazabilidad (SA-PB-02).
///
/// Lo que había antes: una cronología de cinco hitos escrita a mano —siempre
/// los mismos, con las mismas fechas de julio— y cuatro botones con
/// `onPressed: () {}`. Es decir, una pantalla que enseñaba una trazabilidad
/// inventada, que es exactamente lo contrario de una trazabilidad.
///
/// Ahora se arma con lo que de verdad pasó: cuándo se publicó, cuándo se
/// revisó, cada reserva y en qué acabó cada una.
class PublicacionDetailPage extends StatelessWidget {
  const PublicacionDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    // El id llega por argumentos. Antes la ruta lo pasaba fijo como 'demo'.
    final argumentos = Get.arguments;
    final id = argumentos is Map ? '${argumentos['id'] ?? ''}' : '';

    if (id.isEmpty) {
      return const Scaffold(
        body: Row(
          children: [
            BackofficeSidebar(current: 'publicaciones'),
            Expanded(
              child: Center(
                child: VacioPanel(
                  mensaje: 'Falta la publicación',
                  detalle: 'Entra desde la lista para ver una publicación.',
                  icono: Icons.link_off,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final c = Get.put(PublicacionDetalleController(id), tag: id);

    return Scaffold(
      body: Row(
        children: [
          const BackofficeSidebar(current: 'publicaciones'),
          Expanded(
            child: Obx(() {
              if (c.cargando.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (c.error.isNotEmpty || c.detalle.value == null) {
                return Center(
                  child: VacioPanel(
                    mensaje: 'No se pudo cargar la publicación',
                    detalle: c.error.value,
                    icono: Icons.cloud_off_outlined,
                    accion: FilledButton.icon(
                      onPressed: c.cargar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ),
                );
              }
              return _Detalle(detalle: c.detalle.value!);
            }),
          ),
        ],
      ),
    );
  }
}

class _Detalle extends StatelessWidget {
  const _Detalle({required this.detalle});

  final PublicacionDetalle detalle;

  @override
  Widget build(BuildContext context) {
    final p = detalle.publicacion;

    return LienzoPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CabeceraPanel(
            titulo: p.direccion.isEmpty ? 'Publicación' : p.direccion,
            descripcion: _modalidad(p.modalidad),
            icono: Icons.local_parking_outlined,
            acciones: [
              OutlinedButton.icon(
                onPressed: Get.back,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver'),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _Ficha(detalle: detalle)),
              SizedBox(width: Hueco.md),
              Expanded(flex: 2, child: _Cronologia(detalle: detalle)),
            ],
          ),
          if (detalle.reservas.isNotEmpty) ...[
            SizedBox(height: Hueco.md),
            _Reservas(reservas: detalle.reservas),
          ],
        ],
      ),
    );
  }
}

// ── La ficha ─────────────────────────────────────────────────────────────────

class _Ficha extends StatelessWidget {
  const _Ficha({required this.detalle});

  final PublicacionDetalle detalle;

  @override
  Widget build(BuildContext context) {
    final p = detalle.publicacion;

    return TarjetaPanel(
      titulo: 'Datos de la publicación',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Dato(rotulo: 'Estado funcional', hijo: _EstadoFuncional(p: p)),
          _Dato(
            rotulo: 'Estado económico',
            hijo: p.esGratuita
                ? Text('Sin cobro',
                    style: Theme.of(context).textTheme.bodyMedium)
                : EtiquetaEstado(
                    texto: p.economicoTexto,
                    tono: _tonoEconomico(p.economico),
                  ),
          ),
          if (p.motivo.isNotEmpty) _Dato(rotulo: 'Motivo', texto: p.motivo),
          _Dato(
            rotulo: 'Informador',
            texto: p.informador?.comoSeLlama ?? '—',
            pie: p.informador?.email,
          ),
          if (p.solicitante != null)
            _Dato(
              rotulo: 'Solicitante',
              texto: p.solicitante!.comoSeLlama,
              pie: p.solicitante!.email,
            ),
          _Dato(rotulo: 'Publicada', texto: _fecha(p.creada)),
          _Dato(rotulo: 'Caduca', texto: _fecha(p.caduca)),
          if (p.importe.isNotEmpty)
            _Dato(rotulo: 'Importe', texto: '${p.importe} €'),
          if (p.referenciaPago.isNotEmpty)
            _Dato(rotulo: 'Referencia de pago', texto: p.referenciaPago),
          if (detalle.revisadaPor != null)
            _Dato(
              rotulo: 'Revisada por',
              texto: detalle.revisadaPor!.comoSeLlama,
              pie: _fecha(detalle.revisadaEl),
            ),
          // Las señales antifraude son internas: el usuario nunca las ve, pero
          // quien modera las necesita para decidir.
          if (detalle.senales.isNotEmpty)
            _Dato(
              rotulo: 'Señales antifraude',
              hijo: Wrap(
                spacing: Hueco.xxs,
                runSpacing: Hueco.xxs,
                children: [
                  for (final s in detalle.senales)
                    EtiquetaEstado(texto: s, tono: TonoEstado.aviso),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.rotulo, this.texto, this.pie, this.hijo});

  final String rotulo;
  final String? texto;
  final String? pie;
  final Widget? hijo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: Hueco.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child:
                Text(rotulo.toUpperCase(), style: tema.textTheme.labelSmall),
          ),
          Expanded(
            child: hijo ??
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(texto ?? '—',
                        style: tema.textTheme.bodyMedium
                            ?.copyWith(fontFeatures: Letra.numerosDeTabla)),
                    if (pie != null && pie!.isNotEmpty)
                      Text(pie!, style: tema.textTheme.bodySmall),
                  ],
                ),
          ),
        ],
      ),
    );
  }
}

// ── La cronología ────────────────────────────────────────────────────────────

class _Cronologia extends StatelessWidget {
  const _Cronologia({required this.detalle});

  final PublicacionDetalle detalle;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return TarjetaPanel(
      titulo: 'Trazabilidad',
      child: detalle.cronologia.isEmpty
          ? Text('Sin hitos registrados.', style: tema.textTheme.bodySmall)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < detalle.cronologia.length; i++)
                  _Hito(
                    hito: detalle.cronologia[i],
                    ultimo: i == detalle.cronologia.length - 1,
                  ),
              ],
            ),
    );
  }
}

class _Hito extends StatelessWidget {
  const _Hito({required this.hito, required this.ultimo});

  final HitoPublicacion hito;
  final bool ultimo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // El eje se distingue por color: el funcional en el de la marca y el
    // economico en neutro. Asi se ve de un vistazo que son dos historias
    // paralelas y no una sola.
    final esFuncional = hito.eje == 'funcional';
    final color = esFuncional
        ? tema.colorScheme.primary
        : tema.textTheme.bodySmall?.color;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              if (!ultimo)
                Expanded(
                  child: Container(width: 1.5, color: tema.dividerColor),
                ),
            ],
          ),
          SizedBox(width: Hueco.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: ultimo ? 0 : Hueco.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(hito.texto,
                            style: tema.textTheme.labelLarge
                                ?.copyWith(fontSize: 13)),
                      ),
                      Text(esFuncional ? 'Plaza' : 'Cobro',
                          style: tema.textTheme.labelSmall),
                    ],
                  ),
                  Text(_fecha(hito.fecha),
                      style: tema.textTheme.bodySmall
                          ?.copyWith(fontFeatures: Letra.numerosDeTabla)),
                  if (hito.detalle.isNotEmpty)
                    Text(hito.detalle, style: tema.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Las reservas ─────────────────────────────────────────────────────────────

class _Reservas extends StatelessWidget {
  const _Reservas({required this.reservas});

  final List<ReservaModel> reservas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return TarjetaPanel(
      titulo: 'Reservas (${reservas.length})',
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final r in reservas)
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: Hueco.md, vertical: Hueco.sm),
              child: Row(
                children: [
                  EtiquetaEstado(
                    texto: r.estadoTexto,
                    tono: _tonoEconomico(r.estado),
                  ),
                  SizedBox(width: Hueco.sm),
                  Expanded(
                    child: Text(
                      r.solicitante?.comoSeLlama ?? '—',
                      style: tema.textTheme.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    r.referenciaPago.isEmpty ? '—' : r.referenciaPago,
                    style: tema.textTheme.bodySmall
                        ?.copyWith(fontFeatures: Letra.numerosDeTabla),
                  ),
                  SizedBox(width: Hueco.md),
                  Text(
                    _fecha(r.creada),
                    style: tema.textTheme.bodySmall
                        ?.copyWith(fontFeatures: Letra.numerosDeTabla),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EstadoFuncional extends StatelessWidget {
  const _EstadoFuncional({required this.p});

  final PublicacionModel p;

  @override
  Widget build(BuildContext context) {
    final tono = switch (p.funcional) {
      'VALIDATED' => TonoEstado.exito,
      'PENDING' => TonoEstado.info,
      'UNDER_REVIEW' || 'SUSPICIOUS' || 'OBSERVATION' => TonoEstado.aviso,
      'REJECTED' => TonoEstado.error,
      _ => TonoEstado.neutro,
    };

    return Wrap(
      spacing: Hueco.xxs,
      children: [
        EtiquetaEstado(texto: p.funcionalTexto, tono: tono),
        if (p.caducada)
          const EtiquetaEstado(
            texto: 'Caducada',
            tono: TonoEstado.neutro,
            icono: Icons.schedule,
          ),
      ],
    );
  }
}

TonoEstado _tonoEconomico(String estado) => switch (estado) {
      'CONFIRMED' => TonoEstado.exito,
      'REQUESTED' || 'PENDING' => TonoEstado.info,
      'IN_REVIEW' || 'FRUSTRATED' => TonoEstado.aviso,
      'CANCELLED' || 'EXPIRED' || 'REFUNDED' => TonoEstado.error,
      _ => TonoEstado.neutro,
    };

String _modalidad(String m) => switch (m) {
      'PA_01' => 'PA-01 · Alguien vio un sitio libre',
      'PA_02' => 'PA-02 · El informador deja su sitio',
      'PA_03' => 'PA-03 · Con espera coordinada',
      _ => 'Modalidad sin especificar',
    };

String _fecha(DateTime? d) {
  if (d == null) return '—';
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(d.day)}/${dos(d.month)}/${d.year} ${dos(d.hour)}:${dos(d.minute)}';
}
