# MemeLand

Aplicativo Flutter para descobrir e buscar memes animados com a API do [GIPHY](https://developers.giphy.com/).

Nasceu em 2020 como trabalho da disciplina de Multicamadas do curso de BSI, para praticar o padrão de projeto Bridge.

**Versão web:** https://andrey-sales.github.io/Memeland/

## Como rodar

Requer Flutter 3.50 ou mais recente.

1. Crie uma chave gratuita no [painel do GIPHY](https://developers.giphy.com/dashboard/).
2. Copie `env.example.json` para `env.json` e coloque a sua chave.
3. Rode o app:

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

## Testes

```bash
flutter test
```

## Pipeline

A `master` só recebe mudanças por pull request. Cada PR roda os testes e compila as versões web e Android. Depois do merge, a versão web é publicada no GitHub Pages.

O APK fica nos artefatos de cada execução, na aba [Actions](https://github.com/andrey-sales/Memeland/actions). A chave do GIPHY vem do secret `GIPHY_API_KEY` do repositório.

## O padrão Bridge no projeto

- `ApiRequest` é a abstração: faz a requisição e define como a resposta é lida. `GifListRequest` e `UserIdRequest` a especializam.
- `ApiFunction` é a implementação: descreve qual endpoint chamar. `SearchFunction` e `RandomIdFunction` são as variações.

Assim, novos endpoints e novos formatos de resposta podem ser criados de forma independente.
