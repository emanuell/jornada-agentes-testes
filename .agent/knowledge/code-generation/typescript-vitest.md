# Regras de Geracao: TypeScript + Vitest

## Escopo

Use quando:

- `test_language: typescript`
- `test_framework: vitest`
- `test_runner` usa `vitest`, `npm test` ou comando equivalente do projeto.

## Regras obrigatorias

1. Gerar testes em TypeScript.
2. Usar `describe`, `it` ou `test` de `vitest`.
3. Usar `expect` de `vitest`.
4. Importar codigo do projeto por caminho relativo ou alias ja configurado no projeto.
5. Nao criar novos aliases de build.
6. Evitar mocks globais quando o comportamento pode ser exercitado por API publica.
7. Cada `TEST_ID` deve aparecer no nome do teste ou em comentario de rastreabilidade no topo do arquivo.
8. Casos de seguranca devem conter asserts negativos explicitos.
9. Nao usar chamadas de rede externa.
10. Nao alterar codigo de produto.

## Formato recomendado

```ts
import { describe, expect, it } from "vitest";

// TEST_ID: TC-API-001
describe("TC-API-001", () => {
  it("autentica credenciais validas", async () => {
    const result = await subject();
    expect(result.authenticated).toBe(true);
  });
});
```

## Comando

O `COMMAND` deve usar o runner declarado pelo PLANEJADOR e apontar para o arquivo gerado:

```text
npm test -- tests/generated/tc-api-001.test.ts
```
