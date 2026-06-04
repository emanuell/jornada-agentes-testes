# Skill: executar-testes

Versao: 1.0.0

## Trigger

Use depois que `generated-tests.md` estiver pronto.

## Contexto minimo

- `generated-tests.md`
- `project_dir`, `write_target` e `test_output_dir` herdados do plano que originou os testes.
- `.agent/knowledge/artifact-contracts.md`
- `.agent/rules/executor.md`
- Ambiente local do projeto alvo autorizado.

## Workflow

1. Extrair todos os blocos `TEST_ID`.
2. Executar somente os comandos declarados em `COMMAND`, a partir do `project_dir`.
3. Salvar evidencias em um diretorio local de evidencias.
4. Criar `execution-report.md` com uma linha por `TEST_ID`.
5. Marcar `PASS` apenas quando o comando terminar aprovado e as assertions forem exercitadas.
6. Marcar `FAIL` quando o comando executar e falhar.
7. Marcar `SKIPPED` quando ambiente, dependencia ou permissao impedir execucao.

## Proibido

- Editar codigo gerado.
- Editar plano.
- Ocultar falhas.
