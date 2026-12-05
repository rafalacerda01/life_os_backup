# Recuperação dos lembretes de Saúde no Android

O registro nativo mantém a intenção de publicar até conhecer o resultado ou encerrar a janela de recuperação. O fluxo cobre Medicamentos, Ciclo e Contraceptivo. Tarefas mantém o journal e a operação nativa que já usava.

## Estado e autoridade

O receiver privado valida o token, horário, fuso, namespace e epoch da ocorrência. O lock do coordenador nativo mantém a verificação, a transição e o envio na mesma seção serializada. Alteração e cancelamento usam o mesmo coordenador. Cancelar grava o estado antes de retirar os dois PendingIntents. Reagendar gera outro token e invalida o anterior.

O journal v3 lê os formatos v1 e v2 e mantém fases, horários, tokens e histórico existentes. A intenção de publicação é nula nos registros antigos. O formato v3 adiciona a fase de publicação sem migrar o schema Drift. A gravação usa o protocolo de publicação atômica do coordenador. A recuperação depende da versão corrente e o APK antigo não deve ser reinstalado sobre esse journal.

## Entrega e recuperação

1. O receiver solicita ao AlarmManager uma oportunidade de recuperação antes de gravar a intenção PENDING. Na operação normal, conclui e retira essa solicitação no mesmo fluxo.
2. Uma tentativa grava ATTEMPTED antes de chamar o NotificationManager. Um retorno sem exceção grava FINISHED. Se o resultado ficou incerto e o aviso com o mesmo token está ativo, a reconciliação encerra a ocorrência sem um novo envio.
3. Sem confirmação de aviso ativo, a política permite uma única tentativa adicional silenciosa no mesmo par tag/ID. O token opaco nos extras distingue o aviso corrente de uma recorrência anterior. Se o aviso anterior foi dispensado e a tentativa original ficou ambígua, pode surgir novamente uma vez, em silêncio. A lista de avisos ativos não informa por si só que houve dispensa. O contrato não promete entrega exatamente uma vez.
4. Ao finalizar, o journal conserva o resultado enquanto agenda a próxima recorrência. O token seguinte é estável ao repetir a finalização e diferente do token anterior. A próxima ocorrência só substitui o registro concluído depois que o AlarmManager aceita o seu agendamento. Se a permissão estiver negada, a recorrência fica registrada para reconciliação.

A oportunidade extra é inexata e usa a infraestrutura existente. O atraso programado para falha é de dois minutos. A janela reaproveita os 15 minutos de recuperação de ocorrência confirmada, no mesmo dia civil e antes da validade do lembrete. A entrega normal já programada conserva o contrato do mesmo dia. Boot, atualização e inicialização legítima permitem reconciliar dentro dessa janela. Mudança de relógio ou fuso finaliza a publicação antiga e recalcula a recorrência. Android pode atrasar ou suprimir alarmes e a revogação de notificações impede publicação.

O aviso usa título Life OS, texto genérico, visibilidade SECRET e rota protegida. A publicação preserva o PendingIntent imutável. Os logs usam códigos de resultado sem identificar o conteúdo do lembrete. O retorno de notify registra uma chamada concluída. A apresentação visual exige observação separada.

## Verificação

O ensaio Kotlin usa o código de produção da máquina de estados e do codec. As fixtures gravam em arquivos sintéticos e encerram o próprio processo de ensaio após a intenção e após a aceitação simulada. Também cobrem a permissão negada, os resultados ambíguos, o limite de tentativas e a leitura de registros anteriores. A prova Android complementa o contrato de AlarmManager, as permissões e a privacidade. O candidato Release não inclui injeção de falhas.

Referências [AlarmManager](https://developer.android.com/reference/android/app/AlarmManager) e [NotificationManager](https://developer.android.com/reference/android/app/NotificationManager).
