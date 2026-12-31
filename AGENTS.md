# AGENTS.md (Dayora)

## What this repo is
- Flutter/Dart mobile app (`dayora`, SDK `^3.14.4`; local Flutter 3.50.4 / Dart 3.14.4).
- Product/architecture source of truth lives in `docs/` (Obsidian-compatible vault). Read `docs/_Contexto_Vivo.md` first, then the relevant module doc and `docs/roadmap/README.md` before coding.
- Current code is the default Flutter scaffold (`lib/main.dart`, `test/widget_test.dart`); the intended feature-first structure is specified in `docs/ood_architecture/estructura_carpetas.md` (do not assume those folders exist yet).

## Commands (verified)
- Install deps: `flutter pub get`
- Static analysis: `flutter analyze` (uses `analysis_options.yaml`; platform dirs are excluded from analysis)
- Tests: `flutter test` (all) or a focused test: `flutter test test/widget_test.dart`
- Roadmap-required pre-commit check for a scoped change: `flutter analyze && flutter test <ruta_test>`
- Obsidian vault link/hook helper: `./scripts/connect_obsidian.sh <RUTA_VAULT_OBSIDIAN> [NOMBRE_CARPETA_EN_VAULT] [--with-hook]` (see `docs/obsidian/README.md`)

## Repo-specific rules / gotchas
- Follow the roadmap's atomic commit discipline: one logical change = one commit (`C-XXX` sequence in `docs/roadmap/`). Use the exact flow/message conventions documented there; don't bundle unrelated layers/modules.
- When work completes a subfase or changes an architectural decision, update `docs/_Contexto_Vivo.md` (phase, `next_commit`, bitacora) and record decisions in `docs/obsidian/adr_log.md` as applicable.
- Docs are the functional spec: local-first (no own backend), Riverpod + Drift/SQLite + GoRouter + local notifications + native widgets + optional Supabase Auth/Storage only. Do not introduce out-of-scope tech/features (sync backend, AI, GPS, payments, social) without an explicit spec change.
- Planned architecture boundary (from docs): `features/*/domain/` must stay pure Dart (`dart:core` + `core/domain/` only; no Flutter/Drift/Riverpod/Supabase imports). Respect this when creating feature code.
- Current scaffold imports `package:material_ui/material_ui.dart` (and `pubspec.yaml` depends on `material_ui`); match existing imports unless intentionally migrating with the roadmap.
- No CI workflows / Makefile / task runner are present; don't assume CI behavior. `build/`, `.dart_tool/`, and platform build artifacts are generated/ignored.
- `docs/` contains internal links and Obsidian frontmatter; keep paths/links valid when moving or renaming docs.
