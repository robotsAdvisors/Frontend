import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/theme/app_tokens.dart';

/// Las piezas con las que se arma una barra lateral del panel.
///
/// Hay DOS barras y tienen que seguir siendo dos: el backoffice lleva
/// cumplimiento, pagos y todas las tiendas, y el panel del tendero lleva su
/// mostrador, sus canjes y sus premios. Son trabajos distintos y menus
/// distintos.
///
/// Lo que no tiene sentido es que se vean distintas. Estaban escritas dos
/// veces, asi que una agrupaba en bloques, marcaba el activo con una barrita y
/// reaccionaba al raton, y la otra no hacia nada de eso. Con las piezas aqui,
/// cada barra decide QUE lista y las dos se pintan igual.

/// El ancho de una barra lateral.
///
/// 236 dejaba cortado "Puntos de clientes", y un menu que corta el nombre de
/// la pantalla a la que lleva no sirve de menu.
const double anchoBarraLateral = 256;

// ── El bloque de marca ───────────────────────────────────────────────────────

/// El logotipo y el nombre, arriba del todo.
class MarcaBarra extends StatelessWidget {
  const MarcaBarra({
    super.key,
    required this.icono,
    required this.titulo,
    required this.subtitulo,
  });

  final IconData icono;
  final Widget titulo;
  final Widget subtitulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Hueco.md),
      child: Row(
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // El unico violeta lleno de la barra. Si el logotipo, el item
              // activo y los avisos fueran igual de fuertes, no destacaria
              // ninguno.
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Violeta.c500, Violeta.c700],
              ),
              borderRadius: BorderRadius.circular(Curva.xs),
            ),
            child: Icon(icono, size: 19.sp, color: Colors.white),
          ),
          SizedBox(width: Hueco.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [titulo, subtitulo],
            ),
          ),
        ],
      ),
    );
  }
}

// ── El rotulo de cada bloque ─────────────────────────────────────────────────

/// "GESTIÓN", "MOSTRADOR"... lo que separa un grupo de enlaces del siguiente.
///
/// Es el cambio que mas se nota y no cuesta ni un color: una lista de catorce
/// enlaces no se lee, se rastrea; en bloques de tres o cuatro se encuentra de
/// un vistazo.
class RotuloBloque extends StatelessWidget {
  const RotuloBloque(this.texto, {super.key});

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

// ── Un enlace ────────────────────────────────────────────────────────────────

/// Un apartado del menu, con reaccion al raton y barrita de activo.
///
/// La barrita hace mas de lo que parece: el fondo violeta suave por si solo se
/// pierde en una pantalla que ya tenga violeta, y una marca pegada al borde
/// esta siempre en el mismo sitio. Ocupa hueco tambien cuando no esta activa,
/// para que el texto no salte al cambiar de pantalla.
class ItemBarra extends StatefulWidget {
  const ItemBarra({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.activo,
    this.onTap,
  });

  final IconData icono;
  final String etiqueta;
  final bool activo;
  final VoidCallback? onTap;

  @override
  State<ItemBarra> createState() => _ItemBarraState();
}

class _ItemBarraState extends State<ItemBarra> {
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
        onTap: activo ? null : widget.onTap,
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
                widget.icono,
                size: 18.sp,
                color: activo ? acento : tema.iconTheme.color,
              ),
              SizedBox(width: Hueco.xs),
              Expanded(
                child: Text(
                  widget.etiqueta,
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

/// El "cerrar sesión" del final, que se pone rojo al pasar por encima.
class SalirBarra extends StatefulWidget {
  const SalirBarra({super.key, required this.onTap, this.etiqueta = 'Cerrar sesión'});

  final VoidCallback onTap;
  final String etiqueta;

  @override
  State<SalirBarra> createState() => _SalirBarraState();
}

class _SalirBarraState extends State<SalirBarra> {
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
        onTap: widget.onTap,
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
                widget.etiqueta,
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

// ── El armazon ───────────────────────────────────────────────────────────────

/// El contenedor de una barra lateral: ancho, fondo y borde.
class ArmazonBarra extends StatelessWidget {
  const ArmazonBarra({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Container(
      width: anchoBarraLateral,
      decoration: BoxDecoration(
        color: tema.cardColor,
        border: Border(right: BorderSide(color: tema.dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
