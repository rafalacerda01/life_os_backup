# Life OS · Etapa 38 · Acabamento comercial e qualificação local

**NO-GO · ROLLOUT=CLOSED · OWNER_REAL_DATA_TEST_READINESS=BLOCKED**

## A. Resumo executivo

O feedback do terceiro teste no Xiaomi orientou quatro mudanças. A Cosmic Dawn passa a aparecer nas novas entradas, o Ciclo separa início e término, o Premium adota Aurora e a capacidade do Mercado passa a 30/50 itens por lista.

O candidato tem estado **PASS** para o quarto teste sintético. A avaliação estética, biometria física, TalkBack em hardware e execução em kernel de 16 KiB permanecem pendentes.
O v17 ficou como evidência de laboratório. Gravou o término, porém o painel exibiu o estado anterior até reabrir. O candidato final atualiza o painel a partir do registro confirmado e usa a Activity Android para sinalizar as entradas visuais.

## B. Splash Cosmic Dawn

- Implementação em `lib/main.dart`, `official_entry_presentation.dart`, `local_system_handoff.dart` e `OfficialStartupActivity.kt`. Arte original em `cosmic_dawn_splash.dart` e `assets/branding/life_os_mark.png`.
- A implementação de arte, as quatro atmosferas pelo relógio local, o logotipo e as mensagens correspondem ao v16. A apresentação é iniciada por uma camada Flutter fora da sessão de dados. Seu timer começa após o primeiro quadro renderizado.
- Ao entrar, a camada mantém a interface admitida fora da pintura e do foco. A espera pela sessão independe do timer. A admissão Kotlin, o banco e a proteção visual conservam suas implementações.
- A transição para segundo plano arma uma apresentação para o retorno. Alterações somente de foco, como teclado ou diálogos internos, preservam a tela. Uma indicação consumível distingue autenticação, Ajustes, compartilhamento, e-mail ou permissões abertos pelo Life OS. Os bloqueios mantêm seus observadores próprios.
- No teste Flutter, a Splash estava presente aos 4.999 ms e o acesso já admitido apareceu aos 5.000 ms. O canal visual da Activity usa somente eventos de primeiro e último quadro e tempo observado, sem informações do perfil.
- Mediana dos intervalos Android nas entradas fria, pela Home e após outro app. 5034 ms.

| API | Partida fria | Home do Android | Outro aplicativo | Primeiro acesso |
| --- | --- | --- | --- | --- |
| 28 | 5020 ms | 5027 ms | 5029 ms | NOT_VERIFIED |
| 34 | 5045 ms | 5043 ms | 5039 ms | 5103 ms |

## C. Ciclo menstrual

- No APK v16, tocar um dia do mês funcionou na API 34. Mudar o ano do CalendarDatePicker chamou o mesmo callback da escolha de dia. O formulário fechava o seletor naquele callback, antes que a pessoa pudesse completar a escolha. O ensaio reproduziu esse comportamento no emulador. O aparelho do proprietário permanece como próxima verificação.
- A seleção agora fica provisória até Confirmar data. Cancelar preserva a data anterior. O calendário compacto mantém os dois dígitos legíveis em 320 px com fonte 2×. A conversão usa a data civil, e a gravação mantém as validações de limites e sobreposição.
- O primeiro acesso permite começar sem preencher. Meu ciclo agrupa o registro e os acessos a Calendário, Histórico e Configurações. Início, término e edição têm ações próprias. A pessoa pode registrar apenas o início e voltar em outro dia para encerrar. O diário aceita um único campo e oferece detalhes sob demanda.
- Os controles de sessão, callbacks, proteção independente, armazenamento cifrado e apresentação genérica de lembretes foram preservados. As previsões dependem das regras existentes e a Home continua fora do fluxo privado do Ciclo.

## D. Aurora Premium

- O cabeçalho mantém a marca Life OS e identifica o plano atual. O card anual aparece primeiro com R$ 179,90 por ano, cobrança anual integral, equivalência de R$ 14,99 por mês e economia de R$ 58,90 ou 24,7%. Doze mensalidades de R$ 19,90 somam R$ 238,80.
- A troca de seleção só altera a apresentação. O reflexo move a pintura dos cards, respeita a preferência de movimento e fica suspenso fora da tela. A contratação segue indisponível. A comparação expansível lê as cotas de PlanLimits.

## E. Mercado

- PlanLimits define 30 itens por lista Free e 50 por lista Premium. Permanecem 10 e 50 listas. A guarda transacional atual atende catálogo, nome próprio e duplicata confirmada. A redução da cota não altera dados ou fórmulas.
- A operação de adicionar fica bloqueada se já houver 30 itens no Free. A lista utilizável mantém leitura, quantidade, preço, marcação, reordenação, exclusão voluntária e totais. Um teste de disco reabre a mesma identidade depois de trocar o plano, busca os 42 e 50 itens, testa a cota e compara o vínculo financeiro.
- O v16 da API 34 salvou 42 linhas sintéticas pela interface. Observação da mesma lista após o upgrade. PASS.

## F. Evidências visuais

As imagens foram renderizadas com os widgets Flutter e dados sintéticos. As árvores Android foram coletadas com FLAG_SECURE preservado.

- `aurora-anual.png`
- `aurora-comparacao-aberta.png`
- `aurora-comparacao-fechada.png`
- `aurora-mensal-selecionado.png`
- `aurora-premium-320-fonte-2x.png`
- `aurora-reflexo.png`
- `ciclo-calendario.png`
- `ciclo-data-confirmada.png`
- `ciclo-historico.png`
- `ciclo-inicio-persistido.png`
- `ciclo-meu-ciclo.png`
- `ciclo-registro-diario.png`
- `ciclo-seletor-aberto.png`
- `cosmic-dawn-4200ms.png`
- `cosmic-dawn-original.png`
- `mercado-free-30.png`
- `mercado-free-legado-42.png`
- `mercado-premium-50.png`

## G. Testes e atualização

- Análise estática PASS. 126 testes focais. Seis ensaios visuais. Larguras 320, 360, 390 e 412 px e fontes 1×, 1,3× e 2×.
- Regressão integrada. 3026 aprovações, 459 falhas e 0 falhas novas. O baseline tinha 3.017 aprovações e 459 falhas históricas. Resolvidas 0. Assinaturas alteradas 0.
- Permanecem pendentes a recriação isolada da Activity com o mesmo processo, a biometria física, a navegação completa com TalkBack, a medição comparativa de quadros e memória em aparelho e a execução em kernel de 16 KiB.

| API | Antes | Depois |
| --- | --- | --- |
| 28 | navigation PASS, finance PASS, cycle PASS | coldEntry PASS, homeReentry PASS, otherAppReentry PASS, navigation PASS, market PASS, finance PASS, cycleRetention PASS, cycleTouch PASS, cycleReentry PASS |
| 34 | navigation PASS, finance PASS, cycle PASS | coldEntry PASS, homeReentry PASS, otherAppReentry PASS, navigation PASS, market PASS, finance PASS, cycleRetention PASS, cycleTouch PASS, dailyPartial PASS, cycleReentry PASS, external PASS, rotation PASS, firstAccess PASS |

## H. Matriz de 122 gates

Etapa 37 com 77 PASS, 42 NOT_VERIFIED, 3 BLOCKED e 0 FAIL.
Etapa 38 com 79 PASS, 40 NOT_VERIFIED, 3 BLOCKED e 0 FAIL.

| Gate revisto | Antes | Agora | Evidência e pendência |
| --- | --- | --- | --- |
| SPLASH_SCREEN_INTEGRITY | NOT_VERIFIED | PASS | Duração desde o primeiro quadro no Flutter e entradas reais nos AVDs. Confirmar apresentação no Xiaomi. |
| SPLASH_COSMIC_DAWN_IMPLEMENTATION | PASS | PASS | Arquivo visual e logotipo idênticos ao v16. Duas renderizações em tempos distintos. Aceite visual no Xiaomi. |
| SPLASH_SECURE_STARTUP_TRANSITION | PASS | PASS | Admissão e FLAG_SECURE preservados. Apresentação independentemente da abertura da sessão. Confirmar credencial física. |
| SPLASH_NO_ARTIFICIAL_DELAY | PASS | PASS | A missão substitui o tempo anterior por 5.000 ms após o primeiro quadro. Timer único por entrada. Verificar preferência do proprietário sobre a duração. |
| SPLASH_HOME_TRANSITION_INTEGRITY | NOT_VERIFIED | PASS | Abertura para a Home sintética e entrada por Home Android. Caminho interno mantém a rota. Retornos em hardware. |
| MENSTRUAL_CALENDAR | PASS | PASS | Seleção confirmada e persistida por toque. Matriz de 320 a 412 px e fonte até 2×. Aceite no Xiaomi. |
| MENSTRUAL_FLOW_SYMPTOMS_MOOD | PASS | PASS | Fluxo diário e opções preservados com registro parcial. Exploração física. |
| MENSTRUAL_CYCLE_CONFIGURATION | PASS | PASS | Primeiro acesso com dados desconhecidos, detalhes opcionais e proteção preservada. Aceite no Xiaomi. |
| PREMIUM_UI_CONSISTENCY | PASS | PASS | Aurora anual e mensal, brilho pausado fora da tela e fonte até 2×. Aceite estético. |
| PREMIUM_PLAN_TEXT_ACCURACY | PASS | PASS | Preços em centavos, economia explícita e comparativo por PlanLimits. Aceite estético. |
| PREMIUM_UNAVAILABLE_PURCHASE_SAFETY | PASS | PASS | Seleção visual e nenhum comando de contratação. SDK Billing ausente do Release. Integração comercial futura. |
| MARKET_ITEMS_PER_LIST_LIMIT_50 | PASS | PASS | O identificador de gate permanece. A regra passa a 30 itens Free e 50 Premium, com preservação dos 42 itens do v16. Repetir no Xiaomi com dados sintéticos. |
| MARKET_DOWNGRADE_DATA_PRESERVATION | PASS | PASS | Listas de 42 e 50 itens com troca sintética de plano, disco reaberto e compra vinculada. Entitlement comercial futuro. |
| MARKET_CONCURRENT_QUOTA_INTEGRITY | PASS | PASS | Três adições concorrentes quando resta uma posição; apenas uma admitida. Nenhuma neste escopo. |
| MARKET_FINANCE_INTEGRITY | PASS | PASS | Centavos, edição da lista acima da cota e vínculo de compra preservados no repositório. Acompanhar divergência se alguma amostra nativa ficar aberta. |
| MARKET_UI_RESPONSIVENESS | PASS | PASS | Lista e contador em quatro larguras e três escalas, inclusive acima da cota. Conferir leitor de tela no Xiaomi. |
| RELEASE_NON_DEBUGGABLE | PASS | PASS | Manifesto, R8, permissões, ABIs, DEX e assinatura verificados. Kernel físico de 16 KiB tem gate próprio. |
| OWNER_SYNTHETIC_TEST_READINESS | PASS | PASS | Atualizações diretas verificadas nas APIs [28, 34]. Quarto teste físico exclusivamente sintético. |

## I. APK Release

- Pacote `com.rafalacerda.lifeos`, versionCode 18 e versionName 1.0.0.
- SHA-256 `522AABAB3DCB99BAF300F8C393F976B07FD9A9EF55D3D2CEBDB9222CCEDED810`. Certificado de laboratório `703357B8F310F7D06E21336EF1727580E98A0112A42795623D2D186D11554373`.
- Tamanho anterior 54487157 bytes. Tamanho atual 54618229. Variação +131072 bytes (+0.24%). Dependências novas ausentes.
- ABIs. arm64-v8a, x86_64. R8 True. Depuração False. Alinhamento estático APK True e ELF True.
- Permissões observadas. android.permission.POST_NOTIFICATIONS, android.permission.RECEIVE_BOOT_COMPLETED, android.permission.SCHEDULE_EXACT_ALARM, android.permission.USE_BIOMETRIC, android.permission.USE_FINGERPRINT, com.rafalacerda.lifeos.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION.
- Para o ensaio direto, os AVDs retornaram ao APK v16 exato por substituição de pacote assinada, preservando as instalações e os dados sintéticos. A atualização v16→v18 foi confrontada nas APIs [28, 34]. O caminho absoluto está na entrega privada.

## J. Git e armazenamento

- Branch `refactor/launch-local-first-20261117`. HEAD inicial `fd7bfcc01c0f688af29d01c332d910c709181b36`. Código do APK `944676b0414eddbf63a305b6a186384873ddd398`. O commit final e os commits intermediários constam no registro Git privado.
- Branch remota em `a6989760d863a5eff2dbdecbf287c2f2ff91a3f6`, main em `7b5c5ad98dab88fba370326de269ad2575bac19c`, backend em `b316df4302e8ae88e5d17af01780d831c0896ab9`. Os commits ficam locais. A landing preserva as alterações preexistentes verificadas por hash.
- Espaço inicial 33554075648 bytes. Espaço final 24326455296 bytes. 393 evidências da Etapa 37 reconferidas.

## K. Continuidade e quarto teste físico

Usar somente dados sintéticos. Conservar a instalação v16 e conferir um nome e um hábito fictícios antes e depois da atualização manual no Xiaomi.

1. Abra com o perfil já criado e observe as estrelas, o horizonte, o logo e a duração. Saia para a Home do Android, volte e repita após alternar de aplicativo. Abra dois módulos internos e confira a navegação.
2. No Ciclo, comece sem os detalhes opcionais. Mude mês e ano, escolha um dia válido, confirme e salve somente o início. Reabra, registre o término, salve apenas um sintoma e confira Calendário, Histórico e proteção após o segundo plano.
3. No Premium, confira o destaque do anual, a economia de R$ 58,90, o preço mensal, a seleção visual, o reflexo, a comparação e a contratação indisponível. Repita com fonte ampliada e redução de movimento.
4. No Mercado, verifique o contador de 30 itens Free, a guarda de inclusão e a preservação dos registros e dos totais acima da cota. Avalie 50 itens Premium somente no mecanismo de laboratório autorizado.

Os perfis sintéticos, a matriz anterior e as evidências preservadas permanecem no acervo privado. A continuidade registra a revisão final e os gates técnicos e físicos.
