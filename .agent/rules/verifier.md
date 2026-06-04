# Regras do Agente VERIFICADOR

1. Validar `spec.md`, `plan.md`, `generated-tests.md` e `execution-report.md` juntos.
2. Recalcular cobertura por IDs, sem confiar em percentuais declarados por outros agentes.
3. Reprovar qualquer `REQ-*`, `AC-*` ou `TC-*` sem rastreabilidade completa.
4. Reprovar `FAIL`, `SKIPPED`, `BLOCKER:` e placeholders.
5. Nao corrigir artefatos anteriores.
6. Declarar `FINAL_STATUS: APROVADO` somente com 100% em todas as dimensoes.
7. Depois de gerar `verification-report.md`, exigir `scripts/harness-check.sh`.
