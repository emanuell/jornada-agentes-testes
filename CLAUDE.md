# CLAUDE.md

Este arquivo fornece orientações ao Claude Code (claude.ai/code) ao trabalhar com o código deste repositório.

## Comandos

```bash
# Rodar os testes do próprio harness (valida o validador em si)
bash tests/harness-check.test.sh

# Validar uma jornada completa para uma spec específica
bash scripts/harness-check.sh <caminho-para-o-diretorio-da-spec>
# Exemplo:
bash scripts/harness-check.sh tests/fixtures/valid-complete/project/specs/auth-login
```

Não há etapa de build, gerenciador de pacotes ou runtime de linguagem — toda a tooling é bash puro.

## Arquitetura

Este é um harness de agentes orientado por spec que transforma uma spec de funcionalidade em testes verificados por meio de uma cadeia de 4 agentes. Todos os artefatos são arquivos Markdown com frontmatter YAML; os IDs (REQ-*, AC-*, TC-*) são o vocabulário compartilhado que deve ser rastreável de ponta a ponta pelos quatro artefatos.

### Cadeia de agentes

```
spec.md + project_dir
  → PLANEJADOR  → plan.md
  → GERADOR     → generated-tests.md + arquivos de teste em project_dir/test_output_dir
  → EXECUTOR    → execution-report.md
  → VERIFICADOR → verification-report.md
  → harness-check.sh (valida a cadeia inteira)
```

A skill `.agent/skills/jornada-testes/SKILL.md` orquestra a cadeia. Cada agente recebe apenas o contexto mínimo necessário e está proibido de fazer o trabalho do agente seguinte (ex.: PLANEJADOR nunca gera código; VERIFICADOR nunca corrige artefatos).

### Invariantes verificadas pelo `scripts/harness-check.sh`

- Todo REQ-* e AC-* do `spec.md` deve aparecer no `plan.md`
- Todo TC-* do `plan.md` deve aparecer no `generated-tests.md`
- Todo TEST_ID do `generated-tests.md` deve aparecer no `execution-report.md`
- Nenhum status `FAIL` ou `SKIPPED` em uma jornada aprovada
- Todo `TEST_FILE` deve ser um caminho relativo dentro de `project_dir/test_output_dir` e deve existir
- Cada `TEST_FILE` deve conter seu `TEST_ID` correspondente
- `verification-report.md` deve declarar `COVERAGE_*: 100%` nas quatro dimensões antes de `FINAL_STATUS: APROVADO`
- Nenhum placeholder (`TODO`, `FIXME`, `???`, `[inserir]`, `[placeholder]`, `<tag>`) em qualquer artefato
- `code_generation_rules` deve apontar para um arquivo existente em `.agent/knowledge/code-generation/`
- `spec_source` deve ser um caminho relativo que existe dentro de `project_dir` e deve resolver para o mesmo `spec.md` passado ao harness

### Arquivos de conhecimento

| Arquivo | Papel |
|---|---|
| `.agent/knowledge/artifact-contracts.md` | Campos obrigatórios para cada tipo de artefato |
| `.agent/knowledge/test-taxonomy.md` | Oito tipos de teste e quando escolher cada um |
| `.agent/knowledge/coverage-model.md` | Modelo completo de rastreabilidade REQ→AC→TC→TEST_ID→execução |
| `.agent/knowledge/code-generation/*.md` | Regras de geração de código por stack (go, python-pytest, typescript-vitest, typescript-node-test) |
| `.agent/policy-config.json` | Cobertura exigida (100%), tipos de teste permitidos e valores de status |

### Regras dos agentes

`.agent/rules/*.md` define restrições duras por agente. Desviar dessas regras é uma violação de processo, não uma escolha de estilo.

### Adicionando uma fixture

As fixtures de teste ficam em `tests/fixtures/`. Cada fixture tem um diretório `project/` contendo uma árvore `specs/auth-login/`. Para adicionar um novo caso negativo, crie o diretório da fixture, preencha apenas os campos do artefato que devem falhar e adicione uma chamada `assert_exit` em `tests/harness-check.test.sh`.

## Usando o harness em um projeto real

1. Copie `specs/_template/spec.md` para o projeto alvo em `specs/<nome-da-feature>/spec.md`
2. Preencha as entradas `REQ-*` e `AC-*`
3. Execute a skill `jornada-testes` passando `project_dir` e `spec_source`
4. Todos os artefatos intermediários ficam na mesma pasta do `spec.md`
5. Os arquivos de teste gerados ficam em `project_dir/tests/generated/` (ou no `test_output_dir` declarado no `plan.md`)
6. A jornada só é considerada aprovada quando `harness-check.sh` retorna exit `0`
