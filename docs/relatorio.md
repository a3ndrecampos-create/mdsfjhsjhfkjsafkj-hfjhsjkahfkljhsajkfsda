# Porquinhos no Celeiro: relatório (25/12/2026)

## 1. O produto e onde falha
Quebra-cabeça em HTML: tocar nos bichos para saírem do tabuleiro e voltarem ao celeiro. 3 dificuldades de 60 fases, mapa, estrelas, moedas, combo, fases com tempo e 3 botões (Virar, OVNI, Misturar; 10 usos cada, +1 por 30 moedas).
Falhas para app: sem anúncios, compras, abertura ou botão voltar do Android; progresso só no aparelho.

## 2. Proposta
Nomes: Porquinhos no Celeiro, Volta pro Celeiro, Fazenda do Pipoca (disponibilidade não verificada).
Diferenciais: offline, visual próprio, três dificuldades.
MVP: jogo atual, abertura, intersticial a cada 3 fases vencidas, vídeo premiado para recarregar botão, Plano Pro, restaurar compra.
Depois: recompensa diária, salvar na nuvem, novas etapas.

## 3. Telas e visual
Abertura > Pop-up Pro (toda abertura sem Pro) > História/Mapa > Fase > Resultado. Oferta de recarga sobre a fase.
Cores: #2f6b2a, #5c3a20, #c94d22, #ffd35a. Fonte: Baloo 2. Tema único (o jogo é sempre colorido); variante escura fica a decidir.

## 4. Arquitetura
Flutter com o HTML atual em WebView (arquivo local), ponte JavaScript para anúncios e compras. google_mobile_ads (IDs de TESTE), consentimento UMP, in_app_purchase. Sem login e sem servidor.
Custos: conta Google Play (taxa única de US$ 25). Sem servidor, há risco de fraude na compra.

## 5. Segurança, LGPD e riscos
Declarar os dados coletados pelo SDK de anúncios e publicar política de privacidade.
Visual de fazenda pode ser visto como infantil: se o público incluir crianças, vale a política Famílias. Sugestão: declarar 13+ e revisar.
O pop-up precisa ter fechar claro, preço e que é pagamento único.
Sem internet não há vídeo: mostrar aviso e não dar a recompensa.

## 6. Monetização
Anúncios + Pro em compra única (sem assinatura), pelo Google Play Billing. Preço configurado pelo André no Play Console.

## 7. Play Store
- API 36 para apps novos: https://support.google.com/googleplay/android-developer/answer/11926878
- Billing Library 8+ (fonte secundária: https://ecorpit.com/google-play-billing-library-8-migration-deadline-2026/)
- Conta pessoal criada após 13/11/2023: teste fechado com 12 testadores por 14 dias seguidos: https://support.google.com/googleplay/android-developer/answer/14151465
- Páginas de 16 KB: conferir no build.
