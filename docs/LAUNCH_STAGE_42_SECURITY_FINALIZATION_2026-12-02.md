# Etapa 42 · Segurança Local-First e planejamento comercial

02/12/2026 · **NO-GO · rollout fechado · dados reais bloqueados**

O APK v20 permanece qualificado para ensaios sintéticos. A Etapa 42 acrescentou oito testes em três arquivos, complementou a triagem de 298 casos e registrou a arquitetura comercial mínima. A branch de desenvolvimento recebeu exclusivamente o commit autorizado da Etapa 41. Os sete APKs duplicados do Lote 1 foram removidos após verificação das cópias retidas.

## Resultado técnico

- Local-First Official 729 aprovações, Security & Integrity 489 e Functional Regression 246, com contagem de sobreposição. A regressão integral registrou 3058 aprovações e as mesmas 459 falhas históricas, sem novas falhas.
- A rota local do Ciclo recusou credencial simulada, permitiu nova tentativa e voltou ao estado bloqueado após segundo plano. Check-in pendente não gravou depois do encerramento, com preservação do dado na conexão reaberta. Falha de acesso à chave preservou o journal, o banco cifrado e outra identidade. A remoção de histórico menstrual foi verificada apenas no escopo do repositório sintético autorizado.
- 17 casos têm equivalência no recorte atual, 214 cobertura parcial e 67 pertencem a contratos remotos inativos no APK. Quatro grupos de risco alto seguem abertos. Os 122 gates permanecem 81 PASS, 40 NOT_VERIFIED e 1 BLOCKED.

## Produto e próximo trabalho

A árvore executável do v20 mantém Splash Cosmic Dawn de 5.000 ms, Orbital de 2.500 ms e os contratos visuais, privados e funcionais aprovados. O mesmo arquivo e certificado foram verificados. O roteiro direcionado no Xiaomi cobre biometria, gravação e alarmes sob as condições ainda pendentes. A causa das telas antigas do Ciclo observadas em versões anteriores permanece aberta.

A política aprovada prevê autorização Premium offline até 30 dias, tentativa de revalidação em 48 horas e limite pela validade confirmada na Play. A proposta define a fronteira comercial, preserva a identidade e os dados locais e fica em [COMMERCIAL_ARCHITECTURE_MINIMAL_PROPOSAL.md](./COMMERCIAL_ARCHITECTURE_MINIMAL_PROPOSAL.md). Billing, backend comercial e deploy permanecem em fases futuras com autorização específica.
