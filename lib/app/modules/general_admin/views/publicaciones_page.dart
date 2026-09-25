import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../components/panel_ui.dart';
import '../../../data/models/publicacion_model.dart';
import '../../../routes/app_pages.dart';
import '../controllers/publicaciones_controller.dart';
import 'backoffice_sidebar.dart';

/// Publicaciones de aparcamiento (SA-PB-01).
///
/// Todo lo que sale aquí viene de `/api/v1/admin/publications/`. Antes eran dos
/// filas escritas en este mismo fichero —"Juan Pérez", "María Gómez"— y los
/// filtros filtraban esas dos.
///
/// Los dos estados van en columnas separadas y no fundidos en uno: el funcional
/// es lo que le pasa a la plaza y el económico lo que le pasa al dinero. Una
/// plaza puede estar validada y su cobro en disputa, o caducada con el pago ya
/// capturado.
class PublicacionesPage extends StatelessWidget {
  const PublicacionesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(PublicacionesController(), permanent: false);

    return Scaffold(
      body: Row(
        children: [
          // Faltaba: quien entraba aquí se quedaba sin menú y sin forma de
          // volver que no fuera el botón del navegador.
          const BackofficeSidebar(current: 'publicaciones'),
          Expanded(
            child: LienzoPanel(
              desplazable: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CabeceraPanel(
                    titulo: 'Publicaciones de aparcamiento',
                    descripcion:
                        'Plazas publicadas, su estado y el cobro asociado.',
                    icono: Icons.local_parking_outlined,
                    acciones: [
                      Obx(() => OutlinedButton.icon(
                            onPressed: c.cargando.value ? null : c.cargar,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Actualizar'),
                          )),
                    ],
                  ),
                  Expanded(child: _Tabla(c: c)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabla extends StatelessWidget {
  const _Tabla({required this.c});

  final PublicacionesController c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: tema.cardColor,
        borderRadius: BorderRadius.circular(Curva.md),
        border: Border.all(color: tema.dividerColor),
        boxShadow: tema.brightness == Brightness.light ? Sombra.sm : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Filtros(c: c),
          Expanded(child: _Cuerpo(c: c)),
          _Pie(c: c),
        ],
      ),
    );
  }
}

// ── Filtros ──────────────────────────────────────────────────────────────────

class _Filtros extends StatelessWidget {
  const _Filtros({required this.c});

  final PublicacionesController c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Obx(() => BarraFiltros(children: [
          SizedBox(
            width: 300,
            child: TextField(
              style: tema.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Buscar por persona, calle o referencia',
                prefixIcon:
                    Icon(Icons.search, size: 18, color: tema.hintColor),
              ),
              onChanged: c.buscar,
            ),
          ),
          _Desplegable(
            valor: c.modalidad.value,
            vacio: 'Modalidad: todas',
            opciones: c.modalidades,
            onChanged: (v) => c.filtrar(porModalidad: v),
          ),
          _Desplegable(
            valor: c.funcional.value,
            vacio: 'Funcional: todos',
            opciones: c.estadosFuncionales,
            onChanged: (v) => c.filtrar(porFuncional: v),
          ),
          _Desplegable(
            valor: c.economico.value,
            vacio: 'Económico: todos',
            opciones: c.estadosEconomicos,
            onChanged: (v) => c.filtrar(porEconomico: v),
          ),
          FilterChip(
            label: const Text('Solo caducadas'),
            selected: c.soloCaducadas.value,
            onSelected: (v) => c.filtrar(caducadas: v),
            showCheckmark: false,
            labelStyle: tema.textTheme.labelMedium?.copyWith(
              color: c.soloCaducadas.value
                  ? tema.colorScheme.primary
                  : tema.textTheme.bodyMedium?.color,
            ),
            backgroundColor: tema.cardColor,
            selectedColor: tema.colorScheme.primaryContainer,
            side: BorderSide(
              color: c.soloCaducadas.value
                  ? tema.colorScheme.primary
                  : tema.dividerColor,
            ),
          ),
          if (c.hayFiltros)
            TextButton.icon(
              onPressed: c.limpiarFiltros,
              icon: const Icon(Icons.close),
              label: const Text('Quitar filtros'),
            ),
        ]));
  }
}

class _Desplegable extends StatelessWidget {
  const _Desplegable({
    required this.valor,
    required this.vacio,
    required this.opciones,
    required this.onChanged,
  });

  final String valor;
  final String vacio;
  final List<OpcionFiltro> opciones;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: Hueco.sm),
      decoration: BoxDecoration(
        color: tema.cardColor,
        borderRadius: BorderRadius.circular(Curva.sm),
        border: Border.all(
          color: valor.isEmpty ? tema.dividerColor : tema.colorScheme.primary,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: valor,
          isDense: true,
          borderRadius: BorderRadius.circular(Curva.sm),
          style: tema.textTheme.bodyMedium,
          icon: Icon(Icons.expand_more, size: 18, color: tema.hintColor),
          items: [
            DropdownMenuItem(value: '', child: Text(vacio)),
            for (final o in opciones)
              DropdownMenuItem(value: o.valor, child: Text(o.texto)),
          ],
          onChanged: (v) => onChanged(v ?? ''),
        ),
      ),
    );
  }
}

// ── Cuerpo ───────────────────────────────────────────────────────────────────

class _Cuerpo extends StatelessWidget {
  const _Cuerpo({required this.c});

  final PublicacionesController c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Obx(() {
      if (c.cargando.value && c.publicaciones.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      // Un fallo del servidor NO es una tabla vacía. Uno dice "no hay nada" y
      // el otro "no lo sabemos", y confundirlos hace que alguien dé por hecho
      // que no hay publicaciones cuando lo que hay es una conexión caída.
      if (c.error.isNotEmpty) {
        return VacioPanel(
          mensaje: 'No se pudieron cargar las publicaciones',
          detalle: c.error.value,
          icono: Icons.cloud_off_outlined,
          accion: FilledButton.icon(
            onPressed: c.cargar,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        );
      }

      if (c.publicaciones.isEmpty) {
        return VacioPanel(
          mensaje: c.hayFiltros
              ? 'Ninguna coincidencia'
              : 'Todavía no hay publicaciones',
          detalle: c.hayFiltros
              ? 'Prueba a quitar algún filtro o a buscar otra cosa.'
              : 'Aquí aparecerán las plazas en cuanto alguien publique una.',
          icono: c.hayFiltros
              ? Icons.filter_alt_off_outlined
              : Icons.local_parking_outlined,
          accion: c.hayFiltros
              ? OutlinedButton(
                  onPressed: c.limpiarFiltros,
                  child: const Text('Quitar filtros'),
                )
              : null,
        );
      }

      return Scrollbar(
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              decoration: const BoxDecoration(),
              showCheckboxColumn: false,
              columns: const [
                DataColumn(label: Text('Modalidad')),
                DataColumn(label: Text('Dirección')),
                DataColumn(label: Text('Funcional')),
                DataColumn(label: Text('Económico')),
                DataColumn(label: Text('Informador')),
                DataColumn(label: Text('Solicitante')),
                DataColumn(label: Text('Publicada')),
                DataColumn(label: Text('Referencia')),
              ],
              rows: [
                for (final p in c.publicaciones)
                  DataRow(
                    onSelectChanged: (_) => Get.toNamed(
                      Routes.PUBLICACION_DETAIL,
                      arguments: {'id': p.id},
                    ),
                    cells: [
                      DataCell(_Modalidad(modalidad: p.modalidad)),
                      DataCell(ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 170),
                        child: Text(
                          p.direccion.isEmpty ? '—' : p.direccion,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )),
                      DataCell(_EstadoFuncional(p: p)),
                      DataCell(_EstadoEconomico(p: p)),
                      DataCell(_Persona(persona: p.informador)),
                      DataCell(_Persona(persona: p.solicitante)),
                      DataCell(Text(
                        _fecha(p.creada),
                        style: tema.textTheme.bodyMedium
                            ?.copyWith(fontFeatures: Letra.numerosDeTabla),
                      )),
                      DataCell(Text(
                        p.referenciaPago.isEmpty ? '—' : p.referenciaPago,
                        style: tema.textTheme.bodySmall
                            ?.copyWith(fontFeatures: Letra.numerosDeTabla),
                      )),
                    ],
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// Las tres modalidades, con su nombre entero además de la sigla.
///
/// "PA-01" a secas no le dice nada a nadie que no se haya leído la
/// especificación.
class _Modalidad extends StatelessWidget {
  const _Modalidad({required this.modalidad});

  final String modalidad;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final (icono, texto) = switch (modalidad) {
      'PA_01' => (Icons.local_parking, 'PA-01 · Sitio libre'),
      'PA_02' => (Icons.directions_car_outlined, 'PA-02 · Dejo mi sitio'),
      'PA_03' => (Icons.hourglass_bottom_outlined, 'PA-03 · Con espera'),
      _ => (Icons.help_outline, modalidad.isEmpty ? '—' : modalidad),
    };

    // La sigla basta en la tabla y el nombre entero va en el globo: con las
    // ocho columnas, "PA-02 · Dejo mi sitio" en cada fila empujaba la fecha y
    // la referencia fuera de la tarjeta.
    final sigla = texto.split(' · ').first;

    return Tooltip(
      message: texto,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 17, color: tema.colorScheme.primary),
          SizedBox(width: Hueco.xs),
          Text(sigla, style: tema.textTheme.bodyMedium),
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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        EtiquetaEstado(texto: p.funcionalTexto, tono: tono),
        // Caducada va aparte y no en lugar del estado: una plaza puede estar
        // validada Y caducada, y tapar una cosa con la otra pierde la mitad.
        if (p.caducada) ...[
          SizedBox(width: Hueco.xxs),
          const EtiquetaEstado(
            texto: 'Caducada',
            tono: TonoEstado.neutro,
            icono: Icons.schedule,
          ),
        ],
      ],
    );
  }
}

class _EstadoEconomico extends StatelessWidget {
  const _EstadoEconomico({required this.p});

  final PublicacionModel p;

  @override
  Widget build(BuildContext context) {
    // Una plaza gratuita no tiene eje económico. Se dice, en vez de dejar la
    // celda en blanco: un hueco se lee como un dato que falta.
    if (p.esGratuita) {
      return Text('Sin cobro', style: Theme.of(context).textTheme.bodySmall);
    }

    final tono = switch (p.economico) {
      'CONFIRMED' => TonoEstado.exito,
      'REQUESTED' || 'PENDING' => TonoEstado.info,
      'IN_REVIEW' || 'FRUSTRATED' => TonoEstado.aviso,
      'CANCELLED' || 'EXPIRED' || 'REFUNDED' => TonoEstado.error,
      _ => TonoEstado.neutro,
    };
    return EtiquetaEstado(texto: p.economicoTexto, tono: tono);
  }
}

class _Persona extends StatelessWidget {
  const _Persona({required this.persona});

  final PersonaModel? persona;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (persona == null) {
      return Text('—', style: tema.textTheme.bodySmall);
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 180),
      child: Tooltip(
        message: persona!.email,
        child: Text(
          persona!.comoSeLlama,
          overflow: TextOverflow.ellipsis,
          style: tema.textTheme.bodyMedium,
        ),
      ),
    );
  }
}

// ── Pie con la paginación ────────────────────────────────────────────────────

class _Pie extends StatelessWidget {
  const _Pie({required this.c});

  final PublicacionesController c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Obx(() {
      if (c.publicaciones.isEmpty) return const SizedBox.shrink();

      return Container(
        padding: EdgeInsets.symmetric(
            horizontal: Hueco.md, vertical: Hueco.xs),
        decoration: BoxDecoration(
          color: tema.colorScheme.surfaceContainerLow,
          borderRadius:
              BorderRadius.vertical(bottom: Radius.circular(Curva.md)),
          border: Border(top: BorderSide(color: tema.dividerColor)),
        ),
        child: Row(
          children: [
            Text(
              '${c.total.value} publicaciones',
              style: tema.textTheme.bodySmall
                  ?.copyWith(fontFeatures: Letra.numerosDeTabla),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Página anterior',
              onPressed: c.pagina.value > 1
                  ? () => c.irAPagina(c.pagina.value - 1)
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '${c.pagina.value} de ${c.paginas}',
              style: tema.textTheme.labelMedium
                  ?.copyWith(fontFeatures: Letra.numerosDeTabla),
            ),
            IconButton(
              tooltip: 'Página siguiente',
              onPressed: c.pagina.value < c.paginas
                  ? () => c.irAPagina(c.pagina.value + 1)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      );
    });
  }
}

String _fecha(DateTime? d) {
  if (d == null) return '—';
  String dos(int n) => n.toString().padLeft(2, '0');
  // Sin el año: son publicaciones de los ultimos dias y ocupaba una columna
  // entera para decir siempre lo mismo.
  return '${dos(d.day)}/${dos(d.month)} ${dos(d.hour)}:${dos(d.minute)}';
}
