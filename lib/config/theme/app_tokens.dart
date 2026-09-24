import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Los ladrillos del diseno del panel: color, forma, sombra, espacio y letra.
///
/// Existe porque el problema del backoffice no era que faltara estilo, sino que
/// habia demasiado y ninguno era el mismo: 1.068 tamanos de letra, 1.142
/// colores y 650 radios escritos a mano por las pantallas, cada una a su aire.
/// Con el mismo puñado de valores en un sitio, todas se parecen sin que haya
/// que ponerse de acuerdo pantalla por pantalla.
///
/// Nada de aqui inventa la marca: el violeta es el que ya tenia la casa.

// ── Color ────────────────────────────────────────────────────────────────────

/// El violeta de LetDem, con su escala completa.
///
/// El color de marca (#7C3AED) se queda donde estaba; lo que se anade son los
/// tonos de alrededor. Sin ellos, una pantalla que necesitaba "un violeta mas
/// claro para el fondo" se lo inventaba, y salian ocho violetas distintos.
abstract final class Violeta {
  static const Color c50 = Color(0xFFF5F3FF);
  static const Color c100 = Color(0xFFEDE9FE);
  static const Color c200 = Color(0xFFDDD6FE);
  static const Color c300 = Color(0xFFC4B5FD);
  static const Color c400 = Color(0xFFA78BFA);
  static const Color c500 = Color(0xFF8B5CF6);

  /// El color de marca.
  static const Color c600 = Color(0xFF7C3AED);
  static const Color c700 = Color(0xFF6D28D9);
  static const Color c800 = Color(0xFF5B21B6);
  static const Color c900 = Color(0xFF4C1D95);
  static const Color c950 = Color(0xFF2E1065);
}

/// Los grises, en frio para que convivan con el violeta.
///
/// Un gris neutro puro al lado de un violeta saturado se ve sucio, amarillento.
/// Estos llevan algo de azul y por eso el conjunto se lee limpio.
abstract final class Gris {
  static const Color c50 = Color(0xFFF8FAFC);
  static const Color c100 = Color(0xFFF1F5F9);
  static const Color c200 = Color(0xFFE2E8F0);
  static const Color c300 = Color(0xFFCBD5E1);
  static const Color c400 = Color(0xFF94A3B8);
  static const Color c500 = Color(0xFF64748B);
  static const Color c600 = Color(0xFF475569);
  static const Color c700 = Color(0xFF334155);
  static const Color c800 = Color(0xFF1E293B);
  static const Color c900 = Color(0xFF0F172A);
  static const Color c950 = Color(0xFF020617);
}

/// Los colores que dicen COMO esta algo, no de que marca es.
///
/// Un panel se pasa el dia diciendo "aprobado", "pendiente", "rechazado",
/// "caducado". Sin un sitio donde vivan, cada pantalla tiraba de `Colors.green`
/// o `Colors.red`, que son los verdes y rojos de Material —chillones y sin
/// pareja clara para el fondo— y el mismo estado salia de un color distinto en
/// cada tabla.
///
/// Cada uno viene en tres: el fuerte para texto e iconos, el suave para fondos
/// de etiqueta, y el del borde.
abstract final class Estado {
  // Bien: aprobado, activo, pagado, entregado.
  static const Color exito = Color(0xFF047857);
  static const Color exitoSuave = Color(0xFFECFDF5);
  static const Color exitoBorde = Color(0xFFA7F3D0);

  // Ojo: pendiente, en revision, caduca pronto.
  static const Color aviso = Color(0xFFB45309);
  static const Color avisoSuave = Color(0xFFFFFBEB);
  static const Color avisoBorde = Color(0xFFFDE68A);

  // Mal: rechazado, fallido, bloqueado, caducado.
  static const Color error = Color(0xFFB91C1C);
  static const Color errorSuave = Color(0xFFFEF2F2);
  static const Color errorBorde = Color(0xFFFECACA);

  // Neutro informativo: borrador, sin empezar, solo lectura.
  static const Color info = Color(0xFF0369A1);
  static const Color infoSuave = Color(0xFFF0F9FF);
  static const Color infoBorde = Color(0xFFBAE6FD);

  /// Las mismas cuatro familias en version oscura.
  ///
  /// No valen las de arriba: un verde oscuro sobre fondo casi negro no se lee,
  /// y el fondo suave tiene que ser oscuro o tapa la pantalla con un parche
  /// blanco.
  static const Color exitoOscuro = Color(0xFF34D399);
  static const Color exitoSuaveOscuro = Color(0xFF052E23);
  static const Color avisoOscuro = Color(0xFFFBBF24);
  static const Color avisoSuaveOscuro = Color(0xFF2E1F02);
  static const Color errorOscuro = Color(0xFFF87171);
  static const Color errorSuaveOscuro = Color(0xFF330E0E);
  static const Color infoOscuro = Color(0xFF38BDF8);
  static const Color infoSuaveOscuro = Color(0xFF04243A);
}

// ── Forma ────────────────────────────────────────────────────────────────────

/// Las esquinas, en cuatro pasos y no en quince.
///
/// Antes convivian radios de 4, 6, 8, 10, 12, 16, 20, 24 y 30 en la misma
/// pantalla. La escala va de menor a mayor segun el tamano del elemento: lo
/// pequeno lleva poca curva o se deforma, lo grande lleva mas o parece una caja.
abstract final class Curva {
  /// Etiquetas, casillas, cosas diminutas.
  static double get xs => 8.r;

  /// Botones, campos de formulario, celdas.
  static double get sm => 12.r;

  /// Tarjetas, paneles.
  static double get md => 16.r;

  /// Dialogos, hojas, contenedores grandes.
  static double get lg => 20.r;

  /// Pildoras y avatares.
  static const double pildora = 999;
}

// ── Sombra ───────────────────────────────────────────────────────────────────

/// El relieve, que antes no existia.
///
/// El panel tenia `elevation: 0` en todo y se apoyaba solo en bordes de un
/// pixel: plano, sin jerarquia, y con pinta de plantilla sin terminar. Cada
/// nivel son dos sombras superpuestas —una corta y densa que asienta la pieza,
/// otra larga y difusa que la separa del fondo—, que es como cae la luz de
/// verdad y lo que distingue una sombra cuidada de una mancha gris.
abstract final class Sombra {
  /// Apenas un apoyo: filas, celdas, campos.
  static List<BoxShadow> get xs => const [
        BoxShadow(
          color: Color(0x0D101828),
          blurRadius: 2,
          offset: Offset(0, 1),
        ),
      ];

  /// Lo normal de una tarjeta en reposo.
  static List<BoxShadow> get sm => const [
        BoxShadow(
          color: Color(0x0F101828),
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
        BoxShadow(
          color: Color(0x0A101828),
          blurRadius: 2,
          offset: Offset(0, 1),
        ),
      ];

  /// Una tarjeta levantada: al pasar por encima, un menu, un desplegable.
  static List<BoxShadow> get md => const [
        BoxShadow(
          color: Color(0x14101828),
          blurRadius: 8,
          spreadRadius: -2,
          offset: Offset(0, 4),
        ),
        BoxShadow(
          color: Color(0x0F101828),
          blurRadius: 4,
          spreadRadius: -2,
          offset: Offset(0, 2),
        ),
      ];

  /// Lo que flota sobre todo lo demas: dialogos, paneles laterales.
  static List<BoxShadow> get lg => const [
        BoxShadow(
          color: Color(0x1A101828),
          blurRadius: 16,
          spreadRadius: -4,
          offset: Offset(0, 12),
        ),
        BoxShadow(
          color: Color(0x0F101828),
          blurRadius: 6,
          spreadRadius: -2,
          offset: Offset(0, 4),
        ),
      ];

  /// El halo del boton principal: la sombra tenida de violeta.
  ///
  /// Es el detalle que hace que el boton de accion parezca encendido en vez de
  /// pegado. Solo lo lleva el principal; si lo llevaran todos, no destacaria
  /// ninguno.
  static List<BoxShadow> get marca => [
        BoxShadow(
          color: Violeta.c600.withValues(alpha: 0.28),
          blurRadius: 12,
          spreadRadius: -2,
          offset: const Offset(0, 4),
        ),
      ];

  /// En oscuro las sombras negras no se ven: el relieve lo da un halo.
  static List<BoxShadow> get oscura => const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 12,
          spreadRadius: -4,
          offset: Offset(0, 6),
        ),
      ];
}

// ── Espacio ──────────────────────────────────────────────────────────────────

/// La rejilla de 4, que es lo que hace que las cosas parezcan alineadas.
///
/// Los margenes iban a ojo —13, 18, 22, 27— y por eso nada casaba con nada
/// aunque cada pantalla por separado pareciera correcta.
abstract final class Hueco {
  static double get xxs => 4.w;
  static double get xs => 8.w;
  static double get sm => 12.w;
  static double get md => 16.w;
  static double get lg => 24.w;
  static double get xl => 32.w;
  static double get xxl => 48.w;
}

// ── Letra ────────────────────────────────────────────────────────────────────

/// La tipografia del panel.
///
/// Poppins es una geometrica de titular: redonda, ancha y con los numeros muy
/// parecidos entre si. En una pantalla de titulares luce; en un panel que es
/// casi todo tablas, cifras y texto de 13 px, cansa y se lee peor.
///
/// Plus Jakarta Sans (OFL) aguanta mejor el tamano pequeno, ocupa menos a lo
/// ancho —que en una tabla son columnas de mas— y distingue el 1 del 7 y el 0
/// de la O, que en un panel donde se leen importes y matriculas no es un
/// capricho.
abstract final class Letra {
  static const String familia = 'PlusJakartaSans';

  /// La arabe se queda en Cairo: Jakarta no tiene alfabeto arabe, y forzarla
  /// dejaria la interfaz en cuadraditos.
  static const String familiaArabe = 'Cairo';

  /// Numeros de ancho fijo.
  ///
  /// Sin esto, en una columna de importes cada cifra ocupa lo suyo y los
  /// decimales salen en zigzag. Con esto, las unidades caen unas sobre otras y
  /// la columna se puede leer de arriba abajo.
  static const List<FontFeature> numerosDeTabla = [
    FontFeature.tabularFigures(),
  ];
}

/// Cuanto dura cada movimiento.
///
/// Rapido para lo que responde a un dedo, algo mas para lo que aparece y se va.
abstract final class Duracion {
  static const Duration rapida = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration lenta = Duration(milliseconds: 320);
}
