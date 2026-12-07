# Evidência de prontidão do v22

O APK v22 corresponde ao código de produção em `4fd8bacf7ef6f80e14349aff0a5e64256977f584`. SHA-256 `D0536DD7400BF96FDF08615EF1CD39DE61E1E24F1A0ED5709D8214EB9344E5B0`.

## B07 · PASS no critério Android

Um pacote de laboratório separado executou as fontes do receiver, do journal v3 e da máquina de publicação desse commit. O fence de laboratório mudou a identificação do pacote e usou uma observação após a sincronização durável, exclusiva da fixture. A admissão sintética e o lock de escritor continuaram ativos.

Depois do encerramento do worker com a publicação em PENDING, a oportunidade agendada no AlarmManager acordou outro processo. O NotificationManager aceitou uma publicação após cerca de 211 s. Houve um aviso genérico SECRET e a recorrência finalizou com o token esperado. A Activity permaneceu fechada durante a retomada. A prova integrada é do laboratório, combinada com a entrega normal e o reboot já validados no Release. O ponto de interrupção exato não foi induzido no APK v22.

## B08 · PARTIAL

No Release, uma Activity recriada manteve o conteúdo do Ciclo protegido. O cancelamento deixou a tela em carregamento. Voltar à Saúde trouxe a barreira em nova entrada, mas a solicitação seguinte foi recusada sem exibir um novo prompt Android. Isso reproduz uma falha de disponibilidade da autenticação, com severidade média. O ensaio não mostrou exposição de conteúdo.

O Foco Local-First usa temporizador Dart sob o ticket de mutação e a geração do ciclo de vida. Saúde e Tarefas usam namespace e epoch persistidos, além do token de ocorrência. A credencial do Ciclo vincula a exposição à geração da rota. Essas provas têm alcances diferentes. A comprovação de uma resposta nativa antiga diante de uma autoridade nova permanece pendente, assim como a conclusão legítima da credencial após recriação. Uma eventual composição alternativa depende da decisão do proprietário.

Prontidão para o teste físico sintético **BLOCKED**. O v22 mantém seu código, assinatura e empacotamento originais.
