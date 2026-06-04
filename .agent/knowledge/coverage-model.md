# Modelo de Cobertura

A cadeia prova cobertura por rastreabilidade objetiva.

```
REQ-* da spec fonte no project_dir
  -> PROJECT_REF real no project_dir
  -> test_language / test_framework / test_runner / code_generation_rules
  -> TEST_FILE em project_dir/test_output_dir
  -> AC-* observavel
  -> TC-* planejado
  -> TEST_ID gerado
  -> Status de execucao
  -> Verificacao final
```

## Dimensoes de cobertura

- `COVERAGE_SPEC`: todo `REQ-*` e `AC-*` da spec aparece no plano.
- `COVERAGE_PLAN`: todo `TC-*` do plano aparece no artefato de codigo gerado.
- `COVERAGE_GENERATION`: todo `TEST_ID` gerado tem comando e assertions.
- `COVERAGE_EXECUTION`: todo `TEST_ID` gerado tem status de execucao.
- `PROJECT_CONTEXT`: o plano declara `project_dir` e pelo menos um `PROJECT_REF:` existente.
- `TEST_STACK`: o plano declara linguagem, framework, runner de teste e arquivo de regras de geracao por stack.
- `TEST_OUTPUT`: o plano declara `write_target: project_dir`, `test_output_dir` e todo `TEST_FILE` existe nesse diretorio.

## Regras de aprovacao

1. Aprovacao exige 100% nas quatro dimensoes.
2. `FAIL` reprova.
3. `SKIPPED` reprova, mesmo com justificativa.
4. Placeholder reprova.
5. Lacuna desconhecida deve ser registrada como `BLOCKER:` e reprovar.
6. O VERIFICADOR nao pode alterar artefatos anteriores para fechar cobertura.
