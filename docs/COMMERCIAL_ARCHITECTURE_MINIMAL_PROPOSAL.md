# Arquitetura comercial mínima do Life OS

**Etapa 42 · proposta para revisão · 02/12/2026**

O APK v20 é a referência Local-First. A política comercial aprovada prevê uma autorização Premium offline de até **30 dias**, com tentativa de revalidação a cada **48 horas**, limitada ao vencimento confirmado pela Google Play. Mensal e anual seguem a mesma regra. Esta etapa entrega o projeto da arquitetura. O estado de publicação permanece NO-GO, com rollout fechado e dados reais bloqueados.

## 1. Fronteiras de confiança

| Componente | Responsabilidade |
| --- | --- |
| Life OS local | Admissão antes do Dart, banco criptografado, privacidade e regras de cada módulo. O componente comercial futuro recebe apenas a decisão de entitlement, sem poder criar perfis, abrir o banco ou remover registros. |
| Google Play | Compra e gestão da assinatura, proveito comercial confirmado pela Google Play Developer API e eventos de mudança. |
| Serviço comercial futuro | Verificar compra, confirmar quando necessário, reconciliar autorização, emitir uma autorização assinada e apoiar restauração comercial. Sem acesso aos módulos pessoais. |
| Persistência comercial | Estado mínimo e idempotência, isolamento entre autorizações, reconciliações e recuperação após falha. |
| Assinatura e identidade | Chave privada custodiada no serviço de assinatura. Chave pública de assinatura para o cliente. A chave de prova de instalação comercial é distinta da chave que abre o banco local. |

O domínio comercial exclui tarefas, hábitos, metas, estudo e flashcards, Foco, Check-in, Finanças, Mercado, Saúde, hidratação, medicamentos, humor, sintomas, Ciclo, notificações pessoais e preferências privadas. A ausência de conectividade nunca impede a Splash, admissão nativa ou abertura da Home. A primeira prova do componente comercial deve usar fixtures sintéticas isoladas, sem habilitar rede no v20.

## 2. Auditoria do backend de referência

Revisão somente leitura do checkout `b316df4302e8ae88e5d17af01780d831c0896ab9`. Dependências declaradas em package.json incluem Express 5, cors 2, Firebase Admin 14 e google-auth-library 10. O manifesto Vercel historicamente inclui código de Chat no empacotamento daquela função. Nenhum conteúdo de credenciais foi consultado.

| Área atual | Avaliação para o serviço comercial |
| --- | --- |
| api/account/bootstrap e api/account/delete | Custódia e autenticação de contas antigas. Isolar da arquitetura nova e preservar código histórico para auditoria. Nenhum vínculo com a identidade do banco local. |
| api/sync, api/activity, hooks de Saúde e Estudos, api/focus | Contratos legados sobre dados e sincronização. Fora da fronteira do serviço comercial. |
| api/chat, src/ai, api/circles | Funcionalidades descontinuadas no runtime vigente. O novo projeto não depende destas funções. |
| api/billing/google/verify e seus módulos | Protótipo legado com consulta e confirmação Play, catálogo, timeout e respostas estruturadas. Reavaliar cliente Google e mapeamento de estados em testes contratuais. A execução histórica depende de Auth, App Check, Firestore e UID de conta. O handler e seu estado não servem de autoridade para o novo serviço. |
| api/billing/google/rtdn e _rtdn_shared | Validação de envelope, limites de corpo e verificação OIDC podem orientar a adaptação futura. Reconciliador legado usa Firestore e autoridade vinculada à conta. Isolar o tratamento de eventos. |
| api/_distributed_rate_limit | Semântica útil para limites compartilhados. A execução depende da persistência antiga. Substituir por limites com estado comercial durável ou serviço específico depois de aprovado. |
| Logs e integração | Aplicar lista permitida de campos, categoria de decisão, latência e identificador aleatório de correlação. Sem tokens brutos, identificadores do banco local ou corpos. Configuração separada por ambiente. |

O inventário encontrou nomes de configuração Firebase, Gemini, Google Play e RTDN, assim como parâmetros de emulador e perfil de laboratório. A existência de arquivos e referências históricas não atesta que os serviços estejam implantados, configurados ou aprovados. O escopo proposto exclui Firebase Admin, Firestore, App Check e Gemini.

## 3. Fluxo de compra e autoridade

1. O aplicativo funciona sem cadastro online obrigatório. A tela Premium Aurora continua com preços e apresentação aprovados.
2. Em futura versão, a ação de contratar consulta produto e oferta via Play Billing. A interface usa preço e condições retornados pela Play na contratação, com validação de consistência do catálogo.
3. O serviço recebe prova do dispositivo, identificador de idempotência e token de compra. Faz verificação autoritativa em `purchases.subscriptionsv2.get` para o pacote esperado e aceita somente produto e plano permitidos. Produto, estado, validade, acknowledgement, ambiente e linhagem vêm da resposta oficial. A autoridade nunca é um booleano local.
4. Compra pendente fica pendente. Quando elegível, o serviço registra a decisão duravelmente, faz acknowledge de forma idempotente quando exigido e reconcilia resposta ambígua. Após confirmação do estado comercial e do tratamento de acknowledge, emite a autorização assinada. A confirmação inicial deve ocorrer dentro do prazo da Play, contado quando a compra passa a concluída. Renovações comuns não exigem outro acknowledge. Plano substituído ou nova compra segue a regra aplicável ao novo token. [Integração Play Billing](https://developer.android.com/google/play/billing/integrate) · [Consulta de assinatura](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2/get) · [Confirmação de compra](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptions/acknowledge)
5. A autorização é guardada localmente com a maior revisão confirmada. O cliente valida assinatura, versão, chave, produto, instalação comercial e datas antes de aplicar benefícios. O aplicativo trata renovação, indisponibilidade ou mudança de estado sem modificar os registros locais.

### Identidade comercial

| Alternativa | Avaliação |
| --- | --- |
| Identidade lógica do perfil local | Acopla assinatura à troca de perfil e invade a separação de dados. Excluir da proposta. |
| Token de compra como identificador direto | A Play dá o vínculo comercial. O token é sensível e não pode virar ID exposto. Usar índice HMAC e um identificador aleatório de entitlement. |
| Par de chaves comercial por instalação | Vincula autorização offline à instalação sem compartilhar o perfil local. Uma nova instalação exige restauração. Adotar como vínculo técnico, com prova de posse quando a versão comercial puder usá-la. |
| Conta online obrigatória ou identificador do aparelho | Fora da política aprovada. Não usar IMEI, telefone, e-mail Play ou ID do banco. |

Na restauração, o cliente consulta compras disponíveis via `queryPurchasesAsync`, envia o token elegível e prova de nova instalação ao serviço. A Play confirma a validade e a linhagem. Uma assinatura válida pode ser restaurada após reinstalação, troca de aparelho ou reset do perfil quando a Play disponibilizar a compra. Reinstalação offline sem autorização local válida exige conexão. A restauração comercial recupera benefícios, enquanto a recuperação de registros pessoais pertence exclusivamente ao procedimento local. A verificação de token válido limita concessões indevidas, mas um token vazado não atesta por si só a identidade física do comprador. Antes de homologar num aparelho adicional, definir política de dispositivos, sinais proporcionais da Play e contestações, sem cadastro obrigatório. [Compras recuperadas da Play](https://developer.android.com/google/play/billing/integrate) · [Fraude e proteção de compras](https://developer.android.com/google/play/billing/security)

## 4. Autorização offline assinada

Campos mínimos propostos em contrato versionado usando JWS ES256 com algoritmo fixado e uma biblioteca auditada.

| Campo | Regra |
| --- | --- |
| `iss`, `aud`, versão, `kid` | Emissor comercial e público esperado. Verificador aceita chaves públicas pinadas de versão conhecida e seleciona pela lista autorizada. |
| Identificador pseudônimo, pacote, produto, plano | Dados comerciais permitidos. Sem UID de banco, e-mail, purchase token ou dados pessoais dos módulos. |
| Vínculo de instalação | Impressão digital da chave pública comercial da instalação. Prova de posse exigida nos fluxos conectados para autorizações já vinculadas. |
| Estado, revisão monotônica, `jti` | Revisão transacional por linhagem. Identificador opaco do recibo. Autorização inválida/revogação confirmada impede retornar a revisão antiga. |
| `issuedAt`, `commercialEntitlementExpiresAt`, `offlineExpiresAt` | Timestamps UTC confirmados pelo servidor. `offlineExpiresAt = min(issuedAt + 30 dias, commercialEntitlementExpiresAt)`. |

A validade começa com nova verificação comercial confiável. Erro de rede, resposta ambígua e autorização local anterior não renovam o prazo. Para cada tentativa a partir de 48 horas, usar estado de conectividade, uma execução por instalação, backoff com jitter, timeout e deduplicação. Oportunidades incluem retomada com aplicação já admitida e trabalho agendado pelo Android. Políticas do Android podem adiar a execução. Usuários Free não fazem revalidação periódica. Compra, restauração e verificação explícitas são ações escolhidas pelo usuário. [Restrições de tarefas periódicas no Android](https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work)

Contra manipulação de relógio, guardar a âncora UTC de uma confirmação, o marcador de boot, a leitura monotônica Android e a maior revisão/data confiáveis em armazenamento protegido. No mesmo boot, estimar o tempo pelo relógio monotônico. Após reboot, rejeitar recuos incompatíveis e pedir verificação se não houver base confiável. Avanço de relógio ou revisão inconsistente permite recusa conservadora e recuperação conectada. Política de backup impede transportar o recibo junto com dados pessoais. Em dispositivo comprometido, relógio, execução e armazenamento podem ser alterados. A validação criptográfica e a âncora reduzem risco, sem oferecer proteção absoluta.

Rotação futura com assinante protegido, keyset versionado, nova chave distribuída antes da troca e janela de sobreposição compatível com autorizações emitidas. Em incidente, parar emissão com a chave comprometida e invalidar instalações conectadas quando possível. Um dispositivo offline só recebe a mudança ao voltar a se comunicar ou instalar material público atualizado. A validade da autorização anterior limita a janela de uso, em até 30 dias desde a confirmação, reduzida oportunisticamente pela revalidação de 48 horas. É o risco offline aceito pelo proprietário.

### Comportamento por estado

| Estado confirmado ou local | Decisão para a interface |
| --- | --- |
| Ativa e válida | Premium durante a validade confirmada. |
| Válida em modo offline | Manter Premium até a menor data válida do recibo. |
| Nova compra pendente | Aguardar confirmação. Uma autorização anterior independente continua regida por suas próprias condições. |
| Renovação confirmada | Emitir revisão assinada atualizada. |
| Cancelamento voluntário | Manter acesso enquanto houver direito comercial confirmado e autorização local válida. |
| Carência Play | Usar estado e validade confirmados pela Play. A carência comercial é distinta da janela offline. |
| Suspensão, expiração ou revogação confirmada | Aplicar Free. Revogação invalida localmente a revisão anterior conhecida. |
| Autorização offline vencida | Benefícios Premium aguardam verificação. Mensagem sugerida «Conecte-se para verificar sua assinatura». Evitar sugerir nova cobrança. |
| Serviço indisponível ou timeout | Free e dados pessoais continuam acessíveis conforme regras locais. Autorização ainda válida é respeitada. Uma operação ambígua fica pendente. |

Preservar todos os registros ao voltar ao Free. Manter leitura, edição permitida, redução voluntária, proibição de novas inclusões quando a quota estiver excedida e vínculos históricos conforme os contratos existentes. Mercado mantém 10 listas × 30 no Free e 50 × 50 no Premium, incluindo vínculos financeiros de excedentes. O downgrade comercial nunca altera identidade local, chaves, dados ou perfil. Na experiência Aurora futura, mostrar estado, próxima renovação quando informada, última verificação e disponibilidade offline. Prever «Verificar assinatura», «Restaurar compras» e «Gerenciar assinatura», com ação não intrusiva. [Ciclo de vida de assinaturas na Play](https://developer.android.com/google/play/billing/lifecycle/subscriptions)

## 5. Contratos conceituais mínimos

As rotas abaixo descrevem responsabilidades futuras. Todos os contratos limitam tamanho do corpo, método, versão, timeout, erros públicos sem detalhes internos e registro operacional com campos permitidos. A persistência aplica idempotência por operação, instalação e digest do input. Repetição idêntica devolve o mesmo resultado confirmado. Colisão de chave com corpo diferente tem recusa. As cotas modulam por instalação e operação e têm limite global de orçamento. Sinais de rede agregados e efêmeros podem complementar os limites sem formar identificador pessoal durável.

| Método e rota | Autoridade e entrada mínima | Saída e processamento |
| --- | --- | --- |
| POST /commercial/purchases/verify | Bootstrap de instalação comercial com prova de posse, nonce, idempotência e token de compra no corpo. | Verificação Play de pacote, produto, plano, validade e linhagem. Acknowledge idempotente. Resposta de estado pendente, compra recusada ou recibo assinado. Tratar 409, 429 e indisponibilidade explicitamente. |
| POST /commercial/entitlement/refresh | Identificador comercial, prova da chave vinculada, revisão atual, nonce e chave de idempotência. | Reconsultar Play. Retornar recibo atualizado ou estado comercial confirmado. Limitar refresh concorrente e usar espera/backoff. Timeout nunca estende validade. |
| POST /commercial/purchases/restore | Compra encontrada pela Play, nova prova de posse, nonce e idempotência. | Usar o mesmo verificador, política de aparelhos e auditoria de associação. Resposta assinada com vínculo novo. ID de perfil e dados pessoais ficam fora. |
| POST /commercial/events/google-play | Recebimento de Pub/Sub por identidade OIDC e audience verificadas, assinatura e claims esperados, pacote e limites de envelope. | Deduplicar ID de mensagem e reconciliar por consulta Play. Retornar sucesso para o transportador após gravação durável ou enfileiramento durável. Retry transitório, fluxo de alerta para eventos descartados e métrica de atraso. |

Nonce precisa ser emitido e consumido sob validade curta por meio do próprio protocolo, com desafio reutilizável apenas em repetição idempotente. Nunca usar token no URL. Chaves e segredos fora de código e de logs. Storage de replay e deduplicação deve sobreviver a instâncias serverless. Tratar indisponibilidade comunicando status transitório, sem vazar a estrutura interna.

RTDN é gatilho comercial. A mensagem não é fonte completa de verdade e deve induzir a consulta oficial. Atualizações usam revisão transacional e descartam observações antigas sem inverter a ordem efetiva. Reembolso e revogação exigem revalidação e sinais de compras anuladas conforme configuração. RTDN e Pub/Sub podem ficar fora da primeira prova sintética. Para lançamento pago, a recomendação é decidí-los antes de produção para refletir eventos mesmo sem a abertura do app e medir dependências, cotas e entrega. O cliente desconectado continua condicionado ao recibo. [RTDN](https://developer.android.com/google/play/billing/rtdn-reference) · [Compras anuladas](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.voidedpurchases/list)

## 6. Persistência comercial e privacidade

| Registro | Campos mínimos e tratamento |
| --- | --- |
| Linhagem | ID aleatório, HMAC do token indexado, vínculo com token anterior e estado de uso. Token bruto cifrado no servidor apenas enquanto necessário a verificação, confirmação, recuperação ou reconciliação. Jamais em log. |
| Estado comercial | Plano permitido, estado e validade vistos na Play, acknowledgement, maior revisão, identidade de chave, data de verificação e marcadores do ambiente. |
| Instalação comercial | Impressão digital de chave pública, vínculo autorizado e revogação. Nenhum dado de perfil local. |
| Processamento | Idempotência com janela, digest da entrada, status de confirmação, retrabalho por timeout, deduplicação RTDN e contadores agregados. Registro detalhado apenas pelo prazo operacional necessário. |

Opção recomendada para avaliação futura: banco relacional gerenciado isolado com restrição única para token e idempotência, transações, backup, restauração e retenção configuráveis. PostgreSQL serverless com pool pode reduzir custo ocioso. Cloud SQL gerenciado é alternativa de carga previsível com cobrança separada de instância, armazenamento, backup e egress. KV gerenciado serve a rate limiting quando houver garantias documentadas de atomicidade e expiração, com banco transacional como fonte de verdade. Memória de função, cache de CDN e arquivo temporário são inadequados para autorização durável. Nenhum provedor foi escolhido ou contratado. [Neon Pricing](https://neon.com/pricing) · [Cloud SQL Pricing](https://cloud.google.com/sql/pricing)

Propor política de acesso com menor privilégio, trilha de auditoria e restauração ensaiada. Separar permissões de leitura comercial, emissão de autorizações e processamento RTDN. Definir duração do token cifrado, métricas, idempotência e backups após revisão de privacidade, suporte, reembolso e obrigações aplicáveis. O descarte local do perfil permanece separado da retenção comercial e do cancelamento Play. Antes da operação, atualizar política de privacidade, Data Safety, texto da assinatura, suporte de reembolso e revogação, limites de retenção e gestão da assinatura, sem alterar documentos publicados nesta etapa. [Data Safety na Play](https://support.google.com/googleplay/android-developer/answer/10787469)

## 7. Modelo de ameaças e verificação

| Risco | Controle previsto e critério de teste sintético |
| --- | --- |
| Token inválido, reutilizado, produto, pacote ou ambiente errados | A Play confirma titularidade comercial admitida e catálogo. Restrições transacionais, índice HMAC e vínculo de instalação. Casos inválidos recusados, payload idêntico idempotente e substituição encerra entitlement anterior. |
| Resposta local alterada, chave desconhecida, recibo copiado | Validação de assinatura, versão, público e instalação. Recusar recibos sintéticos com campo modificado, assinatura inválida ou chave fora do ciclo autorizado. |
| Compra pendente, novo token e falha de acknowledge | Máquina de estados e consulta oficial antes da emissão. Fluxos pendente→concluída, repetição, retorno ambíguo e retry durável sem concessão duplicada. |
| Renovação atrasada, reembolso, revogação, RTDN duplicado ou fora de ordem | Reconsulta autoritativa, idempotência e revisão monotônica. Derivar capacidade de recuperação e tolerância de atraso. Recebimento de aviso não sobrepõe estado oficial incompatível. |
| Relógio alterado e rollback local | Âncora de tempo e monotônico no mesmo boot, armazenamento de maior revisão, expirado sem renovação falsa. Ensaiar troca de hora, reboot, restauração, falha de acesso seguro e último dia offline. |
| Google Play ou serviço indisponível | Timeouts finitos, backoff, resposta transitória e preservação da autorização ainda válida. Testar desconexão, conexão intermitente e Free sem rede. |
| Excesso de requisições, segredos, logs e dependências | Limite e métricas agregadas, entrada delimitada, privilégios mínimos, chave fora do processo cliente, verificação de dependências e logs sanitizados. Auditar negação, alertas, restauração e acessos indevidos de configuração. |
| Downgrade e troca de perfil | Nenhuma modificação de dados pessoais ou chaves. Testar leitura, vínculos, movimentação e quota em cada módulo com dados sintéticos e restauração comercial separada. |

## 8. Custos estimados

Premissas de planejamento para 30 dias. 10% das pessoas ativas têm Premium, com 1,3 instalações por assinatura e 80% das oportunidades de revalidação a cada 48 h efetivamente aproveitadas. Novas compras são 1% do MAU, restaurações 0,5% e consultas manuais 0,5% dos Premium. Simular eventos equivalentes a 10% do MAU, incluindo renovações mensais estimadas em 7% do MAU e 3% de demais mudanças. Os eventos vêm além das tentativas do cliente. Acrescentar 10% ao volume para retrabalho. Free tem zero chamadas comerciais periódicas.

| MAU | Free / Premium | Revalidações | Compras / restaurações | Eventos | Requisições totais aproximadas |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1.000 | 900 / 100 | 1.560 | 10 / 5 | 100 | 1.843 |
| 10.000 | 9.000 / 1.000 | 15.600 | 100 / 50 | 1.000 | 18.431 |
| 100.000 | 90.000 / 10.000 | 156.000 | 1.000 / 500 | 10.000 | 184.305 |

Vercel Pro tem taxa de US$ 20/mês, com um assento de deploy e US$ 20 de crédito de uso aplicável. Esta projeção usa São Paulo, 35 ms de CPU ativa, 0,75 s de duração, 0,5 GB de memória provisionada e 6 KiB de tráfego por requisição. Tabela regional de Functions consultada em US$ 0,221/h de CPU, US$ 0,0183 por GB-h de memória e US$ 0,60 por milhão de invocações Pro. Os valores de compute abaixo antecedem créditos e são estimativas, sem margem para concorrência extrema, cold starts ou indisponibilidade. [Vercel Pro](https://vercel.com/docs/plans/pro-plan) · [Uso e tarifas de Functions](https://vercel.com/docs/functions/usage-and-pricing)

| MAU | CPU ativa h | Memória GB-h | Tráfego GB | Compute projetado |
| ---: | ---: | ---: | ---: | ---: |
| 1.000 | 0,018 | 0,192 | 0,011 | US$ 0,009 |
| 10.000 | 0,179 | 1,920 | 0,113 | US$ 0,086 |
| 100.000 | 1,792 | 19,198 | 1,132 | US$ 0,858 |

Orçar separadamente armazenamento durável, backup, restauração, transferência regional, requisições de borda, logs adicionais e assinatura protegida. Duas operações duráveis por requisição correspondem a aproximadamente 3,7 mil, 36,9 mil e 368,6 mil operações por mês nos três cenários, antes de índices e jobs. A cobrança do banco depende de região, capacidade e provedor. A entrega básica Pub/Sub tem franquia publicada de 10 GiB/mês por conta de faturamento e tarifa posterior por volume. Um cenário de 10 mil eventos a 3 KiB agregados por evento representa cerca de 0,03 GiB, antes de mínimos de contabilidade, retries e tráfego entre regiões. Observabilidade Plus, assentos extras, serviço de segredos e eventuais ferramentas externas têm orçamento próprio quando contratados. Licenças, comissões da Play, impostos, suporte, encargos regulatórios e tarifas de outros serviços ficam fora do compute. A conclusão econômica é que os US$ 20 podem cobrir o plano base e o compute estimado, com custo total ainda condicionado a medir uma bancada e escolher persistência, região e custódia de chaves. [Pub/Sub Pricing](https://cloud.google.com/pubsub/pricing) · [Vercel Pro e adicionais](https://vercel.com/docs/plans/pro-plan)

## 9. Requisitos Play e decisão seguinte

- Consulta em 02/12/2026. A tabela vigente encerrou a entrega de novos apps/atualizações com Billing Library 7 em 2026. A série 8 mantém janela até agosto de 2027 e a 9 até agosto de 2028, antes das respectivas extensões. A série 9 está disponível. Avaliar o SDK suportado à data de implementação, inclusive os requisitos de compatibilidade do plugin Flutter, antes de incluir dependência. [Prazos de versões](https://developer.android.com/google/play/billing/deprecation-faq) · [Release notes](https://developer.android.com/google/play/billing/release-notes)
- Conferir pacote, autorizações mínimas da API, produtos/planos na Play Console, testes de licença, faixa de teste interno ou fechada conforme tipo de conta, casos de pagamento pendente e Play Billing Lab. Depois, qualificar AAB, assinatura de upload e Play App Signing, target API e 16 KiB no artefato da Play. A compatibilidade observada no APK sintético v20 não cobre a distribuição nova. [Testes de Billing](https://developer.android.com/google/play/billing/test) · [Política de target API](https://support.google.com/googleplay/android-developer/answer/11926878) · [Páginas de 16 KiB](https://developer.android.com/guide/practices/page-sizes)
- A janela 30 dias / 48 horas é decisão aprovada. Janelas curtas favoreceriam a resposta a revogação com pior disponibilidade offline e pressão maior sobre a rede. Janelas superiores aumentariam o intervalo em dispositivos offline. Ambas foram consideradas apenas como comparação, sem substituir o adendo.
- Decisões futuras do proprietário incluem escopo da implementação sintética, provedor e orçamento, política de múltiplos aparelhos e suporte, custódia e rotação de chaves, retenção, RTDN no lançamento, conta e faixa de teste Play. A proposta mantém a separação de responsabilidades da arquitetura.
- Sequência recomendada sob autorização futura. Criar contratos e fixtures isolados, validar estados e concorrência, ensaiar persistência e restauração, integrar Play em trilha de teste, assistir transições de downgrade e revalidar as evidências de segurança do APK. Só depois reavaliar bloqueios de publicação.
