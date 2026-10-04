# Sources and version selection

## Provenance

This guide was checked against `@earendil-works/pi-coding-agent` **1.0.1**, its npm-distributed documentation, public declarations, and examples. The reference installation's `pi --version` returned `1.0.1`.

Do not hardcode this machine's paths in new extensions. Do not replace target-version documentation with a moving repository branch.

## Locate the target installation

1. Run `pi --version` and `command -v pi` (or the platform equivalent).
2. Resolve symlinks or inspect the launcher before assuming a package location. Managed installations may use a shell script rather than a JavaScript symlink.
3. For managed installations, `PI_MANAGED_INSTALL_ROOT` identifies the installation directory. Read its `current-version` to locate `releases/<version>/node_modules/@earendil-works/pi-coding-agent/`. The default is `~/.pi/agent/install/`, but may vary.
4. For global npm, inspect `npm root -g` and verify it matches the executable. For local npm, inspect that project's `node_modules`. Do not assume a checkout matches the installed binary.
5. Confirm name/version in the discovered `package.json`. Refer to this root as `PI_PACKAGE_ROOT` for the task; this label is not an official Pi variable.

`PI_CODING_AGENT_DIR` changes user configuration, not necessarily the executed package location. Node, Bun, and standalone binaries may have different layouts. If a standalone binary lacks declarations, request sources from the same release.

For Pi assets, use public exports such as `getDocsPath()`, `getExamplesPath()`, or `getPackageDir()` after checking declarations. Inside `packages/coding-agent`, use `src/config.ts` helpers rather than `__dirname`.

## Consultation order

1. Target README and documentation: intent and contracts.
2. Its declarations and exports: exact names, signatures, and types.
3. The smallest relevant example: a concrete implementation.
4. Local implementation and runtime checks if discrepancies remain.

Installed declarations are in `dist/index.d.ts` and `dist/core/extensions/types.d.ts`. Inspect related Pi declarations for schemas and results. Internal `.ts` imports in declarations do not authorize extension imports of internal files; use public package exports.

## Documentation by task

Read each relevant document fully and follow implementation-related Markdown references. Consult `packages.md` for every new package deliverable, before designing its file layout. See [packages.md](packages.md) for the install-once workflow and manifest example.

| Capability | Documents under `PI_PACKAGE_ROOT/docs/` | Examples under `PI_PACKAGE_ROOT/examples/extensions/` |
| --- | --- | --- |
| Every extension | `extensions.md`, `packages.md`, `configuration.md`, `settings.md` | `hello.ts`, `commands.ts`, `with-deps/` |
| Tools and data | `extensions.md`; `codemode.md` for script invocation | `hello.ts`, `truncated-tool.ts`, `dynamic-tools.ts`, `structured-output.ts` |
| State and branches | `extensions.md`, `sessions.md`, `session-format.md` | `todo.ts`, `tools.ts` |
| Reload and session switching | `extensions.md` | `reload-runtime.ts`, `handoff.ts` |
| Security and permissions | `extensions.md`, `security.md` | `protected-paths.ts`, `permission-gate.ts`, `project-trust.ts` |
| Terminal UI | `extensions.md`, `tui.md`, `themes.md`, `keybindings.md` | `widget-placement.ts`, `custom-footer.ts`, `modal-editor.ts`, `overlay-qa-tests.ts` |
| RPC UI | `extensions.md`, `rpc-extension-ui.md`; RPC protocol for clients | `rpc-demo.ts` |
| Installation, packages, dependencies | `packages.md`, `cli.md`, `configuration.md`, `settings.md` | `with-deps/` |
| Model providers | `custom-provider.md`, `models.md`, `providers.md` | `custom-provider-anthropic/`, `custom-provider-gitlab-duo/` |
| Model routing | `virtual-models.md` | `jev-router.ts` |
| Code-registered MCP | `extensions.md`, `mcp.md` | Verify local registration signatures |
| SDK/testing runtime | `sdk.md` | Distributed SDK examples |
| CLI invocation | `cli.md` | Check `pi --help` in isolation |

Some guides link to `main`; use links to locate files and compare with the installed version before adopting code. Installation and update behavior must come from the target version's package/CLI contracts.

## Verified imports in 1.0.1

- `ExtensionAPI`, contexts, `defineTool`, type guards, and tool helpers: `@earendil-works/pi-coding-agent`.
- `StringEnum` and AI primitives: `@earendil-works/pi-ai`.
- Terminal components and width helpers: `@earendil-works/pi-tui`.
- Schemas: named `Type` export from `typebox`; `hello.ts` also uses the `pi-ai` re-export.

Do not copy old `@mariozechner/*` or `@sinclair/typebox` imports into an extension for this version. An internal symbol is not necessarily publicly exported.
