import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Los colores del panel en oscuro.
///
/// El oscuro de antes estaba tenido de violeta hasta el fondo (#130D2E), y un
/// panel de trabajo en morado durante ocho horas cansa la vista y hace que
/// cualquier estado de color —un rojo de error, un verde de aprobado— pelee
/// con el fondo en vez de destacar sobre el.
///
/// Este va sobre gris azulado muy oscuro y deja el violeta para lo que es de
/// marca: la accion principal y lo seleccionado. Es lo mismo que en claro, pero
/// al reves, y por eso las dos versiones se parecen entre si.
class DarkThemeColors {
  /// En oscuro el violeta de marca no llega a contrastar sobre el fondo, asi
  /// que se sube un par de escalones. Es el mismo color, mas claro.
  static const Color primaryColor = Violeta.c400;
  static const Color primaryColorLight = Violeta.c300;
  static const Color primaryColorDark = Violeta.c500;
  static const Color accentColor = Violeta.c300;
  static const Color canvasColor = Gris.c900;

  //Appbar
  static const Color appbarColor = Colors.transparent;

  //SCAFFOLD
  static const Color scaffoldBackgroundColor = Color(0xFF0B1220);
  static const Color backgroundColor = Gris.c900;
  static const Color dividerColor = Color(0xFF223046);

  /// La tarjeta es mas CLARA que el lienzo, no mas oscura: en oscuro lo que se
  /// levanta recibe mas luz, al reves que en claro.
  static const Color cardColor = Color(0xFF141D2E);

  /// Cabeceras de tabla y filas alternas.
  static const Color surfaceMuted = Color(0xFF101827);

  //ICONS
  static const Color appBarIconsColor = Gris.c100;
  static const Color iconColor = Gris.c400;

  //BUTTON
  static const Color buttonColor = primaryColor;

  /// Texto oscuro sobre el violeta claro: al reves que en claro, y es lo que
  /// hace que se lea.
  static const Color buttonTextColor = Violeta.c950;
  static const Color buttonDisabledColor = Color(0xFF1E293B);
  static const Color buttonDisabledTextColor = Gris.c600;

  //TEXT
  static const Color bodyTextColor = Gris.c300;
  static const Color headlinesTextColor = Gris.c50;
  static const Color captionTextColor = Gris.c400;
  static const Color hintTextColor = Gris.c500;

  //chip
  static const Color chipBackground = Color(0xFF2A2150);
  static const Color chipTextColor = Violeta.c200;

  // progress bar indicator
  static const Color progressIndicatorColor = primaryColor;
}
