---
name: pi-slash-extensions
description: Create, modify, review, and debug TypeScript extensions for Pi Agent v1 that users invoke inside Pi Agent through slash commands such as /example. Use for Pi extensions or plugins, installable packages, registerTool tools, slash commands, hooks, session state, MCP, providers, and ctx.ui. Deliver new extensions as packages installed once with pi install and automatically loaded by ordinary pi launches. Verify the target installation's public API before coding; the verified reference is Pi 1.0.1. Excludes VS Code extensions and skills or prompts without extension code.
compatibility: Pi Agent 1.x and Node.js >=22.19. Read access to target documentation and declarations; shell and a TypeScript checker for validation.
metadata:
  verified-pi-version: "1.0.1"
  package: "@earendil-works/pi-coding-agent"
---

# Installable extensions for Pi v1

Create the smallest extension that solves the request and fits the user's normal Pi workflow. **The default deliverable is an installable Pi package**, even for a single extension. Installation persists its registration; the user subsequently launches `pi` as usual and uses the extension inside the conversation.

For a published package with a user command, the intended experience is:

```sh
pi install npm:pi-example
pi
```

```text
/example
```

Replace the example package and command with the actual names. Before publication, offer `pi install /absolute/path/to/pi-example` with the same `pi` → `/example` experience. A file that only works when passed to `pi -e` is not the default finished deliverable. Direct loading is a temporary development diagnostic, covered in [references/validation.md](references/validation.md).

This guide is verified against **Pi 1.0.1**; it does not promise identical APIs throughout 1.x.

## 1. Establish the target version and sources

Read [references/sources.md](references/sources.md). Run `pi --version`, locate the package actually executed by that command, and confirm its name and version in `package.json`.

Read the target package's README, `docs/extensions.md`, and `docs/packages.md`. Installation is part of the design: consult package documentation before choosing the layout. Read the documentation and smallest example for the requested capability. Before using an API, inspect its declaration and public export. For npm installations, use `dist/index.d.ts` and `dist/core/extensions/types.d.ts`; use checkout `src/` equivalents only when they match the target version.

The target installation is the source of truth. If documentation, types, and examples disagree, inspect local behavior and report the discrepancy. Examples do not replace concurrency, error, or security checks.

If target sources are unavailable, request their location or authorization to obtain them. Do not invent signatures or update Pi as a side effect. If the target is not v1, explain that this guide needs adaptation.

## 2. Define behavior and the user's entry point

Extract from the request:

- Who invokes the operation: user, model, or event.
- Expected result and how to verify it.
- Files, processes, network, and credentials it may touch.
- Required modes: `tui`, `rpc`, `json`, `print`.
- State ownership: ephemeral, session branch, or shared across sessions.
- Package name and the command, tool, or event available after installation.

Use an installable package unless the user explicitly requests a single development file or an extension confined to an existing project. Do not ask the user to choose packaging for an ordinary extension request. For user-controlled features or modes, register an intuitive slash command with `pi.registerCommand()`. Tools and automatic hooks need no artificial command when it would add no useful control.

Startup flags may provide optional automation; normal interactive use should not require paths, `-e`, a custom launcher, or a feature flag on every launch. Keep installation and activation distinct: installing a mode makes its command available; activation follows the requested behavior.

Ask only about decisions that materially change behavior or safety; state minor assumptions. If instructions or a prompt suffice, explain that alternative before adding executable code.

| Need | Integration point |
| --- | --- |
| Model-invoked operation | `pi.registerTool()` |
| User-invoked command | `pi.registerCommand()` |
| Observe, modify, or block an event | `pi.on()` and its declared result |
| Optional flag or shortcut | `pi.registerFlag()` / `pi.registerShortcut()` |
| Notification, status, or dialog | Simple `ctx.ui` methods |
| Custom terminal component | `ctx.ui.custom()` or renderer |
| Model or MCP integration | Relevant API and specialized documentation |

Do not edit Pi's core when its public API suffices. Read existing files fully, preserve unrelated changes, and follow project instructions. Do not make unsolicited commits, publish packages, or change the user's Pi installation or personal configuration. Validate installation in a temporary profile.

## 3. Implement an installable first slice

Read [references/packages.md](references/packages.md) for layout, manifest, dependencies, local installation, and updates. Create `package.json`, the declared entry point, and a README describing installation and normal use together. Packaging is part of the first complete slice, not an optional task deferred until sharing.

Read [references/patterns.md](references/patterns.md) before implementing tools, events, state, or UI. Use top-level imports, explicit types where needed, and erasable TypeScript. Avoid `any`, dynamic imports, enums, and casts that hide incompatibilities.

An entry point such as `extensions/example/index.ts` exports a factory receiving `ExtensionAPI`:

```ts
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.registerCommand("example", {
    description: "Show a greeting",
    handler: async (name, ctx) => {
      if (!ctx.hasUI) return;
      ctx.ui.notify(`Hello, ${name.trim() || "world"}`, "info");
    },
  });
}
```

The factory may be async for configuration loading, but do not start processes, sockets, watchers, or timers there. Some invocations load extensions without opening a session. Start resources from `session_start`, a command, or a tool; close them idempotently in `session_shutdown`.

Implement and verify one complete route before expanding. Add custom UI, persistence, dependencies, or abstractions only when needed. Pi loads TypeScript directly; do not add a build merely to load an extension.

### Contracts to review

- **Tools:** TypeBox schema, inferred arguments, `content`, and `details`; programmatic data uses `outputSchema` and `structuredContent`. Handle real errors, cancellation, output limits, and tool exposure.
- **Events:** verify whether the declared result modifies data, blocks, or only notifies. Do not assume arbitrary returned objects have an effect.
- **Concurrency:** tools in one message may run concurrently. Use `executionMode: "sequential"` for shared mutable state. Protect complete file read-modify-write operations with `withFileMutationQueue()` after verifying its signature.
- **State:** restore conversation state from `getBranch()` at startup and tree navigation. Do not mix abandoned branches through `getEntries()`.
- **Contexts:** commands receive `ExtensionCommandContext`; tools receive `ExtensionToolContext`. Do not call command-only operations from tools or events.
- **UI:** `ctx.hasUI` includes RPC. Guard terminal components with `ctx.mode === "tui"` and provide an explicit fallback when required.
- **Lifecycle:** return immediately after `await ctx.reload()` without reusing old `pi`, `ctx`, or state. After switching sessions, use the fresh context from `withSession`.
- **Completion:** `agent_end` may precede retries or continuations. Use `agent_settled` for final notifications, never to cause another continuation.
- **Security:** extensions run with Pi's permissions. Do not record secrets, disable project trust, or describe command filters as a sandbox. Keep stdout clean in JSON/RPC.

## 4. Validate behavior and installation

Read [references/validation.md](references/validation.md). Types, direct loading, behavior, and package installation are separate checks. A successful `--help` or test using `-e` does not prove persistent installation or automatic loading.

Use fixtures and mocked APIs without real models, credentials, or destructive operations. Check success, error, cancellation, and affected modes; include branch, concurrency, and cleanup checks when relevant. Run every created or modified test.

Inspect `npm pack --dry-run --ignore-scripts`. Install the absolute local package path in a temporary Pi profile, launch ordinary `pi` without extension paths or custom activation flags, and exercise its entry point. Check a subsequent launch from another directory. For npm delivery, verify the packed manifest, entry point, imports, and runtime assets without checkout-only files. Use an isolated local registry when testing `pi install npm:...`; do not publish to test installation.

When editing Pi itself, follow its `AGENTS.md`: run `npm run check` after code changes; do not run `npm run build`, `npm test`, or real e2e unless requested. If tools or dependencies are unavailable, report the limitation rather than installing silently.

Report only executed checks. Distinguish static review, direct loading, mocked behavior, package installation, and real terminal interaction.

## 5. Deliver installation, use, and maintenance instructions

Lead the README with **Install and use**: one installation command, ordinary `pi`, then the actual slash command or a concrete tool/hook example. Include local-path installation before the first npm release. Label npm instructions as requiring publication when it has not happened; do not claim publication or installation without evidence.

Document `/reload` or restarting Pi after local edits, and updates through Pi's native package commands from [references/packages.md](references/packages.md). Separate development-only loading instructions from the end-user workflow. Personal or project extension directories remain alternatives for explicitly requested scopes.

Finish briefly in the user's language with:

1. Target version and sources checked.
2. Changed files and resulting behavior.
3. Applicable `pi install` command, ordinary `pi`, and usage example.
4. Executed checks and material limitations.
5. Relevant permissions or risks, if any.
