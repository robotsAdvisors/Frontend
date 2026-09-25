import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../components/barra_lateral.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_pages.dart';
import '../controllers/general_admin_controller.dart';

/// La barra lateral del backoffice del superadmin.
/// Uso: `const BackofficeSidebar(current: 'tiendas')`.
///
/// Es lo unico que se ve en TODAS las pantallas, asi que es donde mas se nota
/// lo que este mal. Lo que tenia:
///
/// - Catorce enlaces seguidos, sin agrupar. Un muro de catorce cosas no se lee,
///   se rastrea; en cuatro bloques de tres o cuatro se encuentra de un vistazo.
///   Es el cambio que mas se nota aqui y no ha costado ni un color.
/// - Sus propios colores a mano (`_purple`, `_ink`, `_border`), asi que en modo
///   oscuro quedaba una columna blanca pegada a un panel oscuro.
/// - Ninguna reaccion al pasar el raton, en un panel que se usa con raton.
/// - "Logout" en ingles con todo lo demas en castellano.
class BackofficeSidebar extends StatelessWidget {
  const BackofficeSidebar({super.key, required this.current});

  /// Clave del item activo: dashboard | tiendas | usuarios | campanias |
  /// moderacion | publicaciones | kybc | legal | gdpr | politicas | pagos |
  /// tickets | clientes | configuracion_puntos.
  final String current;


  /// El menu, por bloques.
  ///
  /// El orden no es alfabetico ni el de antes: va de lo que se mira a diario a
  /// lo que se mira de vez en cuando.
  static const List<_Bloque> _bloques = [
    _Bloque('Gestión', [
      _Nav('dashboard', Icons.dashboard_outlined, 'Panel',
          Routes.GENERAL_ADMIN),
      _Nav('tiendas', Icons.store_outlined, 'Tiendas', Routes.COMERCIOS),
      _Nav('usuarios', Icons.people_outline, 'Usuarios',
          Routes.ADMIN_USER_DETAIL),
      _Nav('publicaciones', Icons.local_parking_outlined, 'Publicaciones',
          Routes.PUBLICACIONES),
      _Nav('campanias', Icons.campaign_outlined, 'Campañas', Routes.CAMPAIGNS),
    ]),
    _Bloque('Cumplimiento', [
      _Nav('moderacion', Icons.flag_outlined, 'Moderación', Routes.ANTIFRAUDE),
      _Nav('kybc', Icons.verified_user_outlined, 'KYBC', Routes.KYBC),
      _Nav('legal', Icons.gavel_outlined, 'Legal', Routes.LEGAL_CONSENTS),
      _Nav('gdpr', Icons.privacy_tip_outlined, 'GDPR', Routes.GDPR_REQUESTS),
      _Nav('politicas', Icons.policy_outlined, 'Políticas',
          Routes.SENSITIVE_POLICIES),
    ]),
    _Bloque('Dinero', [
      _Nav('pagos', Icons.payments_outlined, 'Pagos y disputas',
          Routes.STRIPE_DISPUTES),
      _Nav('clientes', Icons.account_balance_wallet_outlined,
          'Puntos de clientes', Routes.CUSTOMERS_POINTS),
      _Nav('configuracion_puntos', Icons.tune_outlined, 'Reglas de puntos',
          Routes.CONFIGURACION_PUNTOS),
    ]),
    _Bloque('Soporte', [
      _Nav('tickets', Icons.support_agent_outlined, 'Tickets',
          Routes.SUPPORT_TICKETS),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return ArmazonBarra(
      children: [
        MarcaBarra(
          icono: Icons.local_parking_rounded,
          titulo: Text('LetDem',
              style: tema.textTheme.titleLarge?.copyWith(height: 1.1)),
          subtitulo: Text('Backoffice', style: tema.textTheme.bodySmall),
        ),
        Divider(height: 1, color: tema.dividerColor),
        const _FichaUsuario(),
        Divider(height: 1, color: tema.dividerColor),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(vertical: Hueco.sm),
            children: [
              for (final bloque in _bloques) ...[
                RotuloBloque(bloque.titulo),
                for (final item in bloque.items)
                  ItemBarra(
                    icono: item.icon,
                    etiqueta: item.label,
                    activo: item.key == current,
                    onTap: () => Get.toNamed(item.route),
                  ),
                SizedBox(height: Hueco.sm),
              ],
            ],
          ),
        ),
        Divider(height: 1, color: tema.dividerColor),
        SalirBarra(onTap: () async {
          await AuthService.signOut();
          Get.offAllNamed(Routes.LOGIN);
        }),
      ],
    );
  }
}

// ── Quien ha entrado ─────────────────────────────────────────────────────────

class _FichaUsuario extends StatelessWidget {
  const _FichaUsuario();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    Widget fila(String nombre, String iniciales) => Padding(
          padding: EdgeInsets.all(Hueco.sm),
          child: Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tema.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  iniciales,
                  style: tema.textTheme.labelMedium?.copyWith(
                    color: tema.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: Hueco.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(nombre,
                        style: tema.textTheme.labelLarge
                            ?.copyWith(fontSize: 13.sp, height: 1.2),
                        overflow: TextOverflow.ellipsis),
                    Text('Superadministrador',
                        style:
                            tema.textTheme.bodySmall?.copyWith(fontSize: 11.sp),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        );

    if (!Get.isRegistered<GeneralAdminController>()) {
      return fila('Super Admin', 'SA');
    }
    final c = Get.find<GeneralAdminController>();
    return Obx(() => fila(
          c.currentUserName.value.isEmpty
              ? 'Super Admin'
              : c.currentUserName.value,
          c.currentUserInitials.value.isEmpty
              ? 'SA'
              : c.currentUserInitials.value,
        ));
  }
}

class _Bloque {
  final String titulo;
  final List<_Nav> items;
  const _Bloque(this.titulo, this.items);
}

class _Nav {
  final String key;
  final IconData icon;
  final String label;
  final String route;
  const _Nav(this.key, this.icon, this.label, this.route);
}
