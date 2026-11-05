# Agent Instructions — Flutter MIAGE — Claude Code & Codex

This file is the shared source of project instructions. Codex reads it directly;
Claude Code imports it from `CLAUDE.md`. Keep shared rules here.

## Project context

- This is the Flutter TP2 application `dev_mobile_flutter_miage`.
- The product requirements are in [`.docs/US/Index.md`](.docs/US/Index.md). The original assignment PDF is stored in `sujet-tp/` for reference only.
- Do not open, read, summarize, or analyze files in `sujet-tp/` unless the user explicitly asks you to consult the assignment.
- Work on one User Story at a time and use its acceptance criteria as the completion checklist. Do not invent behavior when the assignment is unclear; record the open question in the specification.
- Keep Flutter changes focused on the requested target platforms and avoid adding dependencies without a clear need.
- Do not commit credentials, Firebase secrets, local session state, or machine-specific configuration.

## Working style — Ponytail

Ponytail is on by default, including when the plugin is unavailable: make the
smallest complete change, reuse existing code and installed dependencies, and
avoid speculative features. Read affected callers and configuration before
editing. Preserve validation and error handling. Verify behavior with checks
appropriate to the change; trivial documentation edits need no new tests.
End the reply with any skipped checks and material risks.

## Développement et vérification visuelle

Après chaque implémentation de fonctionnalité ou modification de l’interface utilisateur, l’agent doit effectuer une vérification visuelle avant de considérer le travail terminé :

1. Lancer ou utiliser l’émulateur ou simulateur concerné.
2. Capturer l’écran directement en mémoire, sans créer de fichier screenshot temporaire sur le disque. Pour Android, privilégier `adb exec-out screencap -p` et récupérer ses bytes en mémoire.
3. Analyser réellement le screenshot avec ses capacités de vision.
4. Vérifier le design, les alignements, espacements, couleurs, la typographie, les composants, le responsive et l’absence de débordement par rapport au résultat attendu.
5. Identifier les problèmes visuels, les corriger, puis reprendre une capture et son analyse pour vérifier les corrections.

La revue du code source, une compilation réussie ou le lancement de l’application ne remplacent pas cette vérification. Si l’émulateur est indisponible ou si la capture échoue, l’agent doit signaler explicitement que la vérification visuelle n’a pas pu être effectuée. Il ne doit jamais la déclarer réussie sans avoir analysé le screenshot.

## Tooling

- **ponytail** (plugin `ponytail@ponytail`): smallest complete change, nothing speculative.
- **ecc** (plugin `ecc@ecc`): review/verification skills available in the current agent.
- **graphify**: knowledge graph of the repo in `graphify-out/`; use the skill installed for the current agent.
- **Obsidian** (vault `.docs/`): project docs and User Stories; open the folder as a vault in Obsidian.
- **rtk** (CLI, `rtk init`): condenses command output to save tokens; project filters in `.rtk/filters.toml`.

Claude Code plugins are declared in `.claude/settings.json` (`enabledPlugins`).
Codex plugins are declared in `.codex/config.toml` (`[plugins."name@marketplace"]`).
Install plugins separately for each agent; Claude settings and hooks are not
Codex settings and hooks. Use each agent's native installation and hook trust
flow. Codex project skills belong in `.agents/skills/<name>/SKILL.md`.
See `README.md` for setup. Never commit credentials or local session state.

## Specs — Obsidian

Every feature or change, **added or proposed**, gets its spec in `.docs/Cahier des charges.md` (one section: need, business rules, acceptance criteria, out of scope, status `proposé` / `en cours` / `livré`). Write it when proposing, update it when delivering — before the commit. Link related notes with `[[note]]`.

## Commit workflow — ponytail · ecc · graphify

Every change, in this order:

0. **Spec in Obsidian**: update `.docs/Cahier des charges.md`.
1. **Write with ponytail**: smallest complete change.
2. **Verify with ecc**: every time, use the matching installed ECC skill (for example, security-review or verification-loop). Use the name exposed by the current agent. Token-lean: one pass, essentials only, no redundant or unrelated checks. If ECC is unavailable, perform the relevant checks directly and report that ECC was unavailable.
3. **Update the graph**: use the graphify skill on `.` with `--update` (incremental, changed files only); build it first if no graph exists. If graphify is unavailable, report the missing update instead of claiming success.
4. **`git add`** only the files belonging to the change, propose the message, then **wait for explicit validation** before committing. Push only after explicit authorization.

Commit message: English, `feat:` / `fix:` / `refactor:` / `test:` / `docs:` + short keywords, then one keyword line per change. No `Co-Authored-By` or any Claude mention.

```
feat: check constraints extraction
- pg/mysql/clickhouse providers
- ai doc filter
- integration tests
```

@RTK.md

Read `RTK.md` before running shell commands (Codex does not import `@` references).
