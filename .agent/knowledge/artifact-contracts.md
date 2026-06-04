# Contratos de Artefatos

Todos os artefatos sao Markdown com frontmatter YAML simples. Os identificadores sao a lingua comum entre agentes.

## Spec fonte no projeto alvo

A spec de funcionalidade fica no projeto alvo e e apontada por `spec_source` no `plan.md`. A mesma pasta da spec tambem deve receber os artefatos intermediarios da jornada.

Contrato minimo da spec fonte:

```yaml
---
artifact: feature-spec
spec_id: FS-001
status: READY
---
```

Conteudo obrigatorio:

- `REQ-001`, `REQ-002`, etc. para requisitos funcionais, nao funcionais ou de seguranca.
- `AC-001`, `AC-002`, etc. para criterios de aceite observaveis.
- Uma secao de fora de escopo quando existir risco de ambiguidade.

## `plan.md`

Contrato minimo:

```yaml
---
artifact: test-plan
agent: PLANEJADOR
input: spec_source, project_dir
project_dir: /caminho/para/projeto-alvo
spec_source: specs/minha-feature/spec.md
test_language: typescript
test_framework: vitest
test_runner: npm test
code_generation_rules: .agent/knowledge/code-generation/typescript-vitest.md
write_target: project_dir
test_output_dir: tests/generated
status: PLANEJADO
---
```

Conteudo obrigatorio:

- Matriz de rastreabilidade contendo `REQ-*`, `AC-*`, tipo de teste e `TC-*`.
- Pelo menos um `TC-*` para cada `REQ-*` e cada `AC-*`.
- Secao `## Contexto do Projeto` com referencias reais inspecionadas.
- Linha `spec_source:` apontando para a spec fonte dentro de `project_dir`.
- Pelo menos uma linha `PROJECT_REF: caminho/relativo/no/projeto` apontando para arquivo ou diretorio existente no `project_dir`.
- Linguagem, framework e runner de teste declarados no frontmatter e repetidos na secao de contexto.
- Arquivo de regras de geracao por stack declarado em `code_generation_rules` e repetido na secao de contexto.
- Destino de escrita declarado como `write_target: project_dir`.
- Diretorio de saida declarado em `test_output_dir`, sempre relativo ao `project_dir`.
- Justificativa curta para os tipos de teste escolhidos.
- Lacunas marcadas como `BLOCKER:` quando a spec nao permite planejar com seguranca.

Formato recomendado da matriz:

```md
| REQ | AC | Tipo | Test Case |
|---|---|---|---|
| REQ-001 | AC-001 | API | TC-API-001 |
```

O PLANEJADOR usa o diretorio do projeto para entender a implementacao real que recebeu a alteracao, descobrir framework, pontos de entrada, comandos provaveis e superficies de teste. Ele nao deve alterar esse projeto.

`plan.md`, `generated-tests.md`, `execution-report.md` e `verification-report.md` devem ficar na mesma pasta de `project_dir/spec_source`.

Formato recomendado da secao de contexto:

```md
## Contexto do Projeto

PROJECT_REF: package.json
PROJECT_REF: specs/minha-feature/spec.md
PROJECT_REF: src/auth/login.ts
LANGUAGE: typescript
TEST_FRAMEWORK: vitest
TEST_RUNNER: npm test
CODE_GENERATION_RULES: .agent/knowledge/code-generation/typescript-vitest.md
WRITE_TARGET: project_dir
TEST_OUTPUT_DIR: tests/generated
```

## `generated-tests.md`

Contrato minimo:

```yaml
---
artifact: generated-tests
agent: GERADOR
input: plan.md
status: GERADO
---
```

Conteudo obrigatorio por caso:

```md
## TEST_ID: TC-API-001
PLAN_REF: REQ-001, AC-001
TYPE: API
COMMAND: npm test -- tests/api/example.test.ts
TEST_FILE: tests/generated/tc-api-001.test.ts
ASSERTIONS:
- Deve validar ...
CODE:
```text
...
```
```

O codigo deve ser gravado dentro do `project_dir`, exclusivamente abaixo de `test_output_dir`. O `TEST_ID` precisa permanecer estavel.

O GERADOR deve respeitar `test_language`, `test_framework` e `test_runner` definidos pelo PLANEJADOR no `plan.md`.

## `execution-report.md`

Contrato minimo:

```yaml
---
artifact: execution-report
agent: EXECUTOR
input: generated-tests.md
status: EXECUTADO
---
```

Conteudo obrigatorio por caso:

```md
| Test Case | Status | Command | Evidence |
|---|---|---|---|
| TC-API-001 | PASS | npm test -- tests/api/example.test.ts | output/evidence/tc-api-001.log |
```

Status aceitos: `PASS`, `FAIL`, `SKIPPED`.

## `verification-report.md`

Contrato minimo:

```yaml
---
artifact: verification-report
agent: VERIFICADOR
input: spec_source, plan.md, generated-tests.md, execution-report.md
status: APROVADO
---
```

Conteudo obrigatorio:

```md
COVERAGE_SPEC: 100%
COVERAGE_PLAN: 100%
COVERAGE_GENERATION: 100%
COVERAGE_EXECUTION: 100%
FINAL_STATUS: APROVADO
```

Quando qualquer dimensao ficar abaixo de 100%, `FINAL_STATUS` deve ser `REPROVADO` e o relatorio deve listar lacunas por ID.
