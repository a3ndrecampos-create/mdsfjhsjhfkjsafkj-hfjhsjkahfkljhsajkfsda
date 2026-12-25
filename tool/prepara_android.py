import os, re, shutil

def troca(arq, padrao, novo):
    t = open(arq).read()
    t2, n = re.subn(padrao, lambda m: novo, t, count=1)
    assert n == 1, f'nao achei {padrao} em {arq}'
    open(arq, 'w').write(t2)

def grava(arq, texto):
    os.makedirs(os.path.dirname(arq), exist_ok=True)
    open(arq, 'w').write(texto)

M = 'android/app/src/main/AndroidManifest.xml'
app_id = os.environ.get('ADMOB_APP_ID', '').strip()
if not re.fullmatch(r'ca-app-pub-\d{16}~\d{10}', app_id):  # ID errado fecha o app ao abrir
    app_id = 'ca-app-pub-3940256099942544~3347511713'
troca(M, r'android:label="[^"]*"', 'android:label="Porquinho Desafio" android:allowBackup="false"')
troca(M, r'<application', '<uses-permission android:name="android.permission.INTERNET"/>\n    <application')
troca(M, r'</application>', f'<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="{app_id}"/>\n    </application>')

G = 'android/app/build.gradle.kts'
troca(G, r'targetSdk = flutter\.targetSdkVersion', 'targetSdk = 36')
troca(G, r'signingConfig = signingConfigs\.getByName\("debug"\)',
      'signingConfig = signingConfigs.getByName(if (chaveArq.exists()) "release" else "debug")\n'
      # sem R8: a redução de código pode remover classes dos anúncios e fechar o app ao abrir
      '            isMinifyEnabled = false\n            isShrinkResources = false')
troca(G, r'android \{', '''val chaveArq = rootProject.file("key.properties")
val chave = Properties().apply { if (chaveArq.exists()) chaveArq.inputStream().use { load(it) } }

android {
    signingConfigs {
        create("release") {
            if (chaveArq.exists()) {
                storeFile = file(chave.getProperty("storeFile"))
                storePassword = chave.getProperty("storePassword")
                keyAlias = chave.getProperty("keyAlias")
                keyPassword = chave.getProperty("keyPassword")
            }
        }
    }''')
t = open(G).read()
open(G, 'w').write('import java.util.Properties\n' + t)

R = 'android/app/src/main/res'
shutil.copytree('android_res', R, dirs_exist_ok=True)
fundo = '<layer-list xmlns:android="http://schemas.android.com/apk/res/android"><item><color android:color="#0080FB"/></item></layer-list>\n'
for d in ('drawable', 'drawable-v21'):
    grava(f'{R}/{d}/launch_background.xml', fundo)
for d, pai in (('values-v31', 'Light'), ('values-night-v31', 'Black')):
    grava(f'{R}/{d}/styles.xml', f'''<resources>
  <style name="LaunchTheme" parent="@android:style/Theme.{pai}.NoTitleBar">
    <item name="android:windowSplashScreenBackground">#0080FB</item>
    <item name="android:windowSplashScreenAnimatedIcon">@mipmap/ic_launcher</item>
  </style>
</resources>
''')
