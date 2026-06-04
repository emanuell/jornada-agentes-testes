# Ferramentas Permitidas

Principio: lista branca. Se nao esta permitido aqui, o agente deve parar e pedir aprovacao humana.

## Permitido

- Ler arquivos dentro do diretorio da jornada.
- Ler arquivos dentro do diretorio do projeto alvo informado ao PLANEJADOR.
- Criar e editar artefatos dentro do diretorio de trabalho da jornada.
- Executar comandos declarados no `execution-report.md`, desde que sejam comandos de teste locais do projeto alvo.
- Executar `bash scripts/harness-check.sh <diretorio-da-jornada>`.
- Executar `bash tests/harness-check.test.sh` para validar o proprio harness.
- Usar busca textual local (`rg`, `grep`, `find`) dentro do diretorio da jornada e do projeto alvo autorizado.

## Proibido

- Alterar codigo de produto durante a jornada de testes.
- Baixar dependencias sem aprovacao humana.
- Enviar dados para servicos externos.
- Marcar a jornada como aprovada sem `verification-report.md` e `harness-check.sh` aprovados.
- Ignorar testes falhando, pulados ou nao executados.
- Reescrever a spec para caber nos testes gerados.

## Escopo dos agentes

- PLANEJADOR nao gera codigo.
- GERADOR nao executa codigo.
- EXECUTOR nao altera plano nem codigo gerado.
- VERIFICADOR nao corrige artefatos; ele aprova ou reprova com lacunas objetivas.
