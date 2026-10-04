# Package layout and user workflow

Read this when creating or delivering an extension. Package behavior was checked against Pi **1.0.1**, its installed `docs/packages.md` and `docs/cli.md`, and the `pi-plan-claude-codex` manifest, README, and installation tests. Recheck the target version before reusing these contracts.

Official references: [Pi packages](https://github.com/earendil-works/pi/blob/main/packages/coding-agent/docs/packages.md), [package commands](https://github.com/earendil-works/pi/blob/main/packages/coding-agent/docs/cli.md#package-commands). These links track `main`; installed documentation is authoritative for a specific release.

## Minimal deliverable

```text
pi-example/
├── package.json
├── README.md
├── extensions/
│   └── example/
│       └── index.ts
└── test/
    └── example.test.ts
```

Helpers may sit beside the entry point. Keep tests, providers, fixtures, and executable development scripts outside extension discovery. Explicit entry paths avoid loading helper files as extensions.

```json
{
  "name": "pi-example",
  "version": "0.1.0",
  "description": "A short description of the extension's behavior",
  "type": "module",
  "keywords": ["pi-package"],
  "engines": { "node": ">=22.19.0" },
  "files": ["extensions", "README.md"],
  "pi": { "extensions": ["./extensions/example/index.ts"] },
  "peerDependencies": {
    "@earendil-works/pi-coding-agent": "*"
  }
}
```

Choose the actual name and version; preserve existing package identities. All `pi` paths are relative to the package root. Include imported helpers, runtime assets, and linked user documentation in `files`. Pi loads `.ts` directly; this layout needs no build or custom launcher.

The `pi-package` keyword enables eligibility for Pi's package gallery. Previews, release automation, and extra resource types are optional.

## Dependencies

Pi 1.0.1 supplies:

- `@earendil-works/pi-ai`
- `@earendil-works/pi-agent-core`
- `@earendil-works/pi-coding-agent`
- `@earendil-works/pi-tui`
- `typebox`

Declare imported host packages in `peerDependencies` with `"*"`; do not bundle them or put them in `dependencies`. Document the verified Pi version separately: the peer range does not establish compatibility with every host version.

Declare external runtime imports in `dependencies`, using exact direct versions and reviewing the lockfile. Managed npm and git installations install runtime dependencies; local-path installation does not install or modify them. Explain local prerequisites instead of assuming installation occurs. Avoid lifecycle scripts unless explicitly needed and authorized.

## Install once, then use normal Pi

For a **published** package:

```sh
pi install npm:pi-example
pi
```

Inside the conversation:

```text
/example
```

Use the actual command. Tool-only or automatic extensions should show the smallest example demonstrating their behavior in ordinary Pi.

Installation persists the package in personal settings, normally `~/.pi/agent/settings.json`. Subsequent launches load its declared extensions, including launches from other projects. The user need not pass paths or extension-loading flags again.

Before npm publication, install the absolute package root:

```sh
pi install /absolute/path/to/pi-example
pi
```

Then use the same `/example`. Install the directory containing `package.json`, rather than a source file, to validate packaging. Relative local sources resolve according to the settings file containing them; absolute paths make instructions unambiguous.

For explicitly project-only installation, use `pi install --local /absolute/path/to/pi-example`. Project packages require project trust. Do not default to project-only installation for extensions intended across projects.

## Editing and updating

Local packages load from their resolved directory without copying. After editing, use `/reload` or restart Pi; do not reinstall for every source edit. Check resource/configuration changes against the target version's reload behavior.

For a new published version:

```sh
pi update npm:pi-example
```

Use `pi update --extensions` for all configured packages. Bare `pi update` updates Pi itself in 1.0.1. Fixed npm versions such as `npm:pi-example@0.1.0` remain pinned; unversioned sources can follow new releases. Do not promise automatic updates or add a custom notifier without a demonstrated requirement. Verify the target version before describing notification behavior.

Use `pi list` to inspect packages and `pi remove <source>` to remove one. Prefer native commands over manual settings edits or a separate installer.

## Acceptance checks

Inspect `npm pack --dry-run --ignore-scripts`, including each entry point, helper, and asset. Test in temporary `PI_CODING_AGENT_DIR` and working directories; preserve personal configuration. Isolate package-manager configuration/cache for dependency tests.

Verify local installation → ordinary `pi` → entry point, then exit and launch again from another directory. Direct loading cannot substitute for this. To test npm installation, serve the packed artifact from a temporary local registry, run `pi install npm:<name>`, and exercise the same workflow. Keep fake providers separate; do not pass the extension under test through `-e` as a fallback.

Use `pi-plan-claude-codex` as the acceptance example: `pi install npm:pi-plan-claude-codex`, then `pi`, then `/plan`. Generalize its packaging and installation experience; do not copy planning policy into unrelated extensions.

Report any unexecuted stage. An npm-ready package does not authorize publishing it or changing global Pi configuration.
