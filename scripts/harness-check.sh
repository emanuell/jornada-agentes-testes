#!/usr/bin/env bash
# Validador autonomo da jornada de agentes de teste.
# Uso: bash scripts/harness-check.sh <diretorio-com-artefatos>

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-}"

PASSED=0
FAILED=0
FAILURES=()

fail() {
  echo "  [FAIL] $1"
  FAILURES+=("$1")
  (( FAILED++ )) || true
}

pass() {
  echo "  [ OK ] $1"
  (( PASSED++ )) || true
}

contains() {
  local needle="$1"
  local file="$2"
  grep -Eq "$needle" "$file"
}

ids_from() {
  local regex="$1"
  local file="$2"
  grep -Eo "$regex" "$file" 2>/dev/null | sort -u || true
}

require_file() {
  local file="$1"
  if [[ -f "$file" ]]; then
    pass "arquivo presente: $(basename "$file")"
  else
    fail "arquivo ausente: $(basename "$file")"
  fi
}

require_marker() {
  local file="$1"
  local marker="$2"
  local label="$3"
  if contains "$marker" "$file"; then
    pass "$label"
  else
    fail "$label"
  fi
}

require_no_placeholders() {
  local file="$1"
  if grep -Eniq '(^|[^[:alnum:]_])(TODO|FIXME)([^[:alnum:]_]|$)|\?\?\?|\[inserir\]|\[placeholder\]|<[^>]+>' "$file"; then
    fail "placeholder encontrado em $(basename "$file")"
  else
    pass "sem placeholders em $(basename "$file")"
  fi
}

require_ids_present() {
  local label="$1"
  local ids="$2"
  local file="$3"
  local missing=0

  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    if ! grep -q "$id" "$file"; then
      fail "$label ausente: $id em $(basename "$file")"
      missing=1
    fi
  done <<< "$ids"

  if [[ "$missing" -eq 0 ]]; then
    pass "$label coberto em $(basename "$file")"
  fi
}

resolve_project_dir() {
  local declared="$1"
  local base="$2"

  if [[ "$declared" = /* ]]; then
    printf '%s\n' "$declared"
  else
    printf '%s\n' "$base/$declared"
  fi
}

canonical_path() {
  local path="$1"
  local dir
  local base

  dir="$(dirname "$path")"
  base="$(basename "$path")"

  if [[ -e "$path" ]]; then
    (cd "$dir" && printf '%s/%s\n' "$(pwd -P)" "$base")
  fi
}

require_project_refs() {
  local plan="$1"
  local project_dir="$2"
  local refs
  local missing=0

  refs="$(grep -E '^PROJECT_REF:' "$plan" 2>/dev/null | sed 's/^PROJECT_REF:[[:space:]]*//' | sort -u || true)"

  if [[ -z "$refs" ]]; then
    fail "plan nao declara PROJECT_REF"
    return
  fi

  while IFS= read -r ref; do
    [[ -z "$ref" ]] && continue
    if [[ "$ref" = /* ]]; then
      fail "PROJECT_REF deve ser relativo ao project_dir: $ref"
      missing=1
    elif [[ ! -e "$project_dir/$ref" ]]; then
      fail "PROJECT_REF inexistente no project_dir: $ref"
      missing=1
    fi
  done <<< "$refs"

  if [[ "$missing" -eq 0 ]]; then
    pass "PROJECT_REF aponta para implementacao real"
  fi
}

require_code_generation_rules() {
  local declared="$1"

  if [[ -z "$declared" ]]; then
    fail "plan nao declara code_generation_rules"
    return
  fi

  if [[ "$declared" = /* ]]; then
    fail "code_generation_rules deve ser caminho relativo ao harness: $declared"
    return
  fi

  if [[ -f "$ROOT/$declared" ]]; then
    pass "code_generation_rules existe"
  else
    fail "code_generation_rules inexistente: $declared"
  fi
}

require_relative_subdir() {
  local declared="$1"
  local label="$2"

  if [[ -z "$declared" ]]; then
    fail "$label nao declarado"
  elif [[ "$declared" = /* || "$declared" == *".."* ]]; then
    fail "$label deve ser caminho relativo seguro: $declared"
  else
    pass "$label e caminho relativo seguro"
  fi
}

require_generated_test_files() {
  local tests="$1"
  local generated="$2"
  local project_dir="$3"
  local output_dir="$4"
  local missing=0

  if [[ -z "$project_dir" || ! -d "$project_dir" ]]; then
    fail "nao foi possivel validar TEST_FILE sem project_dir valido"
    return
  fi

  while IFS= read -r tc; do
    [[ -z "$tc" ]] && continue
    block="$(awk "/TEST_ID: $tc/{flag=1; next} /^## TEST_ID:/{flag=0} flag" "$generated")"
    test_file="$(grep -E '^TEST_FILE:' <<< "$block" | head -n 1 | sed 's/^TEST_FILE:[[:space:]]*//' || true)"

    if [[ -z "$test_file" ]]; then
      fail "$tc sem TEST_FILE"
      missing=1
    elif [[ "$test_file" = /* || "$test_file" == *".."* ]]; then
      fail "$tc possui TEST_FILE fora do padrao seguro: $test_file"
      missing=1
    elif [[ "$test_file" != "$output_dir"/* ]]; then
      fail "$tc TEST_FILE fora de $output_dir: $test_file"
      missing=1
    elif [[ ! -f "$project_dir/$test_file" ]]; then
      fail "$tc TEST_FILE nao existe no project_dir: $test_file"
      missing=1
    elif ! grep -q "$tc" "$project_dir/$test_file"; then
      fail "$tc nao aparece no arquivo gerado: $test_file"
      missing=1
    fi
  done <<< "$tests"

  if [[ "$missing" -eq 0 ]]; then
    pass "todos os TEST_FILE existem dentro do project_dir"
  fi
}

require_execution_for_tests() {
  local tests="$1"
  local report="$2"
  local missing=0

  while IFS= read -r tc; do
    [[ -z "$tc" ]] && continue
    if ! grep -Eq "\|[[:space:]]*$tc[[:space:]]*\|[[:space:]]*(PASS|FAIL|SKIPPED)[[:space:]]*\|" "$report"; then
      fail "execucao ausente ou status invalido para $tc"
      missing=1
    fi
  done <<< "$tests"

  if [[ "$missing" -eq 0 ]]; then
    pass "todos os TEST_ID possuem execucao"
  fi
}

echo ""
echo "======================================================="
echo "  Harness Check - Jornada de Agentes de Teste"
echo "  Alvo: ${TARGET:-<nao informado>}"
echo "======================================================="
echo ""

if [[ -z "$TARGET" ]]; then
  fail "informe o diretorio com artefatos"
elif [[ ! -d "$TARGET" ]]; then
  fail "diretorio inexistente: $TARGET"
fi

if [[ "$FAILED" -gt 0 ]]; then
  exit 1
fi

SPEC="$TARGET/spec.md"
PLAN="$TARGET/plan.md"
GENERATED="$TARGET/generated-tests.md"
EXECUTION="$TARGET/execution-report.md"
VERIFICATION="$TARGET/verification-report.md"

require_file "$SPEC"
require_file "$PLAN"
require_file "$GENERATED"
require_file "$EXECUTION"
require_file "$VERIFICATION"

if [[ "$FAILED" -gt 0 ]]; then
  echo ""
  echo "STATUS: REPROVADO"
  exit 1
fi

for file in "$SPEC" "$PLAN" "$GENERATED" "$EXECUTION" "$VERIFICATION"; do
  require_no_placeholders "$file"
done

require_marker "$SPEC" '^artifact:[[:space:]]*feature-spec$' "spec declara artifact feature-spec"
require_marker "$PLAN" '^artifact:[[:space:]]*test-plan$' "plan declara artifact test-plan"
require_marker "$PLAN" '^agent:[[:space:]]*PLANEJADOR$' "plan declara agente PLANEJADOR"
require_marker "$PLAN" '^input:[[:space:]]*spec_source,[[:space:]]*project_dir$' "plan declara input spec_source e project_dir"
require_marker "$PLAN" '^spec_source:[[:space:]]*[A-Za-z0-9_./+-]+\.md$' "plan declara spec_source"
require_marker "$PLAN" '^## Contexto do Projeto$' "plan possui contexto do projeto"
require_marker "$PLAN" '^test_language:[[:space:]]*[A-Za-z0-9_.+-]+$' "plan declara test_language"
require_marker "$PLAN" '^test_framework:[[:space:]]*[A-Za-z0-9_.+-]+$' "plan declara test_framework"
require_marker "$PLAN" '^test_runner:[[:space:]]*[^[:space:]].*$' "plan declara test_runner"
require_marker "$PLAN" '^code_generation_rules:[[:space:]]*\.agent/knowledge/code-generation/[A-Za-z0-9_.+-]+\.md$' "plan declara code_generation_rules"
require_marker "$PLAN" '^write_target:[[:space:]]*project_dir$' "plan declara write_target project_dir"
require_marker "$PLAN" '^test_output_dir:[[:space:]]*[A-Za-z0-9_./+-]+$' "plan declara test_output_dir"
require_marker "$PLAN" '^LANGUAGE:[[:space:]]*[A-Za-z0-9_.+-]+$' "contexto declara LANGUAGE"
require_marker "$PLAN" '^TEST_FRAMEWORK:[[:space:]]*[A-Za-z0-9_.+-]+$' "contexto declara TEST_FRAMEWORK"
require_marker "$PLAN" '^TEST_RUNNER:[[:space:]]*[^[:space:]].*$' "contexto declara TEST_RUNNER"
require_marker "$PLAN" '^CODE_GENERATION_RULES:[[:space:]]*\.agent/knowledge/code-generation/[A-Za-z0-9_.+-]+\.md$' "contexto declara CODE_GENERATION_RULES"
require_marker "$PLAN" '^WRITE_TARGET:[[:space:]]*project_dir$' "contexto declara WRITE_TARGET project_dir"
require_marker "$PLAN" '^TEST_OUTPUT_DIR:[[:space:]]*[A-Za-z0-9_./+-]+$' "contexto declara TEST_OUTPUT_DIR"
require_marker "$GENERATED" '^artifact:[[:space:]]*generated-tests$' "generated-tests declara artifact generated-tests"
require_marker "$GENERATED" '^agent:[[:space:]]*GERADOR$' "generated-tests declara agente GERADOR"
require_marker "$EXECUTION" '^artifact:[[:space:]]*execution-report$' "execution-report declara artifact execution-report"
require_marker "$EXECUTION" '^agent:[[:space:]]*EXECUTOR$' "execution-report declara agente EXECUTOR"
require_marker "$VERIFICATION" '^artifact:[[:space:]]*verification-report$' "verification-report declara artifact verification-report"
require_marker "$VERIFICATION" '^agent:[[:space:]]*VERIFICADOR$' "verification-report declara agente VERIFICADOR"
require_marker "$VERIFICATION" '^input:[[:space:]]*spec_source,[[:space:]]*plan\.md,[[:space:]]*generated-tests\.md,[[:space:]]*execution-report\.md$' "verification-report declara input spec_source"

PROJECT_DIR_DECLARED="$(grep -E '^project_dir:' "$PLAN" 2>/dev/null | head -n 1 | sed 's/^project_dir:[[:space:]]*//' || true)"
SPEC_SOURCE_DECLARED="$(grep -E '^spec_source:' "$PLAN" 2>/dev/null | head -n 1 | sed 's/^spec_source:[[:space:]]*//' || true)"
CODE_GENERATION_RULES_DECLARED="$(grep -E '^code_generation_rules:' "$PLAN" 2>/dev/null | head -n 1 | sed 's/^code_generation_rules:[[:space:]]*//' || true)"
TEST_OUTPUT_DIR_DECLARED="$(grep -E '^test_output_dir:' "$PLAN" 2>/dev/null | head -n 1 | sed 's/^test_output_dir:[[:space:]]*//' || true)"
PROJECT_DIR_RESOLVED=""
SPEC_SOURCE_PATH=""

require_code_generation_rules "$CODE_GENERATION_RULES_DECLARED"
require_relative_subdir "$SPEC_SOURCE_DECLARED" "spec_source"
require_relative_subdir "$TEST_OUTPUT_DIR_DECLARED" "test_output_dir"

if [[ -z "$PROJECT_DIR_DECLARED" ]]; then
  fail "plan nao declara project_dir"
else
  PROJECT_DIR_RESOLVED="$(resolve_project_dir "$PROJECT_DIR_DECLARED" "$TARGET")"
  if [[ -d "$PROJECT_DIR_RESOLVED" ]]; then
    pass "project_dir existe"
    require_project_refs "$PLAN" "$PROJECT_DIR_RESOLVED"
    SPEC_SOURCE_PATH="$PROJECT_DIR_RESOLVED/$SPEC_SOURCE_DECLARED"
    if [[ -f "$SPEC_SOURCE_PATH" ]]; then
      pass "spec_source existe no project_dir"
      if [[ "$(canonical_path "$SPEC")" == "$(canonical_path "$SPEC_SOURCE_PATH")" ]]; then
        pass "spec_source aponta para o spec.md do diretorio alvo"
      else
        fail "spec_source deve apontar para o spec.md do diretorio alvo"
      fi
    else
      fail "spec_source inexistente no project_dir: $SPEC_SOURCE_DECLARED"
    fi
  else
    fail "project_dir inexistente: $PROJECT_DIR_DECLARED"
  fi
fi

REQ_IDS="$(ids_from 'REQ-[0-9]{3}' "$SPEC")"
AC_IDS="$(ids_from 'AC-[0-9]{3}' "$SPEC")"
PLAN_TC_IDS="$(ids_from 'TC-[A-Z0-9]+-[0-9]{3}' "$PLAN")"
GENERATED_TC_IDS="$(ids_from 'TC-[A-Z0-9]+-[0-9]{3}' "$GENERATED")"

if [[ -z "$REQ_IDS" ]]; then
  fail "spec nao possui REQ-*"
else
  pass "spec possui REQ-*"
fi

if [[ -z "$AC_IDS" ]]; then
  fail "spec nao possui AC-*"
else
  pass "spec possui AC-*"
fi

if [[ -z "$PLAN_TC_IDS" ]]; then
  fail "plan nao possui TC-*"
else
  pass "plan possui TC-*"
fi

require_ids_present "REQ da spec" "$REQ_IDS" "$PLAN"
require_ids_present "AC da spec" "$AC_IDS" "$PLAN"
require_ids_present "TC do plano" "$PLAN_TC_IDS" "$GENERATED"
require_ids_present "TEST_ID gerado" "$GENERATED_TC_IDS" "$EXECUTION"
require_execution_for_tests "$GENERATED_TC_IDS" "$EXECUTION"
require_generated_test_files "$GENERATED_TC_IDS" "$GENERATED" "$PROJECT_DIR_RESOLVED" "$TEST_OUTPUT_DIR_DECLARED"

while IFS= read -r tc; do
  [[ -z "$tc" ]] && continue
  block="$(awk "/TEST_ID: $tc/{flag=1; next} /^## TEST_ID:/{flag=0} flag" "$GENERATED")"
  if grep -q '^TEST_FILE:' <<< "$block" && grep -q '^COMMAND:' <<< "$block" && grep -q '^ASSERTIONS:' <<< "$block"; then
    pass "$tc possui TEST_FILE, COMMAND e ASSERTIONS"
  else
    fail "$tc sem TEST_FILE, COMMAND ou ASSERTIONS"
  fi
done <<< "$GENERATED_TC_IDS"

if grep -Eq '\|[[:space:]]*TC-[A-Z0-9]+-[0-9]{3}[[:space:]]*\|[[:space:]]*(FAIL|SKIPPED)[[:space:]]*\|' "$EXECUTION"; then
  fail "execution-report contem FAIL ou SKIPPED"
else
  pass "execution-report sem FAIL ou SKIPPED"
fi

if grep -Riq 'BLOCKER:' "$SPEC" "$PLAN" "$GENERATED" "$EXECUTION" "$VERIFICATION"; then
  fail "BLOCKER encontrado nos artefatos"
else
  pass "sem BLOCKER nos artefatos"
fi

require_marker "$VERIFICATION" '^COVERAGE_SPEC:[[:space:]]*100%$' "verificador declara COVERAGE_SPEC 100%"
require_marker "$VERIFICATION" '^COVERAGE_PLAN:[[:space:]]*100%$' "verificador declara COVERAGE_PLAN 100%"
require_marker "$VERIFICATION" '^COVERAGE_GENERATION:[[:space:]]*100%$' "verificador declara COVERAGE_GENERATION 100%"
require_marker "$VERIFICATION" '^COVERAGE_EXECUTION:[[:space:]]*100%$' "verificador declara COVERAGE_EXECUTION 100%"
require_marker "$VERIFICATION" '^FINAL_STATUS:[[:space:]]*APROVADO$' "verificador declara FINAL_STATUS APROVADO"

require_ids_present "REQ final" "$REQ_IDS" "$VERIFICATION"
require_ids_present "AC final" "$AC_IDS" "$VERIFICATION"
require_ids_present "TC final" "$GENERATED_TC_IDS" "$VERIFICATION"

echo ""
echo "======================================================="
echo "  RESULTADO: $PASSED checks aprovados, $FAILED reprovados"
echo "======================================================="

if [[ "$FAILED" -gt 0 ]]; then
  echo "STATUS: REPROVADO"
  exit 1
fi

echo "STATUS: APROVADO"
exit 0
