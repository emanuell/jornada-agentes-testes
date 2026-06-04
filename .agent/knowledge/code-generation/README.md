# Regras de Geracao por Linguagem e Framework

Este diretorio contem regras especificas para o GERADOR produzir codigo na stack detectada pelo PLANEJADOR.

## Convencao

Nome do arquivo:

```text
<test_language>-<test_framework>.md
```

Exemplos:

- `typescript-node-test.md`
- `typescript-vitest.md`
- `python-pytest.md`
- `go-test.md`

## Uso no plano

O `plan.md` deve apontar para exatamente um arquivo:

```yaml
code_generation_rules: .agent/knowledge/code-generation/typescript-node-test.md
```

E repetir no contexto:

```md
CODE_GENERATION_RULES: .agent/knowledge/code-generation/typescript-node-test.md
```

O GERADOR deve carregar apenas o arquivo da stack declarada, alem dos contratos gerais e das regras do agente.
