# Skills

**English** | [Español](README.es.md)

A collection of original agent skills authored and maintained by **santgabo**, installable with [`npx skills`](https://github.com/vercel-labs/skills).

## Installation

```sh
# List available skills without installing them
npx skills add santgabo/skills --list

# Install a skill in the current project
npx skills add santgabo/skills --skill pi-slash-extensions

# Install it globally for a specific agent
npx skills add santgabo/skills --skill pi-slash-extensions --global --agent pi

# Install all skills for a specific agent
npx skills add santgabo/skills --skill '*' --agent pi
```

You can also install from a local clone by running these commands from the repository root:

```sh
npx skills add . --list
npx skills add . --skill pi-slash-extensions
```

There is no need to publish an npm package: `npx` runs the `skills` installer, which retrieves skills from a Git repository or a local path.

## Catalog

| Skill | Description |
| --- | --- |
| [create-svg-avatars](skills/create-svg-avatars/SKILL.md) | Create editable SVG avatars and bot families with expressive geometric shapes, simple eyes, and depth suggested by perspective or overlap. Use for minimalist Grokbot-style mascots, character portraits with capsule eyes, and variations of an avatar in this style. |
| [pi-slash-extensions](skills/pi-slash-extensions/SKILL.md) | Create, modify, review, and debug TypeScript extensions for Pi Agent v1 that users invoke inside Pi Agent through slash commands such as `/example`. Verified reference: Pi 1.0.1. |

Installation compatibility does not mean every skill works with every agent: check the requirements in the corresponding `SKILL.md`.

## Structure

```text
.
├── README.md
├── README.es.md
├── .gitignore
└── skills/
    ├── create-svg-avatars/
    │   ├── SKILL.md
    │   ├── assets/              # Bot and portrait reference SVGs
    │   └── evals/
    │       ├── distinct-silhouettes/
    │       ├── explicit-style-override/
    │       ├── consistent-expression-variants/
    │       ├── extend-portrait-collection/
    │       └── edit-existing-portrait/
    └── pi-slash-extensions/
        ├── SKILL.md
        ├── references/
        │   ├── sources.md
        │   ├── packages.md
        │   ├── patterns.md
        │   └── validation.md
        └── evals/
            └── evals.json
```

Each skill is self-contained and lives in `skills/<name>/`. The installer recognizes this location; no root manifest or `package.json` is required.

## Adding a Skill

1. Create `skills/<name>/SKILL.md` with YAML frontmatter containing `name` and `description`.
2. Use a lowercase, hyphenated name that matches the directory. The description should explain what the skill does and when to use it.
3. Keep resources inside the skill's own directory and link to them using relative paths:
   - `references/`: supporting documentation.
   - `scripts/`: executable utilities, when needed.
   - `assets/`: templates and other resources.
   - `evals/`: evaluation cases, when available.
4. Add a row to the catalog in both READMEs.
5. Check that the installer discovers the skill:

   ```sh
   npx skills add . --list
   ```

Create only the directories you need. Avoid references to files in other skills or absolute paths on your machine: each directory should be independently installable.

See the [Agent Skills specification](https://agentskills.io/specification) and the [installer documentation](https://github.com/vercel-labs/skills#creating-skills).
