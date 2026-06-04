# Skill: planejar-testes

Versao: 1.0.0

## Trigger

Use quando existir uma spec de funcionalidade dentro do projeto alvo, um diretorio de projeto com a alteracao aplicada e a proxima acao for definir plano e casos de teste.

## Contexto minimo

- `spec_source` dentro do projeto alvo
- Diretorio do projeto onde a alteracao foi aplicada
- `.agent/knowledge/test-taxonomy.md`
- `.agent/knowledge/artifact-contracts.md`
- `.agent/rules/planner.md`

## Workflow

1. Ler `project_dir/spec_source`, a taxonomia e o menor conjunto necessario de arquivos do projeto alvo.
2. Identificar linguagem, framework de teste, runner, pontos de entrada, superficies afetadas e comandos provaveis de teste.
3. Extrair todos os IDs `REQ-*` e `AC-*`.
4. Classificar riscos por tipo de teste: E2E, INTERFACE, API, SECURIDADE, CONTRATO, ACESSIBILIDADE, PERFORMANCE ou OBSERVABILIDADE.
5. Criar secao `## Contexto do Projeto` com `PROJECT_REF:` para arquivos ou diretorios reais inspecionados.
6. Declarar `LANGUAGE:`, `TEST_FRAMEWORK:`, `TEST_RUNNER:`, `CODE_GENERATION_RULES:`, `WRITE_TARGET:` e `TEST_OUTPUT_DIR:` no contexto do projeto.
7. Selecionar exatamente um arquivo de `.agent/knowledge/code-generation/` compativel com a stack detectada.
8. Definir `write_target: project_dir` e `test_output_dir: tests/generated`, salvo restricao explicita do projeto.
9. Criar matriz `REQ | AC | Tipo | Test Case`.
10. Garantir que todo `REQ-*` e todo `AC-*` aparece em pelo menos um `TC-*`.
11. Se houver ambiguidade na spec, no projeto ou na stack de testes, registrar `BLOCKER:` e reprovar o planejamento.
12. Entregar `plan.md` na mesma pasta de `project_dir/spec_source`, com frontmatter `agent: PLANEJADOR`, `input: spec_source, project_dir`, `project_dir:`, `spec_source:`, `test_language:`, `test_framework:`, `test_runner:`, `code_generation_rules:`, `write_target:` e `test_output_dir:`.

## Proibido

- Criar codigo de teste.
- Executar comandos.
- Alterar arquivos do projeto alvo.
- Gravar `plan.md` fora da pasta da spec fonte.
- Declarar cobertura final.
