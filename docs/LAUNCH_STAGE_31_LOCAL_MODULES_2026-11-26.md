# Etapa 31 — Módulos Local-First e Ciclo Menstrual

**26 de novembro de 2026 · NO-GO · ROLLOUT=CLOSED**

Aplicativo oficial em `C:/life_os`, entrada `lib/main.dart` e branch `refactor/launch-local-first-20261117`. Base `00d7e7a0dd0e8e0156607f08b01a15ee829d4bba`. As evidências ficam no workspace privado em `stage31`. Os ensaios Android usam dados sintéticos, AVDs offline em modo somente leitura para o disco base e APK Profile para laboratório.

## Correções e funcionalidades

| Módulo | Entrega |
| --- | --- |
| Hábitos | Edição do título com preservação do ID e das datas registradas, inclusive com cota cheia. Testes de concorrência com conclusão, desmarcação e exclusão. |
| Metas | Edição de nome, alvo e período. O progresso é preservado e um alvo abaixo do progresso é recusado. Mudar o período inicia a contagem no ciclo novo, com o progresso preservado. Mantém a data de criação. Incremento e decremento têm rótulos acessíveis. |
| Estudos | Edição de disciplina, prova, pergunta e resposta. Exclusão individual recalcula pendências. Exclusão da disciplina remove dependências. A revisão guarda eventos locais, e a migração aproveita o último evento já registrado. |
| Mercado | Listas locais independentes, preço unitário em centavos, totais, barra de progresso, reordenação e compartilhamento local por Android Sharesheet. Recibos anteriores e lançamentos vinculados foram preservados na migração. O checkout registra a despesa opcional junto com o recibo e recusa seleção alterada. O total pago pode ser confirmado ou ajustado em checkout. A única lista Free segue disponível enquanto o limite de listas adicionais aguarda decisão. |
| Saúde | Registro, edição e exclusão de humor e sintomas sem alterar a hidratação. Medicamentos têm edição de nome, data, hora e duração. Editar somente o nome mantém o alarme. Alterar o período cancela o alarme e requer nova escolha explícita. |
| Ciclo menstrual | Ativação explicitamente consentida, calendário interativo, edição de datas e durações, registros diários, histórico e médias. Controle voluntário de anticoncepcional e lembretes diários privados. A desativação cancela lembretes e preserva histórico. A exclusão total pede confirmação e remove histórico e lembretes, preservando os demais módulos. |
| Foco | Cancelamento explícito, distinção acessível entre iniciar, pausar e retomar, histórico de sessões concluídas. Sessões em andamento ficam em memória. O processo novo abre com o temporizador padrão; somente a conclusão persistida reaparece no histórico. |
| Finanças, Check-in e Início | Cotas testadas pelo repositório, inclusive junto ao checkout. Regressões de filtros, histórico, registros diários e projeções locais foram executadas. Não foram criados indicadores menstruais no Início. |

## Calendário e privacidade para revisão

A duração prevista usa a mediana dos intervalos recentes de inícios cadastrados e a duração menstrual configurada. O algoritmo trabalha com datas civis e suprime estimativas quando os dados estão desatualizados, insuficientes ou incompatíveis com os limites do modelo. A estimativa de ovulação tem critérios adicionais de consistência. A janela é exibida apenas quando a estimativa de ovulação é elegível. O acompanhamento de anticoncepcional suprime estimativas de fertilidade. Esses critérios são regras conservadoras de software e a revisão de produto deve conferir a redação com a finalidade de acompanhamento pessoal. [Orientação da ACOG sobre estimativas do ciclo](https://www.acog.org/womens-health/faqs/fertility-awareness-based-methods-of-family-planning) · [Variabilidade do período fértil segundo o CDC](https://www.cdc.gov/contraception/hcp/usspr/standard-days-method.html).

A proteção opcional usa a autenticação de dispositivo do Android. A rota bloqueia o conteúdo até confirmar a credencial quando exigida e invalida o acesso ao perder o primeiro plano. A atividade nativa aplica `FLAG_SECURE`. A chave continua sob o mecanismo de armazenamento já aprovado, e o banco local usa a admissão, o namespace e o controle de escritores existentes. O schema local 14 admite os predecessores 11, 12 e 13 pelo journal. O schema remoto permanece 11. A migração aditiva conserva entidades anteriores e protege o cabeçalho cifrado.

Os lembretes usam o registro nativo da etapa 30, que guarda IDs opacos e metadados de horário. O texto personalizado fica no Drift. A notificação externa usa texto genérico e `VISIBILITY_SECRET`. Uma edição conserva o identificador e o Android troca o token de disparo preservando a informação de entrega do dia. Uma interrupção entre a gravação local e a confirmação nativa pode deixar um lembrete sem entrega confirmada. Uma interrupção entre consumo e postagem pode perder aquela ocorrência, e o registro tenta restaurar as próximas. Restrições de permissão e bateria podem adiar ou impedir entregas.

O configurador legado inclui horários por dia da semana, opção de adiar e ações de conclusão externas. A entrada oficial usa horários diários e mantém registro de uso e texto personalizado dentro do Ciclo. Na ativação de um perfil com dados antigos, o código aproveita a última data de início válida e as marcações de uso existentes, preservando os registros originais cifrados até exclusão explícita. Datas e detalhes antigos que o novo histórico não representa continuam preservados.

A conexão local ativa `secure_delete`. WAL, SHM, cache, miniaturas, journals, backup Android e logs devem integrar a auditoria física antes de liberação. A exclusão lógica e a limpeza de páginas do SQLite não garantem eliminação física de blocos antigos em memória flash. O APK auditado mantém backups automáticos desativados. A revisão jurídica e a homologação biométrica física continuam pendentes.

## Matriz Android

| Cenário pelo APK oficial | API 28 | API 34 |
| --- | --- | --- |
| Startup nativo, identidade e cabeçalho cifrado | PASS · v8 | PASS · v8 |
| Edição e reabertura de Hábitos | NOT_VERIFIED | PASS |
| Edição, progresso e reabertura de Metas | NOT_VERIFIED | PASS |
| CRUD e revisão de Estudos | NOT_VERIFIED | PASS · v8 |
| Preço, ordem, Sharesheet e checkout de Mercado | PASS · v7 | PASS |
| Humor, sintomas e reabertura de Saúde | PASS | PASS |
| Filtros, histórico e cota em Finanças | NOT_VERIFIED | NOT_VERIFIED |
| Gravação do dia, histórico e exclusão no Check-in | PASS | PASS |
| Controles, duração, conclusão e histórico de Foco | PASS · v7 | PASS · v7 |
| Propagação pelo Início e Analytics | NOT_VERIFIED | NOT_VERIFIED |
| Consentimento, calendário, sintomas, humor e reabertura do Ciclo | PASS · v7 | PASS · v7 |
| Pesquisa de marcador sintético em arquivos e logs | PASS · v7 | PASS · v7 |
| Lembrete do Ciclo, edição, entrega, recorrência e privacidade | NOT_VERIFIED | PASS · v8 |
| Cancelamento e confirmação de PIN do Ciclo | NOT_VERIFIED | NOT_VERIFIED |
| Reabertura depois de reboot Android | PASS · v7 | PASS · v7 |

O roteiro de atualização inicial comparou hashes dos arquivos inteiros de armazenamento seguro, que incluem o journal alterado pela migração. A retomada comparou identidade, namespace, caminho e cabeçalho cifrado em separado. O teste de domínio cifrado verificou a chave em separado. Logs das primeiras tentativas foram preservados. Os registros Android identificam a versão do APK Profile, com hashes próprios de cada revisão. Resultados de cenários parciais não equivalem à homologação de todos os fluxos nas duas APIs.

## Gates obrigatórios

| Gate | Status | Evidência e limite de cobertura |
| --- | --- | --- |
| `HABITS_FULL_CRUD` | NOT_VERIFIED | Edição in-place, concorrência com marcar, desmarcar e excluir, fila vazia, quotas e regressões Flutter. A matriz de interface, histórico por período e cold boot completo permanecem pendentes. |
| `GOALS_FULL_CRUD` | NOT_VERIFIED | Domínio cobre edição com quota cheia, alvo inválido, progresso e mudança de período. Rótulos acessíveis no código. Falta concluir a matriz de interface e cold boot. |
| `STUDY_FULL_CRUD` | NOT_VERIFIED | Domínio cobre edição de disciplina e cartão, exclusão individual e dependências, contadores, preservação da revisão e integração existente com Foco. Faltam ensaios completos de edição e histórico pelo APK. |
| `MARKET_MULTIPLE_LISTS` | BLOCKED | Isolamento de múltiplas listas e limite sintético de 30 aprovados em Flutter. O plano oficial mantém a lista original. A quota Free de listas adicionais depende de decisão do proprietário. |
| `MARKET_REORDER` | PASS | Reordenação transacional por lista e recusa de IDs de outra lista aprovadas em Flutter. A cobertura Android consta da matriz. |
| `MARKET_SHARE` | PASS | Integração com Sharesheet por ação explícita. A evidência Android exige abrir o seletor do sistema com dados sintéticos. |
| `MARKET_FINANCE_INTEGRITY` | PASS | Flutter verificou disputa pela última vaga, repetição concorrente de checkout, cancelamento lógico por seleção alterada, rollback e recibo preservado pela migração cifrada. A matriz detalha o limite do ensaio Android. |
| `HEALTH_FULL_LOCAL_FUNCTIONALITY` | NOT_VERIFIED | Humor, sintomas, hidratação, medicamentos e Ciclo entregues no código. A cobertura de edição, histórico, alarmes e reboot no APK está incompleta. |
| `HEALTH_REMINDER_REGRESSION` | NOT_VERIFIED | Testes de domínio cobrem preservação do alarme em edição só do nome, cancelamento ao alterar período e rollback perante falha nativa. Falta repetir todos os cenários reais de medicamentos e Tarefas da etapa 30. |
| `FINANCE_FREE_QUOTA_10` | PASS | Regressões Flutter cobrem 10 transações ativas, edição com cota cheia, recusa, liberação de vaga e checkout com despesa. A regressão da suíte conserva o comportamento validado na etapa 30. |
| `FREE_PREMIUM_QUOTA_INTEGRITY` | PASS | Cotas de repositório verificadas sob concorrência e direito sintético. A regra Premium cobre 30 e Finanças ilimitadas em testes. Criação de listas Free segue bloqueada na capacidade adicional. |
| `CHECKIN_INTEGRITY` | PASS | Suíte Flutter aprova gravação por dia, atualização e exclusão. A interrupção durante o commit e a revalidação Android completa permanecem pendentes. |
| `FOCUS_API28_API34` | PASS | Flutter aprovou pausa, retomada, conclusão, cancelamento, callback tardio e histórico. A matriz Android diferencia comandos efetivamente comprovados. |
| `HOME_ANALYTICS_INTEGRITY` | NOT_VERIFIED | Regressões Flutter de Início e Analytics passaram. Tarefas, Hábitos, Estudos, Saúde e Finanças leem projeções locais. Mercado repercute pelo lançamento vinculado e Foco por Tarefas e Estudos. Metas não têm indicador direto no Analytics local atual. Falta prova integrada pelos fluxos do APK. |
| `OFFICIAL_APP_FUNCTIONAL_MATRIX` | NOT_VERIFIED | Cobertura Android parcial. O APK Profile tem escopo de laboratório. |
| `LOCAL_DATA_PERSISTENCE` | NOT_VERIFIED | Migração cifrada e reabertura aprovadas em Flutter. Reboot Android preservou identidade, cabeçalho cifrado e registros de Saúde nas duas APIs. Faltam todos os módulos no cold boot e a interrupção determinística de SQLite. |
| `FLUTTER_REGRESSIONS` | PASS | Análise limpa, 2984 aprovações e 459 falhas históricas. Assinaturas novas 0, alteradas 0. Suíte integral no checkpoint de Saúde, Ciclo e Foco e regressão focal do ajuste posterior de preservação legada. |
| `STORAGE_CLEANUP` | PASS | Limpeza limitada à imagem reconstruível e às saídas dedicadas da Etapa 31, com manifesto de descarte e hash do APK preservado. |
| `GITHUB_SYNC` | BLOCKED | Refs remotos conferidos somente por leitura. O complemento veta publicação. As alterações estão na branch local autorizada. |
| `MENSTRUAL_CALENDAR` | PASS | Calendário interativo e legenda semântica distinguem eventos e estimativas. A matriz Android delimita a prova de interface. |
| `MENSTRUAL_CYCLE_CONFIGURATION` | NOT_VERIFIED | Durações configuráveis e validação de faixas aprovadas no domínio. Cobertura Android e reabertura da configuração ainda parciais. |
| `MENSTRUAL_PREDICTION_INTEGRITY` | NOT_VERIFIED | Testes determinísticos cobrem histórico insuficiente, ciclos irregulares, ano bissexto, alteração de datas, configurações, ausência prolongada e aritmética de datas civis. Mudança real de fuso no APK permanece pendente. |
| `MENSTRUAL_FERTILITY_ESTIMATE_SAFETY` | PASS | Domínio recusa estimativas com amostra insuficiente, alta variação, intervalos fora do critério conservador e controle de anticoncepcional ativo. Aviso de uso exclusivo como estimativa presente no fluxo. |
| `MENSTRUAL_FLOW_SYMPTOMS_MOOD` | NOT_VERIFIED | CRUD local, exclusão e preservação de outros registros Saúde verificados em Flutter. A matriz Android cobre apenas os ensaios registrados. |
| `CONTRACEPTIVE_TRACKING` | NOT_VERIFIED | Controle voluntário, uso diário, histórico, edição e cancelamento testados no domínio. Cobertura Android de recorrência e cancelamento ainda necessária. |
| `MENSTRUAL_REMINDER_DELIVERY` | NOT_VERIFIED | API 34 comprovou agendamento, edição, entrega, recorrência e cancelamento. API 28 registrou um callback real. O reagendamento posterior para o mesmo dia foi adiado para a próxima ocorrência e a rodada encerrou sem comprovar todo o ciclo nativo nessa API. O domínio cobriu permissão recusada e falha de cancelamento. |
| `MENSTRUAL_NOTIFICATION_PRIVACY` | NOT_VERIFIED | A implementação nativa usa o canal privado da etapa 30, conteúdo genérico e visibilidade SECRET. Somente as entregas reais registradas qualificam a apresentação Android. |
| `MENSTRUAL_HISTORY_STATISTICS` | NOT_VERIFIED | Histórico de datas, fluxo, sintomas, humor e uso registrado. Médias computadas a partir dos registros. Prova Android e recálculo após exclusão ainda parciais. |
| `MENSTRUAL_ENCRYPTION` | NOT_VERIFIED | Drift usa a conexão cifrada admitida e a migração manteve recibos, fila, chave e integridade. Nas duas APIs, o marcador sintético visível no histórico ficou ausente na busca por texto simples nos arquivos acessíveis do pacote e nos logs inspecionados. A auditoria de resíduos após exclusão e em hardware segue pendente. |
| `MENSTRUAL_ACCESS_CONTROL` | BLOCKED | Flutter validou cancelamento, expiração e isolamento de acesso. A API 34 confirmou a credencial ao habilitar a proteção, mas o ensaio de cancelamento do prompt não qualificou a reabertura da rota. Alteração de credenciais, cobertura adversarial completa e biometria física permanecem pendentes. |
| `MENSTRUAL_SCREEN_PRIVACY` | NOT_VERIFIED | FLAG_SECURE foi observado na janela Android das duas APIs. O fluxo do Ciclo bloqueou o conteúdo ao sair do primeiro plano. Gravação, espelhamento e miniaturas ainda exigem homologação real. |
| `MENSTRUAL_DATA_DELETION` | NOT_VERIFIED | Exclusão total e individual verificadas no domínio; protege as demais métricas. A prova de ausência de resíduos recuperáveis em Android permanece pendente. |
| `MENSTRUAL_ZERO_REMOTE_TRANSMISSION` | PASS | O aplicativo oficial é offline e o manifesto auditado tem zero permissões de rede. Tabelas e operações do Ciclo ficam no runtime local, e os lembretes nativos recebem somente dados opacos de agendamento. |
| `MENSTRUAL_OFFLINE_FUNCTIONALITY` | NOT_VERIFIED | O módulo funciona via repositório local, com escopo Android conforme a matriz. |

## Testes, armazenamento e Git

- Análise Flutter final registrada em `legacy-preservation-analyze.log`. Blocos com 65 testes iniciais de edição, 27 de Mercado/migração, 420 de Saúde, 690 da regressão integrada, seis do ajuste de lembretes e 12 da preservação dos registros legados. Existem interseções entre essas suítes.
- Suíte completa com **2.984 aprovados** e **459 falhas históricas**. O comparador preserva nomes e assinaturas e registrou **0 falhas novas** e **0 assinaturas alteradas**. Os testes históricos permanecem na suíte.
- APK Profile de laboratório x86_64 versão 8, SHA-256 `88AB265EF5583281500014C270DA546EC609D71B2C626D058231274B5DF2CF8D`. O aparelho físico e a compilação não depurável continuam pendentes. Nenhuma dependência nova foi adicionada.
- Espaço físico inicial em C: **39.662.768.128 bytes** e final **39.373.836.288 bytes**. A limpeza e os hashes preservados são registrados em `cleanup-final.json` e nos manifestos privados.
- Checkpoint de edição local `576db07fb1350e9c3b4da894ef4b75e582f8e5b5`. Mercado e revisão `d718aecae47468deab094caa6b187a48f8b5ce28`. Saúde, Ciclo e Foco `b0f6950d55446537204d2c5067a760b0f6f91129`. Preservação de registros legados `e5894aaeb255dd1fef23902bd340f9c8f37dc3fd`. O checkpoint do relatório sucede esses commits.
- GitHub branch `00d7e7a0dd0e8e0156607f08b01a15ee829d4bba`. Main `7b5c5ad98dab88fba370326de269ad2575bac19c`. Backend preservado em `b316df4302e8ae88e5d17af01780d831c0896ab9`. O complemento manteve a entrega local. Não houve push, deploy, alteração da landing page ou publicação na Google Play.

## Preparação para teste pessoal

APK Profile reservado a ensaios sintéticos. O teste pessoal do proprietário permanece bloqueado até concluir a matriz integrada, a revisão de privacidade, o ensaio em hardware para proteção e biometria e a qualificação do APK não depurável. A quota Free de listas de Mercado permanece como decisão de produto. `NO-GO` · `ROLLOUT=CLOSED`.
