# Extension validation

## 1. Static checks and types

- Check default exports, public imports, and handler types against the target version.
- Run the project's TypeScript checker and lint in strict mode with its module resolution. Do not use casts or change APIs to hide incompatibilities.
- Jiti's TypeScript loading is not a typecheck. Do not add a build merely to load an extension.
- Report unavailable tools or dependencies. Do not download tools with `npx` or modify Pi without authorization.

## 2. Package installation and automatic loading

Read [packages.md](packages.md). Inspect the manifest and run `npm pack --dry-run --ignore-scripts`. Check entry points, helpers, runtime assets, linked documentation, and exclusion of development fixtures.

Use a temporary `PI_CODING_AGENT_DIR` and working directory. Install the absolute package root with `pi install /absolute/path/to/package`, preserving real settings, credentials, and sessions. Launch ordinary `pi`, exercise its slash command or other entry point, exit, and launch from another directory to verify persistence. Do not load the extension under test through `-e`, `--extension`, or a manually inserted `extensions` setting in this check.

For npm delivery, pack and extract the artifact outside the checkout; verify it without checkout-only dependencies. To test the npm source, use a temporary local registry containing the artifact, an isolated package-manager configuration/cache, and `pi install npm:<name>`. Do not publish as a test. A deterministic provider may be separate scaffolding in the temporary profile; the extension under test must load through the package.

Avoid real providers, credentials, and remote services. Use offline configuration and fixtures where needed; verify the launcher still uses the target runtime. These overrides isolate configuration, not extension permissions.

## 3. Optional direct-loading development diagnostic

Review the code first: even `--help` executes the factory with full permissions. Direct loading diagnoses imports, registrations, conflicts, and flags independently of packaging. It is not the end-user installation path.

In **1.0.1**, an explicit extension can be loaded for help with:

```sh
pi --offline --no-extensions --no-skills --no-prompt-templates \
  --no-themes --no-context-files --no-approve \
  --extension /absolute/path/extension.ts --help
```

`--no-extensions` does not exclude explicitly specified extensions. `--offline` prevents automatic network activity, not networking by extension code. These flags isolate resources/configuration; they are not a sandbox.

Use a temporary profile here too. Use `--no-session` for session checks when persistence is unnecessary. This diagnostic may not execute tools or session events and proves neither installation, automatic loading, nor end-to-end behavior.

## 4. Deterministic behavioral tests

Collect registrations and callbacks with an `ExtensionAPI` stub and mock required contexts. Type the harness against target declarations, not invented signatures; also check real runtime loading. Keep domain harnesses small.

| Capability | Minimum cases |
| --- | --- |
| Tool | success, data/schema, real error, cancelled AbortSignal |
| Blocking policy | allowed, denied, handler failure, no UI; nested calls when applicable |
| Branch state | empty startup, resume/fork, tree navigation, independent snapshots |
| Concurrency | simultaneous mutations and reads; effective sequential registration or queue |
| Session resources | factory without active resources, repeated start/shutdown, reload/quit without leaks |
| Agent completion | final notification from `agent_settled`, not `agent_end`, without continuation |
| UI | cancellation, TUI, RPC with `hasUI: true`, JSON/print without UI |
| Output | model text, script structuredContent, consistent truncation and redaction |
| Session replacement | cancellation and fresh context; no old runtime after reload |
| Package workflow | local install, plain Pi, activation, subsequent launch, complete tarball |

Do not call real providers, use secrets, or perform destructive operations. Use temporary fixtures and mocks for subprocesses, files, and networking. Run each created or modified test and retain results.

## 5. Integration and interaction when relevant

When editing Pi itself, read its `AGENTS.md`. In the reference repository:

- Run `npm run check` after code changes; it is not a test suite.
- Run targeted Vitest from the package root with the repository CLI, not the full suite.
- Use `node --test test/<file>.test.ts` for `packages/tui`.
- Use `test/suite/harness.ts` and the faux provider for `packages/coding-agent/test/suite/`.
- Do not run `npm run build` or `npm test` unless requested.

For terminal behavior, follow the project's interactive testing guide if present. Use an isolated terminal, not the user's active session. Check `regular`/`fullscreen`, narrow width, resize, Unicode, theme, focus/IME, and cancellation as relevant. A stub does not prove real terminal behavior.

## 6. Final review

- Installed features are available through normal Pi; README starts with installation and use.
- Unpublished packages have actionable local instructions without claiming publication.
- Resources/listeners close after reload, session switches, and exit.
- Arbitrary stdout cannot corrupt JSON/RPC.
- Relevant permissions, secrets handling, and filter limits are documented.
- Tests/scripts are outside discovery and distributed runtime files.
- Imported host packages use `peerDependencies: "*"`; external direct dependencies are pinned and lifecycle scripts were not run without authorization.
- Unrelated files, personal configuration, and out-of-scope lockfiles remain intact.

Report types/lint, direct loading, behavior, package installation, and interaction separately. Give concrete commands/results and identify unexecuted stages.
