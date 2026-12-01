# Life OS · Etapa 37 · Refinamento Premium, acessibilidade e qualificação local

**NO-GO · ROLLOUT=CLOSED · OWNER_REAL_DATA_TEST_READINESS=BLOCKED**

## A. Resumo executivo

O segundo teste exploratório do proprietário no Xiaomi 11 Pro orientou o refinamento do Ciclo, Premium, Privacidade, do catálogo e do arraste no Mercado, de Suporte, da acessibilidade e da separação entre avisos e compromissos.

| Fluxo | Resultado |
| --- | --- |
| Ciclo com registro, calendário e histórico | PASS |
| Premium com preço aprovado e limites reais | PASS |
| Privacidade, backup e exclusão pelo Android | PASS |
| Catálogo rápido | PASS |
| Arraste do Mercado | PASS |
| Suporte local e abertura de e-mail | PASS |
| Acessibilidade | NOT_VERIFIED |
| Avisos e compromissos | PASS |

TalkBack em hardware, biometria física, privacidade visual em espelhamento, alarmes e políticas de bateria do fabricante conservam suas classificações na matriz. A execução em kernel de 16 KiB continua pendente.

## B. Implementação

- O Ciclo troca a faixa de abas por ações no painel e retorno persistente durante a rolagem. O indicador, calendário e histórico leem os registros protegidos. A edição de período seleciona datas dentro da tela e mantém as validações de sobreposição. O diário conserva os campos de texto do domínio e oferece sugestões opcionais. O fluxo usa as três intensidades existentes e deixa o campo em branco quando desconhecido. Sintomas usam o texto já persistido, inclusive a opção explícita Sem sintomas.
- A tela comercial calcula a comparação anual a partir dos preços aprovados em centavos. As cotas e capacidades vêm de PlanLimits. As análises avançadas são apresentadas como indisponíveis e a contratação está desabilitada.
- Privacidade mostra armazenamento, criptografia, proteção e risco de perda dos registros. Os documentos de lançamento continuam em revisão. O único atalho de exclusão abre a configuração oficial do Android após confirmação.
- O catálogo Mercado usa 25 nomes locais e uma busca tolerante a acentos. A confirmação de duplicata é explícita e a verificação inicial ocorre dentro da escrita da lista. O preço continua opcional e a autoridade monetária usa centavos inteiros.
- O proxy do arraste usa uma superfície Material escura com borda própria. As abas passam a rolar horizontalmente em larguras reduzidas ou fontes ampliadas. Os seletores usam a largura disponível. As métricas do gráfico mostram o valor abaixo do rótulo nas larguras ou escalas mais exigentes.
- Suporte envia à ponte Android somente a opção de assunto. O destino é fixo e o Android abre ACTION_SENDTO com mailto. A cópia do endereço funciona como alternativa.
- A Central mostra o aviso persistido e o compromisso projetado a partir da mesma reconciliação. Leitura e dispensa afetam somente o aviso. Conclusão de tarefa, hábito ou revisão vem do módulo de origem. Nenhuma tabela ou migração foi adicionada.

Flo e Clue informaram a separação do calendário e do registro diário. Stardust serviu de referência para acompanhar a etapa do ciclo, e Euki para comunicar privacidade local. A experiência do Life OS usa componentes e conteúdo próprios. [Flo](https://help.flo.health/hc/en-us/articles/4406826542740-Logging-your-symptoms) · [Clue](https://support.helloclue.com/hc/en-us/articles/215935063-How-do-I-track-my-period) · [Stardust](https://apps.apple.com/us/app/stardust-period-tracker/id1495829322) · [Euki](https://eukiapp.org/euki-faqs)

### Arquivos do código e dos testes

- Modificado `android/app/src/officialLocalCandidate/kotlin/com/rafalacerda/lifeos/candidate/OfficialStartupActivity.kt`.
- Modificado `lib/core/theme/local_app_theme.dart`.
- Modificado `lib/features/health/presentation/cycle/local_cycle_screen.dart`.
- Modificado `lib/features/home/presentation/screens/local_navigation_screen.dart`.
- Criado `lib/features/market/data/market_product_catalog.dart`.
- Modificado `lib/features/market/data/market_repository.dart`.
- Modificado `lib/features/market/presentation/market_screen.dart`.
- Modificado `lib/features/notifications/data/repositories/local_notification_inbox.dart`.
- Modificado `lib/features/notifications/domain/models/notification_occurrence.dart`.
- Modificado `lib/features/notifications/presentation/local_inbox_provider.dart`.
- Modificado `lib/features/notifications/presentation/screens/local_notification_center_screen.dart`.
- Modificado `lib/features/premium/presentation/local_premium_screen.dart`.
- Modificado `lib/features/settings/presentation/local_profile_screen.dart`.
- Criado `lib/features/settings/presentation/local_support_screen.dart`.
- Modificado `lib/main_local.dart`.
- Criado `test/features/health/presentation/cycle_refinement_layout_test.dart`.
- Modificado `test/features/market/data/market_repository_test.dart`.
- Criado `test/features/market/presentation/market_refinement_test.dart`.
- Modificado `test/features/notifications/data/repositories/local_notification_inbox_test.dart`.
- Modificado `test/features/settings/presentation/local_premium_screen_test.dart`.
- Criado `test/features/settings/presentation/local_support_privacy_test.dart`.

## C. Evidências visuais

As imagens em `stage37/visual` são renderizações de widgets Flutter reais com dados sintéticos. O acervo Android guarda árvores de acessibilidade e o resultado de cada tentativa de captura padrão com FLAG_SECURE ativo.

- Android v15. 24 de 24 tentativas de captura padrão sem PNG.
- Android v16. 6 de 6 tentativas de captura padrão sem PNG.
- `ciclo-calendario-320-fonte-2x.png`.
- `ciclo-historico.png`.
- `ciclo-primeiro-acesso.png`.
- `ciclo-registrar-dia.png`.
- `ciclo-registrar-menstruacao.png`.
- `ciclo-visao-geral-320-fonte-2x.png`.
- `mercado-320-fonte-2x.png`.
- `mercado-arraste.png`.
- `mercado-catalogo.png`.
- `mercado-graficos-320-fonte-2x.png`.
- `mercado-historico-320-fonte-2x.png`.
- `mercado-premium-graficos-320-fonte-2x.png`.
- `mercado-premium-historico-320-fonte-2x.png`.
- `notificacoes-avisos.png`.
- `notificacoes-compromissos.png`.
- `premium.png`.
- `privacidade.png`.
- `suporte.png`.

## D. Testes e regressões

- Análise estática aprovada. Focais com 110 aprovações.
- Regressão completa com 3017 aprovações e 459 falhas. Referência com 3.009 aprovações e 459 falhas históricas.
- Novas 0. Resolvidas 0. Assinaturas alteradas 0.
- Os testes combinaram 320, 360, 390 e 412 px com 1×, 1,3× e 2×. Cobriram teclado e rolagem de formulário, cancelamento do arraste, mudança de mês e ano, validade bissexta no domínio, quotas, centavos e preservação de compromissos.
- As alterações nativas ficaram circunscritas ao comando de suporte, sujeito à admissão e à identidade vigentes. A referência anterior de segurança e os ensaios das barreiras do repositório permanecem vinculados à matriz.

| API | v14 confirmado | Atualização v14→v15→v16 | Casos nativos v15 | Casos nativos v16 |
| --- | --- | --- | --- | --- |
| 28 | 14 | PASS | retained PASS, market PASS, premium PASS, privacy PASS, support PASS, cycle PASS | retained PASS, notifications PASS |
| 34 | 14 | PASS | retained PASS, market PASS, premium PASS, privacy PASS, support PASS, cycle PASS | retained PASS, notifications PASS |

Ciclo, lista do Mercado, Premium, Privacidade e Suporte foram exercitados no v15. A revisão v16 ficou restrita ao gráfico Premium do Mercado, validado com o repositório sintético em Flutter. No Android, o v16 repetiu a retenção e exercitou o acesso à Central.

API 28, support. Ausência de app de e-mail tratada no Android.


API 28, notifications. O aviso permaneceu dispensado e o hábito pendente após reiniciar o processo.


API 34, support. Android abriu a interface externa. O teste encerrou na abertura.


API 34, notifications. O aviso permaneceu dispensado e o hábito pendente após reiniciar o processo.


API 28, leitores de tela presentes. Nenhum pacote no perfil sintético.


API 34, leitores de tela presentes. package:com.google.android.marvin.talkbackoverlay, package:com.google.android.marvin.talkback

TalkBack na API 34, NOT_VERIFIED. Os atalhos e gestos não comprovaram foco de leitura nos dois seletores da Central.
A configuração de acessibilidade do perfil sintético foi restaurada após o ensaio.
O teste físico com leitor de tela permanece pendente. [Navegação por teclado no TalkBack](https://support.google.com/accessibility/android/answer/6110948?hl=pt-BR)

## E. Matriz de 122 gates

Etapa 36 com 74 PASS, 45 NOT_VERIFIED, 3 BLOCKED e 0 FAIL.

Etapa 37 com 77 PASS, 42 NOT_VERIFIED, 3 BLOCKED e 0 FAIL.

A Etapa 36 rebaixou os gates abaixo ao aplicar novamente a exigência de evidência no candidato.

- `MENSTRUAL_ACCESS_CONTROL` passou de PASS para NOT_VERIFIED. A rota protegida e o repositório reutilizam as barreiras existentes. Registros de abertura do v14 abaixo. Repetir PIN incorreto e correto, retorno do segundo plano e independência do bloqueio global no v14 em ambas as APIs. Estado na Etapa 37. NOT_VERIFIED.
- `HOME_MENSTRUAL_PRIVACY` passou de PASS para NOT_VERIFIED. A Home e a Central consultam tipos e fontes locais permitidos. O catálogo vai a Saúde pelo fluxo normal. Repetir auditoria de inferência em telas e compartilhamento com registros de Ciclo no v14. Estado na Etapa 37. NOT_VERIFIED.
- `MARKET_HISTORY_VISUAL_INTEGRITY` passou de PASS para NOT_VERIFIED. As consultas e os componentes do histórico permanecem preenchidos a partir do repositório. Repetir conferência de renderização com o plano Premium sintético no v14. Estado na Etapa 37. PASS.
- `MARKET_CHART_VISUAL_INTEGRITY` passou de PASS para NOT_VERIFIED. O gráfico continua montado sob demanda na aba autorizada. Repetir conferência de renderização com o plano Premium sintético no v14. Estado na Etapa 37. PASS.

| Gate revisto | Antes | Agora | Evidência e cobertura |
| --- | --- | --- | --- |
| OWNER_SYNTHETIC_TEST_READINESS | PASS | PASS | Atualizações v14→v15→v16 com nome e hábito preservados nas APIs [28, 34]. Roteiro físico com dados sintéticos. |
| RELEASE_NON_DEBUGGABLE | PASS | PASS | Manifesto, classes DEX, certificado, tarefas Gradle e alinhamento estático do candidato. Execução em hardware com kernel de 16 KiB tem gate próprio. |
| MARKET_UI_RESPONSIVENESS | NOT_VERIFIED | PASS | Quatro larguras e três escalas no Flutter. Abas roláveis em 320 px com fonte 2×. Conferir com TalkBack e fonte de sistema no Xiaomi. |
| MARKET_REORDER | PASS | PASS | Fixture real exercitou proxy escuro, cancelamento e estado do repositório. Arraste com toque e TalkBack no hardware. |
| PREMIUM_UI_CONSISTENCY | PASS | PASS | Comparativo PlanLimits e preço com 320 px e 2×. Verificações do APK por API abaixo. Comparar aparência no Xiaomi. |
| MARKET_HISTORY_VISUAL_INTEGRITY | NOT_VERIFIED | PASS | Recibo e gráfico do repositório Premium sintético renderizados em Flutter a 320 px e 2×. Renderização e gestos em aparelho físico. |
| MARKET_CHART_VISUAL_INTEGRITY | NOT_VERIFIED | PASS | Recibo e gráfico do repositório Premium sintético renderizados em Flutter a 320 px e 2×. Renderização e gestos em aparelho físico. |

Os demais gates retêm seus estados e referências anteriores em `stage37/decision.json`.

## F. APK

- Pacote `com.rafalacerda.lifeos`. versionCode `16`, versionName `1.0.0`, tamanho 54487157 bytes. O v14 tinha 54356085 bytes.
- SHA-256 `A4AEC2A855EDB0FD25F810F05636A05344609DA860BEC7E6C927952AC82C6CF0`. Certificado `703357B8F310F7D06E21336EF1727580E98A0112A42795623D2D186D11554373`.
- A qualificação binária registrou R8 True, depuração False, alinhamento APK True e ELF True. ABIs ARM64 e x86_64 verificadas no acervo.
- Permissões observadas. android.permission.POST_NOTIFICATIONS, android.permission.RECEIVE_BOOT_COMPLETED, android.permission.SCHEDULE_EXACT_ALARM, android.permission.USE_BIOMETRIC, android.permission.USE_FINGERPRINT, com.rafalacerda.lifeos.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION.
- O caminho absoluto do APK está no registro de entrega privado e nos marcadores da missão.

## G. Git e publicação

- Branch `refactor/launch-local-first-20261117`. HEAD inicial e remoto verificado `a6989760d863a5eff2dbdecbf287c2f2ff91a3f6`. Commit de código do v16 `c449f50d5957729af685e83a44de850c0d7eceea`.
- Main conferida em `7b5c5ad98dab88fba370326de269ad2575bac19c`. Backend conferido em `b316df4302e8ae88e5d17af01780d831c0896ab9`. Commit do relatório e conferência final em `stage37/git-final.json`.
- Trabalho mantido em commits locais conforme a missão. Publicação e deploy continuam fechados.

## H. Armazenamento

- Espaço inicial 35868024832 bytes. Espaço final 33674899456 bytes.
- 344 evidências da Etapa 36 reconferidas. Foram preservados os APKs intermediários, certificados, mapas R8, árvores Android, logs e imagens.
- Intermediários do lote Gradle liberados conforme inventário. 2620 arquivos.

## I. Terceiro teste físico no Xiaomi 11 Pro

Usar um perfil exclusivo de teste e registros sintéticos. Instalar manualmente o v16 por cima do v14, conservar a instalação e conferir o nome do perfil e um registro de teste antes e depois.

1. **Ciclo.** Em um perfil sintético que ainda não ativou o módulo, percorra a configuração com dados desconhecidos. Registre início e término fictícios, escolha um dia no calendário, salve fluxo e sintomas e confira o histórico. Volte do segundo plano para conferir a proteção independente, se configurada.
2. **Premium.** Confirme o plano atual, R$ 19,90 ao mês, R$ 179,90 no ano e o comparativo Free/Premium. Confira se a contratação está indicada como indisponível.
3. **Privacidade.** Confira a explicação sobre dados locais e falta de backup em nuvem. Abra o diálogo dos Ajustes do Android e volte antes de limpar dados.
4. **Catálogo Mercado.** Pesquise cafe, escolha Café, informe quantidade e deixe preço em branco. Adicione um nome próprio e tente repetir Café para conferir o diálogo de confirmação.
5. **Arraste.** Use dois produtos sintéticos. Arraste um item, observe a superfície e solte em outra posição. Feche e reabra a lista para conferir a ordem.
6. **Suporte.** Confira o endereço, copie-o e abra cada opção de rascunho. Encerre o ensaio na tela de composição.
7. **Acessibilidade.** Aumente a fonte nas configurações do aparelho e percorra Ciclo, Premium, Privacidade, Mercado e Central. Confira a rolagem e os rótulos com TalkBack se disponível.
8. **Avisos e compromissos.** Cadastre uma prova fictícia para hoje. Leia ou dispense o aviso, abra Compromissos e confira a prova. Edite a data ou cancele a prova para conferir a atualização.

## J. Continuidade

A continuidade registra a revisão local, o caminho absoluto do APK, a verificação do remoto e os gates físicos abertos. Preserve as instalações sintéticas e os arquivos de evidência nas próximas rodadas.
