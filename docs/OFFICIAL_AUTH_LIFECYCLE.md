# Lifecycle da autenticação no candidato oficial

A 44-F aprova a composição de evidências para o requisito B08. O Foco Local-First usa temporizador Dart com ticket de mutação e geração do provedor. Os lembretes nativos usam namespace, epoch e token de ocorrência. O acesso menstrual exige uma credencial Android válida associada à rota vigente, inclusive depois de cancelamento e nova entrada.

`NATIVE_LATE_SUCCESS_AFTER_NEW_PERSISTED_AUTHORITY=NOT_OBSERVED`. A evidência não inclui uma troca não destrutiva de identidade persistida. Qualquer fluxo futuro que introduza essa transição exige nova qualificação do efeito antigo após a nova admissão.

## Causa e correção

O `local_auth_android 2.0.9` limpa as referências da Activity no detach definitivo. Sem um callback terminal de Android, o pedido anterior continua ativo e o próximo retorna `ALREADY_IN_PROGRESS` sem abrir o prompt. A rota anterior também fica aguardando o resultado. Esse comportamento foi exibido pelo v22 assinado e reproduzido sob o mesmo artefato compilado do plugin, com a resposta do prompt controlada na fixture.

O host oficial registra `OfficialLifecycleLocalAuthPlugin`. No detach definitivo ele invalida o pedido pertencente à Activity anterior, solicita o cancelamento ao Android, devolve um resultado de cancelamento uma vez e permite um novo pedido. Cada callback é comparado à identidade da solicitação antes de atingir o estado ativo do plugin. O detach temporário de configuração conserva o comportamento existente. O Dart continua validando a geração, a rota ativa e o primeiro plano. O módulo de notificações e suas guardas permanecem iguais.

## Teste offline

O diretório `tools/official_auth_lifecycle` contém os cenários do componente. Execute `python tools/official_auth_lifecycle/qualify.py --help` para informar os artefatos locais de compilação. Use o JAR de runtime do `local_auth_android 2.0.9` e o embedding do mesmo checkout. O modo baseline reproduz a falha e o modo corrected compila a classe Java em uso no aplicativo. Ambos controlam apenas o transporte do prompt. A qualificação do prompt real e do conteúdo protegido deve ser feita no binário Android.
