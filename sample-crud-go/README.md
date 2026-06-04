# Usuario CRUD Go

Aplicacao de exemplo em Go para validar uma jornada agentica de testes e qualidade.

Ela expoe uma API HTTP simples para CRUD de usuarios, com armazenamento em memoria e testes automatizados usando apenas a biblioteca padrao do Go.

## Como rodar

```bash
go run ./cmd/server
```

Por padrao, a API sobe em `http://localhost:8080`.

Para usar outra porta:

```bash
PORT=9090 go run ./cmd/server
```

## Como testar

```bash
go test ./...
```

## Endpoints

| Metodo | Caminho | Descricao |
|---|---|---|
| `GET` | `/health` | Verifica se a API esta online |
| `GET` | `/users` | Lista usuarios |
| `POST` | `/users` | Cria usuario |
| `GET` | `/users/{id}` | Busca usuario por ID |
| `PUT` | `/users/{id}` | Atualiza usuario |
| `DELETE` | `/users/{id}` | Remove usuario |

## Exemplo

```bash
curl -i -X POST http://localhost:8080/users \
  -H 'Content-Type: application/json' \
  -d '{"name":"Ana Silva","email":"ana@example.com"}'

curl -i http://localhost:8080/users
```

## Contrato de usuario

```json
{
  "id": 1,
  "name": "Ana Silva",
  "email": "ana@example.com"
}
```

Regras basicas:

- `name` e obrigatorio.
- `email` e obrigatorio.
- `email` deve conter `@`.
- `email` deve ser unico entre usuarios.
