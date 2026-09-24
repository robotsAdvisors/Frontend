import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Los colores del panel en claro, sacados de la escala de `app_tokens`.
///
/// Se mantienen los mismos nombres de siempre para que las pantallas que ya los
/// usan sigan funcionando; lo que cambia es de donde sale cada valor.
///
/// El arreglo de fondo esta en dos lineas: el lienzo era BLANCO y las tarjetas
/// LAVANDA, o sea justo del reves. Por eso el panel se veia deslavado y las
/// tarjetas no parecian tarjetas, sino manchas. Ahora el lienzo es un gris muy
/// claro y la tarjeta es blanca, que es lo que hace que una tarjeta se lea como
/// una pieza apoyada encima y no como un recorte del fondo.
class LightThemeColors {
  static const Color primaryColor = Violeta.c600;
  static const Color primaryColorLight = Violeta.c100;
  static const Color primaryColorDark = Violeta.c700;
  static const Color accentColor = Violeta.c500;
  static const Color canvasColor = Gris.c50;

  //APPBAR
  static const Color appBarColor = Colors.transparent;

  //SCAFFOLD
  /// El lienzo del panel: gris muy claro, no blanco.
  static const Color scaffoldBackgroundColor = Color(0xFFF6F7FB);
  static const Color backgroundColor = Gris.c100;
  static const Color dividerColor = Color(0xFFE8EAF0);

  /// La tarjeta: blanca, que es lo que se apoya sobre el lienzo.
  static const Color cardColor = Colors.white;

  /// Un gris aun mas suave, para cabeceras de tabla y filas alternas.
  static const Color surfaceMuted = Color(0xFFF9FAFC);

  //ICONS
  static const Color appBarIconsColor = Gris.c800;

  /// Los iconos eran violeta claro sobre blanco: casi invisibles. Un icono de
  /// interfaz es texto, y tiene que leerse como el texto.
  static const Color iconColor = Gris.c500;

  //BUTTON
  static const Color buttonColor = primaryColor;
  static const Color buttonTextColor = Colors.white;

  /// Un boton apagado en gris claro, no en `Colors.grey` sobre texto negro:
  /// aquello se leia mas que el boton activo.
  static const Color buttonDisabledColor = Gris.c200;
  static const Color buttonDisabledTextColor = Gris.c400;

  //TEXT
  static const Color bodyTextColor = Gris.c700;
  static const Color headlinesTextColor = Gris.c900;
  static const Color captionTextColor = Gris.c500;
  static const Color hintTextColor = Gris.c400;

  //chip
  /// Una etiqueta violeta a saco con texto blanco pesaba mas que el contenido
  /// al que acompana. En suave se lee igual y deja de gritar.
  static const Color chipBackground = Violeta.c100;
  static const Color chipTextColor = Violeta.c700;

  // progress bar indicator
  static const Color progressIndicatorColor = primaryColor;
}
