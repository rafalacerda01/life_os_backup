# Etapa 28 · Startup Android Local-First

`NO-GO` · `ROLLOUT=CLOSED`

O Life OS ainda não teve publicação pública, conforme confirmado pelo proprietário. A migração histórica UID/P1 tem o estado `NOT_REQUIRED_FOR_INITIAL_PUBLIC_RELEASE`. A recusa segura de bancos ou chaves incompatíveis e as evidências anteriores continuam fazendo parte das proteções do produto.

## Implementação

O build padrão Android agora liga a Activity e o receiver nativo qualificados ao entrypoint `lib/main.dart`. A Activity admite um processo por instalação via locks, journal e identidade. O Flutter recebe essa admissão antes de ler o SecureStorage ou abrir o Drift e atesta a identidade antes da UI. O receiver usa a mesma barreira para o alarme de tarefas e callbacks de reboot ou atualização. As regras de backup CE/DE permanecem restritivas.

O startup padrão deixou de inicializar Firebase, App Check, App Measurement e Crashlytics. Saiu também a aplicação dos plugins Gradle Google Services e Crashlytics. Os plugins nativos remotos, Billing, credenciais, compartilhamento e outros consumidores exclusivos dos hosts históricos foram excluídos do APK oficial auditado. O registrador automático Java foi retirado desse build. A atividade admite exclusivamente os plugins locais que registra após a barreira. Sync remoto e Functions ficam fora do startup e das operações do perfil local. O pacote auditado também exclui a permissão de Internet.

Os pacotes Dart compartilhados, SDKs usados por testes históricos, scripts Cloud Functions, ferramentas UID/P1 e `lib/main_legacy.dart` ficam no checkout para os consumidores existentes. Os testes antigos passaram a importar o entrypoint histórico de forma explícita. O backend independente permanece em `b316df4302e8ae88e5d17af01780d831c0896ab9`. O plano no runtime Local-First começa como Free. O limite Free de Finanças permanece em dez transações ativas. O domínio permite transações ilimitadas para o direito Premium validado, recurso que ainda depende do Billing.

## Gates

| Gate | Estado | Evidência |
| --- | --- | --- |
| `FRESH_INSTALL_LOCAL_FIRST` | PASS | Instalação vazia nas APIs com prova, sem login, seguida de criação de tarefa sintética. |
| `OFFICIAL_LOCAL_FIRST_STARTUP` | PASS | O launcher do APK padrão executa `lib/main.dart` após a admissão nativa. |
| `NATIVE_PRE_DART_ADMISSION` | PASS | Ordem do runtime confirmada por PID, recusa de journal pendente e hashes preservados. |
| `LOCAL_DATABASE_ENCRYPTION` | PASS | Cabeçalho cifrado, estado CE e reabertura com a mesma chave observados no APK padrão. |
| `LOCAL_IDENTITY_INTEGRITY` | PASS | Compara UID, namespace e impressões da chave após update e reboot, além de isolamento entre perfis quando comprovado. |
| `OFFLINE_MODULES` | NOT_VERIFIED | Há fluxos de interface e cobertura focal descritos abaixo. CRUD completo, limites, persistência e falhas ainda precisam ser fechados módulo a módulo. |
| `LOCAL_DATA_PERSISTENCE` | PASS | A tarefa sintética, a identidade e as impressões das chaves foram verificadas após encerramento, atualização e reboot nas APIs com prova. |
| `LOCAL_FIRST_UPDATE` | PASS | APK v1 → v2 com assinatura de teste compatível e dados retidos. |
| `ANDROID_MIN_SDK` | PASS | O APK final de teste anuncia API 28 mínima e API 36 alvo. APIs 28 e 34 são a matriz deste ensaio. |
| `LEGACY_RUNTIME_REMOVAL` | PASS | APK oficial sem permissões de Internet/Billing, providers Firebase, telemetria ou classes dos SDKs remotos auditados. |
| `FLUTTER_LOCAL_REGRESSIONS` | PASS | Suíte focal aprovada e comparação abrangente com a etapa 27. Falhas compartilhadas continuam rastreadas. |
| `DISTRIBUTION_BUILD_READINESS` | BLOCKED | AAB local sem assinatura montado e auditado. Faltam a assinatura de distribuição, Play Internal Testing e ensaio em dispositivo com páginas de 16 KiB. |
| `STORAGE_CLEANUP` | PASS | Apagados somente intermediários verificados com consumidores encerrados. |
| `GITHUB_SYNC` | NOT_VERIFIED | O resultado pós-push registra o SHA remoto, hooks, workflows e Vercel. |

## Resultados e limites da homologação

- Análise estática limpa. 419 testes focais aprovados. Suíte completa com 2967 aprovados e 459 falhas. A comparação encontrou 0 testes novos com falha e 0 assinaturas alteradas.
- Das 459 falhas, 405 pertencem a autenticação, transporte e sincronização legados. Outras 54 estão em repositórios ou serviços compartilhados e ainda precisam de triagem por comportamento. 134 casos mencionam explicitamente infraestrutura ou admissão de fixture histórica. O inventário por teste fica no workspace privado.
- Navegação Android observada em Tarefas, Finanças, Hábitos, Metas, Check-in, Estudos, Saúde, Início. Ações adicionais comprovadas pelo operador em task_delete, habit, goal, check_in, study, flashcard, hydration, medication, cycle, profile_name, notifications, analytics. Ações adicionais sem prova completa em focus. Navegação sozinha conta apenas como abertura da tela.
- A interface admitiu dez transações ativas, recusou a 11ª e editou a décima com a quota cheia. Mercado manteve o recibo e a despesa vinculada, e Analytics refletiu o saldo atualizado.
- O teste de domínio de Finanças com direito Premium verificado passou. O APK segue aplicando o plano Free enquanto o Billing estiver fora da integração.
- AAB local sem assinatura para arm64-v8a, armeabi-v7a, x86_64. SHA-256 `f4c4b9c157e5dd08f75d9593a30ae3e2373a4ed139560916483d4e3ce5e3997f`. A verificação estática do alinhamento ELF de 16 KiB ficou aprovada nos segmentos de 64 bits.
- O teste nativo usa APKs profile assinados para o laboratório e dados sintéticos. A recusa por journal pendente foi induzida no AVD. Encerrar uma transação SQLite em andamento ainda precisa de ensaio determinístico no APK integrado.
- Na API 34, o perfil secundário recusou um banco cifrado com a chave de outro perfil de laboratório. O proprietário original e o perfil secundário mantiveram suas chaves e o conjunto de arquivos recuperado abriu com a identidade original.
- Salvar o nome do perfil alterou o payload cifrado do SecureStorage. No reencontro com os dados após reboot, a mesma identidade, o invólucro da chave e a tarefa permaneceram válidos.
- Durante o build release, a interface do sistema da API 34 apresentou ANR. A ocorrência e as tentativas interrompidas ficaram arquivadas. Na API 28, o pedido de contatos do teclado AOSP foi recusado e o operador retomou a mesma instalação sintética.
- A API mínima do pacote Android oficial passa a 28. O candidato depende de `Application.getProcessName()` para validar o processo antes do Dart. A mudança exclui Android 7.0 a 8.1. `targetSdk 36` atende o requisito atual para primeira submissão na Play. [Requisitos de API alvo na Google Play](https://developer.android.com/google/play/requirements/target-sdk) · [Tamanhos de página de 16 KiB](https://developer.android.com/guide/practices/page-sizes).

| Ação adicional na API 34 | Resultado |
| --- | --- |
| criação e exclusão de tarefa descartável | Observado no APK |
| criação de hábito | Observado no APK |
| criação de meta | Observado no APK |
| registro de métricas | Observado no APK |
| criação de disciplina | Observado no APK |
| criação e leitura de flashcard | Observado no APK |
| início e pausa de sessão | Sem prova conclusiva nesta rodada |
| registro de hidratação | Observado no APK |
| criação de medicamento | Observado no APK |
| configuração de ciclo | Observado no APK |
| alteração do nome local | Observado no APK |
| abertura da central local | Observado no APK |
| visualização de saldos locais | Observado no APK |

O APK oficial usa o receiver local de tarefas. A tela de Tarefas expõe criação, conclusão e exclusão, e a edição de uma tarefa existente ainda precisa de um fluxo de interface. Entrega de novos lembretes de saúde no Android e auditoria completa de PIN, biometria e permissões precisam de homologação funcional adicional.

## Armazenamento e evidências

Espaço físico inicial em C com 28,255,764,480 bytes e final com 34,311,610,368 bytes. Foram conferidos os hashes anteriores até a etapa 27 e seis arquivos de configuração protegidos. Os AVDs descartáveis, suas bases, WAL/SHM, chaves, journals, APKs de evidência e o ZIP verificado do SDK foram preservados em armazenamento privado. Os arquivos detalhados de descarte ficam nos CSVs privados da etapa 28.

Foram desalocados 2,684,420,096 bytes de blocos zerados do snapshot histórico identificado. O arquivo, seu SHA-256, o tamanho lógico e os hashes dos arquivos vizinhos foram preservados.

- `C:\life_os\build\stage28-gradle` · 4413 arquivos · 1,693,937,664 bytes físicos recuperados.
- `C:\Users\Rafa\.codex\.chatgpt-projects\g-p-6ab194b9dbcc81919c1b2ec093e211fa\launch-local-first-20261117\stage28\api28-image` · 12 arquivos · 2,800,799,744 bytes físicos recuperados.

## Rota para homologação final

1. Testar pessoalmente em dispositivo Android descartável ou perfil dedicado e fechar CRUD, acessibilidade, limites Free, interrupções e lembretes ainda em aberto. Revisar a persistência após reinicialização e atualização do próprio produto.
2. Decidir se autenticação opcional traz um benefício concreto. Preservar a identidade local em qualquer vínculo posterior e tratar Analytics como decisão separada de privacidade.
3. Homologar o Premium mensal/anual e Google Play Billing com um backend mínimo de validação de compras, expiração, revogação e direito offline autenticado.
4. Completar a auditoria de privacidade, preparar a assinatura AAB e testar o canal interno da Play, APIs 28/34 e um dispositivo recente de 16 KiB. Submeter a uma auditoria independente antes de liberar o rollout.

A base desta etapa foi `a955c0bc7482ca96b61d7c85e55b4cd16c5b3086`. A publicação de código, quando validada, usa somente a branch `refactor/launch-local-first-20261117`.
