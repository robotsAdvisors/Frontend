import 'package:flutter/material.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../utils/abrir_enlace.dart';
import '../../../data/repositories/cuenta_cobros_repository.dart';
import 'store_sidebar.dart';

/// Cuenta de cobros de la tienda: donde recibe el dinero de sus ventas.
///
/// La verificacion la hace Stripe en su propia pagina, que se abre en una
/// pestana nueva (spec `cuentas-de-cobro-stripe-v2`). Al volver, "Actualizar"
/// consulta el estado.
class CuentaCobrosView extends StatefulWidget {
  const CuentaCobrosView({super.key});

  @override
  State<CuentaCobrosView> createState() => _CuentaCobrosViewState();
}

class _CuentaCobrosViewState extends State<CuentaCobrosView> {
  final _repo = CuentaCobrosRepository.instance;
  CuentaCobros? _cuenta;
  bool _cargando = true;
  bool _abriendo = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = '';
    });
    try {
      final cuenta = await _repo.fetchCuenta();
      if (!mounted) return;
      setState(() => _cuenta = cuenta);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'No se pudo consultar la cuenta de cobros.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _verificar() async {
    setState(() {
      _abriendo = true;
      _error = '';
    });
    try {
      final url = await _repo.pedirEnlace();
      final abierta = url.isNotEmpty && abrirEnlaceEnPestanaNueva(url);
      if (!abierta && mounted) {
        setState(() => _error = 'No se pudo abrir la pagina de Stripe.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error =
            'No se pudo abrir la pagina de Stripe. Intentalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _abriendo = false);
    }
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Gris.c50,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StoreSidebar(actual: 'cobros'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: _cargando
                    ? const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : CuentaCobrosContenido(
                        cuenta: _cuenta,
                        abriendo: _abriendo,
                        error: _error,
                        onVerificar: _verificar,
                        onActualizar: _cargar,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Contenido sin dependencias de red: se prueba con un widget test.
class CuentaCobrosContenido extends StatelessWidget {
  const CuentaCobrosContenido({
    super.key,
    required this.cuenta,
    required this.abriendo,
    required this.error,
    required this.onVerificar,
    required this.onActualizar,
  });

  final CuentaCobros? cuenta;
  final bool abriendo;
  final String error;
  final VoidCallback onVerificar;
  final VoidCallback onActualizar;

  @override
  Widget build(BuildContext context) {
    final c = cuenta;
    final activa = c?.activa ?? false;
    final enRevision = c?.enRevision ?? false;
    final String titulo;
    final String texto;
    if (activa) {
      titulo = 'Tu cuenta de cobros está activa';
      texto = 'Recibes el dinero de tus ventas en tu saldo. Disponible ahora: '
          '${c!.saldoDisponible} ${c.moneda}.';
    } else if (enRevision) {
      titulo = 'Stripe está revisando tus datos';
      texto = 'Te avisaremos cuando la cuenta esté activa. Puedes pulsar '
          '"Actualizar" para consultar el estado.';
    } else {
      titulo = 'Verifica tu cuenta de cobros';
      texto =
          'Para recibir el dinero de tus ventas, Stripe, nuestra plataforma '
          'de pagos, tiene que verificar tu identidad y tu cuenta bancaria. '
          'Se abrirá una página segura de Stripe en otra pestaña: ten a mano tu '
          'DNI y tu IBAN. Al terminar, vuelve aquí y pulsa "Actualizar".';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cuenta de cobros',
          style: TextStyle(
              fontSize: 24, fontWeight: FontWeight.w800, color: Gris.c900),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Gris.c200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                activa
                    ? Icons.check_circle_outline
                    : (enRevision
                        ? Icons.hourglass_empty
                        : Icons.verified_user_outlined),
                color: activa ? Estado.exito : Violeta.c600,
                size: 36,
              ),
              const SizedBox(height: 12),
              Text(
                titulo,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Gris.c900),
              ),
              const SizedBox(height: 8),
              Text(texto,
                  style:
                      TextStyle(fontSize: 14, height: 1.5, color: Gris.c600)),
              if (error.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(error,
                    style: const TextStyle(fontSize: 14, color: Estado.error)),
              ],
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  if (!activa && !enRevision)
                    FilledButton(
                      onPressed: abriendo ? null : onVerificar,
                      style:
                          FilledButton.styleFrom(backgroundColor: Violeta.c600),
                      child: Text(
                        abriendo
                            ? 'Abriendo Stripe...'
                            : (c == null
                                ? 'Verificar con Stripe'
                                : 'Continuar la verificación'),
                      ),
                    ),
                  OutlinedButton(
                      onPressed: onActualizar, child: const Text('Actualizar')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
