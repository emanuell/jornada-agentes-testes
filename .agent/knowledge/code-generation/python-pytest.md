# Regras de Geracao: Python + pytest

## Escopo

Use quando:

- `test_language: python`
- `test_framework: pytest`
- `test_runner` usa `pytest` ou comando equivalente do projeto.

## Regras obrigatorias

1. Gerar testes em Python.
2. Usar funcoes `test_*` ou classes `Test*` aceitas pelo pytest.
3. Usar `assert` nativo do Python para validacoes diretas.
4. Usar fixtures apenas quando reduzem duplicacao real entre casos.
5. Importar codigo do projeto por caminho ja suportado pela configuracao existente.
6. Nao alterar `PYTHONPATH`, arquivos de produto ou configuracao global sem aprovacao.
7. Cada `TEST_ID` deve aparecer no nome do teste ou em comentario de rastreabilidade no topo do arquivo.
8. Casos negativos devem validar excecao, status ou bloqueio observavel.
9. Nao usar chamadas de rede externa.
10. Nao alterar codigo de produto.

## Formato recomendado

```py
# TEST_ID: TC-API-001
def test_tc_api_001_autentica_credenciais_validas():
    result = subject()
    assert result["authenticated"] is True
```

## Comando

O `COMMAND` deve usar o runner declarado pelo PLANEJADOR e apontar para o arquivo gerado:

```text
pytest tests/generated/test_tc_api_001.py
```
