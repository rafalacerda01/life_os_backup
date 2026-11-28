# LIFE OS — Etapa 34

## Estabilização Local-First e homologação

**NO-GO · ROLLOUT=CLOSED** em 28/11/2026.

Branch `refactor/launch-local-first-20261117` a partir de `abd3f7bf1f419e12fe956301e2b82b7147f227b3`.
Revisão do código `36a010b7b2b97e6c3377e333bf09c4ad05b1f0dd`.

Etapa 33 com 50 PASS, 26 NOT_VERIFIED, 3 BLOCKED e 0 FAIL. Etapa 34 com 122 gates, 75 PASS, 44 NOT_VERIFIED, 3 BLOCKED e 0 FAIL.

## Alarmes e recuperação

Tarefas e Saúde podem recuperar uma ocorrência confirmada que venceu no mesmo dia e fuso há até 15 minutos. O ajuste de relógio ou fuso recalcula a próxima data. Ocorrências pendentes de confirmação, expiradas ou fora da janela são substituídas pela programação elegível. Depois do consumo persistido, uma falha de postagem gera evento operacional sem dados do lembrete. A ocorrência consumida segue encerrada para evitar duplicação. Uma interrupção entre persistência e postagem pode perder a notificação dessa ocorrência.

O fixture usa o journal Kotlin da rodada, PendingIntent e AlarmManager reais, em pacote sintético dedicado. A sua Activity e as decisões de recuperação da bancada são isoladas. A fila pendente do Android é examinada antes e depois dos cortes. O Release usa o fluxo integral de admissão, geração, namespace e privacidade.

- API 28 com 9 registros de cenários. record, intent, accepted, confirmation, edit, cancel, consumed, delivery, missedOccurrencePolicy.
- API 34 com 9 registros de cenários. record, intent, accepted, confirmation, edit, cancel, consumed, delivery, missedOccurrencePolicy.

## Home, projeções e saldo

A Home oficial usa o nome seguro do perfil e o relógio local para saudação e data. O Dashboard recebe tarefas, progresso e fila de Estudos, água e humor, meta de hidratação, medicamentos vigentes e transações ativas do SQLite. Hábitos concluídos no dia e próxima prova vêm dos streams de Hábitos e Estudos. Metas, sessões de Foco, Check-in, receitas e despesas isoladas não ganharam cards novos. Os recibos do Mercado contribuem para o saldo quando há lançamento efetivo em Finanças.

Produtividade combina 70% de tarefas e 30% de estudo quando ambos estão disponíveis. Um único domínio de produtividade usa seu próprio percentual. Saúde usa até 50 pontos de água e 50 de humor. O humor Radiante, Focado, Neutro, Cansado e Estressado contribui com 50, 40, 30, 20 e 10 pontos. Quando apenas uma das fontes está disponível, ela é reescalada para 100. Finanças usa saldo dividido pelo total de receitas, com limites de 0 a 100. A pontuação geral é a média dos domínios com dados. Nenhum cálculo usa informações do Ciclo.

Home, Finanças e o card do Mercado aplicam a mesma soma em centavos às transações do ledger local. Valores de itens e recibos entram no saldo somente por transação financeira persistida. Tipos legados fora do ledger permanecem excluídos. O card exibe saldo negativo e distingue carregamento, ledger vazio e indisponibilidade. O subtotal marcado é identificado como estimativa.

O cálculo da Home invalida sua projeção quando volta ao primeiro plano. Mudanças observadas de dia ou fuso renovam fontes dependentes de calendário. Uma prova marcada para hoje permanece elegível depois da meia-noite do dia da prova. Uma falha de processamento abre o estado de tentativa novamente sem exibir modelo zerado.

## Splash Cosmic Dawn e inicialização

A Cosmic Dawn usa o logo original, quatro atmosferas pelo relógio local, horizonte, dois anéis e partículas discretas. A animação pausa no segundo plano, respeita a solicitação de movimento reduzido e sai quando a sessão está efetivamente pronta. O tema de arranque Android e o Flutter usam #070B14. O Release conserva admissão anterior ao Dart e FLAG_SECURE.

Foram registradas 4 amostras no renderizador Flutter com Roboto local. A seção Android tem alcance próprio para o APK e suas superfícies protegidas.

## Mercado e benchmark Android

A lista está em um único scroll com construção preguiçosa. Histórico e gráfico só observam suas consultas na aba selecionada e o direito Premium continua separado do acabamento e do saldo. A barra de progresso mantém 250 ms com animações habilitadas.

| Medição | Etapa 33 API 34 | Etapa 34 API 34 | Etapa 34 API 28 |
| --- | ---: | ---: | ---: |
| Abertura inicial em ms | 1686,567 | 1186,361 | 457,417 |
| Troca de lista em ms | 2443,937 | 2264,405 | 955,814 |
| Leitura em ms | 2,941 | 9,073 | 1,741 |
| Reordenação persistida em ms | 15,248 | 27,922 | 4,401 |
| Agregação mensal em ms | 5,724 | 6,000 | 1,446 |
| Histórico em ms | 198,092 | 444,366 | 393,619 |
| Dados do gráfico em ms | 145,728 | 433,966 | 388,144 |
| Barra visível em ms | 87,966 | 151,628 | 218,388 |
| P95 de quadro em ms | 1269,257 | 213,440 | 15,288 |
| Quadros | 40 | 34 | 39 |
| Quadros acima de 16,67 ms | 19 | 33 | 1 |
| RSS inicial em bytes | 201.891.840 | 206.553.088 | 194.838.528 |
| RSS final em bytes | 236.216.320 | 231.022.592 | 216.383.488 |

| API | Amostra após aquecimento | Contagem | Mediana em ms | P95 em ms |
| --- | --- | ---: | ---: | ---: |
| 28 | Gestos | 4 | 485.226 | 522.549 |
| 28 | Quadro total | 39 | 9.443 | 15.288 |
| 28 | Build | 39 | 1.017 | 5.861 |
| 28 | Raster | 39 | 5.141 | 6.292 |
| 34 | Gestos | 4 | 869.284 | 1055.196 |
| 34 | Quadro total | 34 | 29.241 | 213.440 |
| 34 | Build | 34 | 1.953 | 115.766 |
| 34 | Raster | 34 | 17.406 | 143.589 |

O benchmark da API 28 foi concluído no usuário sintético dedicado após o bloqueio de tela do usuário principal do AVD.
A coleta usou a depuração do emulador para ler exclusivamente o JSON de métricas do pacote sintético debuggable. O Release ficou fora dessa leitura.

- API 28 no perfil sintético isolado. As três telas chegaram a −R$ 12,37 após a compra vinculada. A compra sem lançamento manteve R$ 0,00.
- API 34 no perfil sintético isolado. As três telas chegaram a −R$ 12,37 após a compra vinculada. A compra sem lançamento manteve R$ 0,00.

O Profile usa direito sintético e AVD x86_64 em modo avião. Na Etapa 34, os quadros foram coletados após aquecimento. As condições do host e a janela de amostragem variaram entre etapas, o que limita a comparação de velocidade e fluidez. O APK oficial mantém a autoridade Free.

## Perfil, ajustes e privacidade

| Controle | Comportamento e alcance |
| --- | --- |
| Nome de exibição | Perfil cifrado. As duas APIs exibiram o nome após o primeiro acesso sintético no v11. A auditoria das demais alterações de nome consta das pendências. |
| Bloqueio do app | Credencial do Android com ativação e desativação explícitas. Ciclo tem autoridade independente. |
| Lembrete de Tarefas | Agendamento local e remoção. Mudanças de relógio, permissões e janela vencida constam da matriz. |
| Planos | Comparação derivada de PlanLimits. Contratação e restauração indisponíveis. |
| Privacidade e dados | Informações locais. O atalho exige confirmação e abre a página do Life OS nos Ajustes do Android. |
| Exclusão | Ação de limpeza pertence ao Android e tem escopo do usuário selecionado. Inspeção de resíduos privados fica fora do Release não depurável. |
| Carregamento e recuperação | O perfil mostra carregamento até ler preferências. Tentar novamente invalida a leitura após erro. O inventário inclui cancelamento dos diálogos e retorno ao primeiro plano. |

Ciclo conserva FLAG_SECURE, notificações genéricas SECRET, proteção independente, dados locais e ausência no Dashboard. As provas anteriores de logs, recents e amostra escura continuam vinculadas ao v10. Clipboard completo, espelhamento, biometria física e resistência a todos os fluxos seguem na matriz.

Na API 34, em usuário novo e descartável, a verificação observou o cancelamento da confirmação e a abertura da página do Life OS, o retorno de sucesso da limpeza pelo gerenciador de pacotes Android, o retorno às boas-vindas, um novo perfil funcional com o registro anterior ausente, a reabertura e preservação do outro usuário sintético.

## APK e Android

APK Release v11 com 54.093.941 bytes e SHA-256 `CD8F9954A20CE8C727FEDD8EF21C5DD5689304E2D56157121BCA6DAF1CD90110`.
Release v10 de referência com 53.962.813 bytes. O v11 acrescentou 131.128 bytes.
Certificado de laboratório SHA-256 `703357B8F310F7D06E21336EF1727580E98A0112A42795623D2D186D11554373`.

Auditoria de pacote, R8, manifesto, ABI ARM64/x86_64 e alinhamento estático de 16 KiB concluída. A execução em kernel de 16 KiB permanece pendente.

Os AVDs das APIs 28 e 34 usam páginas de 4 KiB.

| API | Ação | Mediana Activity | Mediana Dart até sessão | Estado |
| --- | --- | ---: | ---: | --- |
| 28 | startup_v10 | — | — | NOT_VERIFIED |
| 28 | upgrade_admitted_v11 | — | — | PASS |
| 28 | startup_v11 | — | — | NOT_VERIFIED |
| 28 | warm_v11 | — | — | PASS |
| 28 | v11_market_and_dashboard | — | — | NOT_VERIFIED |
| 28 | v11_fresh_onboarding | — | — | PASS |
| 34 | startup_v10 | 10214 ms | 8130 ms | PASS |
| 34 | upgrade_admitted_v11 | — | — | PASS |
| 34 | startup_v11 | 2011 ms | 1314 ms | PASS |
| 34 | warm_v11 | — | — | PASS |
| 34 | v11_market_and_dashboard | — | — | PASS |
| 34 | v11_fresh_onboarding | — | — | PASS |

Activity e sessão Dart são marcos distintos. As três amostras frias completas por versão na API 34 ocorreram sob cargas diferentes. A temporização do primeiro quadro Flutter permanece aberta. Na API 28, a tentativa fria com o v10 expirou.

## Testes Flutter e falhas históricas

Suíte final com 3002 aprovações e 459 falhas. Novas 0, alterações de assinatura 0 e resolvidas 0.

Inventário de 459 falhas históricas preservado. As 54 ocorrências de componentes compartilhados estão ligadas ao arquivo de origem, família de falha e área de cobertura local na matriz privada. A sincronização remota continua fora do runtime oficial. A tabela abaixo conserva as ocorrências aplicáveis para revisão.

| Componente | Ocorrências | Área de cobertura local |
| --- | ---: | --- |
| coordenador de sincronização | 15 | `test/tools/local_native_storage_recovery/` |
| repositório de hábitos | 1 | `test/features/habits/` |
| repositório compartilhado de notificações | 34 | `test/features/notifications/` |
| repositório de estudos | 4 | `test/features/study/` |

## Custódia e referências

A limpeza pré-build descartou 48 cópias nativas regeneráveis. O espaço livre passou de 27.899.441.152 para 30.264.512.512 bytes.

O lote final mediu 20.959.010.816 bytes antes da limpeza e 23.729.111.040 depois. Overlays e bancos sintéticos em uso foram preservados.

A aferição posterior registrou 25.039.839.232 bytes livres. A margem ficou abaixo de 30 GB.

Revisões de código desta etapa `79fcdb735a08e9cde224a2c909270b3d8fc33786`, `9668de8d2dac3eeea0ff668bc8c15f56bf1a850b`, `36a010b7b2b97e6c3377e333bf09c4ad05b1f0dd`.

A sincronização conferiu o código `36a010b7b2b97e6c3377e333bf09c4ad05b1f0dd` na branch de desenvolvimento do GitHub, com `main` em `7b5c5ad98dab88fba370326de269ad2575bac19c` e a branch do backend em `b316df4302e8ae88e5d17af01780d831c0896ab9`.

A auditoria comparou o inventário do Release anterior. A branch de desenvolvimento é a única referência apta à sincronização. A conferência pós-push de GitHub e Vercel fica na continuidade.

## Matriz das 26 pendências de origem

| Gate anterior | Situação atual | Dependência |
| --- | --- | --- |
| `MENSTRUAL_ACCESS_CONTROL` | NOT_VERIFIED | laboratório |
| `MENSTRUAL_PRIVACY_AUDIT` | NOT_VERIFIED | laboratório |
| `MENSTRUAL_DATA_DELETION` | NOT_VERIFIED | laboratório |
| `MENSTRUAL_SCREEN_PRIVACY` | NOT_VERIFIED | laboratório, dispositivo físico para a prova final |
| `MENSTRUAL_PREDICTION_INTEGRITY` | NOT_VERIFIED | laboratório |
| `MENSTRUAL_REMINDER_DELIVERY` | NOT_VERIFIED | laboratório |
| `MENSTRUAL_NOTIFICATION_PRIVACY` | NOT_VERIFIED | laboratório |
| `HEALTH_REMINDER_REGRESSION` | NOT_VERIFIED | laboratório, dispositivo físico para a prova final |
| `OFFICIAL_APP_FUNCTIONAL_MATRIX` | NOT_VERIFIED | laboratório |
| `LOCAL_DATA_RESILIENCE` | NOT_VERIFIED | laboratório |
| `LOCAL_DATA_PERSISTENCE` | NOT_VERIFIED | laboratório |
| `HOME_ANALYTICS_INTEGRITY` | NOT_VERIFIED | laboratório |
| `MENSTRUAL_CYCLE_CONFIGURATION` | NOT_VERIFIED | laboratório |
| `HEALTH_FULL_LOCAL_FUNCTIONALITY` | NOT_VERIFIED | laboratório |
| `MENSTRUAL_HISTORY_STATISTICS` | NOT_VERIFIED | laboratório |
| `HABITS_FULL_CRUD` | NOT_VERIFIED | laboratório |
| `CONTRACEPTIVE_TRACKING` | NOT_VERIFIED | laboratório |
| `MENSTRUAL_FLOW_SYMPTOMS_MOOD` | NOT_VERIFIED | laboratório |
| `GOALS_FULL_CRUD` | NOT_VERIFIED | laboratório |
| `ANDROID_ALARM_INTERRUPTION_RECOVERY` | NOT_VERIFIED | laboratório |
| `LOCAL_PROFILE_DELETION` | NOT_VERIFIED | laboratório, acionamento explícito nos Ajustes do Android do perfil sintético |
| `SPLASH_SCREEN_INTEGRITY` | NOT_VERIFIED | laboratório, dispositivo físico para a prova final |
| `SETTINGS_FULL_FUNCTIONALITY` | NOT_VERIFIED | laboratório |
| `SETTINGS_SECURITY_INTEGRITY` | NOT_VERIFIED | laboratório, dispositivo físico para a prova final |
| `APP_VISUAL_CONSISTENCY` | NOT_VERIFIED | laboratório, dispositivo físico para a prova final |
| `APP_ACCESSIBILITY` | NOT_VERIFIED | laboratório, dispositivo físico para a prova final |

## Gates

| Gate | Estado | Evidência |
| --- | --- | --- |
| `MENSTRUAL_ACCESS_CONTROL` | NOT_VERIFIED | Evidência vinculada à Etapa 33. A prova API 34 da Etapa 32 permanece válida para seu APK. O Release v10 ainda exige fechar todos os passos do PIN na API 28. |
| `MENSTRUAL_PHYSICAL_BIOMETRIC_SECURITY` | BLOCKED | Evidência vinculada à Etapa 33. Sem sensor físico autorizado no inventário. PIN tem evidência independente. |
| `MENSTRUAL_PRIVACY_AUDIT` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Resultado dos marcadores em clipboard, logs, falhas, Recents, Intents, alarmes e notificações está na matriz. Cache privado, arquivos temporários, WAL e SHM do Release ficaram fora do alcance de run-as. |
| `MENSTRUAL_ENCRYPTION` | PASS | Evidência vinculada à Etapa 33. Busca do marcador em pacote Profile cifrado antes da migração, revisão do Release e retenção em atualização nas APIs registradas. |
| `MENSTRUAL_DATA_DELETION` | NOT_VERIFIED | Evidência vinculada à Etapa 33. A Etapa 32 comprovou exclusão lógica após reboot. A Etapa 33 altera a confirmação e o cancelamento nativos, com regressões anotadas na matriz. A inspeção de resíduos do Release permanece limitada. |
| `MENSTRUAL_SCREEN_PRIVACY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. FLAG_SECURE preservado. Os resultados da gravação, dos pixels e de Recents são descritos na matriz. Espelhamento em hardware permanece pendente. |
| `MENSTRUAL_ZERO_REMOTE_TRANSMISSION` | PASS | Evidência vinculada à Etapa 33. Manifesto Release sem rede ou componentes remotos proibidos. Repositório opera com banco local. |
| `MENSTRUAL_PREDICTION_INTEGRITY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Domínio cobre datas civis, irregularidade, ano bissexto, dados insuficientes e desatualizados. Matriz Android de timezone, alteração e exclusão pendente. |
| `MENSTRUAL_FERTILITY_ESTIMATE_SAFETY` | PASS | Evidência vinculada à Etapa 33. Critérios conservadores testados no domínio e aviso no fluxo. As estimativas ficam indisponíveis com anticoncepcional ativo ou dados insuficientes. |
| `MENSTRUAL_REMINDER_DELIVERY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Entregas do v9 preservadas como evidência anterior. Os resultados de reagendamento, entrega e recorrência do v10 estão na matriz. |
| `MENSTRUAL_NOTIFICATION_PRIVACY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Texto e visibilidade preservados no código. A evidência de entrega do v10 está na matriz. |
| `MENSTRUAL_OFFLINE_FUNCTIONALITY` | PASS | Evidência vinculada à Etapa 33. Acompanhamento e leitura do histórico sintético após atualização com as duas APIs offline. |
| `MARKET_FREE_LIST_LIMIT_10` | PASS | Evidência vinculada à Etapa 33. Décima lista aceita, décima primeira recusada. A lista original conta como primeira. |
| `MARKET_PREMIUM_LIST_LIMIT_50` | PASS | Evidência vinculada à Etapa 33. Quinquagésima aceita, quinquagésima primeira recusada com Premium sintético em teste. |
| `MARKET_ITEMS_PER_LIST_LIMIT_50` | PASS | Evidência vinculada à Etapa 33. 50ª linha de produto aceita. 51ª recusada. Alterar quantidade em unidades não consome nova vaga. |
| `MARKET_MULTIPLE_LISTS` | PASS | Evidência vinculada à Etapa 33. Persistência e isolamento por lista testados no repositório na capacidade máxima. |
| `MARKET_CONCURRENT_QUOTA_INTEGRITY` | PASS | Evidência vinculada à Etapa 33. Concorrência pela última vaga e limites transacionais no repositório. |
| `MARKET_FREE_HISTORY_RESTRICTION` | PASS | Evidência vinculada à Etapa 33. Repositório recusa consultar o histórico detalhado. Os recibos internos permanecem. |
| `MARKET_FREE_CHART_RESTRICTION` | PASS | Evidência vinculada à Etapa 33. Repositório recusa gerar o relatório com direito Free. |
| `MARKET_PREMIUM_HISTORY` | PASS | Evidência vinculada à Etapa 33. Histórico de recibos acessível com direito sintético. Inclui compras Free preservadas. |
| `MARKET_PREMIUM_MONTHLY_CHARTS` | PASS | Evidência vinculada à Etapa 33. Renderização Android com direito sintético e agregação conferida. |
| `MARKET_MONTHLY_AGGREGATION_INTEGRITY` | PASS | Evidência vinculada à Etapa 33. Valores de recibos confirmados, meses sem compras, média, mês anterior zero e contagem única cobertos em Flutter. |
| `MARKET_DOWNGRADE_DATA_PRESERVATION` | PASS | Evidência vinculada à Etapa 33. Limites, seleção de dez listas utilizáveis, leitura das excedentes, exclusão voluntária e preservação de vínculos testados. |
| `MARKET_PREMIUM_REACTIVATION` | PASS | Evidência vinculada à Etapa 33. Reativação sintética restaura acesso e histórico sem duplicação. |
| `MARKET_FINANCE_INTEGRITY` | PASS | Evidência vinculada à Etapa 33. Checkout atômico, concorrência, limite de dez transações e recibos preservados pelos testes focais. |
| `MARKET_MAX_CAPACITY_PERFORMANCE` | PASS | Benchmark Android atualizado com latência, memória e quadros. A matriz distingue medição e meta de fluidez. |
| `MARKET_SHARE_PRIVACY` | PASS | Evidência vinculada à Etapa 33. O snapshot vem só do Mercado. Abertura de chooser Android e procura de marcadores do Ciclo constam da matriz. |
| `HEALTH_REMINDER_REGRESSION` | NOT_VERIFIED | O código preserva recorrência e privacidade genérica. Falta concluir a matriz integrada do Release para Tarefas, medicamentos, Ciclo e anticoncepcional. |
| `OFFICIAL_APP_FUNCTIONAL_MATRIX` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Os módulos e controles revisados constam da matriz. Algumas lacunas de interface, alarmes e recorrência ainda estão abertas. |
| `SQLITE_ATOMICITY` | PASS | Evidência vinculada à Etapa 33. Interrupção determinística antes e depois da publicação WAL, com recuperação atômica e sem duplicação no SQLite3MC de laboratório. |
| `LOCAL_DATA_RESILIENCE` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Motor SQLite3MC no Android e atualização do aplicativo comprovados no escopo descrito. Falta interromper checkout e Saúde pelo fluxo completo do APK e inspecionar a custódia real. |
| `RELEASE_NON_DEBUGGABLE` | PASS | APK v11 e manifesto auditados com R8, ABI, rede e alinhamento ELF/APK. |
| `PHYSICAL_ANDROID_QUALIFICATION` | BLOCKED | Inventário ADB sem uso de aparelho físico autorizado. |
| `FLUTTER_LOCAL_FIRST_REGRESSIONS` | PASS | Focais e comparação completa sem novas assinaturas. |
| `FREE_PREMIUM_QUOTA_INTEGRITY` | PASS | Evidência vinculada à Etapa 33. Cotas, autoridade Free oficial, simulação de expiração e preservação de dados validadas no repositório. |
| `OWNER_SYNTHETIC_TEST_READINESS` | PASS | Artefato v11 auditado e admitido nas duas APIs para dados sintéticos, com roteiro físico. |
| `OWNER_REAL_DATA_TEST_READINESS` | BLOCKED | A privacidade e a homologação física ainda contêm lacunas críticas. |
| `STORAGE_CLEANUP` | PASS | Intermediários regeneráveis descartados com inventário, caminho e espaço físico medido. |
| `GITHUB_SYNC` | PASS | A branch autorizada foi sincronizada e verificada. |
| `MARKET_REORDER` | PASS | Evidência vinculada à Etapa 33. Testes de reordenação e isolamento da lista com cota cheia no domínio. |
| `MARKET_SHARE` | PASS | Evidência vinculada à Etapa 33. O snapshot vem só do Mercado. Abertura de chooser Android e procura de marcadores do Ciclo constam da matriz. |
| `STUDY_FULL_CRUD` | PASS | Evidência vinculada à Etapa 33. As duas APIs validaram edição de disciplina e flashcard, preservação da revisão, reabertura e exclusão. |
| `LOCAL_DATA_PERSISTENCE` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Reabertura do perfil, atualização e retenção dos canários conforme a matriz. Evidências do motor isolado não equivalem a todos os módulos no APK. |
| `HOME_ANALYTICS_INTEGRITY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Cobertura Android integrada de Início e Analytics permanece parcial. |
| `CHECKIN_INTEGRITY` | PASS | Evidência vinculada à Etapa 33. As duas APIs comprovaram registro, atualização sem duplicação, reabertura, histórico e exclusão. |
| `MENSTRUAL_CALENDAR` | PASS | Evidência vinculada à Etapa 33. Legenda distingue registros de estimativas. A matriz delimita o calendário observado no APK. |
| `FINANCE_FREE_QUOTA_10` | PASS | Evidência vinculada à Etapa 33. Limite ativo de dez e integração com Mercado passaram nos testes focais. |
| `MENSTRUAL_CYCLE_CONFIGURATION` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Parâmetros, retorno das configurações e recorrência. A validação ponta a ponta nas duas APIs segue incompleta. |
| `HEALTH_FULL_LOCAL_FUNCTIONALITY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. CRUD, hidratação, medicamentos e históricos. A validação ponta a ponta nas duas APIs segue incompleta. |
| `FOCUS_API28_API34` | PASS | Evidência vinculada à Etapa 33. As duas APIs comprovaram pausa, retomada, redefinição, cancelamento, conclusão e histórico após reabertura. API 28 usou o registro de recuperação da observação de conclusão. |
| `MENSTRUAL_HISTORY_STATISTICS` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Histórico e recálculo das médias. A validação ponta a ponta nas duas APIs segue incompleta. |
| `HABITS_FULL_CRUD` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Histórico por período, quotas e reabertura após cold boot. A validação ponta a ponta nas duas APIs segue incompleta. |
| `FLUTTER_REGRESSIONS` | PASS | Comparação completa com a Etapa 33 no SHA final do código. |
| `CONTRACEPTIVE_TRACKING` | NOT_VERIFIED | Evidência vinculada à Etapa 33. A interface e o armazenamento permanecem locais. Agendamento com o Ciclo e avisos nativos são registrados na matriz. |
| `MENSTRUAL_FLOW_SYMPTOMS_MOOD` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Edição, exclusão e histórico dos registros. A validação ponta a ponta nas duas APIs segue incompleta. |
| `GOALS_FULL_CRUD` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Edição, progresso, mudança de período e cold boot. A validação ponta a ponta nas duas APIs segue incompleta. |
| `ANDROID_SQLITE_ATOMICITY` | PASS | Evidência vinculada à Etapa 33. Nas duas APIs, SQLite3MC idêntico ao do v10 interrompido antes do commit e após o WAL, com grupos sintéticos de Mercado/Finanças e Saúde. Rollback ou recuperação integral, sem duplicação e com integridade. |
| `ANDROID_ALARM_INTERRUPTION_RECOVERY` | NOT_VERIFIED | O fixture com AlarmManager real usa o journal de produção. Faltam os cortes determinísticos nos fluxos integrados do Release. |
| `ANDROID_ALARM_CONFIRMATION_INTEGRITY` | PASS | Evidência vinculada à Etapa 33. O código só confirma após o retorno do AlarmManager e a gravação da fase. Interrupções com PendingIntent simulado não tiveram confirmação. As duas APIs migraram e confirmaram o alarme do v9 no Release. |
| `MARKET_PREMIUM_CHART_ANDROID_RENDER` | PASS | A barra mensal ficou visível no viewport do Profile sintético. O direito continua isolado. |
| `MARKET_ANDROID_MAX_CAPACITY` | PASS | APIs 28 e 34. 50 listas de 50 itens e banco cifrado no Profile isolado. |
| `RELEASE_FRESH_INSTALL_API28` | PASS | Evidência vinculada à Etapa 33. Instalação nova do v10 em usuário Android descartável da API 28, com admissão nativa e boas-vindas. A conclusão do perfil tem gate próprio. |
| `OWNER_PHYSICAL_TEST_PREPARATION` | PASS | Evidência vinculada à Etapa 33. Roteiro físico incluído, com SHA, verificação de certificado, dados sintéticos e perfis dedicados. |
| `LOCAL_PROFILE_CREATION` | PASS | Evidência vinculada à Etapa 33. Ambos os AVDs criaram o nome em um perfil local novo e abriram o painel após a confirmação. |
| `ONBOARDING_FULL_FLOW` | PASS | Evidência vinculada à Etapa 33. Boas-vindas, interrupção antes de confirmar, salvamento e reboot repetidos nas duas APIs. |
| `LOCAL_PROFILE_PERSISTENCE` | PASS | Evidência vinculada à Etapa 33. Nome e conclusão permaneceram após reboot nas duas APIs. A atualização do v9 preservou os registros anteriores e pulou as boas-vindas. |
| `LOCAL_PROFILE_DELETION` | NOT_VERIFIED | Evidência vinculada à Etapa 33. A exclusão integral disponível usa a limpeza no Android. A matriz registra a prova em perfil sintético. Identidade, chaves e resíduos privados não foram inspecionados no Release. |
| `SPLASH_SCREEN_INTEGRITY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Tema nativo escuro, ícone oficial e transição Dart ajustados. As duas fases nativa e Dart foram registradas. Falta avaliação visual completa de todos os estados e escalas no aparelho. |
| `SETTINGS_PREFERENCES_PERSISTENCE` | PASS | Evidência vinculada à Etapa 33. Nome e onboarding reabertos após reboot nas duas APIs. Os ajustes constam do inventário. |
| `SETTINGS_FULL_FUNCTIONALITY` | NOT_VERIFIED | Inventário de controles registrado. Alguns cenários Android de bloqueio, permissões e fonte ampliada permanecem abertos. |
| `SETTINGS_SECURITY_INTEGRITY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Bloqueio global coberto por Flutter e pela prova API 34 da Etapa 32. PIN e bloqueio do Ciclo no v10 constam da matriz. Biometria física segue aberta. |
| `PREMIUM_UI_CONSISTENCY` | PASS | Evidência vinculada à Etapa 33. Comparação informativa, com texto da versão e plano Free no Release das duas APIs. |
| `PREMIUM_PLAN_TEXT_ACCURACY` | PASS | Evidência vinculada à Etapa 33. Comparação derivada de PlanLimits. Análises avançadas identificadas como futuras. A tela informa contratação e restauração indisponíveis. |
| `PREMIUM_UNAVAILABLE_PURCHASE_SAFETY` | PASS | Evidência vinculada à Etapa 33. Manifesto sem Billing e tela informativa sem ação de compra ou restauração. Teste Flutter aprovado. |
| `LEGACY_UI_REFERENCE_REMOVAL` | PASS | Evidência vinculada à Etapa 33. Entradas oficiais inspecionadas em main.dart, Perfil, Mercado e Análises. As telas históricas de conta, compra e integrações ficam fora da navegação oficial. |
| `APP_VISUAL_CONSISTENCY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Tema escuro e textos atualizados. A inspeção de transições, proporções e todos os estados gráficos segue parcial nos emuladores. |
| `APP_ACCESSIBILITY` | NOT_VERIFIED | Evidência vinculada à Etapa 33. Escala e navegação dos controles na matriz. Falta completar a avaliação de acessibilidade. |
| `PRIVACY_TEXT_ACCURACY` | PASS | Evidência vinculada à Etapa 33. Avisos refletem armazenamento cifrado local, credencial Android e exclusão pelo sistema. Termos e política de lançamento identificados como documentos em revisão. |
| `OFFLINE_NAVIGATION_INTEGRITY` | PASS | Evidência vinculada à Etapa 33. Fluxos testados de painel, Perfil, Mercado, planos e privacidade foram executados com os AVDs offline. |
| `MARKET_UI_RESPONSIVENESS` | NOT_VERIFIED | O benchmark central separa banco e interface. A aprovação de fluidez depende da configuração estável e do ensaio representativo. |
| `MARKET_LAZY_INSIGHTS_LOADING` | PASS | APIs 28 e 34. O observer Riverpod confirmou zero inscrições Premium na lista, ativação sob demanda e descarte ao sair da aba nos ensaios aprovados. |
| `MARKET_FRAME_PERFORMANCE` | NOT_VERIFIED | A tabela informa P95, amostras e quadros acima de 16,67 ms. A amostra do AVD não sustenta aprovação de fluidez. |
| `MARKET_MEMORY_STABILITY` | NOT_VERIFIED | As amostras de RSS inicial e final descrevem a sessão. Falta ensaio prolongado de estabilização e retorno. |
| `NATIVE_REAL_ALARM_INTERRUPTION_RECOVERY` | PASS | APIs 28 e 34. APK sintético assinável com o journal compartilhado e AlarmManager real. Nove cenários registrados por API. |
| `NATIVE_ALARM_CANCELLATION_INTEGRITY` | PASS | Cancelamento pendente recuperado e operação retirada da fila ativa do Android nas duas APIs do pacote sintético. |
| `LOCAL_PROFILE_DELETION_ISOLATION` | NOT_VERIFIED | Os Ajustes do Android abrem por ação e confirmação explícitas. A Etapa 33 comprovou a volta às boas-vindas. Permanecem abertos identidade, callbacks, alarmes e preservação independente do outro usuário. |
| `HOME_REAL_DATA_ACCURACY` | NOT_VERIFIED | As fontes locais e as regras de cálculo foram revisadas. A comparação dos indicadores renderizados no Release com fixtures sintéticos segue parcial. |
| `HOME_DASHBOARD_CALCULATION_INTEGRITY` | PASS | Os focais preservaram pesos, casos sem dados e limites. O cálculo propaga entradas inválidas para a interface. |
| `HOME_FINANCIAL_PRECISION` | PASS | Drift sintético e os testes de centavos confirmaram saldo negativo e consistência da projeção com a autoridade financeira. |
| `HOME_REACTIVE_DATA_PROPAGATION` | NOT_VERIFIED | Os focais e o ledger cobrem reatividade local. A matriz Android de todos os módulos e retornos segue parcial. |
| `HOME_ERROR_STATE_INTEGRITY` | PASS | Falha de processamento propaga indisponibilidade. Ausência legítima e carga inicial têm estados próprios. |
| `HOME_DATE_ROLLOVER` | NOT_VERIFIED | O código recalcula dados da Home na virada e no retorno, incluindo provas no dia atual. Mudanças de mês e fuso no Release precisam de prova específica. |
| `HOME_ANIMATION_FLUIDITY` | NOT_VERIFIED | Os efeitos existentes foram mantidos. Faltam amostras Flutter específicas da Home no Release Android. |
| `HOME_MENSTRUAL_PRIVACY` | PASS | O Dashboard usa o resumo diário de água e humor, medicamentos e outras fontes gerais já existentes. O banco de Ciclo fica fora da projeção. |
| `SPLASH_NATIVE_VISUAL_INTEGRITY` | NOT_VERIFIED | Fundo nativo e Flutter compartilham #070B14. A prova gráfica do launcher com Android real nas duas APIs segue pendente. |
| `SPLASH_FLUTTER_ANIMATION` | PASS | A renderização Flutter e a retirada imediata da animação foram exercitadas. |
| `SPLASH_SECURE_STARTUP_TRANSITION` | PASS | Native admission precedeu Dart nas duas APIs do Release. Os cenários de recusa seguem vinculados à matriz anterior. |
| `SPLASH_REDUCED_MOTION` | NOT_VERIFIED | O widget repete os textos sem órbitas e com fonte ampliada em teste. A configuração real do Android nas duas APIs ainda requer prova independente. |
| `SPLASH_STARTUP_PERFORMANCE` | NOT_VERIFIED | O quadro comparativo ainda tem amostra ausente ou incompleta. |
| `SPLASH_COSMIC_DAWN_IMPLEMENTATION` | PASS | Widget oficial exercitado e quatro renderizações locais conferidas. |
| `SPLASH_ORIGINAL_BRAND_PRESERVATION` | PASS | Asset oficial local, com proporção preservada e luzes externas. |
| `SPLASH_PLANETARY_HORIZON` | PASS | Horizonte e halo desenhados no Flutter, observados nas quatro renderizações. |
| `SPLASH_NEON_ORBIT_ANIMATION` | PASS | Animador local altera somente as órbitas e pontos luminosos. O logo é estático durante o giro. |
| `SPLASH_ECLIPSE_LIGHTING` | PASS | Eclipse e iluminação adaptativa observados em renderização Flutter. |
| `SPLASH_STAR_PARTICLE_ANIMATION` | PASS | Estrelas e rastro discreto são efeitos limitados do mesmo controlador. |
| `SPLASH_TIME_ADAPTIVE_LIGHTING` | PASS | Quatro atmosferas locais verificadas por relógio injetado em testes. |
| `SPLASH_TIME_BOUNDARY_INTEGRITY` | NOT_VERIFIED | As quatro fronteiras e a meia-noite passaram no relógio de teste. Mudanças de fuso nas duas APIs permanecem abertas. |
| `SPLASH_NATIVE_FLUTTER_CONTINUITY` | NOT_VERIFIED | A arquitetura preserva o fundo compartilhado e a admissão. O registro contínuo da transição nativa permanece aberto. |
| `SPLASH_OFFLINE_FUNCTIONALITY` | PASS | Release inicializado nas duas APIs offline, com recursos locais em manifesto sem rede. |
| `SPLASH_NO_ARTIFICIAL_DELAY` | PASS | A conclusão efetiva troca o app diretamente. O teste conclui antes do fim da animação. |
| `SPLASH_FRAME_PERFORMANCE` | NOT_VERIFIED | A medição de Activity, admissão e sessão não individualiza quadros da Splash Flutter. |
| `SPLASH_MEMORY_STABILITY` | NOT_VERIFIED | O controlador foi descartado em teste Flutter. A série de memória específica da abertura ainda precisa de amostras Android. |
| `SPLASH_RESOURCE_DISPOSAL` | PASS | O teste remove a Splash durante a primeira fase. O controlador é descartado e pausado no segundo plano. |
| `SPLASH_HOME_TRANSITION_INTEGRITY` | NOT_VERIFIED | Admissão e Home são comprovadas nos fluxos registrados. Falta prova visual contínua antes e depois do bloqueio. |
| `MARKET_PREMIUM_VISUAL_REFINEMENT` | NOT_VERIFIED | Refinamento aplicado aos dois planos. A inspeção visual completa dos controles e os limites de captura do Release permanecem registrados. |
| `MARKET_FINANCIAL_BALANCE_ACCURACY` | PASS | O Release exibiu o mesmo saldo em centavos nas três telas nas duas APIs. Os focais conferiram valores independentes e saldo negativo no ledger sintético. |
| `MARKET_FINANCIAL_BALANCE_REACTIVITY` | PASS | A mesma tela do Mercado atualizou o saldo após o checkout vinculado nas duas APIs. Os testes focais exercitaram o stream do ledger e estados indisponíveis. |
| `MARKET_CHECKOUT_BALANCE_INTEGRITY` | PASS | Nas duas APIs, checkout sem vínculo manteve zero e o checkout registrado fez as três telas exibirem menos R$ 12,37. Os focais exercitaram a atomicidade e a cota Free. |
| `MARKET_HOME_FINANCE_CONSISTENCY` | PASS | O Release exibiu o mesmo saldo em centavos nas três telas nas duas APIs. Os focais conferiram valores independentes e saldo negativo no ledger sintético. |
| `MARKET_VISUAL_ACCESSIBILITY` | NOT_VERIFIED | O saldo e a lista podem rolar em telas curtas. Escala, legibilidade e foco nas duas APIs seguem em verificação. |
| `MARKET_HISTORY_VISUAL_INTEGRITY` | PASS | O Profile Android abriu o recibo confirmado com valor e chave persistidos. |
| `MARKET_CHART_VISUAL_INTEGRITY` | PASS | O Profile montou a barra mensal, com valor persistido e viewport confirmado. |

## Roteiro dependente de aparelho físico

1. Autorizar o dispositivo e o perfil dedicado. Conferir certificado e SHA-256. Usar dados sintéticos.
2. Medir cold boot, retorno, quadros da Splash e Home, memória e integridade da transição. Confirmar motion settings e fontes.
3. Exercitar PIN e biometria no bloqueio global e no Ciclo. Conferir captura, gravação, Recents e espelhamento.
4. Observar alarmes sob as políticas de bateria do fabricante. Confirmar relógio, fuso, revogação e reboot.
5. Qualificar o binário em aparelho com páginas de 16 KiB e fechar os fluxos de Mercado, Finanças e Saúde com dados sintéticos.
