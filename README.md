# Carteira: app Flutter

[![CI](https://github.com/gabrielmartins7/projeto-6-app-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/gabrielmartins7/projeto-6-app-flutter/actions/workflows/ci.yml)

App Android da [carteira digital](https://github.com/gabrielmartins7/projeto-4-carteira-digital), que funciona também sem internet. Projeto de estudo, com dados fictícios.

**Stack:** Flutter 3.47, Riverpod, go_router, dio, Drift (SQLite) e Firebase Cloud Messaging.

## O que o app precisa garantir

1. **Ninguém paga duas vezes.** A transferência é guardada no celular antes de sair, com uma chave que se repete em toda tentativa. Se a resposta se perder, a carteira reconhece a chave e não cobra de novo.
2. **Sem internet, o app continua útil.** O último saldo e o extrato ficam no celular, e as transferências esperam numa fila.
3. **O login não vaza nem atrapalha.** Os tokens ficam no cofre do Android. O de acesso vale 15 minutos, e o app o renova sozinho.

## Como funciona

- **Abrir a conta:** mostra o que está guardado, manda a fila e só então busca o saldo novo.
- **Token vencido:** o interceptor renova uma vez só, mesmo com vários pedidos juntos, e repete o pedido. Nunca usa o token de outra pessoa.
- **Dinheiro chegando:** a carteira publica o evento, o [serviço de notificações](https://github.com/gabrielmartins7/projeto-5-notificacoes-filas) manda o aviso pelo Firebase, e o app busca o saldo de novo. O aviso não traz valor nem nome.

## Como rodar

Precisa do Flutter 3.47, de um emulador ou celular Android e da carteira ligada na porta 8080.

```
flutter pub get
flutter run
```

| Para trocar | Use |
|---|---|
| O endereço da carteira | `--dart-define=API_URL=http://10.0.2.2:8080` |
| O endereço do serviço de avisos | `--dart-define=AVISOS_URL=http://10.0.2.2:8081` |

Os avisos precisam do `google-services.json` do **seu** projeto do Firebase em `android/app/`. Sem ele, o app funciona, mas sem avisos.

## Testes

```
flutter test
```

Não precisam de emulador nem da carteira: só a internet é falsa. O resto (interceptor, fila e banco) é o código de verdade.

## A esteira

Todo PR passa por três verificações: `segredos` procura senhas no histórico inteiro, `app` confere formato, análise, testes e código gerado, e `apk` gera o APK, que fica para baixar por 14 dias.

Depois do merge, o APK sai com a chave do app, se estes segredos existirem no GitHub:

| Segredo | O que é |
|---|---|
| `APP_CHAVE_BASE64` | o arquivo da chave que assina o APK, em Base64 |
| `APP_CHAVE_SENHA` | a senha dessa chave |
| `GOOGLE_SERVICES_JSON` | o conteúdo do `google-services.json` |

## Limites conhecidos

- A fila só é enviada com o app aberto.
- Transferência que está esperando não pode ser cancelada: talvez a carteira já a tenha pagado.
- Quem sai sem internet continua recebendo avisos naquele celular, até outra pessoa entrar.
- O APK aponta para o endereço do emulador, e nada usa HTTPS: não publique como está.
- Só Android.

## Pastas

- `lib/`: o app, uma pasta por assunto.
- `test/`: os testes, com as mesmas pastas.
- `exercicios/`: programas pequenos de Dart puro, que rodam no terminal com `dart run`.
