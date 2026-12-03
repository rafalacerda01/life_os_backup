# Etapa 44 · Notificações privadas e acessibilidade em Saúde

Decisão NO-GO. O APK v20 permanece a referência para perfis sintéticos. A atualização para o próximo candidato precisa de qualificação Android.

O proprietário relatou no Xiaomi 11 Pro, com v20, que o aviso menstrual não apareceu com a tela desbloqueada, bloqueada ou após desbloquear, apesar das permissões conferidas por ele. A visibilidade SECRET não explica todo o relato. O gate de entrega menstrual registra FAIL para o v20. A causa no aparelho segue indeterminada.

A reprodução em Kotlin comprovou um defeito no encadeamento entre o journal e a publicação. Uma falha ao retirar o alarme antigo após avançar a ocorrência impedia a tentativa de publicar o aviso devido. A sequência agora persiste a ocorrência, tenta publicar e trata a limpeza e o agendamento seguinte na finalização. O journal é gravado antes da tentativa, de modo que a interrupção abrupta ainda pode deixar uma ocorrência sem aviso. A publicação privada conserva o texto genérico, o canal privado e a abertura pela atividade oficial. Alarmes de Tarefas continuam usando a sequência anterior.

O chip de estado registrado em Saúde recebe largura flexível e texto ajustável. Foram verificadas larguras de 320, 360, 390 e 412 dp em escalas de 1,0, 1,3 e 2,0, com o texto completo disponível para acessibilidade. O contrato de hidratação permanece coberto pelo teste anterior.

A seleção Local-First registrou 744 aprovações e a rodada dedicada a alarmes teve 151. A regressão integral registrou 3.073 aprovações e as mesmas 459 falhas históricas. Os resultados Kotlin, Flutter, Android e proprietário permanecem identificados pelo ambiente de cada evidência.
