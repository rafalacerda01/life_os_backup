# LIFE OS — Etapa 32
## Segurança local, homologação Android e regras definitivas do Mercado

- Data da rodada em 27/11/2026.
- Branch `refactor/launch-local-first-20261117`.
- Decisão de lançamento **NO-GO** · **ROLLOUT=CLOSED**.

## Código e alcance

- Baseline local da Etapa 31: `c25fd04071de810c38a75b6f74c5b7c6121afe5c`.
- Baseline remota: `00d7e7a0dd0e8e0156607f08b01a15ee829d4bba`.
- Segurança do Ciclo: `cf49e5b97acf0c27d651c21cac99cc3ae6598b00`.
- Código Mercado e APK avaliado: `c738aa897dd398a4af485144ed3269e734b2213e`.
- A admissão nativa continua anterior ao Dart. O runtime oficial usa o perfil local e a conexão cifrada admitida, com identidade, namespace e geração. O manifesto oficial mantém o runtime offline e tem a navegação Flutter por deep link desativada.
- As alterações não incluem landing page, sincronização, serviços remotos, backup, Billing, IA Companion ou publicação comercial.

## Ciclo menstrual

O acesso protegido depende de uma autorização emitida para a rota atual, confirmada em primeiro plano. O repositório consulta a política gravada antes de leituras e mutações. Uma autorização emitida antes da ativação da proteção deixa de servir para acessar dados protegidos. Cada rota aceita um prompt do Android por vez. O fluxo de bloqueio global e o fluxo do Ciclo solicitam autorizações distintas. A biometria é tratada pelo Android.

A cobertura Flutter inclui expiração, acessos concorrentes, mudança de política entre repositórios, cancelamento, exclusão diária e integral, histórico legado, médias, anos bissextos, datas civis e critérios de estimativa. A interface distingue eventos registrados de previsões. A estimativa de fertilidade fica indisponível com anticoncepcional ativo, registros insuficientes ou padrão que falha nos critérios conservadores. O aviso explicita a finalidade de acompanhamento.

Os lembretes sensíveis usam texto genérico e visibilidade SECRET. Os ensaios Android da rodada aparecem na matriz. A Etapa 31 já comprovou edição, entrega, recorrência e cancelamento no Profile v8 da API 34. Na API 28 houve entrega, com a ocorrência seguinte fora da janela do ensaio após reagendamento. Os testes de domínio cobrem as falhas de permissionamento e de persistência antes da confirmação. Na entrega nativa, o callback valida identidade, geração, horário e identificador da ocorrência. O código persiste o consumo antes de postar a notificação. Uma interrupção entre essas operações pode perder a entrega da ocorrência para impedir repetição. No agendamento, o registro e o PendingIntent são preparados antes da chamada ao AlarmManager. A existência do PendingIntent é um indicador usado pelo status. A janela entre sua criação e a aceitação do alarme ainda exige prova de interrupção no Android. A política exige admissão e identidade válidas antes de qualquer efeito.

Desativar preserva o histórico e cancela os lembretes. Excluir é uma ação voluntária independente de plano. A eliminação lógica e a ausência de marcadores nas superfícies verificadas têm escopo limitado. A memória flash, a política do Android e o controlador de armazenamento impedem concluir apagamento físico forense com estes ensaios.

## APK Release e matriz Android

- APK v9 compilado de `lib/main.dart`, 53.753.052 bytes. SHA-256 `310508D84E12EFCDC588C1E1C06C40CF08FDCC8A881CB1F8058973DF9D5AD8DB`.
- Certificado de laboratório `703357B8F310F7D06E21336EF1727580E98A0112A42795623D2D186D11554373`, compatível com o Profile escolhido para atualização.
- Release não depurável. R8 executado. ARM64 e x86_64 presentes. Alinhamento de 16 KiB conferido no contêiner e nos ELF de 64 bits. Manifesto sem rede ou SDK remoto, backup bloqueado, receiver de alarmes privado e atividade exportada restrita ao launcher.
- ADB sem dispositivo físico. As duas APIs foram preparadas em sobreposições dos AVDs dedicados, sem rede. As evidências têm dados sintéticos.

| Ensaio Release | API 28 | API 34 |
| --- | --- | --- |
| Atualização v8 para v9, admissão nativa e marcadores | PASS | PASS |
| Instalação nova em perfil Android isolado | NOT_VERIFIED | PASS |
| Reboot real com novo boot ID, reabertura e Mercado | PASS | PASS |
| Ciclo com PIN, recusa, cancelamento, retomada e desativação | NOT_VERIFIED | PASS |
| PIN positivo, histórico e janela protegida | NOT_VERIFIED | PASS |
| Isolamento entre o bloqueio global e o Ciclo | NOT_VERIFIED | NOT_VERIFIED |
| Reensaio de bloqueio global e desafio isolado do Ciclo | NOT_VERIFIED | PASS |
| Troca de PIN com recusa do anterior | NOT_VERIFIED | PASS |
| Fuso e relógio, preservação da data civil | NOT_VERIFIED | NOT_VERIFIED |
| Exclusão diária e total, com verificação do Mercado | PASS | NOT_VERIFIED |
| Ausência dos registros excluídos após reboot | PASS | NOT_VERIFIED |
| Confirmação complementar da ausência após reboot | NOT_VERIFIED | PASS |
| Lembrete menstrual, edição, entrega, recorrência e cancelamento | PASS | PASS |
| Canários fora do app, logs, notificações, alarmes e Dashboard | PASS | PASS |
| Compartilhamento e travas de histórico e gráficos | PASS | PASS |
| Segunda lista e checkout com e sem Finanças | PASS | NOT_VERIFIED |
| Medicamentos, criação, edição, reabertura e remoção | PASS | NOT_VERIFIED |
| Tarefas, criação, edição, reabertura e exclusão | PASS | PASS |
| Hábitos, edição e reabertura | PASS | PASS |
| Metas, edição, progresso e reabertura | PASS | PASS |
| Estudos, edição, flashcards e revisão preservada | PASS | PASS |
| Saúde, sintomas e humor após reabertura | PASS | PASS |
| Hidratação, registro e reabertura | PASS | PASS |
| Finanças, criação, alteração e reabertura | PASS | PASS |
| Check-in, registro, atualização e exclusão | PASS | PASS |
| Foco, pausa, retomada, cancelamento e histórico | NOT_VERIFIED | PASS |
| Foco, confirmação complementar da conclusão e do histórico | PASS | NOT_VERIFIED |

API 28 com prova individual de Mercado pré-existente retido, histórico do Ciclo pré-existente retido, registros excluídos ausentes após reboot, data civil retida após alterar o fuso, seletor de compartilhamento aberto sem canário menstrual no conteúdo acessível, histórico vazio após exclusão total, previsão de fertilidade suprimida com anticoncepcional ativo, callback e notificação genérica observados.

API 34 com prova individual de Mercado pré-existente retido, histórico do Ciclo pré-existente retido, PIN usado para ativar proteção, cancelamento devolveu o bloqueio, tentativa incorreta seguida de bloqueio, PIN correto revelou somente a rota autorizada, retorno após segundo plano exigiu nova autorização, abertura a frio exigiu nova autorização, proteção desativada com credencial, troca de credencial confirmada com PIN novo, credencial global não autorizou a rota do Ciclo, FLAG_SECURE observado, tentativa de screencap sem imagem válida, registros excluídos ausentes após reboot, seletor de compartilhamento aberto sem canário menstrual no conteúdo acessível, previsão de fertilidade suprimida com anticoncepcional ativo, callback e notificação genérica observados.

Faltam a regressão integrada de alarmes de Tarefas, medicamentos e anticoncepcional, os cenários de alteração do relógio e as janelas de interrupção no agendamento. A tentativa de alterar o relógio pelo shell da API 28 falhou. Hábitos e Metas ainda exigem histórico e mudança de período após reboot. Finanças exige revalidar filtros, histórico e a cota na interface. A API 34 ficou sem a prova completa do CRUD de medicamentos e do checkout do Mercado. Início e Analytics ainda exigem validação integrada de projeções e limites. As provas complementares preservam as tentativas iniciais e registram o resultado com o roteiro corrigido.

## Mercado

| Recurso | Free oficial | Premium em teste |
| --- | --- | --- |
| Listas existentes | 10 | 50 |
| Registros ativos por lista | 50 | 50 |
| Capacidade operacional | 500 | 2.500 |
| Histórico detalhado e gráficos | Bloqueados | Disponíveis offline |
| Recibos internos | Preservados | Preservados |
| Checkout com Finanças | Sujeito a dez transações ativas | Sujeito à regra do plano |

A versão 15 local materializa a lista original e preserva recibos, itens arquivados e vínculos financeiros existentes. Quantidade de unidades, troca de lista selecionada e recibos arquivados não consomem vagas de produtos. A autoridade de planos e o repositório aplicam as cotas dentro de transações. Marcar, editar, desmarcar, reordenar e excluir continuam disponíveis nas listas utilizáveis que atingiram a cota. O checkout admite compra com ou sem lançamento, preserva recibos e rejeita duplicação concorrente.

Ao expirar o direito sintético, o catálogo preserva todas as listas, itens, recibos e vínculos. Até dez listas podem ser selecionadas para uso normal e as outras permitem consulta e exclusão voluntária. Enquanto o total armazenado for dez ou mais, o Free recusa criar outra lista. A reativação devolve o acesso e o histórico sem duplicação. O runtime oficial permanece Free, com oferta informativa das funções Premium.

Os gráficos agregam valores em centavos confirmados nos recibos pelos meses civis do dispositivo. O período de 3, 6 ou 12 meses inclui o mês corrente e os meses sem compras. A média divide o total por todos os meses selecionados. O número de compras e o maior gasto mensal usam a mesma janela. O percentual fica indisponível quando o mês anterior é zero. Um lançamento vinculado no Financeiro não duplica o valor e compras canceladas ficam fora da agregação. A tela acompanha os itens da lista selecionada. O compartilhamento explícito usa somente um snapshot autorizado do Mercado.

Os testes focais cobrem 10ª e 50ª listas, rejeição da próxima, fronteira de 50 itens, exclusão para liberar vaga, concorrência, edição e reordenação, isolamento entre listas, checkout, recibos e alterações de acesso após expiração. O benchmark no Dart VM do Windows com SQLite em memória percorreu 50 listas de 50 itens. Criação dos dados em 3.507 ms, leitura da lista selecionada em 1,297 ms, reordenação em 2,915 ms e agregação mensal em 3,175 ms. O delta do RSS do processo foi 10.256.384 bytes. A fluidez e o consumo em Android com direito sintético carregado continuam sem medição direta.

## Resiliência SQLite

Ensaio determinístico em Windows com a DLL SQLite3MC usada pelo ambiente do projeto, WAL, ChaCha20, chave descartável em memória e banco sintético. Processo filho interrompido antes da publicação do commit e após publicação pelo hook de WAL. As quatro inserções de prova representam Finanças, recibo Mercado, Saúde e humor.

| Ponto de interrupção | Registros antes da tentativa seguinte | Resultado depois da tentativa |
| --- | --- | --- |
| Antes de publicar o commit | 0 / 0 / 0 / 0 | Repetição válida, 1 / 1 / 1 / 1 |
| Depois de publicar no WAL | 1 / 1 / 1 / 1 | Repetição recusada, 1 / 1 / 1 / 1 |

As duas recuperações preservaram a identidade de teste, o acesso com a mesma chave e o salt do banco. `integrity_check` e a verificação de chaves estrangeiras passaram. O cenário pós-publicação recuperou 28.872 bytes de WAL. A instrumentação vive apenas no laboratório. A homologação de interrupção com armazenamento Android e Keystore físico permanece aberta.

## Regressão Flutter

Análise estática limpa. Bloco A com 12 testes focais. Bloco B com 185 testes de Mercado, Finanças, planos e migração.

Suíte completa do checkpoint de código da Etapa 32 com 2.991 aprovações e 459 falhas. Baseline de 2.984 e 459. Assinaturas novas 0, alteradas 0, resolvidas 0.

A classificação histórica identifica 54 falhas em componentes compartilhados. Notificações 34, sincronização 15, Estudos 4 e Hábitos 1. Os grupos incluem guarda de admissão, condições de espera e asserções históricas. Os ensaios específicos do runtime Local-First foram preservados. A classificação não excluiu testes da execução.

## Armazenamento

Espaço livre inicial de 39.714.254.848 bytes. Antes da remoção de intermediários, 36.403.331.072 bytes. Após a limpeza, 39.990.038.528 bytes. Recuperação líquida na limpeza de 3.586.707.456 bytes.
Intermediários dedicados da imagem API 28 e do build Gradle descartados após encerrar os emuladores. APK, mapa R8, hashes, registros privados, bancos, WAL, SHM, chaves e estados únicos dos AVDs preservados.

## GitHub e rotina comercial

Checkpoint de código sincronizado por fast-forward em `c738aa897dd398a4af485144ed3269e734b2213e`. `main` e backend mantiveram as referências auditadas. O SHA local e remoto da revisão documental fica no registro de continuidade da rodada.
Revisão de automação e deploy somente por leitura. Nenhum Vercel deploy ou publicação Google Play foi solicitado pelo trabalho de homologação. Relatórios privados, bancos, binários e material de assinatura permanecem no ambiente local.

## Gates

| Gate | Estado | Evidência |
| --- | --- | --- |
| `MENSTRUAL_ACCESS_CONTROL` | PASS | Barreira reforçada, 12 testes focais e PIN no Release aprovados. A API 34 comprovou troca de credencial, separação do bloqueio global, retomada e reboot. O manifesto recusa navegação Flutter por deep link. |
| `MENSTRUAL_PHYSICAL_BIOMETRIC_SECURITY` | BLOCKED | ADB sem aparelho físico autorizado. |
| `MENSTRUAL_PRIVACY_AUDIT` | NOT_VERIFIED | Canários em arquivos e superfícies disponíveis do laboratório. Faltam as verificações integrais de clipboard, relatórios de falhas, gravação, espelhamento e hardware conforme a matriz. |
| `MENSTRUAL_ENCRYPTION` | PASS | Busca do marcador em pacote Profile cifrado antes da migração, revisão do Release e retenção em atualização nas APIs registradas. |
| `MENSTRUAL_DATA_DELETION` | NOT_VERIFIED | Cobertura de domínio e prova de interface conforme a matriz. A ausência de resíduos acessíveis, a invalidação integrada de lembretes e a reabertura após reboot ainda precisam de prova completa. |
| `MENSTRUAL_SCREEN_PRIVACY` | NOT_VERIFIED | Janela com FLAG_SECURE conforme evidência Android. Captura, gravação, espelhamento e Recents exigem os ensaios que faltam. |
| `MENSTRUAL_ZERO_REMOTE_TRANSMISSION` | PASS | Manifesto Release sem rede ou componentes remotos proibidos. Repositório opera com banco local. |
| `MENSTRUAL_PREDICTION_INTEGRITY` | NOT_VERIFIED | Domínio cobre datas civis, irregularidade, ano bissexto, dados insuficientes e desatualizados. Matriz Android de timezone, alteração e exclusão pendente. |
| `MENSTRUAL_FERTILITY_ESTIMATE_SAFETY` | PASS | Critérios conservadores testados no domínio e aviso no fluxo. As estimativas ficam indisponíveis com anticoncepcional ativo ou dados insuficientes. |
| `MENSTRUAL_REMINDER_DELIVERY` | PASS | Entrega, edição, recorrência e cancelamento dependem dos ensaios de cada API na matriz. A cobertura adicional de relógio, fuso e atualização consta da regressão geral. |
| `MENSTRUAL_NOTIFICATION_PRIVACY` | PASS | Texto genérico, visibilidade SECRET e canários ausentes nas entregas nativas qualificadas. |
| `MENSTRUAL_OFFLINE_FUNCTIONALITY` | PASS | Acompanhamento e leitura do histórico sintético após atualização com as duas APIs offline. |
| `MARKET_FREE_LIST_LIMIT_10` | PASS | Décima lista aceita, décima primeira recusada. A lista original conta como primeira. |
| `MARKET_PREMIUM_LIST_LIMIT_50` | PASS | Quinquagésima aceita, quinquagésima primeira recusada com Premium sintético em teste. |
| `MARKET_ITEMS_PER_LIST_LIMIT_50` | PASS | 50ª linha de produto aceita. 51ª recusada. Alterar quantidade em unidades não consome nova vaga. |
| `MARKET_MULTIPLE_LISTS` | PASS | Persistência e isolamento por lista testados no repositório na capacidade máxima. |
| `MARKET_CONCURRENT_QUOTA_INTEGRITY` | PASS | Concorrência pela última vaga e limites transacionais no repositório. |
| `MARKET_FREE_HISTORY_RESTRICTION` | PASS | Repositório recusa consultar o histórico detalhado. Os recibos internos permanecem. |
| `MARKET_FREE_CHART_RESTRICTION` | PASS | Repositório recusa gerar o relatório com direito Free. |
| `MARKET_PREMIUM_HISTORY` | PASS | Histórico de recibos acessível com direito sintético. Inclui compras Free preservadas. |
| `MARKET_PREMIUM_MONTHLY_CHARTS` | NOT_VERIFIED | Relatório, séries cronológicas e regras da tela implementados. A autorização e os dados que alimentam o gráfico passam em Flutter. A renderização do gráfico com direito Premium no APK não foi observada. |
| `MARKET_MONTHLY_AGGREGATION_INTEGRITY` | PASS | Valores de recibos confirmados, meses sem compras, média, mês anterior zero e contagem única cobertos em Flutter. |
| `MARKET_DOWNGRADE_DATA_PRESERVATION` | PASS | Limites, seleção de dez listas utilizáveis, leitura das excedentes, exclusão voluntária e preservação de vínculos testados. |
| `MARKET_PREMIUM_REACTIVATION` | PASS | Reativação sintética restaura acesso e histórico sem duplicação. |
| `MARKET_FINANCE_INTEGRITY` | PASS | Checkout atômico, concorrência, limite de dez transações e recibos preservados pelos testes focais. |
| `MARKET_MAX_CAPACITY_PERFORMANCE` | NOT_VERIFIED | Benchmark SQLite local com 2.500 itens aprovado para abertura, edição e agregação. Fluidez e memória em Android não medidas. |
| `MARKET_SHARE_PRIVACY` | PASS | O snapshot vem só do Mercado. Abertura de chooser Android e procura de marcadores do Ciclo constam da matriz. |
| `HEALTH_REMINDER_REGRESSION` | NOT_VERIFIED | Falta fechar a matriz integrada de Tarefas, medicamentos, Ciclo e anticoncepcional com edição, cancelamento, mudança de fuso e relógio, reboot, atualização, permissão e interrupção. |
| `OFFICIAL_APP_FUNCTIONAL_MATRIX` | NOT_VERIFIED | Cobertura do APK Release e pendências por módulo na matriz. Abrir a tela isoladamente não comprova funcionamento. |
| `SQLITE_ATOMICITY` | PASS | Interrupção determinística antes e depois da publicação WAL, com recuperação atômica e sem duplicação no SQLite3MC de laboratório. |
| `LOCAL_DATA_RESILIENCE` | NOT_VERIFIED | Atomicidade SQLite e migração cifrada aprovadas. A prova de interrupção durante o commit no processo Android e de todos os módulos após reboot permanece incompleta. |
| `RELEASE_NON_DEBUGGABLE` | PASS | Auditoria estática de manifesto, R8, certificado, classes, ABI e alinhamento. A instalação e a atualização estão detalhadas na matriz. |
| `PHYSICAL_ANDROID_QUALIFICATION` | BLOCKED | Nenhum aparelho físico autorizado no inventário ADB. |
| `FLUTTER_LOCAL_FIRST_REGRESSIONS` | PASS | Análise estática limpa. A comparação das assinaturas da suíte completa consta do relatório. |
| `FREE_PREMIUM_QUOTA_INTEGRITY` | PASS | Cotas, autoridade Free oficial, simulação de expiração e preservação de dados validadas no repositório. |
| `OWNER_SYNTHETIC_TEST_READINESS` | PASS | APK e roteiro de laboratório. O hardware e a autorização para execução física seguem independentes. |
| `OWNER_REAL_DATA_TEST_READINESS` | BLOCKED | Prontidão depende do fechamento dos gates de segurança menstrual, privacidade e hardware. |
| `STORAGE_CLEANUP` | PASS | Somente saídas dedicadas reproduzíveis descartadas. Artefato, hashes, evidências e estados únicos preservados. |
| `GITHUB_SYNC` | PASS | Push normal à branch autorizada e igualdade local/remota registrados na continuidade após conferência. |
| `CHECKIN_INTEGRITY` | PASS | As duas APIs comprovaram registro, atualização sem duplicação, reabertura, histórico e exclusão. |
| `CONTRACEPTIVE_TRACKING` | NOT_VERIFIED | Uso diário, histórico e alarmes do anticoncepcional. A validação ponta a ponta nas duas APIs segue incompleta. |
| `FINANCE_FREE_QUOTA_10` | PASS | Limite ativo de dez e integração com Mercado passaram nos testes focais. |
| `FLUTTER_REGRESSIONS` | PASS | Análise estática limpa. A comparação das assinaturas da suíte completa consta do relatório. |
| `FOCUS_API28_API34` | PASS | As duas APIs comprovaram pausa, retomada, redefinição, cancelamento, conclusão e histórico após reabertura. API 28 usou o registro de recuperação da observação de conclusão. |
| `GOALS_FULL_CRUD` | NOT_VERIFIED | Edição, progresso, mudança de período e cold boot. A validação ponta a ponta nas duas APIs segue incompleta. |
| `HABITS_FULL_CRUD` | NOT_VERIFIED | Histórico por período, quotas e reabertura após cold boot. A validação ponta a ponta nas duas APIs segue incompleta. |
| `HEALTH_FULL_LOCAL_FUNCTIONALITY` | NOT_VERIFIED | CRUD, hidratação, medicamentos e históricos. A validação ponta a ponta nas duas APIs segue incompleta. |
| `HOME_ANALYTICS_INTEGRITY` | NOT_VERIFIED | Cobertura Android integrada de Início e Analytics permanece parcial. |
| `LOCAL_DATA_PERSISTENCE` | NOT_VERIFIED | Atomicidade SQLite e migração cifrada aprovadas. A prova de interrupção durante o commit no processo Android e de todos os módulos após reboot permanece incompleta. |
| `MARKET_REORDER` | PASS | Testes de reordenação e isolamento da lista com cota cheia no domínio. |
| `MARKET_SHARE` | PASS | O snapshot vem só do Mercado. Abertura de chooser Android e procura de marcadores do Ciclo constam da matriz. |
| `MENSTRUAL_CALENDAR` | PASS | Legenda distingue registros de estimativas. A matriz delimita o calendário observado no APK. |
| `MENSTRUAL_CYCLE_CONFIGURATION` | NOT_VERIFIED | Parâmetros, retorno das configurações e recorrência. A validação ponta a ponta nas duas APIs segue incompleta. |
| `MENSTRUAL_FLOW_SYMPTOMS_MOOD` | NOT_VERIFIED | Edição, exclusão e histórico dos registros. A validação ponta a ponta nas duas APIs segue incompleta. |
| `MENSTRUAL_HISTORY_STATISTICS` | NOT_VERIFIED | Histórico e recálculo das médias. A validação ponta a ponta nas duas APIs segue incompleta. |
| `STUDY_FULL_CRUD` | PASS | As duas APIs validaram edição de disciplina e flashcard, preservação da revisão, reabertura e exclusão. |

Gates herdados da Etapa 31 permanecem no registro de decisão desta rodada com o status e o alcance da evidência. A qualificação Android e de hardware depende do comportamento observado em cada caso. Um APK de laboratório usa certificado Android de teste compatível com os emuladores.

## Roteiro do aparelho dedicado

1. Usar um perfil Android isolado e autorização explícita para instalar o APK de laboratório. Conferir SHA-256 e versão. Usar somente dados sintéticos. Manter as credenciais pessoais e os dados de outros perfis.
2. Em modo avião, executar instalação nova, admissão inicial e atualização com assinatura compatível. Registrar tempos de abertura, sinais de encerramento ou perda de dados e preservar o log apenas no ambiente privado.
3. Separar o bloqueio global e o do Ciclo. Confirmar PIN e biometria física, recusar e cancelar, sair, voltar, bloquear a tela e reiniciar. Testar alterações de credencial somente se controladas no perfil de laboratório.
4. Verificar captura, gravação, espelhamento, Recents, logs e notificações antes e depois da autorização. Usar somente marcadores sintéticos e observar se aparecem fora do fluxo autorizado.
5. Validar entrega, edição e cancelamento de Tarefas, medicamentos, Ciclo e anticoncepcional. Cobrir permissão negada, fuso, relógio, restrições do fabricante, reboot, atualização e remoção de lembretes associados à exclusão de dados.
6. Verificar retorno do Mercado, Saúde e demais módulos após reboot. Medir abertura, memória, reordenação e fluidez na capacidade máxima em um ambiente de teste com direito sintético. Registrar os resultados por aparelho e versão.

Até encerrar segurança, exposição e privacidade em hardware, manter dados pessoais fora da rodada e manter **NO-GO** e **ROLLOUT=CLOSED**.
