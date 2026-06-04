# Jornada de Agentes para Testes de Software

Mini-harness isolado para uma cadeia de agentes aninhada que transforma uma spec de funcionalidade do projeto alvo em plano, codigo de teste, execucao e verificacao de cobertura.

Este diretorio foi criado para ser extraivel como projeto separado. Ele nao depende dos arquivos do projeto pai.

Detalhes de governanca, autoria, prova e limites de escrita estao em `GOVERNANCE.md`.

---

## Cadeia de agentes

```
spec_source + project_dir
  ↓
PLANEJADOR  →  plan.md
  ↓
GERADOR     →  generated-tests.md
  ↓
EXECUTOR    →  execution-report.md
  ↓
VERIFICADOR →  verification-report.md
  ↓
harness-check.sh valida a cadeia inteira
```

Cada agente recebe apenas o menor contexto necessario:

| Agente | Entrada minima | Saida obrigatoria |
|---|---|---|
| PLANEJADOR | `spec_source` dentro do `project_dir` + diretorio do projeto implementado + taxonomia de testes | `plan.md` com matriz REQ/AC/TC e referencias reais da implementacao |
| GERADOR | `plan.md` + contrato de codigo por tipo de teste | `generated-tests.md` com blocos por `TEST_ID` |
| EXECUTOR | `generated-tests.md` + comandos permitidos | `execution-report.md` com status por `TEST_ID` |
| VERIFICADOR | `spec_source`, `plan.md`, `generated-tests.md`, `execution-report.md` | `verification-report.md` com cobertura 100% ou reprova |

---

## Camadas de harness

### 1. Contexto

| Arquivo | Papel |
|---|---|
| `.agent/knowledge/artifact-contracts.md` | Contratos formais dos artefatos entre agentes |
| `.agent/knowledge/test-taxonomy.md` | Tipos de teste aceitos e quando usar cada um |
| `.agent/knowledge/coverage-model.md` | Modelo de rastreabilidade REQ -> AC -> TC -> execucao |
| `.agent/policy-config.json` | Politicas de severidade, cobertura e status |

### 2. Ferramentas

` .agent/tools.md` define a superficie permitida. A cadeia foi desenhada para funcionar com leitura/escrita local, comandos de teste explicitamente declarados e `scripts/harness-check.sh`.

### 3. Guardrails

` .agent/rules/*.md` descreve regras duras para cada agente. O agente nao deve "melhorar" uma saida anterior sem registrar lacuna ou replanejamento.

### 4. Skills

Cada agente tem uma skill propria em `.agent/skills/*/SKILL.md`, e a skill `jornada-testes` orquestra o encadeamento.

### 5. Verificacao autonoma

`scripts/harness-check.sh` valida se os artefatos produzidos obedecem aos contratos:

- todos os arquivos obrigatorios existem;
- o diretorio validado e a propria pasta da `spec.md` no projeto alvo;
- nao ha placeholders;
- o plano declara `spec_source` dentro do `project_dir`;
- o plano declara `project_dir` e referencias reais da implementacao;
- o plano declara linguagem, framework, runner de teste e regras de geracao por stack;
- o plano declara `write_target: project_dir` e `test_output_dir`;
- todo `TEST_FILE` existe dentro de `project_dir/test_output_dir`;
- todo `REQ-*` e `AC-*` da spec aparece no plano;
- todo `TC-*` do plano existe no codigo gerado;
- todo `TC-*` gerado aparece no relatorio de execucao;
- execucoes aprovadas nao podem ter `FAIL` ou `SKIPPED`;
- o verificador so aprova quando declara 100% nas quatro dimensoes de cobertura.

O proprio harness tem testes em `tests/harness-check.test.sh`.

---

## Como usar

```bash
cd jornada-agentes-testes

# Validar o proprio harness
bash tests/harness-check.test.sh

# Validar uma execucao completa da jornada
bash scripts/harness-check.sh tests/fixtures/valid-complete/project/specs/auth-login
```

Para uma funcionalidade real, copie `specs/_template/spec.md` para dentro do projeto alvo, preencha a spec, informe `project_dir` e `spec_source`, e execute a skill `.agent/skills/jornada-testes/SKILL.md` como workflow.

Exemplo no projeto alvo:

```text
projeto-alvo/
  specs/login-bloqueio/
    spec.md
    plan.md
    generated-tests.md
    execution-report.md
    verification-report.md
  tests/generated/
    tc-api-001.test.ts
```

No `plan.md`, o PLANEJADOR deve registrar:

```yaml
input: spec_source, project_dir
project_dir: /caminho/para/projeto-alvo
spec_source: specs/login-bloqueio/spec.md
test_language: typescript
test_framework: vitest
test_runner: npm test
code_generation_rules: .agent/knowledge/code-generation/typescript-vitest.md
write_target: project_dir
test_output_dir: tests/generated
```

E pelo menos uma referencia real inspecionada:

```md
PROJECT_REF: src/auth/login.ts
PROJECT_REF: specs/login-bloqueio/spec.md
LANGUAGE: typescript
TEST_FRAMEWORK: vitest
TEST_RUNNER: npm test
CODE_GENERATION_RULES: .agent/knowledge/code-generation/typescript-vitest.md
WRITE_TARGET: project_dir
TEST_OUTPUT_DIR: tests/generated
```

---

## Estrutura

```
jornada-agentes-testes/
  .agent/
    knowledge/
    rules/
    skills/
    policy-config.json
    tools.md
  scripts/
    harness-check.sh
  specs/
    _template/spec.md
  tests/
    fixtures/
    harness-check.test.sh
```
