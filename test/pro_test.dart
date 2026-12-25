import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porquinhos/l10n/textos.dart';
import 'package:porquinhos/telas.dart';

void main() {
  testWidgets('pop-up mostra o preço e chama a compra', (t) async {
    var comprou = false;
    await t.pumpWidget(MaterialApp(home: ProDialog(preco: r'R$ 14,90', comprar: () => comprou = true, restaurar: () {})));
    await t.tap(find.text('${T.comprar} · R\$ 14,90'));
    expect(comprou, isTrue);
    expect(find.text(T.continuar), findsOneWidget);
  });

  testWidgets('sem preço, a compra fica desativada', (t) async {
    await t.pumpWidget(MaterialApp(home: ProDialog(preco: null, comprar: () {}, restaurar: () {})));
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });
}
