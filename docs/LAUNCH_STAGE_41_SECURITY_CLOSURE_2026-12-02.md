# Etapa 41 · Segurança e qualificação Local-First

Em 02/12/2026, o aplicativo mantém o APK v20 para ensaios sintéticos. A publicação está em **NO-GO**, o rollout segue fechado e o uso de dados reais permanece bloqueado. A branch de desenvolvimento recebeu exclusivamente os quatro commits autorizados da Etapa 40. As alterações da Etapa 41 incluem documentação, organização das suítes locais e um teste de privacidade da Home.

## Qualificação observada

- O proprietário relatou 33 resultados aprovados no Xiaomi 11 Pro, com APK v20. O critério do roteiro físico representativo foi atendido. Recusa biométrica, transições de privacidade, acessibilidade completa, alarmes e desempenho instrumental continuam com escopo próprio.
- A regressão integral registrou 3050 aprovações e 459 falhas históricas com as mesmas assinaturas. Zero casos novos de falha. A seleção oficial passou em 721 casos. O inventário de falhas tem dez arquivos, embora a descrição anterior mencionasse nove.
- Dos 298 casos históricos de segurança, 9 tiveram cobertura equivalente no recorte atual, 214 cobertura parcial, 8 ficaram sem prova equivalente e 67 eram contratos específicos de rotas remotas inativas. Todos os testes históricos continuam no checkout. Nenhum defeito crítico atual foi confirmado nos ensaios.
- Os 122 gates agora têm 81 PASS, 40 NOT_VERIFIED e um BLOCKED. O roteiro físico Android e o movimento reduzido da Splash passaram. A biometria menstrual em dispositivo físico passou a ter evidência parcial.
- O teste novo usa dois perfis de laboratório em Drift, com e sem registros de Ciclo. As projeções públicas observadas para Home, pontuação, avisos e compromissos permaneceram iguais. Gravação, transições e semântica de todas as superfícies permanecem em verificação.

## APK e atualização

Release sintético 1.0.0, versionCode 20, pacote com.rafalacerda.lifeos, 54749301 bytes, SHA-256 `F706133C0CA72A32293084FF98770AA9F66817B0B3255884BA093AE5E23D39CB` e certificado `703357B8F310F7D06E21336EF1727580E98A0112A42795623D2D186D11554373`. O binário preserva o código da revisão `3a20ff276c301ed3da9f8ce302c74cdc21ca7524`, com R8, arm64-v8a e x86_64, sem permissão INTERNET. O roteiro aproveitou o APK aprovado. A atualização v19 → v20 preservou a instalação nos testes registrados. O proprietário não relatou nova ocorrência das telas antigas de Ciclo na sexta avaliação. A causa segue sem confirmação.

## Continuidade

As evidências privadas estão na pasta stage41 do projeto Life OS. O manifesto em tools/local_first_test_suites documenta as execuções locais. O desenvolvimento da infraestrutura comercial tem prontidão condicionada a escopo e autorização específicos, com perfis sintéticos isolados. Billing, backend comercial e validação do AAB ficam em etapas futuras.
