import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// IDs de TESTE do Google. Os reais entram por --dart-define no build de produção.
const _inter = String.fromEnvironment('ADMOB_INTER', defaultValue: 'ca-app-pub-3940256099942544/1033173712');
const _premio = String.fromEnvironment('ADMOB_REWARD', defaultValue: 'ca-app-pub-3940256099942544/5224354917');

class Anuncios {
  InterstitialAd? _tela;
  RewardedAd? _video;
  bool _pronto = false;
  bool privacidadeNecessaria = false;

  Future<void> iniciar() async {
    final fim = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => fim.complete(true),
      (_) => fim.complete(false),
    );
    if (await fim.future.timeout(const Duration(seconds: 5), onTimeout: () => false)) {
      final form = Completer<void>();
      ConsentForm.loadAndShowConsentFormIfRequired((_) => form.complete());
      await form.future;
    }
    privacidadeNecessaria = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
    if (!await ConsentInformation.instance.canRequestAds()) return;
    await MobileAds.instance.initialize();
    _pronto = true;
    _carregarTela();
    _carregarVideo();
  }

  void abrirPrivacidade() => ConsentForm.showPrivacyOptionsForm((_) {});

  void _carregarTela() {
    if (!_pronto) return;
    InterstitialAd.load(
      adUnitId: _inter,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(onAdLoaded: (a) => _tela = a, onAdFailedToLoad: (_) => _tela = null),
    );
  }

  void _carregarVideo() {
    if (!_pronto) return;
    RewardedAd.load(
      adUnitId: _premio,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (a) => _video = a, onAdFailedToLoad: (_) => _video = null),
    );
  }

  /// Termina quando o anúncio fecha (ou na hora, se não houver anúncio).
  Future<void> telaCheia() {
    final ad = _tela;
    _tela = null;
    if (ad == null) {
      _carregarTela();
      return Future.value();
    }
    final fim = Completer<void>();
    void fechar(InterstitialAd a) {
      a.dispose();
      _carregarTela();
      fim.complete();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(onAdDismissedFullScreenContent: fechar, onAdFailedToShowFullScreenContent: (a, _) => fechar(a));
    ad.show();
    return fim.future;
  }

  /// true se ganhou o prêmio; null se não há vídeo.
  Future<bool?> video() {
    final ad = _video;
    _video = null;
    if (ad == null) {
      _carregarVideo();
      return Future.value(null);
    }
    var ganhou = false;
    final fim = Completer<bool?>();
    void fechar(RewardedAd a) {
      a.dispose();
      _carregarVideo();
      fim.complete(ganhou);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(onAdDismissedFullScreenContent: fechar, onAdFailedToShowFullScreenContent: (a, _) => fechar(a));
    ad.show(onUserEarnedReward: (_, _) => ganhou = true);
    return fim.future;
  }
}
