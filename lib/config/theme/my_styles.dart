import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_tokens.dart';
import 'dark_theme_colors.dart';
import 'light_theme_colors.dart';
import 'my_fonts.dart';

/// Los estilos de cada pieza del panel.
///
/// La idea es que una pantalla no tenga que decidir nada: pone un boton y sale
/// el boton de LetDem, con su esquina, su sombra y su letra. Lo que habia antes
/// era lo contrario —cada pantalla decidia, y salian 83 botones distintos— y de
/// ahi venia la sensacion de que el panel estaba sin terminar.
class MyStyles {
  static Color _texto(bool claro) => claro
      ? LightThemeColors.bodyTextColor
      : DarkThemeColors.bodyTextColor;

  static Color _titular(bool claro) => claro
      ? LightThemeColors.headlinesTextColor
      : DarkThemeColors.headlinesTextColor;

  static Color _marca(bool claro) => claro
      ? LightThemeColors.primaryColor
      : DarkThemeColors.primaryColor;

  ///icons theme
  static IconThemeData getIconTheme({required bool isLightTheme}) =>
      IconThemeData(
        color: isLightTheme
            ? LightThemeColors.iconColor
            : DarkThemeColors.iconColor,
        size: 20.sp,
      );

  ///app bar theme
  static AppBarTheme getAppBarTheme({required bool isLightTheme}) =>
      AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: MyFonts.getAppFontType.fontFamily,
          fontSize: MyFonts.appBarTittleSize,
          fontWeight: FontWeight.w700,
          height: MyFonts.alturaTitular,
          letterSpacing: MyFonts.espaciadoTitular,
          color: _titular(isLightTheme),
        ),
        iconTheme: IconThemeData(
          color: isLightTheme
              ? LightThemeColors.appBarIconsColor
              : DarkThemeColors.appBarIconsColor,
          size: 22.sp,
        ),
        backgroundColor: isLightTheme
            ? LightThemeColors.appBarColor
            : DarkThemeColors.appbarColor,
      );

  /// La escala de texto.
  ///
  /// El arreglo de fondo esta en los pesos. `bodyLarge` venia en `bold`, o sea
  /// que el cuerpo del panel era negrita: de ahi que todo se viera denso y que
  /// los titulares no destacaran de nada, porque a su alrededor ya estaba todo
  /// en negrita. El cuerpo va en normal y el peso se reserva para lo que de
  /// verdad manda.
  static TextTheme getTextTheme({required bool isLightTheme}) {
    final familia = MyFonts.getAppFontType.fontFamily;

    TextStyle titular(double tamano, FontWeight peso) => TextStyle(
          fontFamily: familia,
          fontSize: tamano,
          fontWeight: peso,
          height: MyFonts.alturaTitular,
          letterSpacing: MyFonts.espaciadoTitular,
          color: _titular(isLightTheme),
        );

    TextStyle cuerpo(double tamano, FontWeight peso, Color color) => TextStyle(
          fontFamily: familia,
          fontSize: tamano,
          fontWeight: peso,
          height: MyFonts.alturaCuerpo,
          letterSpacing: MyFonts.espaciadoCuerpo,
          color: color,
        );

    return TextTheme(
      // Titulares, de mayor a menor.
      displayLarge: titular(MyFonts.headline1TextSize, FontWeight.w800),
      displayMedium: titular(MyFonts.headline2TextSize, FontWeight.w800),
      displaySmall: titular(MyFonts.headline3TextSize, FontWeight.w700),
      headlineMedium: titular(MyFonts.headline4TextSize, FontWeight.w700),
      headlineSmall: titular(MyFonts.headline5TextSize, FontWeight.w700),
      titleLarge: titular(MyFonts.headline6TextSize, FontWeight.w700),

      // Cuerpo. En normal, que es como se lee.
      bodyLarge: cuerpo(
          MyFonts.body1TextSize, FontWeight.w400, _texto(isLightTheme)),
      bodyMedium: cuerpo(
          MyFonts.body2TextSize, FontWeight.w400, _texto(isLightTheme)),
      bodySmall: cuerpo(
        MyFonts.captionTextSize,
        FontWeight.w400,
        isLightTheme
            ? LightThemeColors.captionTextColor
            : DarkThemeColors.captionTextColor,
      ),

      // Etiquetas: cortas, algo mas de peso porque suelen ir solas.
      labelLarge: TextStyle(
        fontFamily: familia,
        fontSize: MyFonts.buttonTextSize,
        fontWeight: FontWeight.w600,
        height: MyFonts.alturaCorta,
        color: _titular(isLightTheme),
      ),
      labelMedium: TextStyle(
        fontFamily: familia,
        fontSize: MyFonts.captionTextSize,
        fontWeight: FontWeight.w600,
        height: MyFonts.alturaCorta,
        color: _texto(isLightTheme),
      ),
      // El rotulo de una cabecera de tabla: pequeno, en peso y con aire entre
      // letras, que es como se lee un rotulo y no como un texto encogido.
      labelSmall: TextStyle(
        fontFamily: familia,
        fontSize: 11.sp,
        fontWeight: FontWeight.w700,
        height: MyFonts.alturaCorta,
        letterSpacing: MyFonts.espaciadoRotulo,
        color: isLightTheme
            ? LightThemeColors.captionTextColor
            : DarkThemeColors.captionTextColor,
      ),
    );
  }

  /// Las etiquetas de estado.
  ///
  /// En suave y con el texto del color del estado, no en bloque de color con
  /// texto blanco: una etiqueta acompana al dato, no compite con el.
  static ChipThemeData getChipTheme({required bool isLightTheme}) {
    return ChipThemeData(
      backgroundColor: isLightTheme
          ? LightThemeColors.chipBackground
          : DarkThemeColors.chipBackground,
      brightness: isLightTheme ? Brightness.light : Brightness.dark,
      labelStyle: getChipTextStyle(isLightTheme: isLightTheme),
      secondaryLabelStyle: getChipTextStyle(isLightTheme: isLightTheme),
      selectedColor: _marca(isLightTheme),
      disabledColor: isLightTheme
          ? LightThemeColors.dividerColor
          : DarkThemeColors.dividerColor,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      labelPadding: EdgeInsets.symmetric(horizontal: 4.w),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Curva.xs),
      ),
      secondarySelectedColor: isLightTheme
          ? LightThemeColors.primaryColorLight
          : DarkThemeColors.primaryColorLight,
    );
  }

  ///Chips text style
  static TextStyle getChipTextStyle({required bool isLightTheme}) {
    return TextStyle(
      fontFamily: MyFonts.getAppFontType.fontFamily,
      fontSize: MyFonts.chipTextSize,
      fontWeight: FontWeight.w700,
      height: MyFonts.alturaCorta,
      color: isLightTheme
          ? LightThemeColors.chipTextColor
          : DarkThemeColors.chipTextColor,
    );
  }

  /// El texto de los botones.
  static WidgetStateProperty<TextStyle?>? getElevatedButtonTextStyle(
    bool isLightTheme, {
    bool isBold = true,
    double? fontSize,
  }) {
    final estilo = TextStyle(
      fontFamily: MyFonts.getAppFontType.fontFamily,
      fontSize: fontSize ?? MyFonts.buttonTextSize,
      fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
      height: MyFonts.alturaCorta,
      letterSpacing: 0.1,
    );
    return WidgetStatePropertyAll<TextStyle>(estilo);
  }

  /// El boton principal.
  ///
  /// Tres cosas que no tenia y son justo las que lo hacen parecer un boton de
  /// producto: la esquina de 12 igual que la de los campos, el halo violeta que
  /// lo levanta del fondo, y estados de raton de verdad. Esto ultimo importa
  /// mas de lo que parece: es un panel de escritorio, se usa con raton, y un
  /// boton que no reacciona al pasar por encima se siente muerto.
  static ElevatedButtonThemeData getElevatedButtonTheme(
          {required bool isLightTheme}) =>
      ElevatedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Curva.sm),
            ),
          ),
          // La sombra de Material tine de negro; el relieve lo pone el halo de
          // marca, que se dibuja aparte.
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
          ),
          textStyle: getElevatedButtonTextStyle(isLightTheme),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((estados) {
            if (estados.contains(WidgetState.disabled)) {
              return isLightTheme
                  ? LightThemeColors.buttonDisabledTextColor
                  : DarkThemeColors.buttonDisabledTextColor;
            }
            return isLightTheme
                ? LightThemeColors.buttonTextColor
                : DarkThemeColors.buttonTextColor;
          }),
          iconSize: WidgetStatePropertyAll(18.sp),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((estados) {
            if (estados.contains(WidgetState.disabled)) {
              return isLightTheme
                  ? LightThemeColors.buttonDisabledColor
                  : DarkThemeColors.buttonDisabledColor;
            }
            final base = _marca(isLightTheme);
            // Al pulsar se oscurece y al pasar por encima se aclara: antes se
            // volvia translucido, que sobre un fondo claro parecia que el boton
            // se apagaba justo al tocarlo.
            if (estados.contains(WidgetState.pressed)) {
              return isLightTheme ? Violeta.c800 : Violeta.c500;
            }
            if (estados.contains(WidgetState.hovered)) {
              return isLightTheme ? Violeta.c700 : Violeta.c300;
            }
            return base;
          }),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          // El cursor de mano: sin esto, en web un boton no parece pulsable.
          mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.click),
          animationDuration: Duracion.rapida,
        ),
      );

  /// El boton secundario: mismo cuerpo que el principal, sin el relleno.
  ///
  /// Que compartan medidas es lo que hace que una pareja "Cancelar / Guardar"
  /// se vea como una pareja y no como dos botones de sitios distintos.
  static OutlinedButtonThemeData getOutlinedButtonTheme(
      {required bool isLightTheme}) {
    final borde = isLightTheme
        ? LightThemeColors.dividerColor
        : DarkThemeColors.dividerColor;

    return OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith<Color>((estados) {
          if (estados.contains(WidgetState.disabled)) {
            return isLightTheme
                ? LightThemeColors.buttonDisabledTextColor
                : DarkThemeColors.buttonDisabledTextColor;
          }
          return _titular(isLightTheme);
        }),
        side: WidgetStateProperty.resolveWith<BorderSide>((estados) {
          if (estados.contains(WidgetState.hovered)) {
            return BorderSide(color: _marca(isLightTheme).withValues(alpha: 0.6));
          }
          return BorderSide(color: borde);
        }),
        backgroundColor: WidgetStateProperty.resolveWith<Color>((estados) {
          if (estados.contains(WidgetState.hovered)) {
            return isLightTheme
                ? LightThemeColors.surfaceMuted
                : DarkThemeColors.surfaceMuted;
          }
          return isLightTheme ? Colors.white : DarkThemeColors.cardColor;
        }),
        textStyle: getElevatedButtonTextStyle(isLightTheme),
        iconSize: WidgetStatePropertyAll(18.sp),
        padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
        ),
        shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Curva.sm),
          ),
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.click),
        animationDuration: Duracion.rapida,
      ),
    );
  }

  /// El boton de texto: el "Cancelar" de un dialogo.
  static TextButtonThemeData getTextButtonTheme({required bool isLightTheme}) =>
      TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(_texto(isLightTheme)),
          textStyle: getElevatedButtonTextStyle(isLightTheme),
          iconSize: WidgetStatePropertyAll(18.sp),
          padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((estados) {
            if (estados.contains(WidgetState.hovered)) {
              return isLightTheme
                  ? LightThemeColors.surfaceMuted
                  : DarkThemeColors.surfaceMuted;
            }
            return Colors.transparent;
          }),
          shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Curva.sm),
            ),
          ),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.click),
          animationDuration: Duracion.rapida,
        ),
      );
}
