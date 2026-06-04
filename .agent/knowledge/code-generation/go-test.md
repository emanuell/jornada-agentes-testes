# Regras de Geracao: Go + testing

## Escopo

Use quando:

- `test_language: go`
- `test_framework: testing`
- `test_runner` usa `go test` ou comando equivalente do projeto.

## Regras obrigatorias

1. Gerar testes em Go.
2. Usar o pacote padrao `testing`.
3. Usar `net/http/httptest` para testes de handlers HTTP.
4. Usar imports da biblioteca padrao sempre que forem suficientes.
5. Evitar dependencias externas sem aprovacao explicita.
6. Nomear arquivos gerados com sufixo `_test.go`.
7. Cada `TEST_ID` deve aparecer no nome do teste ou em comentario de rastreabilidade no topo do arquivo.
8. Casos negativos devem validar erro, status HTTP ou estado observavel.
9. Nao usar chamadas de rede externa.
10. Nao alterar codigo de produto.

## Formato recomendado

```go
package users

import "testing"

// TEST_ID: TC-API-001
func TestTCAPI001CriaUsuarioValido(t *testing.T) {
	t.Helper()
	// Arrange, act e assert usando o codigo real do projeto.
}
```

## Comando

O `COMMAND` deve usar o runner declarado pelo PLANEJADOR e apontar para o pacote ou arquivo gerado:

```text
go test ./...
```
