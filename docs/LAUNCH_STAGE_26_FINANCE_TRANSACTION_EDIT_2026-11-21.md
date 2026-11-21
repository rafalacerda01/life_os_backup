# Etapa 26 · Edição segura de transações financeiras

Base `e2fad9364caccb46d6928a9f09314c8319f128a0`, branch `refactor/launch-local-first-20261117`. A edição fica disponível no runtime Local-First do candidato. O fluxo legado mantém o comportamento anterior. O startup oficial, o schema e os perfis existentes foram preservados.

## Implementação e política de Mercado

| Ponto | Contrato |
| --- | --- |
| Lista e formulário | A ação acessível de editar reutiliza o formulário e o visual de Finanças. Título, valor, tipo e categoria carregam os valores atuais. O cancelamento descarta as alterações não submetidas. |
| Provider e custódia | O snapshot da lista local transporta a identidade da mesma conexão que consultou as linhas. A abertura confere a identidade e a versão do registro. O ticket captura a admissão da conexão e da sessão para o salvamento posterior. |
| Escrita Drift | O repositório reutiliza as regras de validação da criação. A revalidação do registro e o `UPDATE` ocorrem na mesma transação, sob `LocalMutationGate`. A ausência do registro, um tombstone, mudança concorrente ou encerramento da sessão impedem o salvamento. |
| Identidade, data e quota | A gravação muda apenas os campos editáveis da linha ativa. ID, identificador existente, data e namespace são preservados. A edição não passa pela quota de criação, que segue em 10 linhas ativas para Free. |
| Derivações locais | Saldo, filtros, histórico e Analytics usam as reemissões do Drift. O editor Local-First não cria item de SyncQueue nem chama transporte. |
| Mercado | Uma despesa vinculada permite corrigir título e categoria. Valor e tipo ficam protegidos no formulário e no repositório, com nova verificação do vínculo dentro da escrita. O recibo original, seus itens e seu total continuam independentes e intactos. |

Commits locais de implementação e regressão. `58fe9663388f229cac8372b4ec0cb2a5cad17201` e `8a724aea7f127170d14d77f5779c4126f05782e9`.

## Flutter e integridade transacional

Os 67 testes focais de Finanças e Mercado passaram, e a análise estática ficou limpa. A suíte completa teve 2965 aprovações e 459 falhas. Os nomes e assinaturas reproduziram a etapa 25. O teste com dez lançamentos altera a décima linha, confirma saldo, totalizadores, filtros e reemissão no Analytics, verifica os IDs e a data e comprova uma nova recusa de criação. Os demais testes cobrem validação, edição concorrente obsoleta, exclusão concorrente, tombstone, proteção de owner e namespace e o bloqueio de valor ou tipo em despesa vinculada. As escritas Local-First preservaram a fila vazia.

## Android offline

O build `:app:assembleProfile --offline` produziu o candidato oficial x86_64 com SHA-256 `82df56c5926e05b8880f2b8ee040422d3d948497c73181e17d7ee5efa9de0e65`. O manifesto binário não pede `INTERNET`. O teste usou o AVD API 34 `LifeOSFinanceEdit26` em modo avião e Wi-Fi desligado, com um banco sintético novo e cabeçalho cifrado.

- Os dez lançamentos somaram R$ 13,75 em despesas. A décima linha preencheu o formulário com os valores existentes e depois passou a ser uma entrada de R$ 25,00 na categoria Trabalho. O saldo passou a R$ 12,25, com entradas de R$ 25,00 e saídas de R$ 12,75.
- O filtro de entradas e Trabalho exibiu a linha corrigida e manteve o total geral. Analytics local exibiu R$ 12,25. A tentativa de gravar valor zero foi recusada. Neste AVD, foi preciso rolar o formulário para ler a mensagem de validação. O cancelamento manteve a transação anterior e a 11ª criação continuou recusada.
- A despesa de Mercado permitiu corrigir o título e a categoria. O formulário manteve protegidos valor e tipo. O recibo único continuou com R$ 4,75, o mesmo item e o vínculo com Finanças. O saldo geral permaneceu em R$ 12,25.
- Após reabrir o processo e depois de um novo boot do Android, a transação corrigida e o recibo apareceram pela interface. A identidade e os hashes de chaves permaneceram iguais. O segundo usuário Android abriu um banco cifrado vazio com namespace independente. O primeiro manteve sua identidade e os hashes de chaves.

## Preservação e limpeza

Conferiram 670 hashes de preservação até a etapa 23, 29 da etapa 24, 83 da etapa 25 e as 6 configurações protegidas. O backend independente permaneceu em `b316df4302e8ae88e5d17af01780d831c0896ab9`.

O espaço livre em C: passou de **25,27 GB** para **26,76 GB**. Após terminar os consumidores, foram removidos 4.839 arquivos nos diretórios dedicados de Flutter e Gradle, com ganho físico de 0,57 GB nos dois lotes. Os manifestos privados registram os caminhos e as medições. O APK verificado, os AVDs, bancos, chaves e evidências foram mantidos. Para recompor a reserva, a alocação esparsa de um arquivo histórico de RAM totalmente zerado liberou mais 2,68 GB. O caminho, identificador NTFS, tamanho lógico e SHA-256 foram preservados. Os hashes dos arquivos vizinhos do AVD também conferiram.

`FINANCE_TRANSACTION_EDIT=PASS` na API 34 e nos testes focais. A suíte Flutter completa segue com falhas históricas. A próxima barreira de lançamento é homologar a custódia UID/P1, o backup e a restauração no APK de distribuição e completar a matriz funcional dos demais módulos. `OFFICIAL_LOCAL_FIRST_STARTUP=BLOCKED`, `NO-GO` e `ROLLOUT=CLOSED`.
