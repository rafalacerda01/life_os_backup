# Etapa 29 — Homologação funcional do APK Local-First

Execução entre 22 e 23 de novembro de 2026 no checkout oficial de `refactor/launch-local-first-20261117`, a partir de `20a571d1360265471a21f95a7981aecfcdafaad5`. Os ensaios Android usaram AVDs exclusivos, perfis sintéticos, modo avião, Wi-Fi desligado e ausência de rede padrão. A entrada foi `lib/main.dart`, iniciada por `OfficialStartupActivity` no pacote `com.rafalacerda.lifeos`.

**Decisão `NO-GO` · `ROLLOUT=CLOSED`.** O APK assinado em modo Profile fica disponível para ensaios sintéticos. O candidato para uso pessoal segue bloqueado pela matriz incompleta e pela falta de homologação em hardware com uma compilação não depurável.

## Correções

- Tarefas permite editar título, prioridade e data, além de filtrar pendentes e concluídas. O repositório atualiza a linha existente no banco admitido, preserva conclusão e ID, rejeita ID ausente e mantém a fila remota intacta. O seletor de data encerra o foco do campo. A recusa da quarta tarefa Free agora aparece dentro do formulário com anúncio para acessibilidade.
- A Activity oficial declara `adjustResize`. O manifesto mesclado confirmou `0x00000010` depois que o ensaio com o seletor de data expôs a sobreposição do teclado ao formulário.
- O controle principal de Foco passou a expor seu estado e ação como botão acessível no Android. A lógica do temporizador foi preservada.
- A regressão Flutter cobre edição com cota cheia, validação, preservação de ID e estado, ausência de fila e recusa após exclusão, além do fluxo pela interface.

## Flutter e histórico

`flutter analyze --no-pub` passou. A suíte focal aprovou 420 testes. A suíte completa aprovou 2.968 e reproduziu as mesmas 459 falhas da etapa 28, com um teste aprovado a mais. O comparador encontrou zero falhas novas, zero falhas resolvidas e zero mudanças de assinatura.

As 54 falhas em arquivos compartilhados foram classificadas por teste. São 15 de `sync_manager` com ACK e sessão remota, 34 de descarte de notificações com fixtures Firestore, quatro de ACK/pull de Estudos e uma de confirmação remota de Hábitos. Dez nomes de testes descrevem invariantes também relevantes no runtime local, incluindo descarte, não ressurreição e sobrevivência à reabertura. Os caminhos locais correspondentes foram conferidos na suíte focal. A classificação mantém as 54 falhas no inventário histórico e não converte o resultado da suíte completa em aprovação.

## APK e fronteira nativa

O APK final de laboratório tem `versionCode 2`, `minSdk 28` e `targetSdk 36`, com `arm64-v8a` e `x86_64`. SHA-256 `1e3272b723733dc2e48ce87aacd304448dadcf29b3c723341e6e5587b113245c`. A análise verificou manifesto, regras de backup, alinhamento de 16 KiB e zero classes dos SDKs remotos pesquisados. O APK é depurável, assinado para ensaio e destinado a perfis sintéticos. Na API 28 o Android recusou a abertura do servidor de depuração da VM no endereço local, e a sessão Dart abriu após a admissão nativa.

O registro explícito após admissão nativa inclui Flutter Android Lifecycle, FlutterSecureStorage, JNI e JNI Flutter, SharedPreferences, LocalAuth e PermissionHandler. O manifesto não concede `INTERNET`. O receptor privado de alarmes de tarefas usa `:local_candidate_worker` e declara `BOOT_COMPLETED` e `MY_PACKAGE_REPLACED`. Os lembretes de Saúde continuam indisponíveis no caminho oficial. Compartilhamento não está exposto no Mercado oficial e não foi encontrado consumidor oficial de seleção de arquivos. A presença de uma classe ou permissão no APK não é evidência de funcionamento dessa capacidade.

## Preservação

Foram revalidados 1.282 hashes de etapas anteriores e seis configurações protegidas. O backend foi verificado em `b316df4302e8ae88e5d17af01780d831c0896ab9`. Um log da etapa 28 foi sobrescrito durante a primeira consulta de refs, restaurado e conferido pelo SHA-256 original. O build preliminar e as evidências da tentativa com o teclado aberto foram mantidos no laboratório.

## Resultados por módulo

As rodadas da API 34 usaram APKs oficiais da etapa. O primeiro APK de laboratório cobriu Saúde, Mercado, Finanças, Analytics e o nome do perfil. A rodada seguinte cobriu Hábitos, Metas, Check-in e o descarte na Central. As duas versões foram arquivadas com os próprios hashes e registros. O último binário acrescentou o ajuste de teclado no manifesto Android.

| Módulo | Operações comprovadas pela interface | Cobertura restante |
| --- | --- | --- |
| Tarefas | `PASS` nas APIs 28 e 34 para criar, editar título, prioridade e data, concluir, filtrar, rejeitar a quarta e excluir. A edição reapareceu após o cold boot. | Na API 28, a edição de data passou pelo calendário. A digitação direta da data com o teclado AOSP ficou `NOT_VERIFIED`. |
| Hábitos | `PASS` criação, conclusão, histórico depois de reabrir e exclusão. | `BLOCKED` edição sem ação na tela. `NOT_VERIFIED` cota pelo APK. |
| Metas | `PASS` criação, progresso de 0 a 2, conclusão e exclusão. | `BLOCKED` edição sem ação na tela. `NOT_VERIFIED` cota pelo APK. O controle de incremento ainda não tem rótulo acessível próprio. |
| Estudos | `PASS` criação de disciplina e flashcard, leitura de pergunta e resposta, revisão, retorno à lista, recusa da quarta disciplina Free e exclusão. | `BLOCKED` edição sem ação na interface oficial. `NOT_VERIFIED` histórico por disciplina após cold boot. |
| Foco | `PASS` na API 34 para vincular tarefa, iniciar, pausar, retomar e redefinir. O relógio preservou `00:56` durante a pausa, avançou para `00:52` após retomada e voltou a `01:00` ao redefinir. Depois de 64 segundos com o launcher em primeiro plano, a sessão havia concluído e o processo era o mesmo. | Na API 28, o registro mostra pausa, retomada, redefinição e o relógio de intervalo `05:00` no retorno. A captura ficou parcialmente visível e o roteiro marcou a asserção do cabeçalho `NOT_VERIFIED`. O ensaio manteve o processo vivo e preservou a proteção de captura da janela. |
| Finanças | `PASS` entrada, despesas, edição da décima com cota cheia, recusa da 11ª, filtros, categoria, saldo e exclusão. O saldo mudou de R$ 12,25 para −R$ 12,75 ao excluir a entrada de teste. | `NOT_VERIFIED` cobertura de todos os filtros, histórico e persistência financeira no build final em ambas as APIs. |
| Mercado | `PASS` inclusão, edição de quantidade, remoção, checkbox, checkout de R$ 4,75, histórico e despesa única vinculada. A edição permitida na despesa manteve as restrições do recibo, que conservou R$ 4,75. | `BLOCKED` reordenação, lista adicional e compartilhamento sem ações no fluxo oficial. |
| Saúde | `PASS` hidratação, criação e exclusão de medicamento, configuração e reabertura do ciclo. | `BLOCKED` alarmes clínicos no caminho atual. `NOT_VERIFIED` humor, sintomas, edição e cota. |
| Check-in | `PASS` gravação, atualização do registro do dia, histórico com uma linha, reabertura e exclusão. | `NOT_VERIFIED` recuperação de Check-in após interrupção durante a escrita. |
| Início e Analytics | `PASS` consulta ao saldo local atualizado após edição financeira. | `NOT_VERIFIED` propagação dos demais módulos e restrições Free na interface. |
| Perfil | `PASS` alteração do nome e perfil novo na API 34 com identidade, namespace e chaves diferentes. | A compatibilidade biométrica em hardware permanece pendente. |
| Notificações | `PASS` geração local por hábito, atualização, descarte e ausência após reabrir. Na API 34, o alarme de Tarefas foi entregue, a próxima ocorrência ficou a 24 horas e os callbacks nativos rearmaram após substituir o APK e reiniciar. O cancelamento também passou. | `NOT_VERIFIED` segunda entrega após 24 horas e alarme pelo APK final na API 28. Os lembretes de Saúde têm gate próprio. |

## Persistência e encerramento controlado

Na API 34, a atualização, a reabertura e o cold boot conservaram a instalação, o banco com cabeçalho cifrado e a tarefa. O ensaio de interrupção executou um toque em Salvar seguido de `am force-stop` no pacote sintético. Após reabrir, havia um registro novo visível, a tarefa editada continuava acessível e os fingerprints das chaves correspondiam ao estado anterior. A janela interna do commit SQLite permanece sem prova de interrupção determinística.

Na primeira passagem pela API 28, o perfil abriu com a mesma identidade e as mesmas chaves após a atualização. A tarefa estava abaixo da área inicial da tela. A rolagem confirmou a retenção no APK final, e a reabertura e o cold boot conservaram a edição feita pelo calendário.

O ANR arquivado na etapa 28 estava associado a uma caixa de diálogo do SystemUI. Na etapa 29, dois eventos da API 34 identificaram o launcher Android. Os rastros de saída do Life OS foram examinados separadamente e não registraram ANR do pacote nos ensaios inspecionados. A causa sistêmica ainda não foi reproduzida de forma controlada.

Em Estudos, uma repetição do roteiro criou duas disciplinas sintéticas com o mesmo título. O seletor ficou ambíguo. A retomada usou um título próprio e comprovou a revisão e a exclusão, além da recusa da quarta disciplina. A tentativa anterior permanece arquivada.

## Gates

| Gate | Status | Evidência e limite |
| --- | --- | --- |
| `OFFICIAL_APP_FUNCTIONAL_MATRIX` | `FAIL` | A matriz contém ações exigidas sem implementação no caminho oficial e operações ainda sem ensaio. |
| `TASKS_FULL_CRUD` | `PASS` | CRUD, filtros, cota Free e reabertura do APK final nas APIs 28 e 34. O caminho de edição da data na API 28 foi o calendário. |
| `FOCUS_LIFECYCLE` | `PASS` | Contador, controles, tarefa vinculada e conclusão no mesmo processo em segundo plano na API 34. O cenário de apresentação completo na API 28 ficou sem prova. |
| `HEALTH_REMINDERS` | `BLOCKED` | O caminho oficial não oferece agendamento de Saúde. A entrega Android comprovada nesta etapa foi a do lembrete de Tarefas. |
| `PIN_BIOMETRIC_SECURITY` | `BLOCKED` | O PIN sintético protegeu o app após cold boot e liberou a tarefa após autenticação. O cancelamento do prompt e a biometria física ficaram sem prova. |
| `ANDROID_PLUGIN_INTEGRITY` | `PASS` | Manifesto mesclado, registro após admissão, armazenamento cifrado e entrega do alarme de Tarefas na API 34. Compartilhamento e seleção de arquivos não fazem parte do fluxo oficial testado. |
| `LOCAL_DATA_RESILIENCE` | `NOT_VERIFIED` | Atualização, cold boot, preservação de identidade e encerramento logo após Salvar aprovados nos cenários descritos. A interrupção dentro do commit e a recuperação de todos os módulos permanecem sem prova. |
| `SHARED_TEST_FAILURE_TRIAGE` | `PASS` | 54 falhas classificadas e nenhuma assinatura nova na suíte completa. As 459 falhas anteriores continuam abertas. |
| `ANDROID_API28_API34` | `PASS` | O mesmo hash do APK final foi conferido nos dois AVDs. Startup, atualização, armazenamento cifrado e Tarefas passaram. A cobertura completa dos módulos e o ARM64 em hardware permanecem pendentes. |
| `APP_ANR_INVESTIGATION` | `PASS` | Dois eventos foram atribuídos ao launcher. O ANR anterior do SystemUI foi preservado. A causa sistêmica continua sem reprodução controlada. |
| `OWNER_TEST_BUILD_READINESS` | `BLOCKED` | APK Profile disponível para dados sintéticos. Ainda faltam a matriz completa e o teste em dispositivo físico com build não depurável. |

Os gates `STORAGE_CLEANUP` e `GITHUB_SYNC` usam as medições e a comparação de refs no fechamento, registradas em `stage29/decision.json`, `cleanup-final.json` e `github-push.json` no workspace privado. As evidências por API, a triagem das 54 falhas e os hashes ficam nessa mesma pasta.

## Armazenamento e entrega

`STORAGE_CLEANUP=PASS`. A unidade C: tinha 33,85 GB no início da etapa e 34,60 GB após a limpeza final. O lote recuperou 3,64 GB medidos de espaço livre. Duas cópias redundantes de APK já arquivadas recuperaram 0,18 GB em lotes anteriores. Foram retirados apenas a saída Gradle dedicada, a extração reproduzível da imagem API 28 e as duplicatas com hash conferido. Os manifestos de descarte detalham os arquivos. Os AVDs e seus bancos, chaves e journals foram preservados.

- Tarefas, regressões Flutter e ajuste de janela Android no commit `4b57e279ca6ee29a43a04fb574e529505678155b`.
- Acessibilidade do controle de Foco no commit `355fbe161e7252e530d9f37a433643455e2555b7`.
- A publicação autorizada se restringe à branch de desenvolvimento. A conferência de automações e dos SHAs está no registro de encerramento.
- Próximo bloqueio de produto. Qualificar lembretes de Saúde com a admissão nativa, completar as ações da matriz e validar a proteção de sessão com um APK não depurável em dispositivo físico.
