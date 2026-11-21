# Etapa 27 · Custódia UID/P1, backup e recuperação Local-First

`P1 RED` · `NO-GO` · `ROLLOUT=CLOSED`

Base `b50c888fedd82c0a7e2ff12d5b05b1dc4286105a` na branch `refactor/launch-local-first-20261117`. Backend independente preservado em `b316df4302e8ae88e5d17af01780d831c0896ab9`. As mudanças desta etapa ficam em `tools/local_native_storage_recovery/`, nos testes da bancada e neste relatório. O startup de produção e o `minSdk` permanecem com a configuração da base.

| Gate | Resultado | Evidência e escopo |
| --- | --- | --- |
| `LEGACY_CUSTODY_VERIFICATION` | PASS | UID e P1 recusados antes do Dart na API 34. 12 e 12 arquivos conservados após atualização e reboot. A autoridade positiva é sintética. |
| `SYNTHETIC_UID_P1_RECOVERY` | PASS | API 34 offline, destinos separados, transações presentes apenas no WAL e comparação de 17 tabelas de origem por perfil. |
| `BACKUP_RESTORE_INTEGRITY` | PASS | Restauração sintética no mesmo dispositivo com a chave de origem disponível. Manifesto autenticado, hashes antes da abertura e verificação após reboot. |
| `LOCAL_DELETION_SAFETY` | PASS | Quiescência primeiro, recusa de novas escritas e exclusão verificada somente de uma identidade descartável e sua chave. |
| `ANDROID_VERSION_COMPATIBILITY` | BLOCKED | API 34 aprovada para o candidato de laboratório. API 28 aprovada para o candidato de laboratório. A matriz de distribuição e a decisão sobre API mínima continuam abertas. |
| `OFFICIAL_STARTUP_TRANSITION_READINESS` | BLOCKED | Falta testar a cadeia assinada pela Play e demonstrar custódia e exclusão entre todos os escritores de uma versão legada distribuída. |

## Custódia e recuperação

A autoridade sintética confere projeto, banco, tenant, UID, geração, namespace e vínculos com os arquivos e a chave. O envelope de backup e publicação vincula esses dados às impressões de origem e à identidade Android observada em runtime, incluindo pacote, assinatura, versão e CE desbloqueado. O certificado público do APK da bancada conferiu com o observado em runtime. O dispositivo usa o Android Keystore para a proteção da chave no SecureStorage. Os relatórios trazem apenas digests e dados de laboratório.

Dois processos disputaram o mesmo lock SQLite. Com o processo escritor admitido, a captura concorrente falhou. Com a captura admitida, o escritor cooperativo falhou. O snapshot guardou banco, WAL e SHM, sem abrir a origem pelo SQLite. A regra de captura recusa famílias com rollback journal ou artefatos de criptografia pendentes. A bancada abriu cópias descartáveis, comparou o estado antes e depois do WAL e preservou SHA-256 e impressões de chave da origem. O destino tem namespace distinto, chave própria e schema Local-First. A comparação abrange entidades, identificadores, relações, sequências, histórico, revisão de flashcards e fila. A fila congelada recusou replay, confirmação e remoção.

O journal autentica os registros de backup e liberação. O ensaio grava arquivos e sincroniza diretórios, reserva um arquivo pendente exclusivo e publica por rename no mesmo diretório. O operador interrompeu o processo durante captura, preparação, validação e imediatamente antes do rename. Nenhum desses quatro diretórios ganhou `ready.json`. A retomada usou uma tentativa nova e preservou os parciais por hash. Após reboot, a bancada revalidou os dois conjuntos completos e duas restaurações em destinos com novas identidades. Casos negativos cobriram manifesto adulterado, identidade divergente, versão de schema incompatível, família inconsistente, chave errada, chave ausente e cópia corrompida. O ensaio de falha usa interrupção de processo e reboot controlado. Queda física de energia continua sem homologação.

## Backup Android e exclusão

`apksigner` confirmou que os APKs examinados pertencem ao pacote `com.rafalacerda.lifeos`, usam a mesma assinatura de depuração e são versões 1, 1 e 2. Os manifests binários dos candidatos têm `allowBackup=false`, regras de backup antigo e exclusões completas nos nove domínios CE, DE e externos. O XML moderno aplica o mesmo conjunto a `cloud-backup` e `device-transfer`. As regras reduzem o risco de transportar o banco sem sua chave. A transferência OEM e a recuperação em hardware diferente seguem `NOT_VERIFIED`. Uma futura restauração de produto precisa verificar a autoridade, a chave e o journal antes de abrir qualquer banco. Os arquivos `.plaintext-backup` e `.encryption-candidate` existentes são artefatos da rotina de criptografia e são tratados separadamente do backup autenticado da bancada.

A exclusão exercitou o `UserDatabaseStorageDestroyer` com um perfil descartável e um escritor admitido. A bancada recusou nova escrita, esperou o escritor admitido, fechou o banco, tomou a admissão exclusiva e removeu os arquivos e o alias correspondente. Os dois originais, o backup e os candidatos mantiveram seus hashes. A etapa não oferece exclusão definitiva de conta no produto. Um fluxo definitivo ainda precisa coordenar callbacks e todos os escritores nativos, transações em outros processos e recuperação de falha entre a remoção de arquivos e do alias.

## Android e Flutter

- API 28 · instalação v1, atualização v2, identidade e chave preservadas em CE, downgrade recusado, cold boot e journal interrompido recusado antes do Dart.
- API 34 · instalação v1, atualização v2, identidade e chave preservadas em CE, downgrade recusado, cold boot e journal interrompido recusado antes do Dart.

A primeira leitura de logs do P1 incluiu registros antigos de outros processos. O log bruto foi preservado e o operador passou a filtrar pela instância do pacote no usuário Android em teste. A repetição usou os perfis existentes, sem novo seed.
A listagem do perfil também precisou aceitar o caractere `:` no nome de uma preferência do SecureStorage. O ensaio foi retomado com o mesmo marcador pendente.

A etapa 23 observou recusa antes do Dart na API 27. As APIs 24 a 26 e o conjunto de aparelhos e assinaturas de distribuição seguem `NOT_VERIFIED`. Proposta técnica é manter a decisão de produto aberta e considerar `minSdk 28` antes do rollout, pois o candidato depende do `AppComponentFactory` e da qualificação de processo disponíveis desde a API 28. Se a decisão for manter APIs 24–27, é necessária uma admissão anterior ao Dart com cobertura equivalente. CE foi conferido após desbloqueio nos AVDs. Uma versão distribuída via Play exige `applicationId`, certificado ou linhagem aceitos e `versionCode` compatível com a versão instalada.

- [Android App Signing](https://developer.android.com/studio/publish/app-signing)
- [Atualizações no Android](https://developer.android.com/google/play/app-updates)
- [Direct Boot](https://developer.android.com/privacy-and-security/direct-boot)
- [Android Auto Backup](https://developer.android.com/identity/data/autobackup)

Build Gradle profile offline concluído para a bancada nativa. SHA-256 do APK `929405BF8D3306EC75BEB1E5AB70EF57C524EB1CD977DD24E304E29F722618CE`. O candidato oficial de testes foi reutilizado por equivalência, com SHA-256 `82df56c5926e05b8880f2b8ee040422d3d948497c73181e17d7ee5efa9de0e65`. Análise estática limpa, 360 testes focais aprovados e suíte completa com 2967 aprovados, 459 falhas, 0 casos novos e 0 assinaturas alteradas, contra a etapa 26.

### Verificações nativas da bancada · 245 no resumo automatizado

- `writer` · 6 verificações
- `blocked` · 3 verificações
- `writer-blocked` · 8 verificações
- `interrupt` · 29 verificações
- `resume` · 48 verificações
- `stage27-pause-capture` · 4 verificações
- `stage27-pause-prepare` · 8 verificações
- `stage27-pause-validation` · 28 verificações
- `stage27-pause-publish` · 29 verificações
- `stage27-complete` · 42 verificações
- `stage27-restore` · 28 verificações
- `stage27-verify` · 12 verificações

## Preservação e armazenamento

Conferência de 870 entradas SHA-256 das etapas anteriores e 6 configurações protegidas. Os AVDs desta etapa foram preservados com os perfis sintéticos próprios. A imagem oficial reproduzível da API 28 foi arquivada com SHA-256 e verificação de cada membro do ZIP. A reconstituição usa `api28_image.py extract` na bancada privada. APKs necessários, journals, chaves e resultados foram preservados. Trabalhou-se apenas com fixtures descartáveis.

- O volume C começou com 26,730,352,640 bytes livres.
- Após a limpeza, o volume C tinha 29,379,170,304 bytes livres.
- Desalocação de 5,368,840,192 bytes de blocos zerados em snapshots antigos, com SHA-256, tamanho lógico, identidade do arquivo e conteúdo vizinho preservados.
- `lab/probe/build` · 1432 arquivos · 334,589,952 bytes de ganho medido.
- `lab/probe/.dart_tool/flutter_build` · 21 arquivos · 38,428,672 bytes de ganho medido.
- `api28-image` · 12 arquivos · 2,800,799,744 bytes de ganho medido.
- `api34-official/synthetic-legacy.apk` · 1 arquivos · 0 bytes de ganho medido.

## Reprodução e próxima decisão

Executar `flutter analyze --no-pub` e `flutter test --no-pub --reporter expanded test/tools/local_native_storage_recovery test/core/database test/features/auth/data/local`. A bancada privada `stage27/` contém o operador `custody_native.py`, o runner `official_native.py`, o índice de evidências e o inventário de descarte. Para repetir a recuperação Android, reservar uma pasta privada irmã para uma execução nova. Nela, executar `Build-Lab.ps1`, `Start-Api34.ps1` e as fases `seed`, `interrupt` e `finish` de `custody_native.py` em um AVD novo. `verify_packages.py` audita os três APKs preservados. Cada cenário usa guardas de serial, nome do AVD, API e modo offline.

Para qualificar a distribuição, obter os certificados públicos e `versionCode` da linhagem real e usar APKs assinados para um ensaio somente sintético. O desenho de custódia de produto ainda precisa abarcar escritores antigos pré-Dart, jobs, notificações, Upgrade, Direct Boot e recuperação sem a chave. A recusa nativa segura de UID/P1 é uma evidência separada do sucesso de recuperação pela bancada.
