# Local tools and syntax

## Native Windows parsers

Use Neovim 0.11.6 with parsers built for its CPU architecture and Tree-sitter ABI 13–15. Neovim normally supplies Lua, C, Vim, Vimdoc, Query and Markdown parsers. Check the actual runtime with `:lua =vim.api.nvim_get_runtime_file("parser/lua.*", true)`. For TypeScript use separate libraries exporting `tree_sitter_typescript` and `tree_sitter_tsx`. JavaScript and JSX share `tree_sitter_javascript`. The configuration supplies the pinned highlights, injections, indentation, fold and text-object queries, including inherited ECMAScript and JSX queries.

If your workplace already supplies compatible parser libraries, set `$env:NVIM_WORK_SITE` to their site directory before launching. For example, `C:\Approved tools\site\parser\typescript.dll` belongs to the site `C:\Approved tools\site`. Neovim also recognizes Windows DLLs named with the upstream `.so` suffix. Use one copy of each parser per site. Native Linux ELF libraries work only with the Linux editor.

Alternatively, the generated C sources, scanners, headers and licenses for TypeScript, TSX and JavaScript are included in `vendor/grammars/`. From GitHub use the full **Raw** text for large generated C files. Their file previews may be truncated. The largest file is approximately 8.8 MB. A Windows-targeting C11 compiler with its matching headers and linker is sufficient. The builder accepts a native Clang or MinGW GCC toolchain, or a Visual Studio Developer PowerShell with an up-to-date C11-capable MSVC or clang-cl toolchain. Build manually into your own local application-data directory before launching.

```powershell
.\tools\Build-Parsers.ps1
$env:NVIM_WORK_SITE = Join-Path $env:LOCALAPPDATA 'nvim-work-parsers'
.\tools\Start-Editor.ps1
```

To select a compiler or destination, pass `-Compiler 'C:\Approved tools\bin\clang.exe' -Site 'C:\My editor tools\site'` to the builder and set `NVIM_WORK_SITE` accordingly. A missing parser leaves Vim syntax highlighting and normal editing available. LSP and Blink operate independently. The editor reports a missing core parser once per language per process. For an ABI or query error, check `:messages`, `:lua =vim.treesitter.language.inspect("tsx").abi_version` and `:lua =vim.api.nvim_get_runtime_file("parser/tsx.*", true)`.

## Mason

**Space c m** opens Mason's local package UI. Use Enter to inspect a package, `g?` for help and `q` to close. With an empty isolated data directory, Installed and Available are both empty. To inspect a workplace-approved Mason installation, set `NVIM_WORK_MASON` to the installation root containing `bin` and `packages`. Mason appends this root's `bin` directory to the editor's PATH. Its UI uses existing installation receipts. If this root also has a local catalog and version record under `registries/github/mason-org/mason-registry/`, it reads that snapshot at its recorded version. The `mason-lspconfig` installed-server lookup then maps supported receipt names to server names. Without catalog metadata, Mason's upstream synthesized package entries can show a deprecation marker because the catalog has no matching definition. PATH tools and the staged JavaScript LSP are independent of Mason receipts.

Upstream's UI checks for outdated packages by default. Its other code path calls registry refresh on first open. This config turns off **both** checks, remote metadata providers, system registries, and the managed firewall. The server bridge's normal refresh call returns immediately with `registry_cache.refresh = false`. Its install list is empty and automatic server enabling is off. Installer and update actions are disabled in this profile. The parser plugin supplies runtime queries and indent logic and its installer is never started by a file event.

## Verification

In an isolated editor launched with the approved parsers, run the following command. The test opens temporary TypeScript, TSX, JavaScript and Lua files, exercises `]f` and mapped JSX tag closing, and opens the Mason UI. It reports the actual library resolved for each parser.

```vim
:lua dofile(vim.fn.stdpath("config") .. "/tests/localtools.lua")
```

On Linux, cold empty and separately seeded profiles passed this test with IPv4 and IPv6 socket creation denied. Tracing the parent and children with `strace -f -e trace=network` recorded local Unix sockets and zero Internet-family socket attempts in either run. The empty profile showed zero Mason packages. The seeded test used a copied local LuaLS receipt and an existing catalog in a path with spaces. The panel displayed that one package and the bridge returned one installed server. This verifies receipt discovery separately from launching the language server. TypeScript, TSX and JavaScript were also freshly compiled from the shipped text and the same syntax, navigation and tag-closing tests passed against those libraries. Windows PowerShell 5.1 parsed the builder. Building and loading native Windows parsers require validation on the destination.

Tree-sitter moves use `]` for next and `[` for previous. Lowercase `f`, `c`, `a` select the start of a function, class or argument. Uppercase `F`, `C`, `A` select the corresponding end. The cursor jumps enter the jumplist. Diff windows retain built-in change navigation on `]c` and `[c`.

## Parser inventory

The table covers all 24 reference parsers and the DTD injection used with XML. The grammar column links to each pinned revision. Each Linux binary loaded successfully. All provided highlighter, injection, indentation, fold and text-object queries for each tested language compiled. “Compatible” records a query-compatible library from another grammar revision. Bundled entries refer to the native Neovim 0.11.6 installation. Only TypeScript, TSX, JavaScript and Lua had fixture-level highlighting checks.

| Parser | Grammar | Linux ABI | Linux prerequisite used |
| --- | --- | ---: | --- |
| bash | [20f55fb96635](https://github.com/tree-sitter/tree-sitter-bash/tree/20f55fb9663568f16ebceaac7673d2aa530add46) | 15 | Compatible, staged a06c2e4415 |
| c | [ae19b676b13b](https://github.com/tree-sitter/tree-sitter-c/tree/ae19b676b13bdcc13b7665397e6d9b14975473dd) | 15 | Bundled with Neovim |
| diff | [2520c3f934b3](https://github.com/tree-sitter-grammars/tree-sitter-diff/tree/2520c3f934b3179bb540d23e0ef45f75304b5fed) | 15 | Compatible, staged ada384ac7b |
| html | [73a3947324f6](https://github.com/tree-sitter/tree-sitter-html/tree/73a3947324f6efddf9e17c0ea58d454843590cc0) | 14 | Staged, matching pin |
| javascript | [58404d8cf191](https://github.com/tree-sitter/tree-sitter-javascript/tree/58404d8cf191d69f2674a8fd507bd5776f46cb11) | 15 | Built from shipped source |
| jsdoc | [658d18dcdddb](https://github.com/tree-sitter/tree-sitter-jsdoc/tree/658d18dcdddb75c760363faa4963427a7c6b52db) | 15 | Staged, matching pin |
| json | [001c28d7a298](https://github.com/tree-sitter/tree-sitter-json/tree/001c28d7a29832b06b0e831ec77845553c89b56d) | 14 | Staged, matching pin |
| jsonc | [02b01653c8a1](https://gitlab.com/WhyNotHugo/tree-sitter-jsonc/-/tree/02b01653c8a1c198ae7287d566efa86a135b30d5) | 13 | Built from pinned source |
| lua | [d76023017f74](https://github.com/tree-sitter-grammars/tree-sitter-lua/tree/d76023017f7485eae629cb60d406c7a1ca0f40c9) | 15 | Bundled with Neovim |
| luadoc | [873612aadd3f](https://github.com/tree-sitter-grammars/tree-sitter-luadoc/tree/873612aadd3f684dd4e631bdf42ea8990c57634e) | 15 | Compatible, staged 4d04632a3a |
| luap | [c134aaec6acf](https://github.com/tree-sitter-grammars/tree-sitter-luap/tree/c134aaec6acf4fa95fe4aa0dc9aba3eacdbbe55a) | 14 | Staged, matching pin |
| markdown | [2dfd57f547f0](https://github.com/tree-sitter-grammars/tree-sitter-markdown/tree/2dfd57f547f06ca5631a80f601e129d73fc8e9f0) | 15 | Bundled with Neovim |
| markdown_inline | [2dfd57f547f0](https://github.com/tree-sitter-grammars/tree-sitter-markdown/tree/2dfd57f547f06ca5631a80f601e129d73fc8e9f0) | 15 | Bundled with Neovim |
| printf | [ec4e5674573d](https://github.com/tree-sitter-grammars/tree-sitter-printf/tree/ec4e5674573d5554fccb87a887c97d4aec489da7) | 14 | Staged, matching pin |
| python | [v0.25.0](https://github.com/tree-sitter/tree-sitter-python/tree/v0.25.0) | 15 | Staged, matching pin |
| query | [60e253d3c9d6](https://github.com/tree-sitter-grammars/tree-sitter-query/tree/60e253d3c9d6b1131a0f75c85e4bdcc9a48d5b42) | 15 | Bundled with Neovim |
| regex | [b2ac15e27fce](https://github.com/tree-sitter/tree-sitter-regex/tree/b2ac15e27fce703d2f37a79ccd94a5c0cbe9720b) | 15 | Staged, matching pin |
| toml | [64b56832c2cf](https://github.com/tree-sitter-grammars/tree-sitter-toml/tree/64b56832c2cffe41758f28e05c756a3a98d16f41) | 14 | Staged, matching pin |
| tsx | [75b3874edb2d](https://github.com/tree-sitter/tree-sitter-typescript/tree/75b3874edb2dc714fb1fd77a32013d0f8699989f) | 14 | Built from shipped source |
| typescript | [75b3874edb2d](https://github.com/tree-sitter/tree-sitter-typescript/tree/75b3874edb2dc714fb1fd77a32013d0f8699989f) | 14 | Built from shipped source |
| vim | [3dd4747082d1](https://github.com/tree-sitter-grammars/tree-sitter-vim/tree/3dd4747082d1b717b8978211c06ef7b6cd16125b) | 15 | Bundled with Neovim |
| vimdoc | [ffa29e863738](https://github.com/neovim/tree-sitter-vimdoc/tree/ffa29e863738adfc1496717c4acb7aae92a80ed4) | 15 | Bundled with Neovim |
| xml | [863dbc381f44](https://github.com/tree-sitter-grammars/tree-sitter-xml/tree/863dbc381f44f6c136a399e684383b977bb2beaa) | 14 | Compatible, staged 5000ae8f22 |
| yaml | [7708026449be](https://github.com/tree-sitter-grammars/tree-sitter-yaml/tree/7708026449bed86239b1cd5bce6e3c34dbca6415) | 15 | Compatible, staged a1c4812a73 |
| dtd | [863dbc381f44](https://github.com/tree-sitter-grammars/tree-sitter-xml/tree/863dbc381f44f6c136a399e684383b977bb2beaa) | 14 | Compatible, staged 5000ae8f22 |
