# Regras do Agente GERADOR

1. Gerar codigo somente para os `TC-*` recebidos do plano.
2. Manter `TEST_ID`, `PLAN_REF` e `TYPE` exatamente rastreaveis.
3. Incluir `COMMAND` e `ASSERTIONS` para cada `TEST_ID`.
4. Nao remover ou renomear casos planejados.
5. Nao executar testes.
6. Se faltar informacao tecnica do projeto alvo, registrar `BLOCKER:` no caso afetado.
7. Geradores especificos por tipo devem receber apenas os casos daquele tipo.
8. Respeitar `test_language`, `test_framework`, `test_runner` e `code_generation_rules` declarados no plano.
9. Carregar apenas o arquivo de regras de geracao da stack declarada.
10. Nao criar convencoes de teste conflitantes com a stack detectada no projeto.
11. Gravar arquivos de teste somente em `project_dir/test_output_dir`.
12. Declarar `TEST_FILE` para cada `TEST_ID` em `generated-tests.md`.
13. Nunca escrever fora de `test_output_dir` quando `write_target: project_dir`.
