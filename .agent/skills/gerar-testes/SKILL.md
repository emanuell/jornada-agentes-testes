# Skill: gerar-testes

Versao: 1.0.0

## Trigger

Use depois que `plan.md` estiver pronto.

## Contexto minimo

- `plan.md`
- `.agent/knowledge/artifact-contracts.md`
- `.agent/rules/generator.md`
- `project_dir`, `PROJECT_REF:`, `test_language`, `test_framework`, `test_runner`, `code_generation_rules`, `write_target` e `test_output_dir` declarados no plano.
- Arquivo unico de regras em `.agent/knowledge/code-generation/` apontado por `code_generation_rules`.
- Apenas arquivos do projeto alvo necessarios para implementar os `TC-*` do tipo em geracao.

## Workflow

1. Ler `project_dir`, `PROJECT_REF:`, `test_language`, `test_framework`, `test_runner`, `code_generation_rules`, `write_target` e `test_output_dir` do plano.
2. Carregar somente o arquivo de regras apontado por `code_generation_rules`.
3. Agrupar `TC-*` por tipo de teste.
4. Instanciar um gerador especifico por tipo:
   - GERADOR_E2E
   - GERADOR_INTERFACE
   - GERADOR_API
   - GERADOR_SECURIDADE
   - GERADOR_CONTRATO
   - GERADOR_ACESSIBILIDADE
   - GERADOR_PERFORMANCE
   - GERADOR_OBSERVABILIDADE
5. Entregar para cada gerador apenas os casos do seu tipo, o arquivo de regras da stack e os arquivos do projeto necessarios para aquele tipo.
6. Gravar arquivos de teste somente abaixo de `project_dir/test_output_dir`.
7. Consolidar a saida em `generated-tests.md`.
8. Para cada `TEST_ID`, incluir `PLAN_REF`, `TYPE`, `TEST_FILE`, `COMMAND`, `ASSERTIONS` e `CODE`.
9. Gerar codigo na linguagem e framework declarados pelo PLANEJADOR.
10. Preservar todos os `TC-*` do plano.

## Proibido

- Executar testes.
- Alterar o plano para adequar ao codigo.
- Criar caso sem `TEST_ID`.
- Escrever fora de `project_dir/test_output_dir`.
