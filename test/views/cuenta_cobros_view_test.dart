import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:letdem/app/data/repositories/cuenta_cobros_repository.dart';
import 'package:letdem/app/modules/admin/views/cuenta_cobros_view.dart';

CuentaCobros _cuenta(String status, {bool onboarding = false}) =>
    CuentaCobros.fromJson({
      'status': status,
      'onboarding_required': onboarding,
      'available_balance': '12.50',
      'currency': 'eur',
    });

Future<void> _pump(WidgetTester tester, CuentaCobros? cuenta,
    {VoidCallback? onVerificar}) {
  return tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: CuentaCobrosContenido(
        cuenta: cuenta,
        abriendo: false,
        error: '',
        onVerificar: onVerificar ?? () {},
        onActualizar: () {},
      ),
    ),
  ));
}

void main() {
  test('el estado se lee de la respuesta del backend', () {
    expect(_cuenta('ACCEPTED').activa, isTrue);
    expect(_cuenta('PENDING').enRevision, isTrue);
    expect(_cuenta('MISSING_INFO', onboarding: true).enRevision, isFalse);
    expect(_cuenta('ACCEPTED').moneda, 'EUR');
  });

  testWidgets('sin cuenta ofrece verificar con Stripe', (tester) async {
    var pulsado = false;
    await _pump(tester, null, onVerificar: () => pulsado = true);

    expect(find.text('Verifica tu cuenta de cobros'), findsOneWidget);
    await tester.tap(find.text('Verificar con Stripe'));
    expect(pulsado, isTrue);
  });

  testWidgets('a medias ofrece continuar', (tester) async {
    await _pump(tester, _cuenta('MISSING_INFO', onboarding: true));
    expect(find.text('Continuar la verificación'), findsOneWidget);
  });

  testWidgets('en revision no ofrece verificar otra vez', (tester) async {
    await _pump(tester, _cuenta('PENDING'));
    expect(find.text('Stripe está revisando tus datos'), findsOneWidget);
    expect(find.text('Verificar con Stripe'), findsNothing);
  });

  testWidgets('activa muestra el saldo disponible', (tester) async {
    await _pump(tester, _cuenta('ACCEPTED'));
    expect(find.text('Tu cuenta de cobros está activa'), findsOneWidget);
    expect(find.textContaining('12.50 EUR'), findsOneWidget);
  });
}
