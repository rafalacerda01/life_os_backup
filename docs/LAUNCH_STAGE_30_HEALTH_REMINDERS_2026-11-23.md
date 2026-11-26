# Etapa 30 — Lembretes de Saúde no Android Local-First

Base `0c51e23664ccc630561f5031eebc804509d893f2` em `refactor/launch-local-first-20261117`. Aplicativo oficial `com.rafalacerda.lifeos`, entrada `lib/main.dart`. Os ensaios usam AVDs exclusivos e perfis sintéticos, com modo avião, Wi-Fi desligado e sem rede padrão. `NO-GO` · `ROLLOUT=CLOSED`.

## Inventário e escopo

| Caminho | Implementação e alcance |
| --- | --- |
| Medicamentos | `HealthRepository.local` e a tabela Drift `Medications` mantêm UUID, início, duração e término no banco cifrado do perfil. O app oficial agora oferece um horário diário por medicamento ativo. Salvar o medicamento e agendar são ações separadas. |
| Medicamentos no legado | `MedicationReminderLifecycleService` e `MedicationReminderSessionReconciler` mantêm alarmes ligados à sessão, via `NotificationService` e `OwnedNotificationService`. O legado considera a preferência `medication_reminders`. A entrada oficial não registra esse plugin nem oferece a tela legada de notificações inteligentes. |
| Central local | `LocalNotificationInbox`, `NotificationModuleReconciler` e `NotificationDao` derivam cartões `health_med_…` no Drift. Os cartões e os descartes ficam dentro do app. A notificação Android usa outro registro e texto genérico. |
| Ciclo | O legado tem pílula, contraceptivo e lembrete pessoal, horários diários ou dias da semana, privacidade configurável, adiar e ações de conclusão. A seção já ficava desativada no caminho oficial e segue sem integração. Requer homologar a autoridade das ações e a privacidade dos textos configuráveis. |
| Hidratação | Há registro de consumo e meta local. A auditoria não encontrou agendador configurável de hidratação. |
| Registro legado | `NativeNotificationRegistry` mantém a propriedade de alarmes do plugin no fluxo anterior. A nova integração usa `health-reminders.json` e `health-reminders.pending` na área CE `no_backup` do coordenador oficial. O worker de Saúde não abre Drift nem SecureStorage. |
| Android | O receiver privado existente continua em `:local_candidate_worker`. Saúde usa uma ação de entrega separada e reconstitui após `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `TIMEZONE_CHANGED` e `TIME_SET`. Os plugins oficiais continuam sendo Lifecycle, SecureStorage, JNI, JNI Flutter, SharedPreferences, LocalAuth e PermissionHandler. |
| Permissões e canais | `POST_NOTIFICATIONS` é solicitada na ação explícita. `RECEIVE_BOOT_COMPLETED` e o acesso especial `SCHEDULE_EXACT_ALARM` já existiam. O canal de Saúde `official_local_private_reminder` é independente do canal de Tarefas. |

## Segurança e comportamento

A sessão Dart captura a admissão antes da solicitação de permissão e confere o medicamento na transação local. O Android compara namespace e geração da chamada com a admissão atestada sob a barreira pré-Dart e o lock de escritor. A edição publica um token novo antes de cancelar o anterior. A entrega confere ID, identidade, token, vencimento e fuso, e persiste o consumo antes de notificar. A remoção tenta cancelar sob a mesma admissão e reverte a exclusão no Drift se o cancelamento falhar. O cancelamento repetido do mesmo ID não recria o registro.

Uma interrupção entre a persistência do consumo e a postagem pode suprimir a ocorrência daquele dia. O Android reconstitui a próxima ocorrência a partir do registro confirmado, sem repetir a que já foi consumida.

O novo registro guarda UUID opaco, horário, término, token e metadados de recorrência. O canal é genérico e a notificação usa `VISIBILITY_SECRET` e texto sem nome, dose, horário ou tipo de tratamento. Acesso revogado ou canal bloqueado impede a postagem. O app preserva o medicamento quando a permissão é negada.

A primeira execução nativa identificou duas regressões. A entrada manual de horas rejeitava um valor de 24 horas. Na API 34, negar notificações produzia a preferência `android.permission.POST_NOTIFICATIONS.xml` do plugin e impedia a reabertura. O seletor passou a seguir o formato de Tarefas. A inspeção de um perfil com identidade nativa admitida agora reconhece somente o XML limitado com o indicador de recusa. O caminho de instalação nova e a recusa de conteúdo extra foram mantidos. O reparo preserva a preferência e o perfil.

O horário segue o fuso local do Android, sem replay de ocorrências de dias anteriores. Na transição de horário civil, uma hora inexistente desloca para frente pela regra do fuso. Em uma hora repetida, há uma ocorrência. Se o acesso exato existente estiver indisponível, o app agenda de forma inexata e sinaliza que o aviso pode atrasar. Um encerramento forçado e restrições de bateria podem impedir a entrega até que o Android permita nova execução. Nenhuma permissão nova foi adicionada. [Regras do Android](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) · [Política do Google Play sobre alarmes exatos](https://support.google.com/googleplay/android-developer/answer/16558241).

## Homologação Android

Ensaios em 23/11/2026 e fechamento em 26/11/2026. A rodada final usou AVDs descartáveis nas APIs 28 e 34, com o pacote oficial em modo avião, Wi-Fi desligado e sem rede padrão. Os APKs Profile x86_64 de laboratório preservaram a assinatura na atualização. O manifesto efetivo tem minSdk 28, targetSdk 36 e a mesma lista de permissões da etapa 29. Os binários passaram no alinhamento de 16 KiB e na inspeção de classes remotas proibidas.

| Gate | Resultado | Evidência |
| --- | --- | --- |
| `HEALTH_REMINDERS` | PASS | Medicamento criado na interface, horário editado, ocorrência anterior silenciosa, entrega real, recorrência diária e cancelamento com fila vazia no AlarmManager. O gate cobre medicamentos no caminho oficial. |
| `NATIVE_NOTIFICATION_OWNERSHIP` | PASS | As duas APIs recusaram namespace, geração, journal de Saúde, journal do startup e token obsoleto. As recusas preservaram os registros sintéticos. |
| `TASK_REMINDER_REGRESSION` | PASS | O lembrete de Tarefas foi agendado pela interface, entregue pelo Android e cancelado nas duas APIs após os ensaios de Saúde. |
| `ANDROID_API28_API34` | PASS | Ensaios nativos nas duas APIs, incluindo mudança real de fuso. APK Profile com assinatura de laboratório. |
| `PERMISSION_DENIAL` | PASS | Diálogo real na API 34, permissão recusada, registro vazio e medicamento preservado. O APK corrigido reabriu com a mesma identidade e chave. A permissão dinâmica existe a partir da API 33. |
| `REBOOT_UPDATE_RECOVERY` | PASS | Reabertura, novo boot ID e atualização v4 → v5 mantiveram o perfil e um único alarme ativo nas duas APIs. |
| `NOTIFICATION_PRIVACY` | PASS | Notificação ativa com visibilidade Android `SECRET` e conteúdo genérico, sem o nome sintético do medicamento. |
| `FLUTTER_REGRESSIONS` | PASS | Formatação, análise e 423 focais aprovados. A suíte completa manteve as 459 falhas históricas com as mesmas assinaturas e aumentou de 2.968 para 2.971 aprovações. |
| `STORAGE_CLEANUP` | PASS | Descarte após encerrar os consumidores Android e Flutter, com preservação verificada. |
| `GITHUB_SYNC` | NOT_VERIFIED neste commit | O registro privado da etapa contém a conferência posterior do push e dos SHAs local e remoto. |

Na API 34 a entrega final usou o alarme inexato. O horário editado para 19:41 no fuso do AVD foi entregue às 19:42:08. A ocorrência antiga de 19:40 ficou silenciosa. O acesso a alarmes exatos foi concedido somente no AVD 34 para delimitar as janelas dos ensaios de recusa de token e de Tarefas. Na API 28, a entrega final do alarme exato foi registrada às 19:48:00.079. A privacidade foi auditada nos registros do Android dos AVDs.

As evidências privadas ficam em `stage30/api28` e `stage30/api34`. Os principais registros são `health-edited-alarm-queue.json`, `health-delivered-callback.log`, `health-notification.log`, `health-cancel-no-delivery.json`, `health-boot-alarm-queue.json`, `health-update-alarm-queue.json`, `health-refused-*.log`, `health-stale-delivery.log`, `task-regression-delivery.log` e `scenarios.json`. A recusa de reabertura e sua reprodução estão preservadas na cópia anterior ao reparo. A primeira tentativa do cenário de callback obsoleto na API 34 foi interrompida pelo Pixel Launcher e o cenário foi repetido com o AVD isolado.

- APK v4 SHA-256 `50372b8bc513c400ccbd503b3c365f01450a0053143ba738dba9af593d0b681f`
- APK v5 SHA-256 `0f89bec742250ad3d35b82f0bdfa70e8124d93781c4053bcd943ce2573196150`
- Implementação nativa `754aa20d5ecdc1b9a3ea3f00a51344c40f005cd6`
- Integração Flutter e regressões `624bce13363a364a79726d41ec7b5e6af6c2831a`

## Preservação e espaço

A unidade C: iniciou com 34,65 GB livres. Antes da limpeza, 36,40 GB. Depois, 39,70 GB. Ganho físico do lote de 3,30 GB.

- `stage30-gradle` · 1839 arquivos · 0,45 GB físicos recuperados.
- `api28-image` · 12 arquivos · 2,80 GB físicos recuperados.
- `official-update.apk` · 1 arquivos · 0,05 GB físicos recuperados.

Foram conferidos 1.864 hashes de evidências anteriores e seis configurações protegidas. Os APKs de homologação, os perfis sintéticos, bancos, chaves, journals e evidências únicas permanecem no armazenamento privado. O backend independente está limpo no commit `b316df4302e8ae88e5d17af01780d831c0896ab9`.

## Limites de lançamento

Continuam para etapas seguintes a edição de Hábitos, Metas e Estudos, reordenação, listas adicionais e compartilhamento no Mercado, humor e sintomas, PIN e biometria em hardware, Foco na API 28, interrupção determinística de commits SQLite e APK não depurável em aparelho físico. O escopo desta etapa se limita a notificações.

O próximo bloqueio é completar a matriz funcional e qualificar o APK não depurável em aparelho físico, incluindo instalação nova, atualização e comportamento sob as políticas de bateria do fabricante.
