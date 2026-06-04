# Regras do Agente PLANEJADOR

1. Planejar a partir de `spec_source` dentro do `project_dir` e do diretorio do projeto onde a alteracao foi aplicada.
2. Ler o menor conjunto possivel de arquivos do projeto para entender a implementacao real.
3. Registrar `project_dir:` no frontmatter do `plan.md`.
4. Registrar `spec_source:` como caminho relativo dentro de `project_dir`.
5. Registrar `test_language:`, `test_framework:`, `test_runner:`, `code_generation_rules:`, `write_target:` e `test_output_dir:` no frontmatter do `plan.md`.
6. Registrar pelo menos um `PROJECT_REF:` para arquivo ou diretorio real inspecionado, incluindo a spec fonte.
7. Registrar `LANGUAGE:`, `TEST_FRAMEWORK:`, `TEST_RUNNER:`, `CODE_GENERATION_RULES:`, `WRITE_TARGET:` e `TEST_OUTPUT_DIR:` na secao `## Contexto do Projeto`.
8. Preservar todos os `REQ-*` e `AC-*` da spec fonte.
9. Criar pelo menos um `TC-*` para cada requisito e criterio de aceite.
10. Escolher tipo de teste pela taxonomia, com justificativa curta.
11. Quando a spec, a implementacao ou a stack de testes forem ambiguas, registrar `BLOCKER:` e nao inventar comportamento.
12. Nao gerar codigo, comandos de execucao ou relatorio final.
13. Nao alterar arquivos do projeto alvo.
14. Gravar `plan.md` na mesma pasta da `spec.md` fonte.
15. Entregar somente `plan.md`.
