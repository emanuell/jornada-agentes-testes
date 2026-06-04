# Skill: jornada-testes

Versao: 1.0.0

## Trigger

Use quando o objetivo for realizar uma jornada completa de testes de software a partir de uma spec.

## Agentes aninhados

```
ORQUESTRADOR_TESTES
  ├─ PLANEJADOR
  ├─ GERADOR
  │   ├─ GERADOR_E2E
  │   ├─ GERADOR_INTERFACE
  │   ├─ GERADOR_API
  │   ├─ GERADOR_SECURIDADE
  │   ├─ GERADOR_CONTRATO
  │   ├─ GERADOR_ACESSIBILIDADE
  │   ├─ GERADOR_PERFORMANCE
  │   └─ GERADOR_OBSERVABILIDADE
  ├─ EXECUTOR
  └─ VERIFICADOR
```

## Workflow

1. Confirmar que foi informado `project_dir`.
2. Confirmar que existe `spec_source` dentro do `project_dir`.
3. Confirmar que a pasta de `project_dir/spec_source` sera usada como diretorio dos artefatos intermediarios.
4. Acionar `planejar-testes` com `spec_source` e `project_dir`, produzindo `plan.md` na pasta da spec.
5. Validar localmente se todos os IDs da spec fonte aparecem no plano e se os `PROJECT_REF:` existem no projeto.
6. Acionar `gerar-testes` e produzir `generated-tests.md`.
7. Validar localmente se todos os `TC-*` do plano aparecem como `TEST_ID`.
8. Acionar `executar-testes` e produzir `execution-report.md`.
9. Acionar `verificar-cobertura` e produzir `verification-report.md`.
10. Rodar `bash scripts/harness-check.sh <pasta-da-spec-no-projeto-alvo>`.
11. Entregar como aprovado somente se o script retornar exit `0`.

## Politica de contexto minimo

- O PLANEJADOR recebe `spec_source` e acesso de leitura ao diretorio do projeto implementado.
- Cada GERADOR recebe apenas casos do seu tipo e arquivos tecnicos necessarios.
- O EXECUTOR recebe apenas comandos e artefatos de teste.
- O VERIFICADOR recebe todos os artefatos, mas nao recebe permissao de edicao.

## Saida final esperada

- `plan.md`
- `generated-tests.md`
- `execution-report.md`
- `verification-report.md`
- Evidencias de execucao quando aplicavel
- Saida aprovada de `scripts/harness-check.sh`

## Proibido

- Executar qualquer comando adicional se o `project_dir` não for informado.