# Taxonomia de Testes

O PLANEJADOR escolhe tipos de teste pelo risco que precisa ser reduzido, nao por preferencia.

| Tipo | Usar quando | Evidencia esperada |
|---|---|---|
| E2E | Fluxo de usuario cruza telas, backend e persistencia | roteiro executavel ponta a ponta |
| INTERFACE | Validar renderizacao, estado visual, acessibilidade local ou interacao de componente | teste de componente, screenshot ou DOM assertion |
| API | Validar contrato HTTP, status, schema, erros e autorizacao | requisicoes automatizadas com asserts |
| SECURIDADE | Risco de permissao, autenticacao, input malicioso ou vazamento | casos negativos e logs de bloqueio |
| CONTRATO | Integracoes entre servicos ou consumers/providers | schema, pact ou validacao equivalente |
| ACESSIBILIDADE | Fluxos de UI usados por teclado, leitores de tela ou contraste | checks automatizados e casos manuais objetivos |
| PERFORMANCE | Latencia, throughput, memoria ou carga importam para o aceite | metrica com limite explicito |
| OBSERVABILIDADE | Funcionalidade exige logs, metricas, traces ou auditoria | evidencia de sinal emitido |

Regra de minimo contexto: cada gerador recebe apenas os `TC-*` do seu tipo, o contrato de artefato e os caminhos estritamente necessarios do projeto alvo.
