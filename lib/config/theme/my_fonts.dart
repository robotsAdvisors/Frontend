import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/data/local/my_shared_pref.dart';
import '../translations/localization_service.dart';
import 'app_tokens.dart';

/// La escala tipografica del panel.
///
/// Antes solo habia tamanos, y sueltos: ocho medidas sin alto de linea ni peso
/// propio. Un tamano por si solo no es un estilo; lo que hace que un texto se
/// lea es la terna tamano + peso + alto de linea, y aqui van las tres juntas.
///
/// Las medidas se quedan casi donde estaban a proposito. Reescalar la letra de
/// 48 pantallas de golpe revienta anchos de columna y celdas por todas partes;
/// lo que estaba mal no era el tamano, era el peso —el cuerpo del panel venia
/// en NEGRITA, que es por lo que todo se veia pesado— y la falta de aire entre
/// lineas.
class MyFonts {
  /// La familia segun el idioma: Jakarta en latino, Cairo en arabe.
  static TextStyle get getAppFontType =>
      LocalizationService.supportedLanguagesFontsFamilies[
          MySharedPref.getCurrentLocal().languageCode]!;

  // headlines text font
  static TextStyle get headlineTextStyle => getAppFontType;

  // body text font
  static TextStyle get bodyTextStyle => getAppFontType;

  // button text font
  static TextStyle get buttonTextStyle => getAppFontType;

  // app bar text font
  static TextStyle get appBarTextStyle => getAppFontType;

  // chips text font
  static TextStyle get chipTextStyle => getAppFontType;

  /// Los numeros de una tabla, en ancho fijo.
  ///
  /// Sin esto, en una columna de importes cada cifra ocupa lo suyo y los
  /// decimales salen en zigzag. Con esto, las unidades caen unas sobre otras y
  /// la columna se lee de arriba abajo de un vistazo.
  static TextStyle get cifras =>
      getAppFontType.copyWith(fontFeatures: Letra.numerosDeTabla);

  // appbar font size
  static double get appBarTittleSize => 18.sp;

  // body font size
  static double get body1TextSize => 15.sp;
  static double get body2TextSize => 14.sp;

  // headlines font size
  static double get headline1TextSize => 28.sp;
  static double get headline2TextSize => 24.sp;
  static double get headline3TextSize => 20.sp;
  static double get headline4TextSize => 18.sp;
  static double get headline5TextSize => 16.sp;
  static double get headline6TextSize => 14.sp;

  /// El texto de un boton no es un titular: a 16 competia con los encabezados.
  static double get buttonTextSize => 14.sp;

  //caption font size
  static double get captionTextSize => 12.sp;

  //chip font size
  static double get chipTextSize => 11.sp;

  // ── Alto de linea ──────────────────────────────────────────────────────────
  //
  // Lo que faltaba. Sin alto de linea Flutter aprieta los renglones contra la
  // caja de la fuente y un parrafo de dos lineas sale pegado. Cuanto mas grande
  // es el texto, menos aire relativo necesita: un titular con el aire de un
  // parrafo parece desarmado.

  /// Titulares.
  static const double alturaTitular = 1.25;

  /// Texto corrido: el aire que hace que un parrafo se lea sin esfuerzo.
  static const double alturaCuerpo = 1.5;

  /// Etiquetas y botones, que casi siempre son de una linea.
  static const double alturaCorta = 1.2;

  // ── Espaciado entre letras ─────────────────────────────────────────────────
  //
  // Un titular grande con el espaciado del cuerpo se ve suelto; cerrarlo un
  // pelo le da aspecto de titular compuesto y no de texto agrandado.

  static const double espaciadoTitular = -0.4;
  static const double espaciadoCuerpo = 0;

  /// Para los rotulos en mayusculas de las cabeceras de tabla: en mayusculas
  /// hay que abrir, o las letras se tocan.
  static const double espaciadoRotulo = 0.6;
}
