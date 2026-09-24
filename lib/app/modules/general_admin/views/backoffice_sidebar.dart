import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../config/theme/app_tokens.dart';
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

  /// 236 dejaba 'Puntos de clientes' cortado. Un menu que corta el nombre
  /// de la pantalla a la que lleva no sirve de menu.
  static const double ancho = 256;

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

    return Container(
      width: ancho,
      decoration: BoxDecoration(
        color: tema.cardColor,
        border: Border(right: BorderSide(color: tema.dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Marca(),
          Divider(height: 1, color: tema.dividerColor),
          const _FichaUsuario(),
          Divider(height: 1, color: tema.dividerColor),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: Hueco.sm),
              children: [
                for (final bloque in _bloques) ...[
                  _Rotulo(bloque.titulo),
                  for (final item in bloque.items)
                    _ItemMenu(item: item, activo: item.key == current),
                  SizedBox(height: Hueco.sm),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: tema.dividerColor),
          const _Salir(),
        ],
      ),
    );
  }
}

// ── La marca ─────────────────────────────────────────────────────────────────

class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(Hueco.md),
      child: Row(
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // El unico violeta lleno de toda la barra. Si el logotipo, el
              // item activo y los avisos fueran igual de violentos de color, no
              // destacaria ninguno.
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Violeta.c500, Violeta.c700],
              ),
              borderRadius: BorderRadius.circular(Curva.xs),
            ),
            child: Icon(Icons.local_parking_rounded,
                size: 19.sp, color: Colors.white),
          ),
          SizedBox(width: Hueco.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('LetDem',
                    style: tema.textTheme.titleLarge?.copyWith(height: 1.1)),
                Text('Backoffice', style: tema.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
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
                    Text(
                      nombre,
                      style: tema.textTheme.labelLarge
                          ?.copyWith(fontSize: 13.sp, height: 1.2),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Superadministrador',
                      style:
                          tema.textTheme.bodySmall?.copyWith(fontSize: 11.sp),
                      overflow: TextOverflow.ellipsis,
                    ),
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

// ── El rotulo de cada bloque ─────────────────────────────────────────────────

class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(Hueco.md, Hueco.xs, Hueco.md, Hueco.xxs),
      child: Text(
        texto.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

// ── Un enlace del menu ───────────────────────────────────────────────────────

/// Con estado al pasar el raton y una barrita a la izquierda cuando esta
/// activo.
///
/// La barrita hace mas de lo que parece: el fondo violeta suave por si solo se
/// pierde en una pantalla que ya tenga violeta, y una marca pegada al borde
/// esta siempre en el mismo sitio.
class _ItemMenu extends StatefulWidget {
  const _ItemMenu({required this.item, required this.activo});

  final _Nav item;
  final bool activo;

  @override
  State<_ItemMenu> createState() => _ItemMenuState();
}

class _ItemMenuState extends State<_ItemMenu> {
  bool _encima = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final activo = widget.activo;
    final acento = tema.colorScheme.primary;

    final colorTexto = activo
        ? acento
        : (_encima
            ? tema.textTheme.titleLarge?.color
            : tema.textTheme.bodyMedium?.color);

    return MouseRegion(
      cursor: activo ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _encima = true),
      onExit: (_) => setState(() => _encima = false),
      child: GestureDetector(
        onTap: activo ? null : () => Get.toNamed(widget.item.route),
        child: AnimatedContainer(
          duration: Duracion.rapida,
          margin: EdgeInsets.symmetric(horizontal: Hueco.xs, vertical: 1.h),
          padding: EdgeInsets.symmetric(horizontal: Hueco.xs, vertical: 9.h),
          decoration: BoxDecoration(
            color: activo
                ? tema.colorScheme.primaryContainer
                : (_encima
                    ? tema.colorScheme.surfaceContainerLow
                    : Colors.transparent),
            borderRadius: BorderRadius.circular(Curva.xs),
          ),
          child: Row(
            children: [
              // La barrita del activo. Ocupa sitio siempre, activo o no, para
              // que el texto no salte al cambiar de pantalla.
              AnimatedContainer(
                duration: Duracion.rapida,
                width: 3.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: activo ? acento : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(width: Hueco.xs),
              Icon(
                widget.item.icon,
                size: 18.sp,
                color: activo ? acento : tema.iconTheme.color,
              ),
              SizedBox(width: Hueco.xs),
              Expanded(
                child: Text(
                  widget.item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    fontSize: 13.sp,
                    fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
                    color: colorTexto,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Salir ────────────────────────────────────────────────────────────────────

class _Salir extends StatefulWidget {
  const _Salir();

  @override
  State<_Salir> createState() => _SalirState();
}

class _SalirState extends State<_Salir> {
  bool _encima = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;
    final rojo = claro ? Estado.error : Estado.errorOscuro;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _encima = true),
      onExit: (_) => setState(() => _encima = false),
      child: GestureDetector(
        onTap: () async {
          await AuthService.signOut();
          Get.offAllNamed(Routes.LOGIN);
        },
        child: AnimatedContainer(
          duration: Duracion.rapida,
          margin: EdgeInsets.all(Hueco.xs),
          padding: EdgeInsets.symmetric(horizontal: Hueco.sm, vertical: 10.h),
          decoration: BoxDecoration(
            color: _encima
                ? (claro ? Estado.errorSuave : Estado.errorSuaveOscuro)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(Curva.xs),
          ),
          child: Row(
            children: [
              Icon(Icons.logout_rounded,
                  size: 17.sp, color: _encima ? rojo : tema.iconTheme.color),
              SizedBox(width: Hueco.xs),
              Text(
                'Cerrar sesión',
                style: tema.textTheme.bodyMedium?.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: _encima ? rojo : tema.textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
