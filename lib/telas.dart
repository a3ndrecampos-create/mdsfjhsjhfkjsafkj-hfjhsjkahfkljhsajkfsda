import 'package:flutter/material.dart';
import 'l10n/textos.dart';

class Abertura extends StatelessWidget {
  const Abertura({super.key});
  @override
  Widget build(BuildContext context) {
    const sombra = [Shadow(offset: Offset(0, 4), color: Color(0xFF7A2F12))];
    TextStyle t(double s, Color c) => TextStyle(fontSize: s, color: c, fontWeight: FontWeight.w800, height: 1.05, shadows: sombra);
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/splash.png', fit: BoxFit.cover),
        SafeArea(
          child: Column(children: [
            const SizedBox(height: 40),
            Text('Porquinhos', style: t(54, const Color(0xFFFFD92E))),
            Text('no Celeiro', style: t(34, Colors.white)),
            const Spacer(),
            Text(T.from, style: t(15, Colors.white)),
            Text(T.autor, style: t(24, Colors.white)),
            const SizedBox(height: 24),
          ]),
        ),
      ]),
    );
  }
}

class Cartao extends StatelessWidget {
  const Cartao({super.key, required this.titulo, required this.texto, required this.botoes});
  final String titulo, texto;
  final List<Widget> botoes;
  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: const Color(0xFF4D301A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26), side: const BorderSide(color: Color(0xFFE0A45C), width: 4)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(titulo, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFFFFE08A))),
            Text(texto, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: Colors.white)),
            const SizedBox(height: 16),
            ...botoes,
          ]),
        ),
      );
}

Widget botao(String texto, VoidCallback? aoTocar, {Color cor = const Color(0xFFFFD35A), Color letra = const Color(0xFF4A2500)}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FilledButton(
        onPressed: aoTocar,
        style: FilledButton.styleFrom(backgroundColor: cor, foregroundColor: letra, minimumSize: const Size.fromHeight(52)),
        child: Text(texto, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Baloo2', fontSize: 18, fontWeight: FontWeight.w800)),
      ),
    );

Widget link(String texto, VoidCallback aoTocar) => TextButton(onPressed: aoTocar, child: Text(texto, style: const TextStyle(color: Colors.white)));

class ProDialog extends StatelessWidget {
  const ProDialog({super.key, required this.preco, required this.comprar, required this.restaurar, this.privacidade});
  final String? preco;
  final VoidCallback comprar, restaurar;
  final VoidCallback? privacidade;
  @override
  Widget build(BuildContext context) => Cartao(titulo: T.pro, texto: T.proDesc, botoes: [
        botao(preco == null ? T.indisponivel : '${T.comprar} · $preco', preco == null ? null : comprar),
        const Text(T.unico, textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 13)),
        link(T.continuar, () => Navigator.pop(context)),
        link(T.restaurar, restaurar),
        if (privacidade != null) link(T.privacidade, privacidade!),
      ]);
}
