# Using the Neovim profile on Windows

This port follows Evan’s configured Neovim environment, including its personal editing and UI additions. The [importable profile](../LazyVim.code-profile) contains the settings, workbench keybindings and Lua needed to drive VS Code. It uses native Windows Neovim and the compatible editing modules from the existing Neovim installation. Start with [the editor key reference](KEYS.md) or [the Explorer, completion and panel shortcuts](PANELS.md).

![Windows VS Code with the Moon palette, relative numbers, file tree and minimap](editor-preview.svg)

## Update the existing LazyVim profile

You can do this on the work PC with PowerShell. You need Windows VS Code, the existing LazyVim profile, the VSCode Neovim extension enabled in that profile, and the Neovim config at `C:\Users\ejmcpher\AppData\Local\nvim`. The updater uses Node.js and the JSON-with-comments library already in that Neovim distribution. It works locally after you have the two files below.

1. In Windows VS Code, press **F1**, run **Profiles: Switch Profile**, and select **LazyVim**. Press **F1** again and run **Preferences: Open User Settings (JSON)**.
2. Open ordinary **Windows PowerShell** from Start. Paste this line and press **Enter**. It waits for a path.

```powershell
$settingsFile = (Read-Host 'Paste the full path to your LazyVim settings.json').Trim().Trim('"')
```

3. Go back to VS Code. Right-click the **settings.json** editor tab and choose **Copy Path**. Return to PowerShell, paste the path at the waiting prompt and press **Enter**. Use the User Settings file for the active profile. A named profile normally opens a path containing `User\profiles\`. If it opens the default profile’s files, go to **Profiles**, select **LazyVim**, and give it its own Settings and Keyboard Shortcuts before updating. A project’s .vscode folder configures the project instead.

4. If you already have a checkout, use the same PowerShell window and change directory to its root. Run the following block. If you need to download just the two update files, use the next block instead.

```powershell
git pull --ff-only
if ($LASTEXITCODE -eq 0) { node .\vscode\update-profile.cjs "$settingsFile" }
```

   For a work PC with access to the public GitHub repository, paste this block into the PowerShell window holding `$settingsFile`. It creates a small folder in Downloads and fetches the profile and updater from the same revision.

```powershell
$kit = Join-Path $HOME 'Downloads\lazy-vscode-update'
New-Item -ItemType Directory -Force -Path (Join-Path $kit 'vscode') | Out-Null
$rev = (Invoke-RestMethod 'https://api.github.com/repos/evanmcpheron/lazy/commits/main').sha
$raw = "https://raw.githubusercontent.com/evanmcpheron/lazy/$rev"
Invoke-WebRequest -UseBasicParsing "$raw/LazyVim.code-profile" -OutFile (Join-Path $kit 'LazyVim.code-profile') -ErrorAction Stop
Invoke-WebRequest -UseBasicParsing "$raw/vscode/update-profile.cjs" -OutFile (Join-Path $kit 'vscode\update-profile.cjs') -ErrorAction Stop
node (Join-Path $kit 'vscode\update-profile.cjs') "$settingsFile"
```

   For offline transfer, copy `LazyVim.code-profile` and `vscode\update-profile.cjs` from the same revision into that folder, keeping the subfolder. Run just the final `node` command after setting `$kit`. If Node is installed outside PATH, substitute `& 'C:\path\to\node.exe'` for `node` using its actual path.

5. PowerShell prints the updated directory and a backup folder, or “already current.” Return to VS Code, press **F1**, run **Developer: Reload Window**, open a source file, press **Esc** and type `:PortHealth` followed by **Enter**. Look for the configuration directory and the list of missing editing packages, if any.

The updater merges profile settings, including nested color settings, and places the managed keyboard shortcuts last so they take priority. It replaces the managed `vscode-neovim.afterInitConfig` startup block and matching key/context rules. It preserves unrelated shortcuts and settings, supports JSON comments and trailing commas, and saves the prior versions of changed files in `before-lazyvim-*` beside the settings file. To roll back, close that VS Code window, copy the backed-up files over their updated counterparts and reopen it. If the updater created a previously absent keyboard file, remove that new file to return to the prior defaults.

### Import or apply without Node

For a **new** profile, open VS Code’s gear menu → **Profiles**, choose the arrow beside **New Profile** → **Import Profile**, select `LazyVim.code-profile`, keep Settings, Keyboard Shortcuts and Extensions checked, and choose **Create**. Switch to that profile in the project window.

To **keep an existing profile** without running the updater, you can apply the two exported resources through the UI. This method replaces the contents of the two open files. Save copies of your existing files first if you have personal additions to retain.

1. Put `LazyVim.code-profile` in Downloads. In PowerShell, run the following block. It copies the decoded VS Code settings to the clipboard.

```powershell
$profileFile = Join-Path $HOME 'Downloads\LazyVim.code-profile'
$port = Get-Content -LiteralPath $profileFile -Encoding UTF8 -Raw | ConvertFrom-Json
Set-Clipboard -Value (($port.settings | ConvertFrom-Json).settings)
```

2. In the active LazyVim profile, run **Preferences: Open User Settings (JSON)**, use the **Selection → Select All** and **Edit → Paste** menu items, then **File → Save**. Return to the same PowerShell window and run:

```powershell
Set-Clipboard -Value (($port.keybindings | ConvertFrom-Json).keybindings)
```

3. Run **Preferences: Open Keyboard Shortcuts (JSON)** in VS Code. Use **Selection → Select All**, **Edit → Paste** and **File → Save** again. Restore any additional settings or shortcuts you saved, then run **Developer: Reload Window**.

## What gets loaded

The extension starts `nvim` from the Windows PATH. Run `nvim --version` in PowerShell if startup fails. The tested release is **Neovim 0.11.6**. To use an executable outside PATH, set `vscode-neovim.neovimExecutablePaths.win32` to its full path in the active profile. Reapply that override after a profile update.

Your terminal init constructs its own runtime path and launches several UI plugins, completion and language servers. For VS Code, the profile starts the embedded Neovim with `--clean`, selects the `nvim` app directory, then initializes its own mappings. Under your Windows account it reads packages from `C:\Users\ejmcpher\AppData\Local\nvim\pack\work\start`. Your standalone terminal continues to use its original init. The profile keeps its own ShaDa file under Neovim’s state directory for history, registers and marks.

- **Editing packages.** Mini AI and Mini Surround keep your text objects and `gs` mappings. Comment.nvim and ts-comments supply the `gc`/`gb` family. Dial keeps your date, boolean, JS/TS, CSS, JSON, Markdown and numeric cycles. Yanky keeps its ring, paste variants and register semantics. Flash handles jumps and syntax selection. RocketLog inserts and removes logs. Mini Pairs handles command-line pairs; the VS Code language configuration supplies editor typing, brackets, snippets and tag completion.
- **Local prerequisites.** If `:PortHealth` reports a missing package, inspect `%LOCALAPPDATA%\nvim\pack\work\start`. Copy the matching package directory from your working Neovim setup, or restore its `pack\work\start` directory from the compatible distribution, and reload. The updater’s JSON parser is at `%LOCALAPPDATA%\nvim\vendor\vtsls\node_modules\jsonc-parser`. Installations containing just a personal `init.lua` can still use the workbench bindings, but need the packaged modules for those editing features.
- **Parsers.** Syntax motions and Tree-sitter text objects require matching Windows parser libraries and text-object queries. Built-in Lua works on the tested Win64 release. In a TSX file, check `:lua =vim.api.nvim_get_runtime_file("parser/tsx.*", true)`. If empty, use the existing parser site or the Windows builder in the Neovim config. For a persistent site, set `NVIM_WORK_SITE` to its parent directory, for example `C:\Users\ejmcpher\AppData\Local\nvim-work-parsers` containing `parser\tsx.dll`, then fully exit and reopen VS Code. Linux parser binaries cannot load into a Windows process. [Windows parser instructions](../docs/LOCALTOOLS.md)
- **Search and project roots.** Space Space / ff and Space / / sg use the nearest package or project marker when the active file is inside a workspace. Space fF / sG use the VS Code workspace. In a nested project the root file picker limits its results to that folder. Space fg uses local Git’s tracked-file list. Both Explorer variants share the open workspace tree. Recent files follow VS Code’s editor history. Space ft opens a shell in the nearest project, fT in the current file’s directory. Ctrl+/ toggles the integrated terminal.
- **Git.** Install Git for Windows or use your existing approved Git and put it on PATH. VS Code’s built-in Git extension supplies SCM, staging, diff views and the graph. First/last hunk, hunk text objects and buffer restore compare the current buffer to the index for tracked files. Restore asks before replacing the buffer, and the result is a normal unsaved edit. Use the diff editor for deleted-only hunks. `Space gD` compares with the local `origin` ref when available. `Space gY` builds a local commit URL for GitHub-compatible remotes. `Space gg` / `gG` launch an existing `lazygit.exe`, reusing the terminal for that directory and the original `tools\lazygit.yml` when present. Use `Space gs` for the built-in alternative.
- **Formatting and language tools.** JS/TS and JSON use VS Code’s built-in language integrations. Open the project folder for cross-file references. Choose **TypeScript: Select TypeScript Version** or use `Space cV` for a project SDK. `Space cf` uses the active document or selection formatter. `Space uf` toggles format-on-save for the profile. `Space uF` controls the Ctrl+S save route for the current buffer. Menu Save and Auto Save use the effective VS Code settings. Your original injected-language Conform pipeline, local offline JSON schemas, Prettier → markdownlint → Markdown TOC chain and ShellCheck/fish hooks require equivalent language extensions or the original terminal workflow.
- **Look and feel.** The Moon palette comes from the installed TokyoNight module. It covers tabs, tree, terminal, cursor line, selections, diagnostics, Git signs, syntax and semantic tokens. Relative numbers, a two-space indent, a right-side minimap, five lines of sticky context, trailing whitespace, smooth scrolling and a moving caret mirror your settings. Markdown and Git commit buffers wrap. The palette is scoped to Dark Modern so you can choose another theme with Space uC. VS Code draws its own status bar, file icons, cursor animation, dashboard and popups. The terminal’s precise lualine sections, Smear trail and floating minimap are different. An optional Nerd Font can be selected through **Settings → Editor: Font Family** if you already use one. The profile has no required font download.

### Add providers where you need them

Open **Extensions** with **Ctrl+Shift+X**, search by the exact ID, and install into the active LazyVim profile. For an offline installation, use **Extensions: Install from VSIX** with a compatible local package. These providers are optional; the profile imports only VSCode Neovim. Use your project’s test provider if it already appears in **Testing**.

| Desired original feature | Windows setup |
|---|---|
| Node test discovery, file/cursor runs, debug and test results | Install `connor4312.nodejs-testing` and have Node on PATH. Open the project containing `package.json` and a native test file such as `example.test.cjs`. Open Testing and refresh. File, nearest and workspace runs depend on discovery. TypeScript tests may need the project’s existing loader or compilation step. [Node test runner](https://marketplace.visualstudio.com/items?itemName=connor4312.nodejs-testing) |
| Prettier for JS/TS, JSON, CSS or Markdown | Install `esbenp.prettier-vscode`. In a file of the desired language run **Format Document With… → Configure Default Formatter → Prettier**. Repeat by language. The extension uses its supported project configuration. [Prettier](https://marketplace.visualstudio.com/items?itemName=esbenp.prettier-vscode) |
| LuaLS features | Install `sumneko.lua`, then open the workspace containing the Lua source. For separate StyLua formatting select your available StyLua formatter under **Format Document With…**. [Lua language server](https://marketplace.visualstudio.com/items?itemName=sumneko.lua) |
| Markdown lint diagnostics | Install `DavidAnson.vscode-markdownlint`. Markdown preview itself is built in. Use Space cp or um and close the preview when done. [markdownlint](https://marketplace.visualstudio.com/items?itemName=DavidAnson.vscode-markdownlint) |
| Spell checking, Tailwind decorations, shell lint, extra snippets | `Space us` offers Code Spell Checker (`streetsidesoftware.code-spell-checker`) if missing. Tailwind projects can use Tailwind CSS IntelliSense (`bradlc.vscode-tailwindcss`). For shell diagnostics use a ShellCheck integration and the local binary. Language snippets appear through VS Code’s snippet providers or **Snippets: Configure Snippets**. The vendored Blink completion menu, friendly-snippets set and custom Markdown triple-backtick insertion are available in terminal Neovim. |

## Check your installation

1. Open two files, click inside one and press **Esc**. **Shift+h/l** cycles files, **Space -** splits below, and **Ctrl+h/j/k/l** changes focus. **Ctrl+w** closes the active tab from Normal or Insert mode. This deliberately takes the original Ctrl+w prefix. Use **Space w** mappings to manage splits.
2. **Space e** focuses the actual file tree. Press **Space e** again with the tree focused to close it. **Space ?** in an editor opens the live Neovim key list. Native workbench bindings are visible in **Preferences: Open Keyboard Shortcuts**.
3. In a scratch TypeScript file, type `const answer = 41;` and press **Esc**. Move to `const` and press **Ctrl+a** to toggle it to `let`. On an ordinary word, `gsaiw'` adds quotes. `gcc` toggles a line comment. Use `yy` then `p` and open yank history with **Space p**.
4. Open a file with a diagnostic and try **Space s D**, then **]e** or **]w**. In a Lua file with two functions, **]f** moves to the next function start. In JS/TS, **Space r L** inserts a marked log for the word and **Space r d/D** removes the next/previous log.
5. **Space uL** switches relative and absolute numbering. If a shortcut misfires, run **Developer: Toggle Keyboard Shortcuts Troubleshooting**, press it once and inspect the matching command and context. Within Neovim, `:verbose nmap <Space>bd` identifies the active mapping. A workspace-level or language-specific preference can override a profile setting.

## Verification and source files

The source inventory used Neovim config revision `d6626d2` and included a tracked TS file with attached Git/LSP, parser-aware languages, and transient dashboard, picker, explorer, replacement, Mason, test and RocketLog views. The editor reference groups repeated keys by mode and provider. The panel reference also records controls that belong to terminal widgets.

The port was exercised on Windows with VS Code 1.149.0, VSCode Neovim 1.20.1 and native Neovim 0.11.6, in a separate user-data directory. Tests verified H/L, Space bd, editor splits, TypeScript comments, surrounds, Dial, TODO motion, Lua Tree-sitter movement, severity-filtered diagnostics, Yanky paste, RocketLog, line-number toggling and all ten primary vendored modules loading. Keyboard-event tests verified Ctrl+W, Ctrl+S in Insert mode and opening/closing the file tree using Space e. Git tests verified the first and last hunk positions and staged one hunk while preserving a second unstaged edit. The screenshot came from that Windows session. The updater was run twice against a Windows profile with comments, trailing commas and independent shortcuts. Provider-specific test execution, every Git action and every key on your physical keyboard were not exercised.

The readable settings and shortcuts are `settings.json` and `keybindings.json`. `navigation.lua` contains the VS Code bridge and `editing.lua` loads the vendored modules. After changing those sources, run `python vscode/build.py` from the repository root to regenerate `LazyVim.code-profile`. End users do not need Python for import or update.
