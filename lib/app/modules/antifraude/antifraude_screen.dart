import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/theme/app_tokens.dart';
import '../../components/panel_ui.dart';
import '../../data/models/antifraud_report_model.dart';
import '../../routes/app_pages.dart';
import '../general_admin/views/backoffice_sidebar.dart';
import 'controllers/antifraude_controller.dart';

/// Etiqueta legible de un estado de moderación.
String antifraudStatusLabel(String status) {
  switch (status.toUpperCase()) {
    case 'SUSPICIOUS':
      return 'Sospechosa';
    case 'UNDER_REVIEW':
      return 'En revisión';
    case 'OBSERVATION':
      return 'En observación';
    default:
      return status;
  }
}

/// El tono con el que se pinta cada estado de la cola.
///
/// Antes eran `Colors.red`, `Colors.orange` y `Colors.blueGrey` al 12% de
/// opacidad: tres colores que no estan en la marca y que ademas no coincidian
/// con los que usa la misma idea en otras pantallas.
TonoEstado tonoDeModeracion(String estado) => switch (estado.toUpperCase()) {
      'SUSPICIOUS' => TonoEstado.error,
      'UNDER_REVIEW' => TonoEstado.aviso,
      'OBSERVATION' => TonoEstado.info,
      _ => TonoEstado.neutro,
    };

/// Cola de contribuciones sospechosas (BG-06), cableada al backend
/// (`/admin/moderation/contributions/`).
///
/// Los datos ya venian del servidor; lo que fallaba era el marco. La pantalla
/// no pintaba la barra lateral y se apoyaba en una `AppBar` violeta, asi que
/// quien entraba en Moderacion perdia el menu y se quedaba sin forma de salir
/// que no fuera el boton del navegador. Es el mismo fallo que tenia
/// Publicaciones.
class AntifraudeScreen extends GetView<AntifraudeController> {
  const AntifraudeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const BackofficeSidebar(current: 'moderacion'),
          Expanded(
            child: LienzoPanel(
              desplazable: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CabeceraPanel(
                    titulo: 'Moderación antifraude',
                    descripcion:
                        'Contribuciones retenidas a la espera de una decisión.',
                    icono: Icons.flag_outlined,
                    acciones: [
                      Obx(() => OutlinedButton.icon(
                            onPressed: controller.isLoading.value
                                ? null
                                : () => controller.loadQueue(
                                    controller.statusFilter.value),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Actualizar'),
                          )),
                      OutlinedButton.icon(
                        onPressed: () =>
                            Get.toNamed(Routes.ANTIFRAUDE_SETTINGS),
                        icon: const Icon(Icons.tune),
                        label: const Text('Umbrales'),
                      ),
                    ],
                  ),
                  Expanded(child: _Cola(controller: controller)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cola extends StatelessWidget {
  const _Cola({required this.controller});

  final AntifraudeController controller;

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
          _Filtros(controller: controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.queue.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              // Un fallo NO es una cola vacia. Decir "nada pendiente" cuando
              // lo que pasa es que no se ha podido preguntar deja al moderador
              // tranquilo mientras las contribuciones se acumulan.
              if (controller.error.isNotEmpty) {
                return VacioPanel(
                  mensaje: 'No se pudo cargar la cola',
                  detalle: controller.error.value,
                  icono: Icons.cloud_off_outlined,
                  accion: FilledButton.icon(
                    onPressed: () =>
                        controller.loadQueue(controller.statusFilter.value),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                );
              }
              if (controller.queue.isEmpty) {
                // Que no haya nada en la cola antifraude es una BUENA noticia,
                // y se cuenta como tal en vez de con una linea gris que parece
                // que algo ha fallado.
                return const VacioPanel(
                  mensaje: 'Nada pendiente de revisar',
                  detalle:
                      'No hay contribuciones retenidas por las reglas antifraude.',
                  icono: Icons.verified_outlined,
                );
              }
              return ListView.separated(
                padding: EdgeInsets.symmetric(vertical: Hueco.xs),
                itemCount: controller.queue.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: tema.dividerColor),
                itemBuilder: (_, i) => _Fila(
                  reporte: controller.queue[i],
                  controller: controller,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _Filtros extends StatelessWidget {
  const _Filtros({required this.controller});

  final AntifraudeController controller;

  static const _opciones = [
    ('', 'Todas'),
    ('SUSPICIOUS', 'Sospechosas'),
    ('UNDER_REVIEW', 'En revisión'),
    ('OBSERVATION', 'En observación'),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Obx(() {
      // Lectura SÍNCRONA de la observable para que Obx registre la dependencia.
      final actual = controller.statusFilter.value;

      return BarraFiltros(children: [
        for (final (valor, etiqueta) in _opciones)
          ChoiceChip(
            label: Text(etiqueta),
            selected: actual == valor,
            showCheckmark: false,
            onSelected: (_) => controller.loadQueue(valor),
            backgroundColor: tema.cardColor,
            selectedColor: tema.colorScheme.primaryContainer,
            labelStyle: tema.textTheme.labelMedium?.copyWith(
              color: actual == valor
                  ? tema.colorScheme.primary
                  : tema.textTheme.bodyMedium?.color,
            ),
            side: BorderSide(
              color: actual == valor
                  ? tema.colorScheme.primary
                  : tema.dividerColor,
            ),
          ),
      ]);
    });
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.reporte, required this.controller});

  final AntifraudReportModel reporte;
  final AntifraudeController controller;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final detalles = [
      if (reporte.type != null && reporte.type!.isNotEmpty) reporte.type!,
      if (reporte.streetName.isNotEmpty) reporte.streetName,
    ].join('  ·  ');

    return ListTile(
      onTap: () {
        controller.select(reporte);
        Get.toNamed(Routes.ANTIFRAUDE_DETAIL);
      },
      mouseCursor: SystemMouseCursors.click,
      shape: const RoundedRectangleBorder(),
      contentPadding:
          EdgeInsets.symmetric(horizontal: Hueco.md, vertical: Hueco.xs),
      leading: CircleAvatar(
        backgroundColor: tema.colorScheme.primaryContainer,
        child: Icon(
          reporte.isSpace ? Icons.local_parking : Icons.warning_amber,
          color: tema.colorScheme.primary,
          size: 19,
        ),
      ),
      title: Text(
        // Sin correo no se dice "Usuario desconocido", que suena a que se ha
        // perdido el dato: se dice que la contribucion no tiene dueño.
        reporte.user ?? 'Sin usuario asociado',
        style: tema.textTheme.labelLarge?.copyWith(fontSize: 13),
      ),
      subtitle: detalles.isEmpty
          ? null
          : Text(detalles, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Cuantas reglas ha disparado. Es lo que dice si es un caso claro o
          // un roce, y antes iba escondido al final de una linea de texto.
          if (reporte.signals.isNotEmpty) ...[
            EtiquetaEstado(
              texto: reporte.signals.length == 1
                  ? '1 señal'
                  : '${reporte.signals.length} señales',
              tono: TonoEstado.neutro,
            ),
            SizedBox(width: Hueco.xs),
          ],
          EtiquetaEstado(
            texto: antifraudStatusLabel(reporte.status),
            tono: tonoDeModeracion(reporte.status),
          ),
          SizedBox(width: Hueco.xs),
          Icon(Icons.chevron_right, size: 18, color: tema.hintColor),
        ],
      ),
    );
  }
}
