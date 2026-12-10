# Language tools

| Filetype | LSP and SDK | Format on save and Space c f | Diagnostics |
|---|---|---|---|
| TypeScript, TSX, JavaScript, JSX | `vtsls` 0.3.0 running on Node.js ≥18. A project SDK takes priority, including one hoisted above a nested package. The config-local fallback is TypeScript 5.9.3. | Conform routes the request to vtsls. Project TypeScript settings apply. | vtsls, including compiler and suggestion diagnostics. Project types such as React Native's must already exist. |
| Lua | `lua_ls` (LuaLS 3.18.2). LazyDev adds definitions from the local Neovim runtime and modules as they are referenced. | StyLua 2.5.2 if available, otherwise LuaLS formatting if attached. | LuaLS |
| sh | No configured LSP | shfmt 3.13.1 if available | ShellCheck 0.11.0 if available |
| fish | No configured LSP | Installed fish_indent | Installed fish, via nvim-lint |

Conform runs one provider for each format operation. Use `:ConformInfo` for its view of the current buffer. `Space u f` toggles global automatic formatting and `Space u F` toggles it for the buffer. Manual formatting works with automatic formatting disabled. `Space c F` formats injected languages in a selection where a parser, injection query and formatter exist. ShellCheck integration extends the reference's fish-only lint configuration. TS/JS lint from ESLint and formatting from Prettier are optional extras outside this build.

## Install the Node packages

From the Neovim config directory (the folder containing `init.lua` and `package-lock.json`), run the following command after checkout and whenever the lockfile changes.

```sh
npm ci
```

In Windows PowerShell, use `npm.cmd ci` to invoke npm’s command shim. This installs vtsls, the fallback TypeScript SDK and the Tree-sitter parser sources in the config’s `node_modules/`. Neovim starts vtsls directly with Node and can run offline after setup. Automatic acquisition of typings is disabled. For the optional Windows parser build, see [Local tools and syntax](LOCALTOOLS.md#native-windows-parsers).

## Windows prerequisites

- Use an approved native Node executable, tested with Node 22.22.0 on Linux. The server accepts Node 18 or newer. `Get-Command node.exe` checks discovery. The editor launches an argv array containing the executable, a full local JS path and `--stdio`. npm's vtsls.cmd, PowerShell quoting, PATH additions for npm and global npm packages aren't required. To select a non-PATH Node executable, set `$env:NVIM_NODE = 'C:\Approved Tools\node.exe'` before launch. Use the actual path on your machine.
- For Lua, install-free discovery requires an already approved LuaLS distribution for your platform. The tested release's Windows x64 package is `lua-language-server-3.18.2-win32-x64.zip`. Use the existing `bin\lua-language-server.exe` with its sibling resources intact. `$env:NVIM_LUA_LS = 'C:\Approved Tools\LuaLS\bin\lua-language-server.exe'` selects it explicitly. On Windows an existing Mason installation may supply the executable from its package directory, even if its bin directory contains a .cmd shim. The editor reports a missing runtime or Lua server once when opening a relevant file.
- TSX and Lua Tree-sitter parsers are independent of LSP. See `docs/LOCALTOOLS.md`. No native Blink matcher is needed. The pinned Blink downloader returns immediately for the explicitly selected Lua implementation, before inspecting versions or looking up any release. Binary download is also disabled.

## Verify in the editor

1. In a project containing a tsconfig, create `catalog.ts` with `export const catalog = { stellarBeacon: 7 };`. In `view.tsx`, enter `import { catalog } from "./catalog";`, then type `catalog.` on a new line. Wait briefly. Select `stellarBeacon` using Ctrl-N/Ctrl-P or the arrows, then press Enter. The first occurrence of that name in the consumer should be the inserted property. Type `const n: number = "wrong";` for TS2322. On the use of `catalog`, press `gd` to jump to the declaration. `Space c r` on a symbol renames it throughout the project.
2. `Space c l` opens LSP info. To see the exact clients, roots and commands for the current buffer, run `:lua for _,c in ipairs(vim.lsp.get_clients({bufnr=0})) do print(c.name,c.root_dir,vim.inspect(c.config.cmd)) end`. Expect one `vtsls` for a JS/TS buffer and one `lua_ls` for Lua. Roots follow the closest project marker. A standalone file uses its containing directory.
3. In a Lua buffer under this config, type `vim.api.nvim_get_current_b`. After LuaLS indexes the runtime, the menu should include `nvim_get_current_buf`. Open `:LazyDev` for active Lua libraries. To check whether the binary and the runtime definitions are visible, use `:echo exepath('lua-language-server')` and `:echo glob($VIMRUNTIME . '/lua/vim/_meta/api.lua')`.
4. Hover with `K`, show a signature with `gK` or insert-mode Ctrl-K, find symbol references with `gr`, and request code actions with `Space c a`. `Space c A` requests source actions. `gI` finds implementations and `gy` type definitions. TS overrides `gD` with source definition, `gR` finds file references and `Space c V` selects the TypeScript SDK. `Space c o`, `Space c M`, `Space c u` and `Space c D` organize imports, add missing imports, remove unused declarations and apply supported fixes.
5. Blink uses its Enter preset. Enter accepts the selected entry, Ctrl-Y selects and accepts, Ctrl-E cancels and Ctrl-Space requests completion or toggles documentation. Documentation opens after a short delay. Ctrl-B/F scroll documentation. Tab and Shift-Tab move between expanded snippet fields. As a snippet test in JavaScript, type `apm`, choose the snippet, accept it, then Tab between `array` and `value`. Sources include LSP, path, buffer, friendly-snippets and Lua module names. There are no AI sources.

If only buffer words appear, inspect the client and project root before checking Blink. Use `:LspLog` for launch errors. Explicit executable paths must identify a runnable native binary, with no enclosing quotes stored in the variable. For a missing React type, check the project's own SDK, tsconfig, dependencies and declarations. Ignore files and the search backend do not control TypeScript's project membership.

## Pinned language server packages

The config’s `package-lock.json` records the registry tarball and integrity hash for each dependency.

| npm package | Version | License |
|---|---|---|
| `@vscode/l10n` | 0.0.18 | MIT |
| `@vtsls/language-server` | 0.3.0 | MIT |
| `@vtsls/language-service` | 0.3.0 | MIT |
| `@vtsls/vscode-fuzzy` | 0.1.0 | MIT |
| `jsonc-parser` | 3.3.1 | MIT |
| `lru-cache` | 6.0.0 | ISC |
| `semver` | 7.5.2 | ISC |
| `typescript` | 5.9.3 | Apache-2.0 |
| `vscode-jsonrpc` | 8.2.0 | MIT |
| `vscode-languageserver` | 9.0.1 | MIT |
| `vscode-languageserver-protocol` | 3.17.5 | MIT |
| `vscode-languageserver-textdocument` | 1.0.12 | MIT |
| `vscode-languageserver-types` | 3.17.5 | MIT |
| `vscode-uri` | 3.1.0 | MIT |
| `yallist` | 4.0.0 | ISC |

## Verified on Linux

The full cold-start test passed on WSL2 x86-64 with Neovim 0.11.6 and Node 22.22.0. TSX opened with `vtsls` rooted at `/tmp/nvim language checks 96s_c1fz/projects/client app`. A real projectInfo response included the hoisted workspace SDK's library files. All workspace tsserver workers had `--disableAutomaticTypingAcquisition` in their process arguments. The JSX fixture without a project marker attached to a single vtsls at `/tmp/nvim language checks 96s_c1fz/plain jsx`, using the config-local SDK's library files.

Typing `catalog.` automatically displayed the previously absent `stellarBeacon` property. The test confirmed Blink's `lsp` source, documentation window and insertion after Enter. TS2322, cross-file `gd`, references, hover, signature help, organize-imports action, edits in both modules during rename and vtsls formatting on save passed. A JS friendly-snippets entry expanded and moved both forward and back across its fields.

`lua_ls` attached to `/tmp/nvim language checks 96s_c1fz/config/nvim`. Blink displayed `nvim_get_current_buf()` from the LSP. Conform selected StyLua and formatting changed the file on save. Opening a shell fixture produced SC2086 through nvim-lint and ShellCheck. Native Windows launch, work-machine executables, workplace SDK and parsers require a separate run there. The fish command requires a local fish installation and was not exercised on this host.

## Repeating the language suite

Run `tests/language.py` with Python 3.9+ and pynvim available to the **test driver**. The editor does not require a Python provider. The test copies the config to a temporary path containing spaces, starts Neovim through its own init with an attached RGB grid, and checks real key input, source IDs, server responses and resulting text. It needs approved Node, LuaLS, StyLua and ShellCheck. For the WSL provisioning in this session, from the config directory use:

```sh
PATH="$HOME/.local/share/nvim-work-prereqs/tools/bin:$PATH" \
NVIM_WORK_SITE="$HOME/.local/share/nvim-work-prereqs/site" \
/usr/bin/python3 tests/offline.py /usr/bin/python3 tests/language.py
```

The Linux seccomp wrapper denies IPv4 and IPv6 sockets to the test process and every child while allowing Unix sockets for local process I/O.
