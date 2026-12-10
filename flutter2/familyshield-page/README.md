# Family Shield

Landing page responsiva criada com Flutter e Dart, inspirada nas referências
visuais do projeto. A página usa `modelos/logo.png`,
`modelos/shield.png` e `web/favicon.ico`. A seção “Sócios idealizadores” exibe
os participantes em ordem alfabética, com as fotos disponíveis em `modelos/`.
O formulário valida o e-mail e informa que o envio on-line ainda não está
integrado.

## Executar localmente

```sh
flutter pub get
flutter run -d chrome
```

## Gerar a versão Web

```sh
flutter build web
```

Os arquivos de produção são gerados em `build/web`.
