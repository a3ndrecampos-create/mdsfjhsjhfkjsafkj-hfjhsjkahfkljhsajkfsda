import 'package:flutter/material.dart';
import 'l10n/textos.dart';

class Abertura extends StatelessWidget {
  const Abertura({super.key, required this.progresso});
  final ValueNotifier<double> progresso;
  @override
  Widget build(BuildContext context) {
    const sombra = [Shadow(offset: Offset(0, 4), color: Color(0xFF7A2F12))];
    TextStyle t(double s) => TextStyle(fontSize: s, color: Colors.white, fontWeight: FontWeight.w800, height: 1.05, shadows: sombra);
    return Scaffold(
      backgroundColor: const Color(0xFF0080FB),
      body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/splash.jpg', fit: BoxFit.cover, alignment: Alignment.bottomCenter),
        SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text(T.from, style: t(15)),
            Text(T.autor, style: t(24)),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: ValueListenableBuilder<double>(
                valueListenable: progresso,
                builder: (_, alvo, __) => TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: alvo),
                  duration: const Duration(milliseconds: 250),
                  builder: (_, v, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: v, minHeight: 12, color: const Color(0xFFFFD35A), backgroundColor: const Color(0x80000000)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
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
