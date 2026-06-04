---
artifact: feature-spec
spec_id: FS-AUTH-001
status: READY
---

# Funcionalidade: Login com bloqueio por tentativas

## Objetivo

Permitir login com credenciais validas e bloquear tentativas repetidas de senha incorreta.

## Requisitos

- REQ-001: Usuario com credenciais validas deve autenticar com sucesso.
- REQ-002: Usuario com cinco tentativas invalidas deve ser bloqueado por 15 minutos.

## Criterios de aceite

- AC-001: Dado email e senha validos, quando o usuario envia o formulario, entao recebe status autenticado.
- AC-002: Dado cinco senhas invalidas, quando a quinta tentativa ocorre, entao novas tentativas sao negadas ate expirar a janela.

## Fora de escopo

- Recuperacao de senha.
