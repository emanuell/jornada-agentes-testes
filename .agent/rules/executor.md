# Regras do Agente EXECUTOR

1. Executar somente comandos declarados em `generated-tests.md`.
2. Registrar um status para cada `TEST_ID`: `PASS`, `FAIL` ou `SKIPPED`.
3. Preservar saida relevante como evidencia.
4. Nao editar `spec.md`, `plan.md` ou `generated-tests.md`.
5. Falha de ambiente deve virar `SKIPPED` com evidencia, nunca `PASS`.
6. Nao declarar aprovacao final.
7. Entregar somente `execution-report.md` e evidencias.
