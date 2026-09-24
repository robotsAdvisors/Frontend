import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app/data/local/my_shared_pref.dart';
import 'app_tokens.dart';
import 'dark_theme_colors.dart';
import 'light_theme_colors.dart';
import 'my_fonts.dart';
import 'my_styles.dart';

/// El tema del panel.
///
/// Aqui esta casi todo el rediseno, y no es casualidad: en Flutter el tema baja
/// solo hasta el ultimo widget, asi que dejar bien puesto un `DataTableTheme`
/// arregla las tablas de las 48 pantallas sin abrir ninguna.
///
/// Lo que faltaba no era gusto, era cobertura: solo habia ocho componentes
/// definidos, y todo lo demas —tablas, pestanas, desplegables, interruptores,
/// menus, barras de desplazamiento— caia en el Material de fabrica, que es azul
/// y no se parece a nada de la casa. De ahi que cada pantalla se lo pintara a
/// mano, y de ahi que ninguna se pareciera a la de al lado.
class MyTheme {
  static getThemeData({required bool isLight}) {
    final Color primary = isLight
        ? LightThemeColors.primaryColor
        : DarkThemeColors.primaryColor;
    final Color onPrimary =
        isLight ? Colors.white : DarkThemeColors.buttonTextColor;
    final Color surface =
        isLight ? LightThemeColors.cardColor : DarkThemeColors.cardColor;
    final Color surfaceMuted =
        isLight ? LightThemeColors.surfaceMuted : DarkThemeColors.surfaceMuted;
    final Color onSurface = isLight
        ? LightThemeColors.headlinesTextColor
        : DarkThemeColors.headlinesTextColor;
    final Color cuerpo = isLight
        ? LightThemeColors.bodyTextColor
        : DarkThemeColors.bodyTextColor;
    final Color apagado = isLight
        ? LightThemeColors.captionTextColor
        : DarkThemeColors.captionTextColor;
    final Color borde =
        isLight ? LightThemeColors.dividerColor : DarkThemeColors.dividerColor;
    final Color error = isLight ? Estado.error : Estado.errorOscuro;
    final textTheme = MyStyles.getTextTheme(isLightTheme: isLight);

    return ThemeData(
      useMaterial3: true,
      // La familia, en el tema y no solo en cada estilo: asi tambien la heredan
      // los widgets que se dibujan su propio texto.
      fontFamily: MyFonts.getAppFontType.fontFamily,

      primaryColor: primary,
      primaryColorLight: isLight
          ? LightThemeColors.primaryColorLight
          : DarkThemeColors.primaryColorLight,
      primaryColorDark: isLight
          ? LightThemeColors.primaryColorDark
          : DarkThemeColors.primaryColorDark,

      colorScheme: ColorScheme(
        brightness: isLight ? Brightness.light : Brightness.dark,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: isLight
            ? LightThemeColors.primaryColorLight
            : DarkThemeColors.chipBackground,
        onPrimaryContainer: isLight ? Violeta.c800 : Violeta.c100,
        secondary: isLight
            ? LightThemeColors.accentColor
            : DarkThemeColors.accentColor,
        onSecondary: onPrimary,
        error: error,
        onError: Colors.white,
        errorContainer: isLight ? Estado.errorSuave : Estado.errorSuaveOscuro,
        onErrorContainer: error,
        surface: surface,
        onSurface: onSurface,
        // El gris con el que se pintan cabeceras de tabla, filas alternas y
        // fondos de campo. Sin esto Material se inventa un tinte del primario,
        // o sea lavanda, que es justo lo que hacia que el panel se viera
        // desvaido.
        surfaceContainerLowest: surface,
        surfaceContainerLow: surfaceMuted,
        surfaceContainer: surfaceMuted,
        surfaceContainerHigh:
            isLight ? Gris.c100 : DarkThemeColors.backgroundColor,
        surfaceContainerHighest:
            isLight ? Gris.c200 : DarkThemeColors.dividerColor,
        onSurfaceVariant: cuerpo,
        outline: borde,
        outlineVariant: borde,
        shadow: Colors.black,
      ),

      brightness: isLight ? Brightness.light : Brightness.dark,
      canvasColor:
          isLight ? LightThemeColors.canvasColor : DarkThemeColors.canvasColor,
      cardColor: surface,
      hintColor: isLight
          ? LightThemeColors.hintTextColor
          : DarkThemeColors.hintTextColor,
      dividerColor: borde,
      scaffoldBackgroundColor: isLight
          ? LightThemeColors.scaffoldBackgroundColor
          : DarkThemeColors.scaffoldBackgroundColor,

      // El azul de fabrica con el que Material selecciona texto y dibuja el
      // cursor: en un panel violeta cantaba.
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.22),
        selectionHandleColor: primary,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: isLight ? Gris.c200 : DarkThemeColors.dividerColor,
        circularTrackColor: Colors.transparent,
      ),

      appBarTheme: MyStyles.getAppBarTheme(isLightTheme: isLight),
      textTheme: textTheme,
      chipTheme: MyStyles.getChipTheme(isLightTheme: isLight),
      iconTheme: MyStyles.getIconTheme(isLightTheme: isLight),
      primaryIconTheme: IconThemeData(color: primary, size: 20.sp),

      elevatedButtonTheme:
          MyStyles.getElevatedButtonTheme(isLightTheme: isLight),
      outlinedButtonTheme:
          MyStyles.getOutlinedButtonTheme(isLightTheme: isLight),
      textButtonTheme: MyStyles.getTextButtonTheme(isLightTheme: isLight),

      // `FilledButton` es el boton por defecto de Material 3 y no estaba
      // definido: salia con el morado de fabrica, parecido al nuestro pero no
      // el nuestro. De los errores que peor sientan, porque no se ve a simple
      // vista: solo se nota que algo desentona.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          disabledBackgroundColor: isLight
              ? LightThemeColors.buttonDisabledColor
              : DarkThemeColors.buttonDisabledColor,
          disabledForegroundColor: isLight
              ? LightThemeColors.buttonDisabledTextColor
              : DarkThemeColors.buttonDisabledTextColor,
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
          textStyle: textTheme.labelLarge?.copyWith(color: onPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Curva.sm),
          ),
        ),
      ),

      // Los botones de solo icono de las tablas (ver, editar, borrar): sin tema
      // salian con un area de pulsado enorme que descuadraba las filas.
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: cuerpo,
          iconSize: 18.sp,
          padding: EdgeInsets.all(8.w),
          minimumSize: Size(36.w, 36.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Curva.xs),
          ),
        ),
      ),

      // ── Superficies ────────────────────────────────────────────────────────

      // La tarjeta: blanca, con borde fino Y sombra corta. Antes iba con
      // `elevation: 0` y solo borde, que es lo que la dejaba pegada al fondo
      // como un recorte de papel.
      cardTheme: CardThemeData(
        color: surface,
        elevation: isLight ? 1 : 0,
        shadowColor: Colors.black.withValues(alpha: isLight ? 0.06 : 0),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Curva.md),
          side: BorderSide(color: borde),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Curva.lg),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        actionsPadding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Curva.lg)),
        ),
      ),

      // El menu de los tres puntos, que salia cuadrado y sin sombra.
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.14),
        textStyle: textTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
          side: BorderSide(color: borde),
        ),
      ),

      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(8),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Curva.sm),
              side: BorderSide(color: borde),
            ),
          ),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: borde,
        thickness: 1,
        space: 1,
      ),

      // ── Tablas ─────────────────────────────────────────────────────────────
      //
      // Media pantalla del panel es una tabla y no tenian tema ninguno: salian
      // con la cabecera igual que el cuerpo, sin separacion entre filas y con
      // el azul de Material al seleccionar.
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(surfaceMuted),
        headingTextStyle: textTheme.labelSmall,
        headingRowHeight: 44.h,
        dataRowMinHeight: 48.h,
        dataRowMaxHeight: 60.h,
        dataTextStyle: textTheme.bodyMedium,
        horizontalMargin: 16.w,
        columnSpacing: 20.w,
        dividerThickness: 1,
        dataRowColor: WidgetStateProperty.resolveWith<Color?>((estados) {
          if (estados.contains(WidgetState.selected)) {
            return primary.withValues(alpha: 0.08);
          }
          // Resaltar la fila bajo el raton: en una tabla ancha es lo que evita
          // perder el renglon a mitad de camino.
          if (estados.contains(WidgetState.hovered)) {
            return surfaceMuted;
          }
          return null;
        }),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(Curva.md),
          border: Border.all(color: borde),
        ),
      ),

      // ── Navegacion ─────────────────────────────────────────────────────────

      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: apagado,
        labelStyle: textTheme.labelLarge?.copyWith(color: primary),
        unselectedLabelStyle:
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: primary, width: 2.5),
          insets: EdgeInsets.symmetric(horizontal: 2),
        ),
        dividerColor: borde,
        overlayColor: WidgetStatePropertyAll(primary.withValues(alpha: 0.05)),
      ),

      listTileTheme: ListTileThemeData(
        iconColor:
            isLight ? LightThemeColors.iconColor : DarkThemeColors.iconColor,
        textColor: cuerpo,
        titleTextStyle: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        subtitleTextStyle: textTheme.bodySmall,
        selectedColor: primary,
        selectedTileColor: isLight
            ? LightThemeColors.primaryColorLight
            : DarkThemeColors.chipBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        minLeadingWidth: 24.w,
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: isLight
            ? LightThemeColors.primaryColorLight
            : DarkThemeColors.chipBackground,
        selectedIconTheme: IconThemeData(color: primary, size: 22.sp),
        unselectedIconTheme: IconThemeData(color: apagado, size: 22.sp),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(color: primary),
        unselectedLabelTextStyle: textTheme.labelMedium,
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: apagado,
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: IconThemeData(color: apagado),
        selectedLabelStyle: textTheme.labelMedium?.copyWith(color: primary),
        unselectedLabelStyle: textTheme.labelMedium,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),

      // ── Formularios ────────────────────────────────────────────────────────

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? Colors.white : DarkThemeColors.surfaceMuted,
        // Sin densidad ni relleno definidos, Material da a los campos una
        // altura pensada para movil: en los dialogos del panel salian como
        // bloques enormes.
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: isLight
              ? LightThemeColors.hintTextColor
              : DarkThemeColors.hintTextColor,
        ),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(color: primary),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: isLight
              ? LightThemeColors.hintTextColor
              : DarkThemeColors.hintTextColor,
        ),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall?.copyWith(
          color: error,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: apagado,
        suffixIconColor: apagado,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
          borderSide: BorderSide(color: borde),
        ),
        // El foco, con el borde algo mas grueso y en violeta: es lo que hace
        // que se vea de un vistazo en que campo estas escribiendo.
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
          borderSide: BorderSide(color: error, width: 1.6),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
          borderSide: BorderSide(color: borde),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
          borderSide: BorderSide(color: borde),
        ),
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: textTheme.bodyMedium,
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(8),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Curva.sm),
              side: BorderSide(color: borde),
            ),
          ),
        ),
      ),

      // Interruptores y casillas: sin tema salian con el verde y el azul de
      // Material, dos colores que no estan en ninguna parte de la marca.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((estados) {
          if (estados.contains(WidgetState.disabled)) return Gris.c300;
          return Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((estados) {
          if (estados.contains(WidgetState.disabled)) {
            return isLight ? Gris.c200 : DarkThemeColors.dividerColor;
          }
          if (estados.contains(WidgetState.selected)) return primary;
          return isLight ? Gris.c300 : DarkThemeColors.dividerColor;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((estados) {
          if (estados.contains(WidgetState.selected)) return primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(onPrimary),
        side: BorderSide(color: isLight ? Gris.c300 : Gris.c600, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5.r),
        ),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((estados) {
          if (estados.contains(WidgetState.selected)) return primary;
          return isLight ? Gris.c400 : Gris.c500;
        }),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: isLight ? Gris.c200 : DarkThemeColors.dividerColor,
        thumbColor: primary,
        overlayColor: primary.withValues(alpha: 0.12),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((estados) {
            if (estados.contains(WidgetState.selected)) return primary;
            return cuerpo;
          }),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((estados) {
            if (estados.contains(WidgetState.selected)) {
              return isLight
                  ? LightThemeColors.primaryColorLight
                  : DarkThemeColors.chipBackground;
            }
            return surface;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: borde)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Curva.xs),
            ),
          ),
        ),
      ),

      // ── Avisos ─────────────────────────────────────────────────────────────

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? Gris.c900 : DarkThemeColors.cardColor,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isLight ? Colors.white : DarkThemeColors.headlinesTextColor,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: isLight ? Violeta.c300 : primary,
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Curva.sm),
        ),
      ),

      // El globo de ayuda salia negro opaco y con las esquinas rectas.
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isLight ? Gris.c900 : Gris.c800,
          borderRadius: BorderRadius.circular(Curva.xs),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: Colors.white),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        waitDuration: const Duration(milliseconds: 400),
      ),

      // En web la barra de desplazamiento se ve siempre: sin tema salia como
      // una franja gris ancha y cuadrada encima del contenido.
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((estados) {
          if (estados.contains(WidgetState.hovered)) {
            return isLight ? Gris.c400 : Gris.c500;
          }
          return isLight ? Gris.c300 : Gris.c700;
        }),
        thickness: const WidgetStatePropertyAll(8),
        radius: const Radius.circular(8),
        crossAxisMargin: 2,
      ),

      // La onda de Material al pulsar es de movil: en escritorio, con raton,
      // lo que se espera es que el elemento cambie de color bajo el cursor.
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: primary.withValues(alpha: 0.04),
      focusColor: primary.withValues(alpha: 0.1),
    );
  }

  /// update app theme and save theme type to shared pref
  /// (so when the app is killed and up again theme will remain the same)
  static changeTheme() {
    bool isLightTheme = MySharedPref.getThemeIsLight();
    MySharedPref.setThemeIsLight(!isLightTheme);
    Get.changeThemeMode(!isLightTheme ? ThemeMode.light : ThemeMode.dark);
  }

  /// check if the theme is light or dark
  bool get getThemeIsLight => MySharedPref.getThemeIsLight();
}
