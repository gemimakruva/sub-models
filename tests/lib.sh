#!/usr/bin/env bash
# Minimal test helpers. No external deps.
_TESTS_RUN=0
_TESTS_FAIL=0

assert_eq() {
  local expected="$1" actual="$2" msg="${3:-}"
  _TESTS_RUN=$((_TESTS_RUN+1))
  if [ "$expected" != "$actual" ]; then
    _TESTS_FAIL=$((_TESTS_FAIL+1))
    echo "  FAIL: ${msg:-assert_eq}"
    echo "    expected: [$expected]"
    echo "    actual:   [$actual]"
  else
    echo "  ok: ${msg:-assert_eq}"
  fi
}

assert_contains() {
  local haystack="$1" needle="$2" msg="${3:-}"
  _TESTS_RUN=$((_TESTS_RUN+1))
  if [[ "$haystack" != *"$needle"* ]]; then
    _TESTS_FAIL=$((_TESTS_FAIL+1))
    echo "  FAIL: ${msg:-assert_contains}"
    echo "    expected to contain: [$needle]"
    echo "    in: [$haystack]"
  else
    echo "  ok: ${msg:-assert_contains}"
  fi
}

assert_status() {
  local expected="$1" actual="$2" msg="${3:-}"
  _TESTS_RUN=$((_TESTS_RUN+1))
  if [ "$expected" != "$actual" ]; then
    _TESTS_FAIL=$((_TESTS_FAIL+1))
    echo "  FAIL: ${msg:-assert_status} (expected exit $expected, got $actual)"
  else
    echo "  ok: ${msg:-assert_status}"
  fi
}

finish() {
  echo "--- $_TESTS_RUN run, $_TESTS_FAIL failed ---"
  [ "$_TESTS_FAIL" -eq 0 ]
}
