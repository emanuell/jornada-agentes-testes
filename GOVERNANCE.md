# Governanca da Jornada de Agentes de Teste

Este documento mapeia como esta jornada responde as perguntas fundamentais de governanca para agentes que planejam, geram, executam e verificam testes de software.

O objetivo e tornar auditavel:

- se a acao era permitida;
- qual agente produziu cada artefato;
- se o teste foi baseado em uma spec fonte e em uma implementacao real;
- se o codigo gerado ficou no local permitido;
- se a cobertura declarada pode ser reproduzida pelo harness.

---

## Pergunta 1 — Esta acao e permitida?

**Resposta:** Sim/nao e determinado pela combinacao de ferramentas permitidas, regras duras, contratos de artefato e workflow das skills.

### Camada A — Superficie de ferramentas

**Arquivo:** `.agent/tools.md`

Define o que os agentes podem ler, escrever e executar:

- leitura do diretorio da jornada;
- leitura do `project_dir` informado;
- escrita dos artefatos da jornada;
- escrita de testes apenas em `project_dir/test_output_dir`;
- execucao de comandos de teste declarados;
- execucao de `scripts/harness-check.sh`.

Tambem proibe:

- alterar codigo de produto;
- escrever fora de `test_output_dir`;
- baixar dependencias sem aprovacao;
- marcar como aprovado sem harness aprovado.

### Camada B — Regras por agente

**Arquivos:** `.agent/rules/*.md`

Cada agente tem limites proprios:

- PLANEJADOR planeja a partir de `spec.md` na pasta da spec do projeto alvo e `project_dir`, mas nao gera codigo.
- GERADOR gera apenas casos planejados e escreve somente em `project_dir/test_output_dir`.
- EXECUTOR executa apenas comandos declarados e nao altera plano/codigo.
- VERIFICADOR recalcula cobertura e nao corrige artefatos anteriores.

### Camada C — Contratos entre agentes

**Arquivo:** `.agent/knowledge/artifact-contracts.md`

Define campos obrigatorios de:

- `spec.md`
- `plan.md`
- `generated-tests.md`
- `execution-report.md`
- `verification-report.md`

Se um agente omite um campo obrigatorio, o harness reprova a jornada.

### Camada D — Workflow autorizado

**Arquivo:** `.agent/skills/jornada-testes/SKILL.md`

O fluxo autorizado e estritamente encadeado:

```text
spec_source + project_dir
  -> plan.md
  -> testes em project_dir/test_output_dir
  -> generated-tests.md
  -> execution-report.md
  -> verification-report.md
  -> harness-check.sh
```

Gerar ou executar fora dessa ordem deve ser tratado como violacao de processo.

---

## Pergunta 2 — Qual agente fez?

**Resposta:** Cada artefato declara seu agente no frontmatter.

### Artefatos da cadeia

Cada arquivo tem `artifact:` e `agent:`:

```yaml
artifact: test-plan
agent: PLANEJADOR
```

```yaml
artifact: generated-tests
agent: GERADOR
```

```yaml
artifact: execution-report
agent: EXECUTOR
```

```yaml
artifact: verification-report
agent: VERIFICADOR
```

O harness valida esses campos.

### Rastreabilidade por ID

Os IDs funcionam como trilha comum entre agentes:

```text
REQ-* -> AC-* -> TC-* -> TEST_ID -> TEST_FILE -> Status
```

O GERADOR nao pode renomear `TC-*`. O EXECUTOR nao pode registrar teste sem `TEST_ID`. O VERIFICADOR deve recalcular a cobertura por esses IDs.

### Versionamento git

O historico git do projeto que contem a jornada registra quem iniciou ou revisou mudancas nos artefatos, regras e scripts. Quando a jornada for extraida para outro repositorio, o mesmo mecanismo continua sendo a trilha de auditoria operacional.

---

## Pergunta 3 — Consigo provar o que aconteceu?

**Resposta:** Sim, por artefatos independentes que se corroboram e por validacao executavel.

### Prova 1 — A especificacao fonte

**Arquivo:** `project_dir/spec_source`

Contem `REQ-*` e `AC-*`, que sao a base da cobertura. A mesma pasta da spec tambem guarda `plan.md`, `generated-tests.md`, `execution-report.md` e `verification-report.md`.

### Prova 2 — O plano baseado na implementacao real

**Arquivo:** `project_dir/<diretorio-da-spec>/plan.md`

Deve declarar:

```yaml
project_dir: /caminho/para/projeto
spec_source: specs/minha-feature/spec.md
test_language: typescript
test_framework: node-test
test_runner: npm test
code_generation_rules: .agent/knowledge/code-generation/typescript-node-test.md
write_target: project_dir
test_output_dir: tests/generated
```

E referencias reais:

```md
PROJECT_REF: package.json
PROJECT_REF: specs/minha-feature/spec.md
PROJECT_REF: src/auth/login.ts
```

O harness valida que `project_dir` existe, que `spec_source` existe dentro dele e que cada `PROJECT_REF` existe dentro dele.

### Prova 3 — O codigo gerado

**Arquivos:** `project_dir/test_output_dir/*`

O GERADOR escreve os testes dentro do projeto real, mas somente na pasta permitida.

**Arquivo de indice:** `project_dir/<diretorio-da-spec>/generated-tests.md`

Cada caso precisa declarar:

```md
TEST_ID: TC-API-001
TEST_FILE: tests/generated/tc-api-001.test.ts
COMMAND: npm test -- tests/generated/tc-api-001.test.ts
```

O harness valida que o `TEST_FILE`:

- e relativo;
- nao contem `..`;
- fica abaixo de `test_output_dir`;
- existe dentro de `project_dir`;
- contem o respectivo `TEST_ID`.

### Prova 4 — O relatorio de execucao

**Arquivo:** `project_dir/<diretorio-da-spec>/execution-report.md`

Deve registrar um status por `TEST_ID`:

```md
| Test Case | Status | Command | Evidence |
|---|---|---|---|
| TC-API-001 | PASS | npm test -- tests/generated/tc-api-001.test.ts | evidence/tc-api-001.log |
```

O harness valida que todos os `TEST_ID` aparecem e que nao existe `FAIL` ou `SKIPPED` em uma jornada aprovada.

### Prova 5 — A verificacao final

**Arquivo:** `project_dir/<diretorio-da-spec>/verification-report.md`

Deve declarar:

```md
COVERAGE_SPEC: 100%
COVERAGE_PLAN: 100%
COVERAGE_GENERATION: 100%
COVERAGE_EXECUTION: 100%
FINAL_STATUS: APROVADO
```

O harness nao aceita `FINAL_STATUS: APROVADO` sem rastreabilidade completa.

### Prova 6 — O harness executavel

**Arquivo:** `scripts/harness-check.sh`

Executavel novamente sobre os mesmos artefatos:

```bash
bash scripts/harness-check.sh /caminho/para/projeto/specs/minha-feature
```

O proprio harness e validado por:

```bash
bash tests/harness-check.test.sh
```

---

## Pergunta 4 — Os testes foram gerados no lugar certo?

**Resposta:** Sim, quando o harness aprova.

A politica padrao e:

```yaml
write_target: project_dir
test_output_dir: tests/generated
```

Isso significa que o GERADOR so pode escrever em:

```text
<project_dir>/tests/generated/
```

Qualquer `TEST_FILE` fora dessa pasta reprova. Existe fixture especifica para isso:

```text
tests/fixtures/invalid-test-file-outside-output-dir/
```

---

## Pergunta 5 — A cobertura e 100%?

**Resposta:** Apenas se o VERIFICADOR declarar 100% e o harness conseguir reproduzir a rastreabilidade.

O modelo de cobertura esta em `.agent/knowledge/coverage-model.md`:

```text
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

O harness reprova:

- requisito da spec ausente no plano;
- criterio de aceite ausente no plano;
- `TC-*` planejado sem teste gerado;
- `TEST_ID` gerado sem execucao;
- `FAIL` ou `SKIPPED`;
- `TEST_FILE` ausente ou fora da pasta permitida;
- `BLOCKER:`;
- placeholders;
- verificador declarando aprovacao sem cobertura declarada de 100%.

---

## Resumo Visual

```text
Pergunta                         Onde esta a resposta
──────────────────────────────── ─────────────────────────────────────────────
Esta acao e permitida?           .agent/tools.md
                                 .agent/rules/*.md
                                 .agent/skills/*.md
                                 .agent/knowledge/artifact-contracts.md

Qual agente fez?                 Frontmatter dos artefatos
                                 IDs REQ/AC/TC/TEST_ID
                                 git log

Consigo provar o que aconteceu?  spec.md
                                 plan.md
                                 generated-tests.md
                                 execution-report.md
                                 verification-report.md
                                 scripts/harness-check.sh

O codigo foi gerado no lugar?    write_target: project_dir
                                 test_output_dir
                                 TEST_FILE
                                 harness-check.sh

A cobertura e 100%?              coverage-model.md
                                 verification-report.md
                                 harness-check.sh
```

---

## O que esta estrutura ainda nao garante

Honestidade sobre limites tambem faz parte da governanca.

1. **Execucao real dos comandos:** o harness valida o contrato do `execution-report.md`, mas ainda nao recalcula exit code a partir de evidencias assinadas.
2. **Qualidade semantica dos testes:** o harness prova rastreabilidade e presenca de asserts, mas nao prova que cada assert e o melhor possivel.
3. **Configuracao de ambiente:** se o projeto alvo exige banco, servicos externos ou seeds especificas, isso precisa aparecer na spec, no plano ou em evidencias de execucao.
4. **Mudancas fora de `tests/generated`:** o harness reprova `TEST_FILE` fora da pasta permitida, mas nao impede tecnicamente uma ferramenta externa de alterar outros arquivos. Isso deve ser controlado por sandbox, revisao git e permissao de ferramenta.
5. **Evidencias fortes de execucao:** o proximo endurecimento recomendado e exigir `EXIT_CODE`, `EXECUTED_AT`, `EVIDENCE` e `EVIDENCE_SHA256` por `TEST_ID`.
