import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/theme/app_tokens.dart';

/// Las piezas con las que se arma una pantalla del panel.
///
/// El problema del backoffice no era que las pantallas estuvieran mal hechas
/// por dentro, sino que cada una se inventaba su fuera: una ponia el titulo a
/// 22 y otra a 18, una metia la tabla en una tarjeta y otra a pelo, y el mismo
/// estado salia verde en una pantalla y azul en la de al lado. Con estas piezas
/// una pantalla nueva sale igual que las demas sin tener que mirar como lo hizo
/// la anterior.
///
/// Son deliberadamente pocas y tontas. Un kit con treinta widgets acaba igual
/// que no tener ninguno, porque nadie se los aprende.

// ── Cabecera de pantalla ─────────────────────────────────────────────────────

/// El titulo de la pantalla con su explicacion y sus acciones.
///
/// Va arriba del todo y siempre igual, que es lo que hace que al cambiar de
/// pantalla no parezca que has cambiado de aplicacion.
class CabeceraPanel extends StatelessWidget {
  const CabeceraPanel({
    super.key,
    required this.titulo,
    this.descripcion,
    this.acciones = const [],
    this.icono,
  });

  final String titulo;

  /// Una linea diciendo que se hace aqui. Corta.
  final String? descripcion;

  /// Los botones de la esquina derecha. El principal, el ultimo.
  final List<Widget> acciones;

  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: Hueco.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icono != null) ...[
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: tema.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(Curva.sm),
              ),
              child: Icon(icono, size: 20.sp, color: tema.colorScheme.primary),
            ),
            SizedBox(width: Hueco.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: tema.textTheme.displaySmall),
                if (descripcion != null) ...[
                  SizedBox(height: 2.h),
                  Text(descripcion!, style: tema.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          if (acciones.isNotEmpty) ...[
            SizedBox(width: Hueco.md),
            // `Wrap` y no `Row`: en una ventana estrecha los botones bajan en
            // vez de desbordar la pantalla.
            Wrap(
              spacing: Hueco.xs,
              runSpacing: Hueco.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: acciones,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Tarjeta ──────────────────────────────────────────────────────────────────

/// La superficie sobre la que va todo: la pieza blanca apoyada en el lienzo.
///
/// Lleva su borde y su sombra corta. No es lo mismo que una `Card` a secas: la
/// de Material no trae relleno, y sin relleno el contenido queda pegado al
/// borde, que es la mitad de la sensacion de "esto esta sin terminar".
class TarjetaPanel extends StatelessWidget {
  const TarjetaPanel({
    super.key,
    required this.child,
    this.padding,
    this.titulo,
    this.accion,
    this.relieve = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  /// El titulo de la seccion, con su separador debajo.
  final String? titulo;

  /// Un boton o enlace a la derecha del titulo.
  final Widget? accion;

  /// Levantarla mas de lo normal, para lo que de verdad es principal.
  final bool relieve;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;

    return Container(
      decoration: BoxDecoration(
        color: tema.cardColor,
        borderRadius: BorderRadius.circular(Curva.md),
        border: Border.all(color: tema.dividerColor),
        boxShadow: claro
            ? (relieve ? Sombra.md : Sombra.sm)
            : (relieve ? Sombra.oscura : null),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titulo != null) ...[
            Padding(
              padding:
                  EdgeInsets.fromLTRB(Hueco.md, Hueco.md, Hueco.md, Hueco.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(titulo!, style: tema.textTheme.titleLarge),
                  ),
                  if (accion != null) accion!,
                ],
              ),
            ),
            Divider(height: 1, color: tema.dividerColor),
          ],
          Padding(
            padding: padding ?? EdgeInsets.all(Hueco.md),
            child: child,
          ),
        ],
      ),
    );
  }
}

// ── Estados ──────────────────────────────────────────────────────────────────

/// Que familia de estado es algo, para pintarlo siempre igual.
enum TonoEstado { exito, aviso, error, info, neutro }

/// La etiqueta de estado: "Aprobado", "Pendiente", "Rechazado".
///
/// Es de lo que mas hay en un panel y de lo que peor estaba: el mismo estado
/// salia de un color en cada tabla porque cada pantalla elegia su `Colors.green`
/// a ojo. Aqui el color lo decide el TONO, no quien lo escribe.
class EtiquetaEstado extends StatelessWidget {
  const EtiquetaEstado({
    super.key,
    required this.texto,
    this.tono = TonoEstado.neutro,
    this.icono,
  });

  final String texto;
  final TonoEstado tono;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;
    final (frente, fondo, borde) = _colores(claro, tema);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(Curva.xs),
        border: Border.all(color: borde),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 13.sp, color: frente),
            SizedBox(width: 5.w),
          ],
          Text(
            texto,
            style: tema.textTheme.labelMedium?.copyWith(
              color: frente,
              fontWeight: FontWeight.w700,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, Color) _colores(bool claro, ThemeData tema) {
    switch (tono) {
      case TonoEstado.exito:
        return claro
            ? (Estado.exito, Estado.exitoSuave, Estado.exitoBorde)
            : (
                Estado.exitoOscuro,
                Estado.exitoSuaveOscuro,
                Estado.exitoOscuro.withValues(alpha: 0.3)
              );
      case TonoEstado.aviso:
        return claro
            ? (Estado.aviso, Estado.avisoSuave, Estado.avisoBorde)
            : (
                Estado.avisoOscuro,
                Estado.avisoSuaveOscuro,
                Estado.avisoOscuro.withValues(alpha: 0.3)
              );
      case TonoEstado.error:
        return claro
            ? (Estado.error, Estado.errorSuave, Estado.errorBorde)
            : (
                Estado.errorOscuro,
                Estado.errorSuaveOscuro,
                Estado.errorOscuro.withValues(alpha: 0.3)
              );
      case TonoEstado.info:
        return claro
            ? (Estado.info, Estado.infoSuave, Estado.infoBorde)
            : (
                Estado.infoOscuro,
                Estado.infoSuaveOscuro,
                Estado.infoOscuro.withValues(alpha: 0.3)
              );
      case TonoEstado.neutro:
        return claro
            ? (Gris.c600, Gris.c100, Gris.c200)
            : (Gris.c300, Gris.c800, Gris.c700);
    }
  }
}

// ── Cifras ───────────────────────────────────────────────────────────────────

/// El recuadro de un numero grande: ingresos del mes, plazas activas, etc.
///
/// El numero va con cifras de ancho fijo, que es lo que hace que una fila de
/// cuatro recuadros quede alineada en vez de bailar.
class CifraPanel extends StatelessWidget {
  const CifraPanel({
    super.key,
    required this.rotulo,
    required this.valor,
    this.icono,
    this.pie,
    this.tono = TonoEstado.neutro,
  });

  final String rotulo;
  final String valor;
  final IconData? icono;

  /// La letra pequena de debajo: "+12% frente al mes pasado".
  final String? pie;

  final TonoEstado tono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;
    final acento = switch (tono) {
      TonoEstado.exito => claro ? Estado.exito : Estado.exitoOscuro,
      TonoEstado.aviso => claro ? Estado.aviso : Estado.avisoOscuro,
      TonoEstado.error => claro ? Estado.error : Estado.errorOscuro,
      TonoEstado.info => claro ? Estado.info : Estado.infoOscuro,
      TonoEstado.neutro => tema.colorScheme.primary,
    };

    return TarjetaPanel(
      padding: EdgeInsets.all(Hueco.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rotulo.toUpperCase(),
                  style: tema.textTheme.labelSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (icono != null)
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: acento.withValues(alpha: claro ? 0.1 : 0.18),
                    borderRadius: BorderRadius.circular(Curva.xs),
                  ),
                  child: Icon(icono, size: 15.sp, color: acento),
                ),
            ],
          ),
          SizedBox(height: Hueco.xs),
          Text(
            valor,
            style: tema.textTheme.displayMedium?.copyWith(
              fontFeatures: Letra.numerosDeTabla,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (pie != null) ...[
            SizedBox(height: 2.h),
            Text(pie!, style: tema.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

// ── Vacio ────────────────────────────────────────────────────────────────────

/// Lo que se ve cuando no hay nada que ver.
///
/// Una tabla vacia sin mas es indistinguible de una tabla rota: quien la mira
/// no sabe si no hay datos o si ha fallado algo. Esto lo dice.
class VacioPanel extends StatelessWidget {
  const VacioPanel({
    super.key,
    required this.mensaje,
    this.detalle,
    this.icono = Icons.inbox_outlined,
    this.accion,
  });

  final String mensaje;
  final String? detalle;
  final IconData icono;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    // Se centra el solo. Antes dependia de como lo colocara el padre, y en una
    // tarjeta cuyo `Column` alinea a la izquierda salia pegado al borde, con
    // el resto de la tarjeta vacio al lado.
    return Center(
      child: Padding(
        padding:
            EdgeInsets.symmetric(vertical: Hueco.xxl, horizontal: Hueco.lg),
        // Con un ancho maximo. El mensaje de un fallo puede ser largo, y sin
        // techo se estira de lado a lado hasta meterse por debajo de la barra
        // lateral: una linea de 1.300 px no se lee.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(Hueco.md),
              decoration: BoxDecoration(
                color: tema.colorScheme.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icono,
                size: 28.sp,
                color: tema.textTheme.bodySmall?.color,
              ),
            ),
            SizedBox(height: Hueco.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Text(
                mensaje,
                style: tema.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            if (detalle != null) ...[
              SizedBox(height: Hueco.xxs),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(
                  detalle!,
                  style: tema.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            if (accion != null) ...[
              SizedBox(height: Hueco.md),
              accion!,
            ],
          ],
        ),
      ),
    );
  }
}

// ── Barra de filtros ─────────────────────────────────────────────────────────

/// La fila de buscador y filtros que va encima de una tabla.
///
/// Va sobre fondo apagado y pegada a la tabla, no flotando aparte: asi se lee
/// que los filtros son DE esa tabla y no de la pantalla entera.
class BarraFiltros extends StatelessWidget {
  const BarraFiltros({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Hueco.sm),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(top: Radius.circular(Curva.md)),
        border: Border(bottom: BorderSide(color: tema.dividerColor)),
      ),
      child: Wrap(
        spacing: Hueco.xs,
        runSpacing: Hueco.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }
}

// ── El lienzo ────────────────────────────────────────────────────────────────

/// El cuerpo de una pantalla del panel: ancho maximo, margen y desplazamiento.
///
/// El ancho maximo es lo que evita que en un monitor de 27 pulgadas una tabla
/// se estire hasta dejar los ojos yendo de una punta a otra de la pantalla.
class LienzoPanel extends StatelessWidget {
  const LienzoPanel({
    super.key,
    required this.child,
    this.anchoMaximo = 1360,
    this.desplazable = true,
  });

  final Widget child;
  final double anchoMaximo;
  final bool desplazable;

  @override
  Widget build(BuildContext context) {
    final contenido = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoMaximo),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Hueco.lg,
            vertical: Hueco.lg,
          ),
          child: child,
        ),
      ),
    );

    if (!desplazable) return contenido;
    return SingleChildScrollView(child: contenido);
  }
}
