import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../components/custom_form_field.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_pages.dart';
import '../controllers/login_controller.dart';

/// La entrada al panel.
///
/// Es lo primero que ve cualquiera, asi que era lo primero que habia que
/// arreglar. Lo que tenia:
///
/// - Tres textos cortados con puntos suspensivos —"¿Olvidaste tu contr...",
///   "o contin...", "Super Admin"—, y no por falta de sitio: la etiqueta y el
///   enlace iban los dos dentro de un `Flexible` en la misma fila, asi que cada
///   uno se quedaba con la mitad del ancho aunque sobrara espacio. Un panel que
///   te corta las palabras antes de entrar no da buena impresion.
/// - Una tarjeta sola en medio de 1.600 px de blanco.
/// - Elegir con que papel entras —Tienda, Viewer, Super Admin— era lo ULTIMO
///   de la pantalla, debajo de todo, cuando en realidad es la primera decision:
///   cambia hasta el texto del boton de entrar.
///
/// Ahora va a dos columnas, que es como entra uno a un panel de trabajo: la
/// marca a la izquierda y el formulario a la derecha. Por debajo de 1.000 px la
/// columna de marca desaparece y queda solo el formulario.
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  /// Por debajo de esto no caben dos columnas sin apretar el formulario.
  static const double _dosColumnas = 1000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: LayoutBuilder(
        builder: (context, restricciones) {
          final ancho = restricciones.maxWidth >= _dosColumnas;
          if (!ancho) return const _Formulario();

          return Row(
            children: [
              const Expanded(flex: 5, child: _PanelDeMarca()),
              const Expanded(flex: 4, child: _Formulario()),
            ],
          );
        },
      ),
    );
  }
}

// ── La columna de marca ──────────────────────────────────────────────────────

/// La mitad izquierda: violeta, con el nombre y lo que se hace aqui.
///
/// No es decoracion porque si. Un panel de administracion se abre veinte veces
/// al dia y es la unica pantalla donde la marca puede ocupar sitio sin estorbar
/// al trabajo.
class _PanelDeMarca extends StatelessWidget {
  const _PanelDeMarca();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Violeta.c700, Violeta.c600, Violeta.c800],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Stack(
        children: [
          // Dos halos muy suaves: le quitan el aspecto de rectangulo de color
          // plano sin llegar a llamar la atencion.
          Positioned(
            top: -120,
            left: -80,
            child: _Halo(size: 380, opacidad: 0.16),
          ),
          Positioned(
            bottom: -140,
            right: -100,
            child: _Halo(size: 420, opacidad: 0.12),
          ),
          Padding(
            padding: EdgeInsets.all(Hueco.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44.w,
                  height: 44.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(Curva.sm),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Icon(Icons.local_parking_rounded,
                      color: Colors.white, size: 24.sp),
                ),
                SizedBox(height: Hueco.lg),
                Text(
                  'Backoffice de LetDem',
                  style: TextStyle(
                    fontSize: 34.sp,
                    height: 1.15,
                    letterSpacing: -0.8,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: Hueco.sm),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 420.w),
                  child: Text(
                    'Tiendas, usuarios, pagos y cumplimiento, '
                    'en un solo sitio.',
                    style: TextStyle(
                      fontSize: 16.sp,
                      height: 1.55,
                      color: Colors.white.withValues(alpha: 0.82),
                    ),
                  ),
                ),
                SizedBox(height: Hueco.xl),
                const _Punto('Gestión de tiendas y publicaciones'),
                const _Punto('KYBC, GDPR y consentimientos legales'),
                const _Punto('Pagos, disputas y puntos de clientes'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.size, required this.opacidad});

  final double size;
  final double opacidad;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white.withValues(alpha: opacidad),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class _Punto extends StatelessWidget {
  const _Punto(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Hueco.sm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline_rounded,
              size: 17.sp, color: Colors.white.withValues(alpha: 0.75)),
          SizedBox(width: Hueco.xs),
          Flexible(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: 14.sp,
                height: 1.45,
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── El formulario ────────────────────────────────────────────────────────────

class _Formulario extends GetView<LoginController> {
  const _Formulario();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
              horizontal: Hueco.lg, vertical: Hueco.xl),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420.w),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SvgPicture.asset(
                    'assets/vectors/letdem_logo.svg',
                    width: 132.w,
                    height: 32.h,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                  ),
                  SizedBox(height: Hueco.lg),
                  Text('Entrar al panel', style: tema.textTheme.displayMedium),
                  SizedBox(height: Hueco.xxs),
                  Text(
                    'Usa la cuenta con la que gestionas LetDem.',
                    style: tema.textTheme.bodyMedium,
                  ),
                  SizedBox(height: Hueco.lg),

                  // El papel, arriba: es la primera decision y cambia el resto
                  // de la pantalla, incluido el texto del boton de entrar.
                  Text('Entrar como', style: tema.textTheme.labelSmall),
                  SizedBox(height: Hueco.xs),
                  const _SelectorDePapel(),
                  SizedBox(height: Hueco.lg),

                  _Etiqueta('Correo electrónico'),
                  SizedBox(height: Hueco.xs),
                  Semantics(
                    label: 'Correo electrónico',
                    textField: true,
                    child: CustomFormField(
                      hint: 'ejemplo@correo.com',
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: controller.validateEmail,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icon(Icons.mail_outline_rounded,
                          color: tema.hintColor, size: 19.sp),
                    ),
                  ),
                  SizedBox(height: Hueco.md),

                  // La fila del cortado. El fallo estaba en poner los dos
                  // textos en `Flexible`: se repartian el ancho a medias y los
                  // dos acababan con puntos suspensivos aunque sobrara sitio.
                  // La etiqueta se queda con lo que sobre y el enlace pide solo
                  // lo que ocupa.
                  Row(
                    children: [
                      Expanded(child: _Etiqueta('Contraseña')),
                      _Enlace(
                        texto: '¿Olvidaste tu contraseña?',
                        onTap: () => Get.toNamed(Routes.FORGOT_PASSWORD),
                      ),
                    ],
                  ),
                  SizedBox(height: Hueco.xs),
                  Obx(() => Semantics(
                        label: 'Contraseña',
                        textField: true,
                        child: CustomFormField(
                          hint: '••••••••',
                          controller: controller.passwordController,
                          obscureText: controller.hidePassword.value,
                          validator: controller.validatePassword,
                          prefixIcon: Icon(Icons.lock_outline_rounded,
                              color: tema.hintColor, size: 19.sp),
                          suffixIcon: IconButton(
                            tooltip: controller.hidePassword.value
                                ? 'Mostrar contraseña'
                                : 'Ocultar contraseña',
                            icon: Icon(
                              controller.hidePassword.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: tema.hintColor,
                              size: 19.sp,
                            ),
                            onPressed: () => controller.hidePassword.value =
                                !controller.hidePassword.value,
                          ),
                          textInputAction: TextInputAction.done,
                          // Enter envia. Es un panel de escritorio: se escribe
                          // el correo, se tabula, se escribe la clave y se
                          // pulsa Enter. Sin esto no pasaba nada y habia que
                          // ir al raton.
                          onFieldSubmit: (_) {
                            if (!controller.isLoading.value) controller.login();
                          },
                        ),
                      )),
                  SizedBox(height: Hueco.lg),

                  const _BotonEntrar(),
                  SizedBox(height: Hueco.md),
                  const _Separador(),
                  SizedBox(height: Hueco.md),
                  const _BotonGoogle(),
                  SizedBox(height: Hueco.xl),
                  const _PieLegal(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13.sp),
    );
  }
}

/// Un enlace de texto con cursor de mano y subrayado al pasar por encima.
class _Enlace extends StatefulWidget {
  const _Enlace({required this.texto, required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  State<_Enlace> createState() => _EnlaceState();
}

class _EnlaceState extends State<_Enlace> {
  bool _encima = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _encima = true),
      onExit: (_) => setState(() => _encima = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          widget.texto,
          style: tema.textTheme.labelMedium?.copyWith(
            color: tema.colorScheme.primary,
            fontSize: 12.sp,
            decoration: _encima ? TextDecoration.underline : null,
            decorationColor: tema.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

// ── El papel con el que se entra ─────────────────────────────────────────────

/// Tienda / Viewer / Super Admin.
///
/// Antes eran tres cajas repartidas a partes iguales, y "Super Admin" no cabia
/// en su tercio: salia cortado. Ahora cada una ocupa lo que necesita y, si no
/// caben en una linea, bajan.
class _SelectorDePapel extends GetView<LoginController> {
  const _SelectorDePapel();

  static const _papeles = [
    ('Tienda', AuthService.storeAdminRole),
    ('Viewer', AuthService.storeViewerRole),
    ('Super Admin', AuthService.generalAdminRole),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final actual = controller.selectedRole.value;
      return Wrap(
        spacing: Hueco.xs,
        runSpacing: Hueco.xs,
        children: [
          for (final (etiqueta, papel) in _papeles)
            _Papel(
              etiqueta: etiqueta,
              elegido: actual == papel,
              onTap: () => controller.selectedRole.value = papel,
            ),
        ],
      );
    });
  }
}

class _Papel extends StatefulWidget {
  const _Papel({
    required this.etiqueta,
    required this.elegido,
    required this.onTap,
  });

  final String etiqueta;
  final bool elegido;
  final VoidCallback onTap;

  @override
  State<_Papel> createState() => _PapelState();
}

class _PapelState extends State<_Papel> {
  bool _encima = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final elegido = widget.elegido;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _encima = true),
      onExit: (_) => setState(() => _encima = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: Duracion.rapida,
          padding:
              EdgeInsets.symmetric(horizontal: Hueco.sm, vertical: 9.h),
          decoration: BoxDecoration(
            color: elegido
                ? tema.colorScheme.primaryContainer
                : (_encima
                    ? tema.colorScheme.surfaceContainerLow
                    : tema.cardColor),
            borderRadius: BorderRadius.circular(Curva.xs),
            border: Border.all(
              color: elegido ? tema.colorScheme.primary : tema.dividerColor,
              width: elegido ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (elegido) ...[
                Icon(Icons.check_rounded,
                    size: 14.sp, color: tema.colorScheme.primary),
                SizedBox(width: 5.w),
              ],
              Text(
                widget.etiqueta,
                style: tema.textTheme.labelMedium?.copyWith(
                  fontSize: 13.sp,
                  color: elegido
                      ? tema.colorScheme.primary
                      : tema.textTheme.bodyMedium?.color,
                  fontWeight: elegido ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Botones ──────────────────────────────────────────────────────────────────

class _BotonEntrar extends GetView<LoginController> {
  const _BotonEntrar();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cargando = controller.isLoading.value;
      final esAdmin = controller.selectedRole.value != AuthService.customerRole;

      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Curva.sm),
          // El halo violeta solo cuando el boton esta vivo: con el puesto y el
          // boton apagado, parece encendido y no lo esta.
          boxShadow: cargando ? null : Sombra.marca,
        ),
        child: SizedBox(
          height: 50.h,
          child: ElevatedButton(
            onPressed: cargando ? null : controller.login,
            child: cargando
                ? SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(esAdmin
                          ? 'Entrar como administrador'
                          : 'Iniciar sesión'),
                      SizedBox(width: Hueco.xs),
                      Icon(Icons.arrow_forward_rounded, size: 17.sp),
                    ],
                  ),
          ),
        ),
      );
    });
  }
}

class _BotonGoogle extends GetView<LoginController> {
  const _BotonGoogle();

  @override
  Widget build(BuildContext context) {
    return Obx(() => SizedBox(
          height: 50.h,
          child: OutlinedButton(
            onPressed:
                controller.isLoading.value ? null : controller.loginWithGoogle,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const _IconoGoogle(),
                SizedBox(width: Hueco.xs),
                const Text('Continuar con Google'),
              ],
            ),
          ),
        ));
  }
}

/// El separador con el texto en medio.
///
/// El texto iba dentro de un `Flexible`, asi que se repartia el ancho con las
/// dos rayas y salia "o contin...". Las rayas se reparten el sobrante y el
/// texto ocupa lo suyo.
class _Separador extends StatelessWidget {
  const _Separador();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Row(
      children: [
        Expanded(child: Divider(color: tema.dividerColor)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Hueco.sm),
          child: Text('o continúa con', style: tema.textTheme.bodySmall),
        ),
        Expanded(child: Divider(color: tema.dividerColor)),
      ],
    );
  }
}

class _IconoGoogle extends StatelessWidget {
  const _IconoGoogle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.w,
      height: 20.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Gris.c200),
      ),
      child: Text(
        'G',
        style: TextStyle(
          color: const Color(0xFF4285F4),
          fontWeight: FontWeight.w800,
          fontSize: 12.sp,
          height: 1.2,
        ),
      ),
    );
  }
}

class _PieLegal extends StatelessWidget {
  const _PieLegal();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estilo = tema.textTheme.bodySmall?.copyWith(fontSize: 11.sp);

    Widget enlace(String texto) => _Enlace(texto: texto, onTap: () {});

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Hueco.xs,
      children: [
        enlace('Términos'),
        Text('·', style: estilo),
        enlace('Privacidad'),
        Text('·', style: estilo),
        enlace('Ayuda'),
      ],
    );
  }
}
