# Protocolo de desenvolvimento contínuo do Life OS

## Checkpoint e GitHub

Cada checkpoint funcional registra o commit, as verificações de escopo, as evidências exigidas e o estado do APK. Publicar o checkpoint autorizado na própria etapa por fast-forward da branch de trabalho. Antes de publicar, conferir a referência remota, os arquivos alterados, segredos, assinaturas, dados privados, artefatos e efeitos externos. Consultar workflows, webhooks, integrações e gatilhos de deploy. Conferir o SHA remoto e as demais referências depois da publicação. Mudanças de escopo e proteções do projeto continuam sujeitas à autorização vigente. Main, tags e promoção de releases têm autorizações próprias. Correções que falharam em runtime conservam o status de qualificação nos relatórios.

## Repositórios e custódia

O aplicativo fica em `C:/life_os`. A branch `commercial/local-first-billing` do repositório oficial `life_os_backend` usa checkout vinculado em `C:/life_os/backend/.worktrees/local-first-billing`. O checkout legado continua na pasta raiz e o histórico comercial conserva seus commits independentes. Cada nova entrega usa a branch oficial, revisa os commits publicados e reconfirma a recuperação a partir do GitHub. Código, testes sintéticos e documentação podem integrar o Git. Dados pessoais, bancos, journals, chaves, mapas privados, logs sensíveis e estados Android ficam em custódia privada.

## Vercel

O checkout comercial contém uma configuração que suspende o deploy automático nessa branch. Um Preview sintético protegido requer comprovar conta, equipe, projeto, branch de produção, proteção efetiva, isolamento de variáveis, ausência de promoção e custo adicional zero. Registrar o motivo quando uma condição não puder ser demonstrada. A persistência durável exige um provedor qualificado. SQLite efêmero do Preview fica fora desse contrato. Produção, Play real, Premium real, modificações de cobrança e gastos seguem as autorizações da etapa.

## Espaço e continuidade

Após cada checkpoint, medir espaço físico, identificar processos consumidores e registrar árvores grandes, dependências, estado Git e evidências exclusivas. Verificar restauração antes de descartar uma cópia redundante. Executar exclusões por caminho literal com manifesto, prévia e conferência posterior. Preservar APKs oficiais, candidatos, material de assinatura, bancos, snapshots exclusivos e as dependências em uso. Terminar a bancada sintética de forma segura. Registrar as ocupações retidas e os respectivos motivos, atualizar o registro de continuidade privado e conservar relatórios anteriores.

## Qualificação comercial e Android

O contrato vigente concede até três instalações ativas por assinatura, até 30 dias offline limitados pela validade comercial confirmada e revalidação oportuna em 48 horas. Identidade comercial por instalação fica separada do perfil pessoal, sem conta Life OS obrigatória. A troca preserva outros vínculos e o histórico local. Registrar, separadamente, verificação estática, atualização em Android sintético e ensaio físico. Dados reais e rollout só podem avançar por decisão expressa com os gates aplicáveis satisfeitos.
