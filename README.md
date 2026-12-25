# Porquinhos no Celeiro

## Gerar o APK
1. Crie um repositório PRIVADO no GitHub e envie todo o conteúdo desta pasta para a branch `main` (inclusive `.github`).
2. Abra a aba Actions, espere o fluxo "Android" e baixe o arquivo em Artifacts.

Sem os 4 Secrets sai só o APK de teste. O AAB da Play Store exige a chave.

## Chave de assinatura (no seu computador)
    keytool -genkey -v -keystore upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
    base64 -w0 upload.jks > chave.txt
Guarde backup. Em Settings > Secrets and variables > Actions, cadastre os Secrets
KEYSTORE_BASE64, KEYSTORE_PASSWORD, KEY_ALIAS e KEY_PASSWORD.

## Anúncios reais
Cadastre as Variables ADMOB_APP_ID, ADMOB_INTER e ADMOB_REWARD. Sem elas o app usa IDs de TESTE:
não publique assim, e não clique nos seus próprios anúncios reais.

## Plano Pro
No Play Console: Monetizar > Produtos > produto único, ID `pro_sem_anuncios`, defina o preço e ative.
O preço só aparece em app instalado pela Play Store (teste interno ou fechado).
