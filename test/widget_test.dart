import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roraigeo/main.dart';

void main() {
  testWidgets('App inicia com tela de selecao', (WidgetTester tester) async {
    await tester.pumpWidget(const RoraiGeoApp());
    await tester.pump();
    expect(find.text('RTK GNSS'), findsOneWidget);
    expect(find.text('BASE'), findsOneWidget);
    expect(find.text('ROVER'), findsOneWidget);
  });

  testWidgets('Botao BASE navega para base home', (WidgetTester tester) async {
    await tester.pumpWidget(const RoraiGeoApp());
    await tester.pump();
    await tester.tap(find.text('BASE'));
    await tester.pumpAndSettle();
    expect(find.text('BASE RTK'), findsOneWidget);
  });

  testWidgets('Botao ROVER navega para rover home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RoraiGeoApp());
    await tester.pump();
    await tester.tap(find.text('ROVER'));
    await tester.pumpAndSettle();
    expect(find.text('ROVER RTK'), findsOneWidget);
  });

  testWidgets('Base home tem 5 abas', (WidgetTester tester) async {
    await tester.pumpWidget(const RoraiGeoApp());
    await tester.pump();
    await tester.tap(find.text('BASE'));
    await tester.pumpAndSettle();
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Mapa'), findsOneWidget);
    expect(find.text('Config'), findsOneWidget);
    expect(find.text('Satelites'), findsOneWidget);
    expect(find.text('Log'), findsOneWidget);
  });

  testWidgets('Rover home tem 5 abas', (WidgetTester tester) async {
    await tester.pumpWidget(const RoraiGeoApp());
    await tester.pump();
    await tester.tap(find.text('ROVER'));
    await tester.pumpAndSettle();
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Mapa'), findsOneWidget);
    expect(find.text('Pontos'), findsOneWidget);
    expect(find.text('Satelites'), findsOneWidget);
    expect(find.text('Log'), findsOneWidget);
  });

  testWidgets('Botao trocar modo volta para selecao',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RoraiGeoApp());
    await tester.pump();
    await tester.tap(find.text('BASE'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.swap_horiz));
    await tester.pumpAndSettle();
    expect(find.text('RTK GNSS'), findsOneWidget);
  });
}
