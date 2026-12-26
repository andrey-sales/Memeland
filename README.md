# MemeLand

[![MemeLand: memes animados em um só lugar](docs/thumbnail.png)](https://andrey-sales.github.io/Memeland/)

Aplicativo Flutter para descobrir e buscar memes animados.

Nasceu em 2020 como trabalho da disciplina de Multicamadas do curso de BSI, para praticar o padrão de projeto Bridge.

## O padrão Bridge no projeto

- `ApiRequest` é a abstração: faz a requisição e define como a resposta é lida. `GifListRequest` e `UserIdRequest` a especializam.
- `ApiFunction` é a implementação: descreve qual endpoint chamar. `SearchFunction` e `RandomIdFunction` são as variações.

Assim, novos endpoints e novos formatos de resposta podem ser criados de forma independente.
