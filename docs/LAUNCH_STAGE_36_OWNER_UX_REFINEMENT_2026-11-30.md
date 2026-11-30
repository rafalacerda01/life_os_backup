# Life OS · Etapa 36 · Refinamento após o primeiro teste físico

**NO-GO · ROLLOUT=CLOSED · OWNER_REAL_DATA_TEST_READINESS=BLOCKED**

O proprietário relatou abertura percebida de aproximadamente um segundo, Cosmic Dawn exibida brevemente e nenhum travamento visível no Xiaomi 11 Pro com o v11. O relato é exploratório. A homologação física continua pendente. O código e os recursos da Splash com quatro atmosferas são os da versão aprovada.

Branch `refactor/launch-local-first-20261117`. Referência anterior `3f6a2b8f8806cf712b9b0e4b5daa75413dbbc5c3`. Código do APK v14 `dd451176e320209f2a6563f97ce83c756634455d`.

## Antes e depois

| Área | Feedback ou referência v11 | Entrega v14 |
| --- | --- | --- |
| Tema | Aparência desigual no runtime Local-First. | Tema escuro compartilhado com fundo #070B14, destaque #B026FF e componentes de superfície, controles e estados. |
| Home e navegação | Atalhos avulsos e oito destinos fixos. | Menu por categorias, sino, catálogo, Início fixo e até quatro atalhos adicionais. Seleção, ordem e restauração persistem por instalação. A saudação, a pontuação e Planejar meu dia continuam disponíveis. |
| Perfil e Ajustes | Grupos visualmente pouco distintos. | Cabeçalho, grupos, switches e feedback. Navegação, credencial e exclusão seguem as rotas locais protegidas. |
| Análises | Hierarquia de texto limitada. | Cards e indicadores a partir das leituras locais, com estado explícito de indisponibilidade. |
| Notificações | Compromissos de hoje com pouca visibilidade. | Caixa local com prova do dia, tarefas, hábitos e revisões elegíveis. Leitura e dispensa da ocorrência, estados Hoje, Atrasados, Próximos e Concluídos, e contador de ocorrências não lidas. |
| Mercado | Total da lista pouco destacado. | Saldo do ledger local e estimativa do Mercado em cards responsivos. Total parcial quando há preços ausentes e saldo movimentado pela despesa confirmada. |
| Ciclo | Configuração e formulários concentrados. | Entrada protegida, configuração em cinco passos e áreas Meu ciclo, Calendário, Registrar meu dia, Histórico e estatísticas e Configurações. Datas e durações desconhecidas podem ficar em branco. |
| Premium e Hábitos | Informação comercial com aparência inconsistente, controle de conclusão sem descrição. | Comparativo baseado em PlanLimits com contratação indisponível e rótulos de conclusão e reversão para o leitor de tela. |

## Verificação Flutter e acessibilidade

- Análise estática concluída com código 0. Testes focais com 94 aprovações.
- Regressão completa 3009 aprovações e 459 falhas. Referência 3.002 e 459. Diferença de falhas com 0 novas, 0 resolvidas e 0 assinaturas alteradas.
- Em Mercado a 320 px e fonte 2×, o saldo e a estimativa permaneceram legíveis em cards empilhados. Os rótulos de Histórico e Gráficos e o nome da lista foram truncados nessa combinação. A responsividade geral continua em verificação.
- Os testes exercitam catálogo com fonte 2× em 320 px, isolamento e recuperação das preferências, compromissos após edição e virada do dia, desfazer a conclusão, evolução da revisão, bloqueio de data inválida no Ciclo, rótulos de Hábitos e integridade do saldo.
- Permanecem pendentes TalkBack físico, fonte e rotação em todas as superfícies e testes comparativos de quadros e memória.

## Release e evidências Android

- Release 14 do pacote `com.rafalacerda.lifeos`. SHA-256 `B170C133C0D9F30796A8E72031424944D56C4933266A54969C3DF3890DAB101D`. Certificado de laboratório `703357B8F310F7D06E21336EF1727580E98A0112A42795623D2D186D11554373`.
- Auditoria binária Verificado. O relatório privado arquiva o manifesto, verificação de assinatura, alinhamento do ZIP e dos segmentos ELF, ABIs e inventário das classes.
- O ensaio usa apenas perfis sintéticos e AVDs offline. Os perfis da Etapa 35 residiam em camadas temporárias de execução, ausentes após o reinício do host. A atualização nesta rodada usa registros criados pela interface do v11 e preserva o estado-base dos AVDs.
- Atualização sem desinstalação, com nome e hábito preservados, comprovada nas APIs 28, 34.
- O candidato v12 expunha só a contagem do sino com avisos pendentes. O v13 expunha o rótulo e a ação em nós separados. O v14 reúne nome, quantidade e ação em um único botão acessível.
- O v14 atualiza o painel do Ciclo logo após gravar a configuração, dentro da mesma autorização.
- As atualizações sucessivas usaram as mesmas instalações sintéticas. API 28 v11→v13→v14. API 34 v11→v12→v13→v14. Cada salto observado foi feito pelo instalador Android com preservação do perfil e do hábito verificados na versão final.
- Primeiro acesso completo do Ciclo com painel no API 28. Estado Verificado.
- Central após reboot no API 34 com preservação de leitura e pendência do hábito. Estado Verificado.
- Reconciliação após mudança de fuso com virada de data na mesma sessão Android. Estado Verificado.
- Foram registradas 61 tentativas de captura padrão. 60 retornaram zero bytes. As árvores oficiais e os logs nativos ficam no acervo privado com FLAG_SECURE ativo.
- Renderizações de widgets Flutter reais com dados sintéticos em laboratório de host. catalogo.png, ciclo-configuracao.png, mercado-fonte-ampliada.png, mercado.png, premium.png
- A renderização de laboratório usou Roboto, ícones Material e dados sintéticos. Executor visual concluído.
- No API 34, o candidato v12 demonstrou configuração da barra e persistência após reiniciar o processo, Análises, Perfil, Mercado e Premium. A configuração guiada do Ciclo persistiu, com painel confirmado após reabrir o módulo.
- A compilação é não depurável. A assinatura de laboratório coincide com a usada no v11. A auditoria confirma alinhamento ZIP e ELF de 16 KiB em ARM64 e x86_64, com R8 e sem permissão de rede. Resta execução em kernel físico de 16 KiB.

| API | v11, mediana (ms) | v14, mediana (ms) | Casos observados no v14 |
| --- | ---: | ---: | --- |
| 28 | 6454 | 4202 | retained_profile PASS, cold_startup PASS, retained_habit PASS, notifications PASS, cycle_private_entry PASS |
| 34 | 4949 | 841 | retained_profile PASS, cold_startup PASS, retained_habit PASS, notifications PASS, cycle_private_entry PASS, notifications_after_reboot NOT_VERIFIED |

As séries usam o mesmo perfil sintético por API e o mesmo recorte de três partidas frias. A carga do host variou com a compilação e a regressão Flutter. As medianas são descritivas. A medição termina quando a sessão Dart fica pronta. O primeiro quadro e o tempo de abertura percebido no Xiaomi são medições distintas.

## Matriz e estado de entrega

- 122 gates existentes, sem novos gates. Linha de base da Etapa 35 com 77 PASS, 42 NOT_VERIFIED, 3 BLOCKED e 0 FAIL.
- Etapa 36 com 74 PASS, 45 NOT_VERIFIED, 3 BLOCKED e 0 FAIL. Evidência anterior preservada em 233 arquivos revalidados por SHA-256.
- `OWNER_SYNTHETIC_TEST_READINESS=PASS`. A avaliação física completa e dados pessoais seguem bloqueados.
- A branch de desenvolvimento é o único destino autorizado de sincronização por fast-forward. A pré-verificação encontrou zero workflows, webhooks de push, projetos associados ao repositório e deploys nos escopos Vercel consultados.
- Referências conferidas de main e backend em `7b5c5ad98dab88fba370326de269ad2575bac19c` e `b316df4302e8ae88e5d17af01780d831c0896ab9`.
- Espaço livre em C de 37510819840 bytes após a limpeza. Foram removidos 2611 intermediários regeneráveis do Gradle. O mapa R8, o APK assinado, os estados Android e o acervo anterior foram preservados.
