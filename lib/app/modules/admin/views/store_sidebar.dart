import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../components/barra_lateral.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_pages.dart';
import '../controllers/admin_controller.dart';

/// La barra lateral del panel de tienda.
///
/// Lista cosas DISTINTAS de la del backoffice, y asi debe ser: el tendero
/// trabaja con su mostrador, sus canjes y sus premios, no con el cumplimiento
/// legal de toda la plataforma. Lo que comparte con ella es el aspecto, que
/// sale de `barra_lateral.dart`: antes estaban escritas dos veces y solo una
/// agrupaba, marcaba el activo con una barrita y reaccionaba al raton.
class StoreSidebar extends StatelessWidget {
  const StoreSidebar({
    super.key,
    required this.actual,
    this.onNuevoCanje,
    this.onCerrarSesion,
  });

  /// Clave del apartado activo: inicio | resenas | canjes | premios |
  /// material | estadisticas | cobros | pin | seguridad.
  final String actual;

  /// Que hacer al pulsar "Validar canje". Sin esto se va al mostrador, que es
  /// lo que hace falta desde cualquier pantalla menos el propio mostrador.
  final VoidCallback? onNuevoCanje;

  /// Como se cierra sesion. Sin esto, lo de siempre: salir y volver a la
  /// entrada.
  final VoidCallback? onCerrarSesion;

  /// El menu, por bloques. El orden va de lo que se usa a diario en el
  /// mostrador a lo que se toca de vez en cuando.
  static final _bloques = [
    ('Mostrador', [
      ('inicio', Icons.home_outlined, 'Inicio', Routes.ADMIN),
      ('canjes', Icons.swap_horiz_rounded, 'Canjes',
          Routes.REDEMPTION_CODE_HISTORY),
      ('resenas', Icons.star_outline, 'Reseñas', Routes.REVIEWS),
    ]),
    ('Catálogo', [
      ('premios', Icons.card_giftcard_outlined, 'Premios', Routes.PREMIOS),
      ('material', Icons.grid_view_rounded, 'Material', Routes.INVENTARIO),
    ]),
    ('Negocio', [
      ('estadisticas', Icons.bar_chart_outlined, 'Estadísticas',
          Routes.ANALYTICS),
      ('cobros', Icons.account_balance_outlined, 'Cuenta de cobros',
          Routes.CUENTA_COBROS),
      ('pin', Icons.lock_outline, 'PIN de mostrador', Routes.ADMIN_SETTINGS),
      ('seguridad', Icons.shield_outlined, 'Seguridad', Routes.ADMIN_SETTINGS),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final c = Get.find<AdminController>();

    return ArmazonBarra(
      children: [
        MarcaBarra(
          icono: Icons.storefront_rounded,
          // `storeId` se lee dentro del Obx para que se repinte cuando la
          // tienda termine de cargar.
          titulo: Obx(() {
            c.storeId.value;
            return Text(
              c.currentStore.name.isEmpty ? 'Mi tienda' : c.currentStore.name,
              style: tema.textTheme.titleLarge?.copyWith(height: 1.1),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          }),
          subtitulo: Obx(() {
            c.storeId.value;
            final sub = c.currentStore.subtitle;
            return Text(
              sub.isNotEmpty ? sub : 'Gestión de tienda',
              style: tema.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          }),
        ),
        Divider(height: 1, color: tema.dividerColor),

        // La accion de cada dia, arriba y a la vista: validar un canje es a lo
        // que se abre este panel. Antes iba al final y en negro, un color que
        // no esta en la paleta.
        Padding(
          padding: EdgeInsets.fromLTRB(Hueco.xs, Hueco.sm, Hueco.xs, Hueco.xxs),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Curva.sm),
              boxShadow: Sombra.marca,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onNuevoCanje ??
                    () => Get.toNamed(Routes.CONFIRMAR_ENTREGA),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Validar canje'),
              ),
            ),
          ),
        ),

        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(vertical: Hueco.xs),
            children: [
              for (final (titulo, items) in _bloques) ...[
                RotuloBloque(titulo),
                for (final (clave, icono, etiqueta, ruta) in items)
                  ItemBarra(
                    icono: icono,
                    etiqueta: etiqueta,
                    activo: clave == actual,
                    onTap: () => Get.toNamed(ruta),
                  ),
                SizedBox(height: Hueco.sm),
              ],
            ],
          ),
        ),
        Divider(height: 1, color: tema.dividerColor),
        SalirBarra(
          onTap: onCerrarSesion ??
              () async {
                await AuthService.signOut();
                Get.offAllNamed(Routes.LOGIN);
              },
          etiqueta: 'Cerrar sesión',
        ),
      ],
    );
  }
}
