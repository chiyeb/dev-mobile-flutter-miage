# Mise en place des agents

Ce projet utilise la base commune [agent-setup](https://github.com/chiyeb/agent-setup) pour Codex et Claude Code. Les spécifications sont suivies dans [[Cahier des charges]] et les exigences du TP dans [[US/Index]].

## Instructions et configuration

- `AGENTS.md` est la source des règles communes ; Codex le lit directement.
- `CLAUDE.md` importe ces règles pour Claude Code.
- `.claude/settings.json` déclare les plugins Claude Code.
- `.codex/config.toml` active les plugins Codex installés dans le profil utilisateur.
- Ponytail et ECC doivent être installés séparément dans chaque agent.
- Les skills Codex propres au projet peuvent être placées dans `.agents/skills/`.
- RTK est configuré localement pour Codex avec `rtk init --codex` ; les filtres du projet sont dans `.rtk/filters.toml`.

## Initialiser les outils sur une machine

Installer et authentifier Codex, Claude Code, RTK et les plugins séparément. Les configurations du dépôt déclarent les plugins Ponytail et ECC, mais ne les installent pas.

Pour Codex, vérifier la configuration RTK avec :

```sh
rtk init --codex --show
```

Le hook Codex invoque `rtk hook codex` avant les commandes Bash. Examiner la demande de confiance de Codex avant d’autoriser un hook de projet. Pour Claude Code, initialiser RTK séparément si souhaité.

## Workflow de développement

1. Documenter le besoin, les règles métier, les critères d’acceptation, le hors périmètre et le statut dans [[Cahier des charges]].
2. Traiter une User Story à la fois et appliquer le plus petit changement complet.
3. Effectuer une revue ECC adaptée et signaler les vérifications qui n’ont pas pu être faites.
4. Mettre à jour le graphe avec la skill graphify si elle est installée ; signaler si elle est indisponible.
5. Mettre à jour le statut de la spécification, préparer les fichiers concernés avec `git add` et proposer le message de commit.
6. Attendre la validation explicite avant de commit ; demander l’autorisation avant tout push.
