# [INTEGRATOR] Fix Lune test runner spec paths

Owner: INTEGRATOR — never auto-claimed by /pc1 or /pc2

## Problem
`tests/init.luau` calls `collectSpecs("tests", "./tests", specs)`, producing require paths like `./tests/server/data-service.spec.luau`. Two issues:

1. Lune resolves `require()` relative to the **requiring file** (`tests/`), not the project root, so `./tests/...` points at a non-existent `tests/tests/...`.
2. Spec filenames contain dots, so the `.luau` suffix must be omitted in the require path.

Result: every spec fails to load and `lune run tests` exits 1.

## Exact fix (in `tests/init.luau`, PC2-owned)
- Change `collectSpecs("tests", "./tests", specs)` to `collectSpecs("tests", ".", specs)` (paths become `./server/...` from `tests/`).
- Strip the extension before requiring: `local modulePath = specPath:gsub("%.luau$", ""):gsub("%.lua$", "")` then `pcall(require, modulePath)`.

## Verification
`lune run tests` must report all specs passing. PC1 verified its own spec independently: 5 passed, 0 failed.

## Notes
This blocks the acceptance criterion of `[SERVER] 001 DataService`. PC1 does not edit `tests/init.luau` because it is outside its lane.

Resolved-by: integrator
Resolved-at: 2026-11-30T14:44:42Z
Resolution: tests/init.luau now uses ./tests prefix with .luau suffix stripped; client spec require paths normalized. lune run tests passes 66/66.
