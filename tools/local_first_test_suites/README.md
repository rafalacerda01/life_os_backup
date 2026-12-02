# Suítes locais do Life OS

Execute na raiz do checkout com PowerShell 7, Flutter disponível e dependências já resolvidas.

| Conjunto | Seleção |
| --- | --- |
| LocalFirstOfficial | Casos do Release local, incluindo focais herdados |
| SecurityIntegrity | Identidade, chaves, sessão, retenção e integridade |
| FunctionalRegression | Comportamentos dos módulos e limites locais |
| AndroidNative | Índice das evidências existentes do APK v20 |
| LegacyCloud | Dez arquivos do inventário histórico, incluindo os oito com responsabilidades compartilhadas |
| CommercialReadiness | Reserva para contratos comerciais futuros |
| Integrated | Todos os testes do checkout, incluindo os históricos |

```powershell
pwsh -File tools/local_first_test_suites/run.ps1 -Suite LocalFirstOfficial
pwsh -File tools/local_first_test_suites/run.ps1 -Suite SecurityIntegrity -Machine
pwsh -File tools/local_first_test_suites/run.ps1 -Suite FunctionalRegression -Machine
pwsh -File tools/local_first_test_suites/run.ps1 -Suite AndroidNative
pwsh -File tools/local_first_test_suites/run.ps1 -Suite LegacyCloud
pwsh -File tools/local_first_test_suites/run.ps1 -Suite CommercialReadiness
pwsh -File tools/local_first_test_suites/run.ps1 -Suite Integrated
```

`-Flutter` permite informar o executável do SDK. `-Machine` seleciona o relatório JSON por eventos. Evite execuções simultâneas no mesmo checkout, pois o Flutter usa uma área de build compartilhada. Casos compartilhados contam uma vez na seleção oficial. O comando AndroidNative imprime o índice de evidências a conferir na pasta privada da Etapa 40. O comando CommercialReadiness informa o conjunto reservado.

O diagnóstico da seleção LegacyCloud usa o mesmo inventário preservado para a regressão integral. As falhas históricas continuam com resultado de falha. Consulte a matriz de equivalência da Etapa 41 para as propriedades ativas e suas lacunas.
