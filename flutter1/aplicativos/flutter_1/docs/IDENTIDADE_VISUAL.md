# Abertura e ícone Android

- Abertura nativa: fundo preto e escudo F, incluindo o SplashScreen do Android 12+.
- Splash Flutter: `lib/ui/splash_screen.dart`, com marca Digital Protect azul/ciano sobre preto piano, indicador de carregamento e opção de tentar novamente em caso de erro na leitura local.
- A inicialização ocorre durante a splash, exibida por pelo menos 3 segundos. Cadastro ou início abre conforme o estado salvo do usuário.
- Marca usada na splash: `assets/images/digital_protect_splash.png`, adaptada da referência fornecida. O arquivo anterior permanece preservado.
- Ícone Android adaptável: `android/app/src/main/res/drawable/ic_shield_foreground.xml`, com escudo prateado e F azul. Inclui versão monocromática para ícones temáticos do Android 13+.
- Ícones PNG para launchers antigos: `mipmap-mdpi` até `mipmap-xxxhdpi`. Para regenerar: `flutter test tools/branding_assets_test.dart`.
- Prévia do ícone: `assets/images/familyshield_icon.png`. Referência visual da splash: `test/goldens/splash.png`.

Os recursos são locais ao APK; a abertura não depende de internet.
