import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'anuncios.dart';
import 'l10n/textos.dart';
import 'loja.dart';
import 'telas.dart';

void main() {
  // segura o primeiro quadro até a imagem da abertura ficar pronta
  WidgetsFlutterBinding.ensureInitialized().deferFirstFrame();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(MaterialApp(title: T.titulo, debugShowCheckedModeBanner: false, theme: ThemeData(fontFamily: 'Baloo2', useMaterial3: true), home: const Jogo()));
}

class Jogo extends StatefulWidget {
  const Jogo({super.key});
  @override
  State<Jogo> createState() => _JogoState();
}

class _JogoState extends State<Jogo> {
  final loja = Loja();
  final anuncios = Anuncios();
  late final WebViewController web;
  bool abrindo = true, carregado = false;

  @override
  void initState() {
    super.initState();
    _abrir();
  }

  void _criarJogo() {
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF2F6B2A))
      ..addJavaScriptChannel('App', onMessageReceived: (m) => _mensagem(m.message))
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => setState(() => carregado = true),
        onNavigationRequest: (r) => r.url.startsWith('file:') ? NavigationDecision.navigate : NavigationDecision.prevent,
      ))
      ..loadFlutterAsset('assets/game/index.html');
  }

  Future<void> _abrir() async {
    await Future<void>.value();
    if (!mounted) return;
    await precacheImage(const AssetImage('assets/splash.png'), context);
    WidgetsBinding.instance.allowFirstFrame();
    // a abertura aparece antes de começar o trabalho pesado
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    _criarJogo();
    final lojaPronta = loja.iniciar();
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => abrindo = false);
    await lojaPronta.timeout(const Duration(seconds: 4), onTimeout: () {});
    if (loja.pro.value) return;
    await anuncios.iniciar();
    if (mounted && !loja.pro.value) await _mostrarPro();
  }

  Future<void> _mostrarPro() async {
    if (!mounted) return;
    var aberto = true;
    void virouPro() {
      if (loja.pro.value && aberto && mounted) Navigator.of(context).pop();
    }

    loja.pro.addListener(virouPro);
    await showDialog(
      context: context,
      builder: (_) => ProDialog(
        preco: loja.produto?.price,
        comprar: loja.comprar,
        restaurar: loja.restaurar,
        privacidade: anuncios.privacidadeNecessaria ? anuncios.abrirPrivacidade : null,
      ),
    );
    aberto = false;
    loja.pro.removeListener(virouPro);
  }

  Future<void> _mensagem(String m) async {
    if (m == 'inter') {
      if (!loja.pro.value) await anuncios.telaCheia();
      await web.runJavaScript('adFechado()');
    } else if (m.startsWith('recarga:')) {
      await _recarga(int.parse(m.split(':')[1]));
      await web.runJavaScript('fimRecarga()');
    }
  }

  Future<void> _recarga(int i) async {
    if (loja.pro.value) return web.runJavaScript('recarregar($i)');
    final escolha = await showDialog<String>(
      context: context,
      builder: (c) => Cartao(titulo: T.acabou, texto: T.ganhe, botoes: [
        botao(T.assistir, () => Navigator.pop(c, 'video'), cor: const Color(0xFF47A524), letra: Colors.white),
        botao(T.verPro, () => Navigator.pop(c, 'pro'), cor: const Color(0xFFFFF3DC)),
        link(T.agoraNao, () => Navigator.pop(c)),
      ]),
    );
    if (escolha == 'pro') {
      await _mostrarPro();
      if (loja.pro.value) await web.runJavaScript('recarregar($i)');
    } else if (escolha == 'video') {
      final ganhou = await anuncios.video();
      if (ganhou == true) {
        await web.runJavaScript('recarregar($i)');
      } else if (ganhou == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(T.semVideo)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (saiu, _) async {
          if (saiu || abrindo) return;
          final r = await web.runJavaScriptReturningResult('voltar()');
          if ('$r'.contains('sair')) await SystemNavigator.pop();
        },
        child: abrindo
            ? const Abertura()
            : Scaffold(
                backgroundColor: const Color(0xFF2F6B2A),
                body: SafeArea(child: carregado ? WebViewWidget(controller: web) : const Center(child: CircularProgressIndicator())),
              ),
      );
}
