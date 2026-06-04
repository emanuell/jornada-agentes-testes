# Regras de Geracao: TypeScript + node:test

## Escopo

Use quando:

- `test_language: typescript`
- `test_framework: node-test`
- `test_runner` usa `npm test`, `node --test` ou comando equivalente do projeto.

## Regras obrigatorias

1. Gerar testes em TypeScript.
2. Usar `node:test` para estrutura de testes.
3. Usar `node:assert/strict` para assertions.
4. Importar codigo do projeto por caminho relativo estavel.
5. Evitar snapshots para comportamento funcional, API ou seguranca.
6. Cada arquivo gerado deve cobrir um unico `TEST_ID` ou declarar claramente todos os `TEST_ID` cobertos.
7. Cada `TEST_ID` deve aparecer no nome do teste ou em comentario de rastreabilidade no topo do arquivo.
8. Casos negativos devem validar erro, status ou bloqueio observavel, nao apenas ausencia de excecao.
9. Nao usar chamadas de rede externa.
10. Nao alterar codigo de produto.

## Formato recomendado

```ts
import test from "node:test";
import assert from "node:assert/strict";

// TEST_ID: TC-API-001
test("TC-API-001 autentica credenciais validas", async () => {
  const result = await subject();
  assert.equal(result.authenticated, true);
});
```

## Comando

O `COMMAND` deve usar o runner declarado pelo PLANEJADOR e apontar para o arquivo gerado:

```text
npm test -- tests/generated/tc-api-001.test.ts
```
