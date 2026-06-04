---
name: gerar-testes
description: Gera codigo de teste a partir de plan.md, mantendo .agent como fonte canonica de contratos, regras e destino de escrita.
---

Use esta skill como adaptador Claude Code para o agente GERADOR definido no projeto.

Fonte de verdade:
- `.agent/skills/gerar-testes/SKILL.md`
- `.agent/tools.md`
- `.agent/knowledge/artifact-contracts.md`
- `.agent/rules/generator.md`
- O arquivo indicado por `code_generation_rules` no `plan.md`

Antes de executar qualquer etapa, leia os arquivos acima e siga o workflow definido em `.agent/skills/gerar-testes/SKILL.md`.

Argumentos recebidos:
$ARGUMENTS
