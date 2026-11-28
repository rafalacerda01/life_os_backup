# LIFE OS — Etapa 33

## Homologação Android, alarmes e primeiro acesso

- Abertura em 27/11/2026 e fechamento em 28/11/2026, no horário de Brasília.
- Decisão **NO-GO** · **ROLLOUT=CLOSED**.
- Branch `refactor/launch-local-first-20261117`.
- Baseline local e remota `a64712a78b095bf09d94c0e90708e5a3205b8fe1`.
- Código usado para o APK `b831636e36fd1e33515283d4c75fa080bf7298ed`.
- Gates da Etapa 33 e herdados. 50 PASS · 26 NOT_VERIFIED · 3 BLOCKED · 0 FAIL.

## Alarmes nativos

O protocolo do registro sincroniza a intenção de armar antes de criar o PendingIntent e grava a confirmação depois que o AlarmManager retorna. A interface consulta a fase persistida, a ocorrência esperada e a disponibilidade atual. Uma falha registra uma fase distinta de uma aceitação. Cancelamento persistido invalida a ocorrência antiga, e a reconciliação termina o cancelamento sem reativá-la. O caminho de edição conserva o identificador opaco do lembrete e invalida o token da ocorrência substituída.

A admissão, a identidade e a geração continuam obrigatórias antes do worker nativo. O aplicativo recupera intentos de Tarefas e Saúde ao abrir, atualizar, reiniciar ou receber a mudança do relógio ou fuso pelo Android. A migração reconhece os registros v1 e exige confirmação nova. O protocolo registra consumo antes da tentativa de postar. A interrupção entre consumo e chamada de postagem pode perder aquela ocorrência. A aceitação da chamada pelo Android e a presença da notificação em ensaio são observações distintas.

Nos dois AVDs, os pontos exatos de interrupção da função de protocolo foram exercitados em processos Android separados. Um agendador simulado guardou a evidência da criação e aceitação sintéticas, e registrou a ocorrência recuperada após interrupção. O Release usa o AlarmManager real. Os resultados de entrega e cancelamento do APK estão na matriz.

## Primeiro acesso, Ajustes e Premium

Na primeira instalação admitida, o armazenamento seguro recebe a preferência de onboarding pendente. A tela pede apenas um nome opcional e explica a proteção local. A confirmação grava o nome e o estado de conclusão juntos. Uma instalação já admitida conserva as preferências v1 e segue para o Início. Um encerramento no formulário é distinto de uma interrupção da admissão inicial. A barreira nativa continua recusando a reabertura de um bootstrap incompleto sem prova suficiente.

| Ação ou informação | Implementação oficial | Persistência, funcionamento e dependências |
| --- | --- | --- |
| Boas-vindas e abrir o Life OS | Formulário local com nome opcional, validação e ação habilitada enquanto não grava | Preferência cifrada da instalação. Instalação nova, interrupção e reboot na matriz |
| Nome de exibição e Salvar | Diálogo de Perfil com validação e confirmação da gravação | SecureStorage por identidade local. Reabertura e reboot na matriz |
| Bloqueio do dispositivo e Desbloquear | Switch e barreira global. O Android confirma a credencial | Preferência persistente. Sessão é revogada em segundo plano. Prova API 34 anterior preservada |
| Bloqueio do Ciclo | Preferência separada, acessível em Saúde | Capacidade por rota e validação nativa independente do plano |
| Lembrete de tarefas | Agendamento e remoção no Perfil | Registro nativo offline. Permissões Android delimitam a entrega |
| Alertas de medicamentos e Ciclo | Nos módulos de Saúde e Ciclo, com avisos genéricos | Regras nativas, horário civil, identidade e cancelamento |
| Planos Free e Premium e Ver planos | Comparação informativa, a partir de Perfil e Mercado | Autoridade PlanLimits. Sem ações de contratação, preço ou restauração |
| Privacidade e dados locais | Tela sobre armazenamento, proteção, exclusão e documentos | Texto incluído localmente. Termos e política de lançamento requerem revisão jurídica |
| Exclusão integral | Limpeza de dados da instalação nos Ajustes do Android | Confirmação do sistema. O roteiro testa somente usuário descartável |
| Tema, fonte, Foco e Saúde | Tema oficial escuro. Escala de fonte do Android. Controles de Foco e Saúde nos respectivos módulos | Sem seletor de tema no Perfil oficial. Aumento da fonte na matriz |
| Versão e suporte | Versão do pacote nos Ajustes do Android. Texto informa o estado do suporte | Sem link de suporte ativo e sem consulta externa |
| Links legais e serviços legados | Entrada oficial não usa tela de conta, Círculos, compra, sincronização ou IA | O código histórico permanece disponível às auditorias |

Free com três tarefas ativas, três hábitos, três metas, três disciplinas, três medicamentos e dez transações financeiras ativas. Premium com tarefas e transações ilimitadas e trinta em cada um dos outros quatro recursos. Mercado com 10 ou 50 listas e cinquenta itens por lista. Histórico completo, gráficos e comparativos do Mercado são informações do plano Premium. Análises avançadas estão identificadas como ainda indisponíveis. Foco, Check-in, criptografia, privacidade e credencial do Android independem do plano. A situação de expiração mantém os dados.

## APK e matriz Android

APK Release v10 com 53.962.813 bytes. SHA-256 `7382E410B8D47A1A564FCEEF737B960613A9558C39546C7E74784586987224F1`.
Certificado de laboratório `703357B8F310F7D06E21336EF1727580E98A0112A42795623D2D186D11554373`. Atualização compatível com v9 e escopo de dados sintéticos.

Manifesto sem INTERNET, Billing, receivers exportados ou instrumentação. ARM64 e x86_64, R8 e alinhamento estático de 16 KiB. A execução em sistema com páginas de 16 KiB continua sem prova direta.

| Fluxo no Release | API 28 | API 34 |
| --- | --- | --- |
| Atualização e preservação de Mercado e alarme v9 | PASS | PASS |
| Instalação isolada, primeiro acesso, interrupção e nome | PASS | PASS |
| Escala Android 1,35, planos e dados locais | NOT_VERIFIED | PASS |
| Reboot Android e reabertura | PASS | NOT_VERIFIED |
| Conferência focal do nome depois do reboot já registrado | NOT_VERIFIED | PASS |
| Limpeza Android em perfil descartável e preservação do outro perfil | NOT_VERIFIED | NOT_VERIFIED |
| Reabertura do outro perfil depois da limpeza do descartável | NOT_VERIFIED | NOT_VERIFIED |
| Ciclo com PIN, recusa, cancelamento e retorno | NOT_VERIFIED | NOT_VERIFIED |
| Confirmação focal para desativar a proteção do Ciclo | NOT_VERIFIED | NOT_VERIFIED |
| Entrega, recorrência, interrupção e cancelamento de Tarefas | PASS | NOT_VERIFIED |
| Recusa de permissão e ausência de falsa confirmação | NOT_VERIFIED | NOT_VERIFIED |
| Edição, entrega e exclusão de medicamento associado | PASS | NOT_VERIFIED |
| Dois lembretes de Saúde, ciclo e anticoncepcional | NOT_VERIFIED | NOT_VERIFIED |
| Mudança de fuso e relógio com alarme ativo | NOT_VERIFIED | NOT_VERIFIED |
| Checkout do Mercado com e sem Finanças | NOT_VERIFIED | NOT_VERIFIED |
| Registros sintéticos, janela, Recents e superfícies Android | NOT_VERIFIED | PASS |

Detalhes das provas individuais ficam no registro privado. Medições emuladas dependem da configuração dos AVDs e da atividade do host. ADB sem aparelho físico autorizado. Exemplos, marcadores e dados de checkout pertencem a usuários descartáveis.

Os AVDs registraram interrupções no System UI e na coleta da árvore de acessibilidade. As etapas sem observação conclusiva de interface permanecem pendentes na matriz.

Tarefas na API 28 confirmou o lembrete, reconciliou após encerrar e reabrir o processo, entregou a notificação no horário, confirmou a ocorrência seguinte e removeu o lembrete e a notificação após cancelamento.

Saúde na API 28 criou e editou um medicamento sintético, confirmou a mudança do horário, entregou o lembrete genérico com visibilidade SECRET e removeu a notificação e o registro após a exclusão.

Na API 28, as boas-vindas foram apresentadas no usuário descartável. A interrupção descartou o texto ainda sem confirmação. Após continuar, o perfil conservou o nome e abriu a comparação Free/Premium e a página de privacidade offline.

O reboot da API 28 confirmou o nome persistido e o acesso direto ao painel no usuário criado, além do item do Mercado no usuário principal do laboratório.

Na API 34, o painel voltou após o reboot. A leitura inicial do perfil foi interrompida pelo System UI. A execução focal posterior confirmou o mesmo nome persistido no usuário criado na rodada.

Após a limpeza pelo Android, as boas-vindas voltaram no usuário descartável da API 28. A confirmação independente do outro perfil consta da matriz.

Retenção do item do Mercado após reboot observada nas APIs 28, 34. O caso de reboot na matriz também exige a reabertura do perfil criado nas boas-vindas.

Na API 28, o PIN do Android abriu o Ciclo e o retorno do segundo plano exigiu nova validação. A evidência inclui as telas de recusa e cancelamento. A desativação tem uma execução focal na matriz.

Na API 34, a janela do Ciclo tinha FLAG_SECURE. O marcador apareceu no próprio módulo e esteve ausente em logs, relatórios de falha, alarmes, notificações, Intents, no resumo semântico de Recents e no compartilhamento testado. A coleta do clipboard só é contabilizada quando o Android retorna conteúdo inspecionável.

A gravação da API 34 contém um quadro decodificável. Na região central, 2304 de 2304 amostras de pixel ficaram escuras.

## Resiliência SQLite3MC no Android

As provas usam o mesmo binário SQLite3MC x86_64 do Release quando a equivalência de hash foi registrada. Os ensaios usam chave sintética volátil, grupos SQL que representam Mercado/Finanças e Saúde, verificação de ciphertext, integridade e chaves estrangeiras. O processo escritor foi interrompido no hook de pré-commit ou no hook de WAL após a publicação. O teste do motor complementa as atualizações do APK e não extrai Keystore, WAL ou SHM de perfis oficiais.

- API 28 · `PASS market-before hook=commit recovered=zero retry=committed wal=0`
- API 28 · `PASS market-after hook=wal recovered=1:1:1 retry=rejectedDuplicate wal=12392`
- API 28 · `PASS health-before hook=commit recovered=zero retry=committed wal=0`
- API 28 · `PASS health-after hook=wal recovered=1:1 retry=rejectedDuplicate wal=8272`
- API 34 · `PASS market-before hook=commit recovered=zero retry=committed wal=0`
- API 34 · `PASS market-after hook=wal recovered=1:1:1 retry=rejectedDuplicate wal=12392`
- API 34 · `PASS health-before hook=commit recovered=zero retry=committed wal=0`
- API 34 · `PASS health-after hook=wal recovered=1:1 retry=rejectedDuplicate wal=8272`

## Desempenho Premium isolado

Como referência do acervo, o benchmark Windows da Etapa 32 com SQLite em memória e 2.500 itens registrou 3.507 ms para criar os dados, 1,297 ms para ler a lista selecionada, 2,915 ms para reordenar, 3,175 ms para agregar por mês e delta de RSS de 10.256.384 bytes.

APK Profile .localdev com direito sintético. Registros disponíveis no relatório Android. Configuração da API 34 · AVD x86_64 dedicado · modo avião.

Revisão do fixture `454f8b674f7aec39be3307758f29ef6493f72718`. A correção é exclusiva do teste Android isolado. O binário oficial usa a revisão identificada no início do relatório.

| Operação | Tempo em ms |
| --- | ---: |
| Criação do conjunto de dados | 1264,181 |
| Leitura da lista selecionada | 2,941 |
| Reordenação persistida | 15,248 |
| Agregação mensal | 5,724 |
| Primeira exibição do Mercado | 1686,567 |
| Troca de lista | 2443,937 |
| Primeira exibição do histórico | 198,092 |
| Primeira exibição dos dados do gráfico | 145,728 |
| Barra do mês atual no viewport | 87,966 |
| P95 da duração de quadros | 1269,257 |

Amostra de 40 quadros, com 19 acima de 16,67 ms.

RSS do processo de 201.891.840 bytes no início e 236.216.320 bytes após as operações repetidas.


## Regressão Flutter

A análise estática final e 30 testes focais foram registrados. A comparação completa preserva a suíte histórica sem remover testes.

Baseline de 2.991 aprovações e 459 falhas. Resultado de 2.995 aprovações e 459 falhas. Novas 0, alteradas 0, resolvidas 0.

As 54 falhas de componentes compartilhados incluem 34 de notificações, 15 de sincronização, quatro de Estudos e uma de Hábitos. A classificação do acervo diferencia a admissão histórica, o transporte remoto e os invariantes locais. Os testes focais e os ensaios Android exercitam confirmação, revogação, persistência, disciplina, histórico e isolamento de dados no escopo da matriz.

## Armazenamento e repositório

Espaço inicial 39.989.964.800 bytes. Espaço após limpeza 28.017.881.088 bytes. Os lotes reproduzíveis, medições e arquivos preservados constam do registro privado.

Os AVDs de laboratório em modo somente leitura e a imagem temporária em uso permaneceram ativos para preservar os estados sintéticos da rodada. Os estados-base permanecem no acervo.

Checkpoint de código sincronizado por fast-forward. A verificação dos SHAs finais, main e backend está em CONTINUATION_LATEST.md.

A verificação da Vercel é somente por leitura. O repositório público recebe código revisado e este relatório. APKs, canários, logs, bancos, dados de teste e material de assinatura ficam no ambiente privado.

## Gates

| Gate | Estado | Evidência |
| --- | --- | --- |
| `MENSTRUAL_ACCESS_CONTROL` | NOT_VERIFIED | A prova API 34 da Etapa 32 permanece válida para seu APK. O Release v10 ainda exige fechar todos os passos do PIN na API 28. |
| `MENSTRUAL_PHYSICAL_BIOMETRIC_SECURITY` | BLOCKED | Sem sensor físico autorizado no inventário. PIN tem evidência independente. |
| `MENSTRUAL_PRIVACY_AUDIT` | NOT_VERIFIED | Resultado dos marcadores em clipboard, logs, falhas, Recents, Intents, alarmes e notificações está na matriz. Cache privado, arquivos temporários, WAL e SHM do Release ficaram fora do alcance de run-as. |
| `MENSTRUAL_ENCRYPTION` | PASS | Prova preservada da Etapa 32. Busca do marcador em pacote Profile cifrado antes da migração, revisão do Release e retenção em atualização nas APIs registradas. |
| `MENSTRUAL_DATA_DELETION` | NOT_VERIFIED | A Etapa 32 comprovou exclusão lógica após reboot. A Etapa 33 altera a confirmação e o cancelamento nativos, com regressões anotadas na matriz. A inspeção de resíduos do Release permanece limitada. |
| `MENSTRUAL_SCREEN_PRIVACY` | NOT_VERIFIED | FLAG_SECURE preservado. Os resultados da gravação, dos pixels e de Recents são descritos na matriz. Espelhamento em hardware permanece pendente. |
| `MENSTRUAL_ZERO_REMOTE_TRANSMISSION` | PASS | Prova preservada da Etapa 32. Manifesto Release sem rede ou componentes remotos proibidos. Repositório opera com banco local. |
| `MENSTRUAL_PREDICTION_INTEGRITY` | NOT_VERIFIED | Prova preservada da Etapa 32. Domínio cobre datas civis, irregularidade, ano bissexto, dados insuficientes e desatualizados. Matriz Android de timezone, alteração e exclusão pendente. |
| `MENSTRUAL_FERTILITY_ESTIMATE_SAFETY` | PASS | Prova preservada da Etapa 32. Critérios conservadores testados no domínio e aviso no fluxo. As estimativas ficam indisponíveis com anticoncepcional ativo ou dados insuficientes. |
| `MENSTRUAL_REMINDER_DELIVERY` | NOT_VERIFIED | Entregas do v9 preservadas como evidência anterior. Os resultados de reagendamento, entrega e recorrência do v10 estão na matriz. |
| `MENSTRUAL_NOTIFICATION_PRIVACY` | NOT_VERIFIED | Texto e visibilidade preservados no código. A evidência de entrega do v10 está na matriz. |
| `MENSTRUAL_OFFLINE_FUNCTIONALITY` | PASS | Prova preservada da Etapa 32. Acompanhamento e leitura do histórico sintético após atualização com as duas APIs offline. |
| `MARKET_FREE_LIST_LIMIT_10` | PASS | Prova preservada da Etapa 32. Décima lista aceita, décima primeira recusada. A lista original conta como primeira. |
| `MARKET_PREMIUM_LIST_LIMIT_50` | PASS | Prova preservada da Etapa 32. Quinquagésima aceita, quinquagésima primeira recusada com Premium sintético em teste. |
| `MARKET_ITEMS_PER_LIST_LIMIT_50` | PASS | Prova preservada da Etapa 32. 50ª linha de produto aceita. 51ª recusada. Alterar quantidade em unidades não consome nova vaga. |
| `MARKET_MULTIPLE_LISTS` | PASS | Prova preservada da Etapa 32. Persistência e isolamento por lista testados no repositório na capacidade máxima. |
| `MARKET_CONCURRENT_QUOTA_INTEGRITY` | PASS | Prova preservada da Etapa 32. Concorrência pela última vaga e limites transacionais no repositório. |
| `MARKET_FREE_HISTORY_RESTRICTION` | PASS | Prova preservada da Etapa 32. Repositório recusa consultar o histórico detalhado. Os recibos internos permanecem. |
| `MARKET_FREE_CHART_RESTRICTION` | PASS | Prova preservada da Etapa 32. Repositório recusa gerar o relatório com direito Free. |
| `MARKET_PREMIUM_HISTORY` | PASS | Prova preservada da Etapa 32. Histórico de recibos acessível com direito sintético. Inclui compras Free preservadas. |
| `MARKET_PREMIUM_MONTHLY_CHARTS` | PASS | Renderização Android com direito sintético e agregação conferida. |
| `MARKET_MONTHLY_AGGREGATION_INTEGRITY` | PASS | Prova preservada da Etapa 32. Valores de recibos confirmados, meses sem compras, média, mês anterior zero e contagem única cobertos em Flutter. |
| `MARKET_DOWNGRADE_DATA_PRESERVATION` | PASS | Prova preservada da Etapa 32. Limites, seleção de dez listas utilizáveis, leitura das excedentes, exclusão voluntária e preservação de vínculos testados. |
| `MARKET_PREMIUM_REACTIVATION` | PASS | Prova preservada da Etapa 32. Reativação sintética restaura acesso e histórico sem duplicação. |
| `MARKET_FINANCE_INTEGRITY` | PASS | Prova preservada da Etapa 32. Checkout atômico, concorrência, limite de dez transações e recibos preservados pelos testes focais. |
| `MARKET_MAX_CAPACITY_PERFORMANCE` | PASS | Execução Android no emulador com criptografia. Ver resultados do benchmark e seu escopo. |
| `MARKET_SHARE_PRIVACY` | PASS | Prova preservada da Etapa 32. O snapshot vem só do Mercado. Abertura de chooser Android e procura de marcadores do Ciclo constam da matriz. |
| `HEALTH_REMINDER_REGRESSION` | NOT_VERIFIED | A matriz cobre Tarefas, medicamento e Ciclo conforme a execução observada. A regressão conjunta completa com relógio, reboot e callbacks ainda não encerrou. |
| `OFFICIAL_APP_FUNCTIONAL_MATRIX` | NOT_VERIFIED | Os módulos e controles revisados constam da matriz. Algumas lacunas de interface, alarmes e recorrência ainda estão abertas. |
| `SQLITE_ATOMICITY` | PASS | Prova preservada da Etapa 32. Interrupção determinística antes e depois da publicação WAL, com recuperação atômica e sem duplicação no SQLite3MC de laboratório. |
| `LOCAL_DATA_RESILIENCE` | NOT_VERIFIED | Motor SQLite3MC no Android e atualização do aplicativo comprovados no escopo descrito. Falta interromper checkout e Saúde pelo fluxo completo do APK e inspecionar a custódia real. |
| `RELEASE_NON_DEBUGGABLE` | PASS | Release v10 auditado com R8, manifesto, ARM64/x86_64, 16 KiB no APK/ELF e certificado de laboratório. |
| `PHYSICAL_ANDROID_QUALIFICATION` | BLOCKED | Inventário do ADB sem dispositivo físico autorizado. |
| `FLUTTER_LOCAL_FIRST_REGRESSIONS` | PASS | Análise limpa e comparação integral preservou as 459 falhas históricas. |
| `FREE_PREMIUM_QUOTA_INTEGRITY` | PASS | Prova preservada da Etapa 32. Cotas, autoridade Free oficial, simulação de expiração e preservação de dados validadas no repositório. |
| `OWNER_SYNTHETIC_TEST_READINESS` | PASS | Release auditado, atualização verificada nas duas APIs e instalação nova na API 28. Roteiro entregue para ensaio em perfil dedicado, somente com dados sintéticos. |
| `OWNER_REAL_DATA_TEST_READINESS` | BLOCKED | Privacidade e resiliência ainda têm lacunas em Android e aparelho físico. Dados reais seguem fora da homologação. |
| `STORAGE_CLEANUP` | PASS | Intermediários reproduzíveis registrados e removidos, com APKs e acervo preservados. |
| `GITHUB_SYNC` | PASS | Branch autorizada sincronizada por fast-forward. Revisão e refs finais registradas na continuidade. |
| `MARKET_REORDER` | PASS | Prova preservada da Etapa 32. Testes de reordenação e isolamento da lista com cota cheia no domínio. |
| `MARKET_SHARE` | PASS | Prova preservada da Etapa 32. O snapshot vem só do Mercado. Abertura de chooser Android e procura de marcadores do Ciclo constam da matriz. |
| `STUDY_FULL_CRUD` | PASS | Prova preservada da Etapa 32. As duas APIs validaram edição de disciplina e flashcard, preservação da revisão, reabertura e exclusão. |
| `LOCAL_DATA_PERSISTENCE` | NOT_VERIFIED | Reabertura do perfil, atualização e retenção dos canários conforme a matriz. Evidências do motor isolado não equivalem a todos os módulos no APK. |
| `HOME_ANALYTICS_INTEGRITY` | NOT_VERIFIED | Prova preservada da Etapa 32. Cobertura Android integrada de Início e Analytics permanece parcial. |
| `CHECKIN_INTEGRITY` | PASS | Prova preservada da Etapa 32. As duas APIs comprovaram registro, atualização sem duplicação, reabertura, histórico e exclusão. |
| `MENSTRUAL_CALENDAR` | PASS | Prova preservada da Etapa 32. Legenda distingue registros de estimativas. A matriz delimita o calendário observado no APK. |
| `FINANCE_FREE_QUOTA_10` | PASS | Prova preservada da Etapa 32. Limite ativo de dez e integração com Mercado passaram nos testes focais. |
| `MENSTRUAL_CYCLE_CONFIGURATION` | NOT_VERIFIED | Prova preservada da Etapa 32. Parâmetros, retorno das configurações e recorrência. A validação ponta a ponta nas duas APIs segue incompleta. |
| `HEALTH_FULL_LOCAL_FUNCTIONALITY` | NOT_VERIFIED | Prova preservada da Etapa 32. CRUD, hidratação, medicamentos e históricos. A validação ponta a ponta nas duas APIs segue incompleta. |
| `FOCUS_API28_API34` | PASS | Prova preservada da Etapa 32. As duas APIs comprovaram pausa, retomada, redefinição, cancelamento, conclusão e histórico após reabertura. API 28 usou o registro de recuperação da observação de conclusão. |
| `MENSTRUAL_HISTORY_STATISTICS` | NOT_VERIFIED | Prova preservada da Etapa 32. Histórico e recálculo das médias. A validação ponta a ponta nas duas APIs segue incompleta. |
| `HABITS_FULL_CRUD` | NOT_VERIFIED | Prova preservada da Etapa 32. Histórico por período, quotas e reabertura após cold boot. A validação ponta a ponta nas duas APIs segue incompleta. |
| `FLUTTER_REGRESSIONS` | PASS | Análise e comparação de baseline completas. |
| `CONTRACEPTIVE_TRACKING` | NOT_VERIFIED | A interface e o armazenamento permanecem locais. Agendamento com o Ciclo e avisos nativos são registrados na matriz. |
| `MENSTRUAL_FLOW_SYMPTOMS_MOOD` | NOT_VERIFIED | Prova preservada da Etapa 32. Edição, exclusão e histórico dos registros. A validação ponta a ponta nas duas APIs segue incompleta. |
| `GOALS_FULL_CRUD` | NOT_VERIFIED | Prova preservada da Etapa 32. Edição, progresso, mudança de período e cold boot. A validação ponta a ponta nas duas APIs segue incompleta. |
| `ANDROID_SQLITE_ATOMICITY` | PASS | Nas duas APIs, SQLite3MC idêntico ao do v10 interrompido antes do commit e após o WAL, com grupos sintéticos de Mercado/Finanças e Saúde. Rollback ou recuperação integral, sem duplicação e com integridade. |
| `ANDROID_ALARM_INTERRUPTION_RECOVERY` | NOT_VERIFIED | As duas APIs encerraram processos sintéticos nos pontos de persistência, aceitação, consumo e postagem do protocolo em ensaio com agendador simulado. A repetição dos cortes em AlarmManager real e nos fluxos completos de edição e cancelamento segue pendente. |
| `ANDROID_ALARM_CONFIRMATION_INTEGRITY` | PASS | O código só confirma após o retorno do AlarmManager e a gravação da fase. Interrupções com PendingIntent simulado não tiveram confirmação. As duas APIs migraram e confirmaram o alarme do v9 no Release. |
| `MARKET_PREMIUM_CHART_ANDROID_RENDER` | PASS | Gráfico real do Mercado renderizado no APK Profile .localdev, com direito de teste e recibos do banco cifrado. |
| `MARKET_ANDROID_MAX_CAPACITY` | PASS | ADB e integração Flutter registraram 50 listas, 2.500 itens, leitura selecionada, tempos, memória e amostra de frames no Android. |
| `RELEASE_FRESH_INSTALL_API28` | PASS | Instalação nova do v10 em usuário Android descartável da API 28, com admissão nativa e boas-vindas. A conclusão do perfil tem gate próprio. |
| `OWNER_PHYSICAL_TEST_PREPARATION` | PASS | Roteiro físico incluído, com SHA, verificação de certificado, dados sintéticos e perfis dedicados. |
| `LOCAL_PROFILE_CREATION` | PASS | Ambos os AVDs criaram o nome em um perfil local novo e abriram o painel após a confirmação. |
| `ONBOARDING_FULL_FLOW` | PASS | Boas-vindas, interrupção antes de confirmar, salvamento e reboot repetidos nas duas APIs. |
| `LOCAL_PROFILE_PERSISTENCE` | PASS | Nome e conclusão permaneceram após reboot nas duas APIs. A atualização do v9 preservou os registros anteriores e pulou as boas-vindas. |
| `LOCAL_PROFILE_DELETION` | NOT_VERIFIED | A exclusão integral disponível usa a limpeza no Android. A matriz registra a prova em perfil sintético. Identidade, chaves e resíduos privados não foram inspecionados no Release. |
| `SPLASH_SCREEN_INTEGRITY` | NOT_VERIFIED | Tema nativo escuro, ícone oficial e transição Dart ajustados. As duas fases nativa e Dart foram registradas. Falta avaliação visual completa de todos os estados e escalas no aparelho. |
| `SETTINGS_PREFERENCES_PERSISTENCE` | PASS | Nome e onboarding reabertos após reboot nas duas APIs. Os ajustes constam do inventário. |
| `SETTINGS_FULL_FUNCTIONALITY` | NOT_VERIFIED | Inventário das ações do Perfil oficial e dos controles nos próprios módulos. A cobertura Android por ação está na matriz. |
| `SETTINGS_SECURITY_INTEGRITY` | NOT_VERIFIED | Bloqueio global coberto por Flutter e pela prova API 34 da Etapa 32. PIN e bloqueio do Ciclo no v10 constam da matriz. Biometria física segue aberta. |
| `PREMIUM_UI_CONSISTENCY` | PASS | Comparação informativa, com texto da versão e plano Free no Release das duas APIs. |
| `PREMIUM_PLAN_TEXT_ACCURACY` | PASS | Comparação derivada de PlanLimits. Análises avançadas identificadas como futuras. A tela informa contratação e restauração indisponíveis. |
| `PREMIUM_UNAVAILABLE_PURCHASE_SAFETY` | PASS | Manifesto sem Billing e tela informativa sem ação de compra ou restauração. Teste Flutter aprovado. |
| `LEGACY_UI_REFERENCE_REMOVAL` | PASS | Entradas oficiais inspecionadas em main.dart, Perfil, Mercado e Análises. As telas históricas de conta, compra e integrações ficam fora da navegação oficial. |
| `APP_VISUAL_CONSISTENCY` | NOT_VERIFIED | Tema escuro e textos atualizados. A inspeção de transições, proporções e todos os estados gráficos segue parcial nos emuladores. |
| `APP_ACCESSIBILITY` | NOT_VERIFIED | Escala e navegação dos controles na matriz. Falta completar a avaliação de acessibilidade. |
| `PRIVACY_TEXT_ACCURACY` | PASS | Avisos refletem armazenamento cifrado local, credencial Android e exclusão pelo sistema. Termos e política de lançamento identificados como documentos em revisão. |
| `OFFLINE_NAVIGATION_INTEGRITY` | PASS | Fluxos testados de painel, Perfil, Mercado, planos e privacidade foram executados com os AVDs offline. |

## Roteiro de teste físico com o proprietário

1. Confirmar o aparelho, o Android, a autorização e um usuário dedicado. Conferir SHA-256 e certificado. Usar dados sintéticos e guardar a instalação atual se a assinatura divergir.
2. Instalar offline, medir tempo até as boas-vindas e testar entrada, preenchimento, interrupção, reabertura, edição e reboot. Conferir o hash do APK após transferir o arquivo.
3. Ativar e testar separadamente o bloqueio global e o do Ciclo. Cobrir PIN, biometria física, recusa, cancelamento e segundo plano. Condicionar alterações de credencial ao usuário descartável.
4. Verificar captura, gravação, espelhamento e Recents com marcadores sintéticos. Conferir se clipboard, notificações, logs e compartilhamento preservam os limites do aplicativo.
5. Testar Tarefas, medicamentos, Ciclo e anticoncepcional sob as configurações de bateria do fabricante. Registrar entrega observada, permissão negada, horários, edição, reboot, exclusão e preservação do outro perfil.
6. Medir abertura, memória e fluidez. Usar a variante de teste para o direito Premium sintético. Registrar versão, memória, modelo e configuração de páginas do sistema, se suportada.

Dados reais e liberação comercial permanecem em **NO-GO** com **ROLLOUT=CLOSED**.
