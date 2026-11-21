# Etapa 25 · Quota Free de Finanças

Base `93daa6080e36f27fe591990b1aef9aba82dfa3ea` na branch `refactor/launch-local-first-20261117`. Aplicam-se o protocolo permanente de armazenamento e a continuidade da etapa 24. A alteração limita apenas novas gravações de Finanças. O startup oficial, a configuração de distribuição e os perfis UID/P1 existentes foram preservados.

## Inventário e correção

| Ponto | Responsabilidade |
| --- | --- |
| `PlanLimits` e `QuotaService` | Free em 10 transações ativas. Premium mensal e anual mantêm transações ilimitadas. A matriz de teste fixa as demais quotas dos dois planos. |
| `planLimitsProvider` e `financeRepositoryProvider` | O fluxo autenticado existente consulta o plano no início da criação. O candidato Local-First continua em Free e a criação local não resolve provedores de Auth, Firestore, transporte ou Billing. |
| `FinanceRepository` | O `COUNT` das linhas ativas de `Transactions` e a inserção ocorrem dentro de `transactionWithSync`. A guarda executa antes do `INSERT`. A conexão Local-First usa a admissão local e não gera filhos da fila. O fluxo legado mantém o lançamento e seu item de fila na mesma transação. |
| Drift e schema | A tabela `Transactions` está declarada em `transaction_table.dart`. Finanças usa as operações Drift do `AppDatabase`, sem DAO financeiro separado. A quota conta `isDeleted=false` e independe dos filtros ou da paginação da tela. O schema ficou intacto. |
| `FinanceScreen` | O formulário envia uma solicitação por vez. A rejeição do repositório aparece no formulário com o limite aplicado. O stream continua responsável por leitura, filtros e totais. |
| `MarketRepository` e `MarketScreen` | A compra com despesa usa `FinanceRepository.addLocalExpense` dentro da transação que grava o recibo e arquiva os itens marcados. A recusa da quota preserva a seleção. É possível salvar um recibo sem despesa. |

Compras duplicadas para a mesma seleção, disputa entre uma criação manual e um checkout pela última vaga e falha SQL depois da tentativa de criar a despesa foram exercitadas em testes. Ao apagar uma despesa vinculada, o recibo e seus itens permanecem e o vínculo fica nulo. A gravação em uma linha existente foi testada diretamente no banco sintético com a quota cheia. Um formulário de edição de transação continua pendente na interface. A atualização de histórico pela sincronização legada preserva os registros recebidos, inclusive acima da quota, e o teste de downgrade verifica a recusa de novas criações sem apagar registros existentes.

## Commits de implementação

- `926f9bd7953aa0c096203650585492a1ad4ac7e4` · Política central de 10, guarda transacional, provider e retorno da interface.
- `7c97b4040fd43dadff5a765082d9707a85cd1414` · Regressões Flutter de Finanças, Mercado, Premium e atualização da prova de integração nativa.

## Flutter

| Execução | Aprovados | Falhas |
| --- | ---: | ---: |
| Base da etapa 24, Finanças e Mercado | 58 | 0 |
| Finanças e Mercado, revisão final | 62 | 0 |
| Regressão ampliada de módulos e quotas | 928 | 5 |
| Suíte completa | 2960 | 459 |

Os casos reprovados na regressão ampliada são cinco casos históricos de Hábitos e Estudos. Os casos reprovados na suíte completa têm os nomes registrados na etapa 23. Sem assinatura nova. A análise final `flutter analyze --no-pub` ficou limpa. A quota foi verificada com 18 criações concorrentes, das quais 10 entraram, uma disputa com Mercado pela última vaga e um fluxo Premium sintético com 12 criações. No downgrade do Premium, os registros anteriores e a fila ficaram iguais após a recusa. O teste de edição in-place, a exclusão repetida e a vaga única liberada também passaram.

## Android offline

O build Gradle `:app:assembleProfile --offline`, ABI x86_64, produziu o candidato `com.rafalacerda.lifeos` com SHA-256 `28616f51100011ed3891b85bfc7dbe010efe698b6410c776549b9650aabe1ae9`. O manifesto binário não solicita `INTERNET`. O APK foi instalado no AVD API 34 novo `LifeOSFinanceQuota25`, em modo avião e Wi-Fi desligado, com banco cifrado próprio e perfil sintético. O ensaio foi pela interface do APK real. O alvo de instrumentação atualizado foi coberto na análise estática e não recebeu um segundo APK.

- De 1 a 10, cada cadastro gravou uma despesa de R$ 1,00 e o total cumulativo apareceu na tela. A décima apareceu no histórico, com total de R$ 10,00.
- A 11ª tentativa manteve o formulário e exibiu “Você atingiu o limite de 10 transações do seu plano.” Após voltar, o total continuou em R$ 10,00 e a última despesa visível era a décima. A regressão do repositório comparou todas as linhas antes e depois dessa recusa.
- Com a quota cheia, o checkout com despesa foi recusado. A seleção permaneceu marcada e o histórico de compras ficou vazio. O checkout sem despesa gravou o recibo de R$ 4,75 e o total em Finanças permaneceu R$ 10,00.
- Após excluir a décima transação, surgiu uma única vaga. A segunda compra gerou uma despesa de R$ 2,50 e um recibo vinculado, com total de Finanças em R$ 11,50. O histórico mostrou exatamente um recibo de cada compra. Uma nova criação avulsa foi recusada com a quota cheia.
- Após reboot, a identidade e os hashes do armazenamento de chaves conferiram. A despesa vinculada e ambos os recibos reapareceram pela interface.

## Preservação e armazenamento

Foram verificados 670 hashes de preservação das rodadas anteriores, 29 arquivos do índice da etapa 24 e as 6 configurações oficiais protegidas. A versão original do protocolo foi arquivada com o SHA-256 da etapa 24. O backend independente permaneceu em `b316df4302e8ae88e5d17af01780d831c0896ab9`.

O espaço livre inicial em C: foi de 26,35 GB e a medição após a limpeza ficou em **25,27 GB**. Os processos de teste e o AVD foram encerrados antes da limpeza. A rodada descartou 4,839 arquivos nos dois diretórios dedicados de Gradle e Flutter, com ganho líquido nos lotes de 0,57 GB. Os caminhos individuais constam nos manifestos privados de descarte. O APK verificado, o AVD sintético, os logs e as provas únicas foram preservados. O SDK e os caches offline compartilhados foram reutilizados.

`FREE_FINANCE_QUOTA_10=PASS` no candidato API 34 e nas regressões Flutter. `FLUTTER_FULL_SUITE=FAIL` com as falhas históricas. `OFFICIAL_LOCAL_FIRST_STARTUP=BLOCKED`, `NO-GO` e `ROLLOUT=CLOSED`. O próximo bloqueio funcional é completar CRUD e validações nos módulos, incluindo a edição de transações pela interface, mantendo a custódia UID/P1 pendente antes de qualquer ativação do startup oficial.
