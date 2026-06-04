---
artifact: feature-spec
spec_id: FS-USUARIO-CRUD-GO
status: READY
---

# Funcionalidade: CRUD de usuarios

## Objetivo

Disponibilizar uma API HTTP simples para criar, listar, consultar, atualizar e remover usuarios, permitindo validar uma jornada agentica de testes em um projeto Go real.

## Escopo

- Inclui: API REST para usuarios, validacao basica, armazenamento em memoria, endpoint de saude e testes automatizados.
- Nao inclui: banco de dados persistente, autenticacao, autorizacao, paginacao, observabilidade avancada ou deploy.

## Requisitos

- REQ-001: A API deve expor `GET /health` e retornar status HTTP 200 com um corpo JSON indicando que o servico esta online.
- REQ-002: A API deve permitir criar usuarios via `POST /users` com `name` e `email` obrigatorios.
- REQ-003: A API deve normalizar o email para letras minusculas e rejeitar emails duplicados.
- REQ-004: A API deve listar todos os usuarios via `GET /users`.
- REQ-005: A API deve consultar um usuario existente via `GET /users/{id}`.
- REQ-006: A API deve atualizar um usuario existente via `PUT /users/{id}` mantendo o mesmo ID.
- REQ-007: A API deve remover um usuario existente via `DELETE /users/{id}`.
- REQ-008: A API deve retornar erros HTTP observaveis para JSON invalido, dados invalidos, usuario inexistente e conflito de email.

## Criterios de aceite

- AC-001: Dado que a API esta em execucao, quando `GET /health` e chamado, entao a resposta tem status 200 e JSON com `status: "ok"`.
- AC-002: Dado um payload valido com `name` e `email`, quando `POST /users` e chamado, entao a resposta tem status 201 e retorna o usuario criado com ID.
- AC-003: Dado um email ja cadastrado, quando outro usuario e criado com o mesmo email em caixa diferente, entao a resposta tem status 409.
- AC-004: Dado um usuario cadastrado, quando `GET /users` e chamado, entao a lista contem esse usuario.
- AC-005: Dado um usuario cadastrado, quando `GET /users/{id}` e chamado com seu ID, entao a resposta retorna os dados do usuario.
- AC-006: Dado um usuario cadastrado, quando `PUT /users/{id}` e chamado com dados validos, entao a resposta retorna o usuario atualizado com o mesmo ID.
- AC-007: Dado um usuario cadastrado, quando `DELETE /users/{id}` e chamado, entao a resposta tem status 204 e uma consulta posterior por ID retorna 404.
- AC-008: Dado payloads invalidos ou IDs inexistentes, quando os endpoints sao chamados, entao a API retorna status 400, 404 ou 409 conforme o erro.

## Riscos de teste

- Interface: Nao ha interface grafica; validar apenas contrato HTTP e JSON.
- API: Cobrir metodos, status codes, serializacao JSON, validacoes e rotas com ID invalido.
- Seguranca: Confirmar que entradas invalidas nao criam ou alteram usuarios.
- Performance: Armazenamento em memoria e escopo pequeno; testar apenas comportamento funcional, nao carga.

## Fora de escopo

- Persistencia em banco de dados.
- Autenticacao e autorizacao.
- Testes contra rede externa.
- Concorrencia de alto volume.
