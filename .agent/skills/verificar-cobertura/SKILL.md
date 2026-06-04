# Skill: verificar-cobertura

Versao: 1.0.0

## Trigger

Use depois de `execution-report.md`.

## Contexto minimo

- `spec_source` dentro do `project_dir`
- `plan.md`
- `generated-tests.md`
- `execution-report.md`
- `project_dir`, `PROJECT_REF:`, `test_language`, `test_framework`, `test_runner`, `write_target` e `test_output_dir` declarados no plano
- `.agent/knowledge/coverage-model.md`
- `.agent/rules/verifier.md`

## Workflow

1. Extrair IDs `REQ-*` e `AC-*` de `project_dir/spec_source`.
2. Validar que o `project_dir` existe e que cada `PROJECT_REF:` aponta para implementacao real.
3. Validar que linguagem, framework, runner e destino de escrita foram declarados no plano.
4. Validar que cada `TEST_FILE` existe em `project_dir/test_output_dir`.
5. Extrair `TC-*` do plano.
6. Extrair `TEST_ID` do codigo gerado.
7. Extrair status do relatorio de execucao.
8. Recalcular as quatro coberturas.
9. Criar `verification-report.md`.
10. Declarar `FINAL_STATUS: APROVADO` somente se tudo estiver em 100% e sem `FAIL`, `SKIPPED`, `BLOCKER:` ou placeholders.
11. Rodar `bash scripts/harness-check.sh <diretorio-da-jornada>`.

## Proibido

- Corrigir artefatos anteriores.
- Aceitar cobertura declarada sem recalculo.
