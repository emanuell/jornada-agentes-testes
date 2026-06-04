#!/usr/bin/env bash
# O harness testa a si mesmo.
# Uso: bash tests/harness-check.test.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$SCRIPT_DIR/.."
CHECK="$ROOT/scripts/harness-check.sh"
FIXTURES="$SCRIPT_DIR/fixtures"

PASSED=0
FAILED=0
FAILURES=()

assert_exit() {
  local description="$1"
  local target="$2"
  local expected="$3"

  set +e
  bash "$CHECK" "$target" > /dev/null 2>&1
  local actual=$?
  set -e

  if [[ "$actual" -eq "$expected" ]]; then
    echo "  [ OK ] $description"
    (( PASSED++ )) || true
  else
    echo "  [FAIL] $description (esperado $expected, obteve $actual)"
    FAILURES+=("$description")
    (( FAILED++ )) || true
  fi
}

echo ""
echo "======================================================="
echo "  Self-Test - Jornada de Agentes de Teste"
echo "======================================================="
echo ""

assert_exit "jornada completa valida deve passar" "$FIXTURES/valid-complete/project/specs/auth-login" 0
assert_exit "diretorio fora da pasta da spec deve falhar" "$FIXTURES/invalid-artifacts-outside-spec-dir" 1
assert_exit "plano sem contexto de projeto deve falhar" "$FIXTURES/invalid-missing-project-context/project/specs/auth-login" 1
assert_exit "plano sem stack de teste deve falhar" "$FIXTURES/invalid-missing-test-stack/project/specs/auth-login" 1
assert_exit "plano com regras de geracao inexistentes deve falhar" "$FIXTURES/invalid-missing-code-generation-rules/project/specs/auth-login" 1
assert_exit "teste gerado fora do diretorio permitido deve falhar" "$FIXTURES/invalid-test-file-outside-output-dir/project/specs/auth-login" 1
assert_exit "plano sem cobertura de requisito deve falhar" "$FIXTURES/invalid-missing-plan-coverage/project/specs/auth-login" 1
assert_exit "teste gerado sem execucao deve falhar" "$FIXTURES/invalid-missing-execution/project/specs/auth-login" 1
assert_exit "execucao com SKIPPED deve falhar" "$FIXTURES/invalid-skipped-test/project/specs/auth-login" 1
assert_exit "verificador falso positivo deve falhar" "$FIXTURES/invalid-verifier-false-positive/project/specs/auth-login" 1

TOTAL=$(( PASSED + FAILED ))

echo ""
echo "======================================================="
echo "  RESULTADO: $PASSED/$TOTAL testes passaram"
echo "======================================================="

if [[ "$FAILED" -gt 0 ]]; then
  echo ""
  echo "Testes com falha:"
  for failure in "${FAILURES[@]}"; do
    echo "  - $failure"
  done
  echo ""
  echo "STATUS: REPROVADO"
  exit 1
fi

echo "STATUS: APROVADO"
exit 0
