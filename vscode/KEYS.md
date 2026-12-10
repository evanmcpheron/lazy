# Neovim to VS Code key reference

Read <code>&lt;Space&gt;ff</code> as three consecutive keys. Modes are Normal (n), Visual (x), operator-pending (o), Insert (i), command-line (c), Select (s) and terminal (t). Uppercase letters mean Shift.

The inventory includes active global mappings, five filetypes, parser-aware buffers and a tracked TypeScript file with Git and LSP attached. A key can have different actions by mode and provider. Internal Plug targets and WhichKey prefix hooks are implementation details. See [contextual shortcuts](PANELS.md) for widget keys.

## Editing, motions and modifier keys

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&quot;</code> | c | global | Closeopen action for &#x27;&quot;&quot;&#x27; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>&quot;</code> | i | global | Pair &quot;&quot; | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>#</code> | x | global | :help v_#-default | :help v_#-default |
| <code>%</code> | n | global | &lt;Plug&gt;(MatchitNormalForward) | Embedded Neovim or extension mapping. |
| <code>%</code> | o | global | &lt;Plug&gt;(MatchitOperationForward) | Embedded Neovim or extension mapping. |
| <code>%</code> | x | global | &lt;Plug&gt;(MatchitVisualForward) | Embedded Neovim or extension mapping. |
| <code>&amp;</code> | n | global | :help &amp;-default | :help &amp;-default |
| <code>&#x27;</code> | c | global | Closeopen action for &quot;&#x27;&#x27;&quot; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>&#x27;</code> | i | global | Pair &#x27;&#x27; | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>(</code> | c | global | Open action for &quot;()&quot; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>(</code> | i | global | Pair () | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>)</code> | c, i | global | Close action for &quot;()&quot; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>*</code> | x | global | :help v_star-default | :help v_star-default |
| <code>,</code> | n, o, x | global | Character jump / repeat | Embedded Neovim or extension mapping. |
| <code>;</code> | n, o, x | global | Character jump / repeat | Embedded Neovim or extension mapping. |
| <code>&lt;</code> | x | global | Indent left | Indent left and reselect |
| <code>&lt;BS&gt;</code> | c, i | global | MiniPairs &lt;BS&gt; | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>&lt;C-/&gt;</code> | n, t | global | Terminal (root) | Toggle integrated terminal |
| <code>&lt;C-A&gt;</code> | n, x | global | increment | increment |
| <code>&lt;C-B&gt;</code> | i, n, s | global | Scroll LSP documentation | Scroll a visible hover up or use ordinary mode behavior |
| <code>&lt;C-Down&gt;</code> | n | global | Resize window down | Decrease pane height |
| <code>&lt;C-F&gt;</code> | i, n, s | global | Scroll LSP documentation | Scroll a visible hover down or use ordinary mode behavior |
| <code>&lt;C-H&gt;</code> | n | global | Focus left window | Focus left pane |
| <code>&lt;C-J&gt;</code> | n | global | Focus lower window | Focus pane below |
| <code>&lt;C-K&gt;</code> | i | file or language | Signature help | VS Code parameter hints |
| <code>&lt;C-K&gt;</code> | n | global | Focus upper window | Focus pane above |
| <code>&lt;C-L&gt;</code> | n | global | Focus right window | Focus right pane |
| <code>&lt;C-Left&gt;</code> | n | global | Resize window left | Decrease pane width |
| <code>&lt;C-Right&gt;</code> | n | global | Resize window right | Increase pane width |
| <code>&lt;C-S&gt;</code> | i, n, s, x | global | Save file | Save and return to Normal mode |
| <code>&lt;C-S&gt;</code> | c | global | Toggle Flash search | Flash search toggle if forwarded by the command-line widget. |
| <code>&lt;C-U&gt;</code> | i | global | :help i_CTRL-U-default | :help i_CTRL-U-default |
| <code>&lt;C-Up&gt;</code> | n | global | Resize window up | Increase pane height |
| <code>&lt;C-W&gt;</code> | i | global | :help i_CTRL-W-default | Ctrl+W closes the current tab by request. |
| <code>&lt;C-W&gt;&lt;C-D&gt;</code> | n | global | Show diagnostics under the cursor | Ctrl+W closes the tab by request. Use Space c d for line diagnostics. |
| <code>&lt;C-W&gt;d</code> | n | global | Show diagnostics under the cursor | Ctrl+W closes the tab by request. Use Space c d for line diagnostics. |
| <code>&lt;C-X&gt;</code> | n, x | global | decrement | decrement |
| <code>&lt;C-_&gt;</code> | n, t | global | Terminal (root) | Toggle integrated terminal |
| <code>&lt;CR&gt;</code> | i | global | MiniPairs &lt;CR&gt; | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>&lt;Esc&gt;</code> | n | global | Clear search highlighting | Clear search highlight |
| <code>&lt;M-j&gt;</code> | n | global | Move line down | Move line or selection down |
| <code>&lt;M-j&gt;</code> | x | global | Move selection down | Move line or selection down |
| <code>&lt;M-k&gt;</code> | n | global | Move line up | Move line or selection up |
| <code>&lt;M-k&gt;</code> | x | global | Move selection up | Move line or selection up |
| <code>&lt;P</code> | n | global | Yanky PutIndentBeforeShiftLeft | Yanky PutIndentBeforeShiftLeft |
| <code>&lt;S-CR&gt;</code> | c | global | Redirect command output | Display Ex command output |
| <code>&lt;S-Tab&gt;</code> | i, s | global | vim.snippet.jump if active, otherwise &lt;S-Tab&gt; | VS Code snippet next/previous field when active. |
| <code>&lt;Tab&gt;</code> | i, s | global | vim.snippet.jump if active, otherwise &lt;Tab&gt; | VS Code snippet next/previous field when active. |
| <code>&lt;p</code> | n | global | Yanky PutIndentAfterShiftLeft | Yanky PutIndentAfterShiftLeft |
| <code>=P</code> | n | global | Yanky PutBeforeFilter | Yanky PutBeforeFilter |
| <code>=p</code> | n | global | Yanky PutAfterFilter | Yanky PutAfterFilter |
| <code>&gt;</code> | i | file or language | Auto-close tag | VS Code language auto-closing tags and linked editing. |
| <code>&gt;</code> | x | global | Indent right | Indent right and reselect |
| <code>&gt;P</code> | n | global | Yanky PutIndentBeforeShiftRight | Yanky PutIndentBeforeShiftRight |
| <code>&gt;p</code> | n | global | Yanky PutIndentAfterShiftRight | Yanky PutIndentAfterShiftRight |
| <code>@</code> | x | global | :help v_@-default | :help v_@-default |
| <code>F</code> | n, o, x | global | Character jump / repeat | Embedded Neovim or extension mapping. |
| <code>H</code> | n | global | Previous buffer | Previous editor |
| <code>K</code> | n | file or language | Hover documentation | Show hover and line diagnostics |
| <code>L</code> | n | global | Next buffer | Next editor |
| <code>N</code> | n, o, x | global | Previous search result | Previous search result |
| <code>P</code> | n, x | global | Yanky PutBefore | Yanky PutBefore |
| <code>Q</code> | x | global | :help v_Q-default | :help v_Q-default |
| <code>R</code> | o, x | global | Tree-sitter search | Flash syntax search |
| <code>S</code> | n, o, x | global | Flash Tree-sitter | Flash syntax node |
| <code>T</code> | n, o, x | global | Character jump / repeat | Embedded Neovim or extension mapping. |
| <code>Y</code> | n | global | :help Y-default | :help Y-default |
| <code>[</code> | c | global | Open action for &quot;[]&quot; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>[</code> | i | global | Pair [] | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>[%</code> | n | global | &lt;Plug&gt;(MatchitNormalMultiBackward) | Embedded Neovim or extension mapping. |
| <code>[%</code> | o | global | &lt;Plug&gt;(MatchitOperationMultiBackward) | Embedded Neovim or extension mapping. |
| <code>[%</code> | x | global | &lt;Plug&gt;(MatchitVisualMultiBackward) | Embedded Neovim or extension mapping. |
| <code>[&lt;C-L&gt;</code> | n | global | :lpfile | :lpfile |
| <code>[&lt;C-Q&gt;</code> | n | global | :cpfile | :cpfile |
| <code>[&lt;C-T&gt;</code> | n | global |  :ptprevious |  :ptprevious |
| <code>[&lt;Space&gt;</code> | n | global | Add empty line above cursor | Add empty line above cursor |
| <code>[A</code> | n | global | :rewind | :rewind |
| <code>[B</code> | n | global | Move buffer left | Move tab left |
| <code>[D</code> | n | global | Jump to the first diagnostic in the current buffer | Neovim diagnostic list. Use [d / ]d or Space s D for VS Code diagnostics. |
| <code>[H</code> | n | Git | First hunk | Jump to first Git hunk |
| <code>[L</code> | n | global | :lrewind | :lrewind |
| <code>[P</code> | n | global | Yanky PutIndentBeforeLinewise | Yanky PutIndentBeforeLinewise |
| <code>[Q</code> | n | global | :crewind | :crewind |
| <code>[T</code> | n | global | :trewind | :trewind |
| <code>[[</code> | x | Markdown | Move selection to a Markdown heading | Uses the filetype runtime when present. Space ss opens the document outline. |
| <code>[[</code> | n | file or language | Jump to previous section | Previous highlighted reference |
| <code>[[</code> | n | file or language | Previous reference | Previous highlighted reference |
| <code>[a</code> | n | global | :previous | :previous |
| <code>[b</code> | n | global | Previous buffer | Previous editor |
| <code>[d</code> | n | global | Previous diagnostic | Previous problem in file |
| <code>[e</code> | n | global | Previous error | Previous error |
| <code>[h</code> | n | Git | Prev hunk | Previous change |
| <code>[l</code> | n | global | :lprevious | :lprevious |
| <code>[p</code> | n | global | Yanky PutIndentBeforeLinewise | Yanky PutIndentBeforeLinewise |
| <code>[q</code> | n | global | Previous quickfix | Previous problem across files |
| <code>[t</code> | n | global | Previous TODO | Jump to TODO in this buffer |
| <code>[w</code> | n | global | Previous warning | Previous warning |
| <code>[y</code> | n | global | Yanky CycleForward | Yanky CycleForward |
| <code>]</code> | c, i | global | Close action for &quot;[]&quot; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>]%</code> | n | global | &lt;Plug&gt;(MatchitNormalMultiForward) | Embedded Neovim or extension mapping. |
| <code>]%</code> | o | global | &lt;Plug&gt;(MatchitOperationMultiForward) | Embedded Neovim or extension mapping. |
| <code>]%</code> | x | global | &lt;Plug&gt;(MatchitVisualMultiForward) | Embedded Neovim or extension mapping. |
| <code>]&lt;C-L&gt;</code> | n | global | :lnfile | :lnfile |
| <code>]&lt;C-Q&gt;</code> | n | global | :cnfile | :cnfile |
| <code>]&lt;C-T&gt;</code> | n | global | :ptnext | :ptnext |
| <code>]&lt;Space&gt;</code> | n | global | Add empty line below cursor | Add empty line below cursor |
| <code>]A</code> | n | global | :last | :last |
| <code>]B</code> | n | global | Move buffer right | Move tab right |
| <code>]D</code> | n | global | Jump to the last diagnostic in the current buffer | Neovim diagnostic list. Use [d / ]d or Space s D for VS Code diagnostics. |
| <code>]H</code> | n | Git | Last hunk | Jump to last Git hunk |
| <code>]L</code> | n | global | :llast | :llast |
| <code>]P</code> | n | global | Yanky PutIndentAfterLinewise | Yanky PutIndentAfterLinewise |
| <code>]Q</code> | n | global | :clast | :clast |
| <code>]T</code> | n | global | :tlast | :tlast |
| <code>]]</code> | x | Markdown | Move selection to a Markdown heading | Uses the filetype runtime when present. Space ss opens the document outline. |
| <code>]]</code> | n | file or language | Jump to next section | Next highlighted reference |
| <code>]]</code> | n | file or language | Next reference | Next highlighted reference |
| <code>]a</code> | n | global | :next | :next |
| <code>]b</code> | n | global | Next buffer | Next editor |
| <code>]d</code> | n | global | Next diagnostic | Next problem in file |
| <code>]e</code> | n | global | Next error | Next error |
| <code>]h</code> | n | Git | Next hunk | Next change |
| <code>]l</code> | n | global | :lnext | :lnext |
| <code>]p</code> | n | global | Yanky PutIndentAfterLinewise | Yanky PutIndentAfterLinewise |
| <code>]q</code> | n | global | Next quickfix | Next problem across files |
| <code>]t</code> | n | global | Next TODO | Jump to TODO in this buffer |
| <code>]w</code> | n | global | Next warning | Next warning |
| <code>]y</code> | n | global | Yanky CycleBackward | Yanky CycleBackward |
| <code>`</code> | c | global | Closeopen action for &quot;``&quot; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>`</code> | i | global | Pair `` | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>a</code> | o, x | global | Around textobject | Around textobject |
| <code>a%</code> | x | global | &lt;Plug&gt;(MatchitVisualTextObject) | Embedded Neovim or extension mapping. |
| <code>al</code> | o, x | global | Around last textobject | Around last textobject |
| <code>an</code> | o, x | global | Around next textobject | Around next textobject |
| <code>f</code> | n, o, x | global | Character jump / repeat | Embedded Neovim or extension mapping. |
| <code>g%</code> | n | global | &lt;Plug&gt;(MatchitNormalBackward) | Embedded Neovim or extension mapping. |
| <code>g%</code> | o | global | &lt;Plug&gt;(MatchitOperationBackward) | Embedded Neovim or extension mapping. |
| <code>g%</code> | x | global | &lt;Plug&gt;(MatchitVisualBackward) | Embedded Neovim or extension mapping. |
| <code>g&lt;C-A&gt;</code> | n, x | global | Sequential increment | Sequential increment |
| <code>g&lt;C-X&gt;</code> | n, x | global | Sequential decrement | Sequential decrement |
| <code>gD</code> | n | file or language | Go to declaration | Go to source definition (JS/TS) or declaration |
| <code>gD</code> | n | file or language | Go to source definition | Go to source definition (JS/TS) or declaration |
| <code>gI</code> | n | file or language | Go to implementation | Go to implementation |
| <code>gK</code> | n | file or language | Signature help | Show signature help |
| <code>gO</code> | n | file or language | Show an Outline of the current buffer | Document symbols |
| <code>gO</code> | n | global | vim.lsp.buf.document_symbol() | Document symbols |
| <code>gP</code> | n, x | global | Yanky GPutBefore | Yanky GPutBefore |
| <code>gR</code> | n | file or language | File references | Find TS/JS file references |
| <code>g[</code> | n, o, x | global | Move to left &quot;around&quot; | Move to left &quot;around&quot; |
| <code>g]</code> | n, o, x | global | Move to right &quot;around&quot; | Move to right &quot;around&quot; |
| <code>gb</code> | n | global | Comment toggle blockwise | Comment toggle blockwise |
| <code>gb</code> | x | global | Comment toggle blockwise (visual) | Comment toggle blockwise (visual) |
| <code>gbc</code> | n | global | Comment toggle current block | Comment toggle current block |
| <code>gc</code> | o | global | Comment textobject | Comment textobject |
| <code>gc</code> | n | global | Comment toggle linewise | Comment toggle linewise |
| <code>gc</code> | x | global | Comment toggle linewise (visual) | Comment toggle linewise (visual) |
| <code>gcO</code> | n | global | Comment insert above | Comment insert above |
| <code>gcc</code> | n | global | Comment toggle current line | Comment toggle current line |
| <code>gcl</code> | n | global | Comment insert end of line | Comment insert end of line |
| <code>gco</code> | n | global | Comment insert below | Comment insert below |
| <code>gd</code> | n | file or language | Go to definition | Go to definition |
| <code>gp</code> | n, x | global | Yanky GPutAfter | Yanky GPutAfter |
| <code>gr</code> | n | file or language | References | Find references |
| <code>gra</code> | n, x | global | vim.lsp.buf.code_action() | Code actions |
| <code>gri</code> | n | global | vim.lsp.buf.implementation() | Go to implementation |
| <code>grn</code> | n | global | vim.lsp.buf.rename() | Rename symbol |
| <code>grr</code> | n | global | vim.lsp.buf.references() | Find references |
| <code>grt</code> | n | global | vim.lsp.buf.type_definition() | Go to type definition |
| <code>gsF</code> | n, o, x | global | Find left surrounding | Find left surrounding |
| <code>gsFl</code> | n, o, x | global | Find previous left surrounding | Find previous left surrounding |
| <code>gsFn</code> | n, o, x | global | Find next left surrounding | Find next left surrounding |
| <code>gsa</code> | n | global | Add surrounding | Add surrounding |
| <code>gsa</code> | x | global | Add surrounding to selection | Add surrounding to selection |
| <code>gsd</code> | n | global | Delete surrounding | Delete surrounding |
| <code>gsdl</code> | n | global | Delete previous surrounding | Delete previous surrounding |
| <code>gsdn</code> | n | global | Delete next surrounding | Delete next surrounding |
| <code>gsf</code> | n, o, x | global | Find right surrounding | Find right surrounding |
| <code>gsfl</code> | n, o, x | global | Find previous right surrounding | Find previous right surrounding |
| <code>gsfn</code> | n, o, x | global | Find next right surrounding | Find next right surrounding |
| <code>gsh</code> | n | global | Highlight surrounding | Highlight surrounding |
| <code>gshl</code> | n | global | Highlight previous surrounding | Highlight previous surrounding |
| <code>gshn</code> | n | global | Highlight next surrounding | Highlight next surrounding |
| <code>gsn</code> | n | global | Set surround search range | Set surround search range |
| <code>gsr</code> | n | global | Replace surrounding | Replace surrounding |
| <code>gsrl</code> | n | global | Replace previous surrounding | Replace previous surrounding |
| <code>gsrn</code> | n | global | Replace next surrounding | Replace next surrounding |
| <code>gx</code> | n, x | global | Opens filepath or URI under cursor with the system handler (file explorer, web browser, …) | Opens filepath or URI under cursor with the system handler (file explorer, web browser, …) |
| <code>gy</code> | n | file or language | Go to type definition | Go to type definition |
| <code>i</code> | o, x | global | Inside textobject | Inside textobject |
| <code>ih</code> | o, x | Git | Git hunk | Select current Git hunk |
| <code>il</code> | o, x | global | Inside last textobject | Inside last textobject |
| <code>in</code> | o, x | global | Inside next textobject | Inside next textobject |
| <code>j</code> | n, x | global | Move by display line | Move by display line |
| <code>k</code> | n, x | global | Move by display line | Move by display line |
| <code>n</code> | n, o, x | global | Next search result | Next search result |
| <code>p</code> | n, x | global | Yanky PutAfter | Yanky PutAfter |
| <code>r</code> | o | global | Remote Flash | Remote Flash |
| <code>s</code> | n, o, x | global | Flash | Flash jump |
| <code>t</code> | n, o, x | global | Character jump / repeat | Embedded Neovim or extension mapping. |
| <code>y</code> | n, x | global | Yanky Yank | Yanky Yank |
| <code>{</code> | c | global | Open action for &quot;{}&quot; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>{</code> | i | global | Pair {} | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |
| <code>}</code> | c, i | global | Close action for &quot;{}&quot; pair | VS Code language pairing and Enter in Insert mode; Mini Pairs in command-line mode. |

## Space · Buffers

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;bD</code> | n | global | Delete buffer and window | Close current tab |
| <code>&lt;Space&gt;bP</code> | n | global | Close unpinned buffers | Close unpinned tabs in group |
| <code>&lt;Space&gt;bb</code> | n | global | Other buffer | Alternate editor |
| <code>&lt;Space&gt;bd</code> | n | global | Delete buffer | Close current tab |
| <code>&lt;Space&gt;bl</code> | n | global | Close buffers to the left | Close tabs to left |
| <code>&lt;Space&gt;bo</code> | n | global | Delete other buffers | Close other tabs in group |
| <code>&lt;Space&gt;bp</code> | n | global | Toggle pin | Toggle pinned tab |
| <code>&lt;Space&gt;br</code> | n | global | Close buffers to the right | Close tabs to right |

## Space · Code

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;cA</code> | n | file or language | Source actions | Source actions |
| <code>&lt;Space&gt;cD</code> | n | file or language | Fix diagnostics | source.fixAll.ts |
| <code>&lt;Space&gt;cF</code> | n, x | global | Format injected language | Format selection. Embedded-language formatting depends on the provider. |
| <code>&lt;Space&gt;cM</code> | n | file or language | Add missing imports | source.addMissingImports.ts |
| <code>&lt;Space&gt;cR</code> | n | file or language | Rename file | Rename current file in Explorer |
| <code>&lt;Space&gt;cS</code> | n | global | LSP references and definitions | Peek references |
| <code>&lt;Space&gt;cV</code> | n | file or language | Select TypeScript SDK | Select TypeScript SDK |
| <code>&lt;Space&gt;ca</code> | n, x | file or language | Code action | Code actions |
| <code>&lt;Space&gt;cd</code> | n | global | Line diagnostics | Show hover and line diagnostics |
| <code>&lt;Space&gt;cf</code> | n, x | global | Format buffer or selection | Format document |
| <code>&lt;Space&gt;cl</code> | n | file or language | LSP information | Inspect running extensions and language providers |
| <code>&lt;Space&gt;cm</code> | n | global | Mason (local tools) | Installed extensions |
| <code>&lt;Space&gt;co</code> | n | file or language | Organize imports | Organize imports |
| <code>&lt;Space&gt;cp</code> | n | file or language | Browser Markdown preview | Open Markdown preview beside source |
| <code>&lt;Space&gt;cr</code> | n | file or language | Rename symbol with preview | Rename symbol |
| <code>&lt;Space&gt;cs</code> | n | global | Symbols | Document symbols |
| <code>&lt;Space&gt;cu</code> | n | file or language | Remove unused declarations | source.removeUnused.ts |

## Space · Files

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;fB</code> | n | global | All buffers | Open editors |
| <code>&lt;Space&gt;fE</code> | n | global | Explorer (cwd) | Open workspace tree; VS Code shares this tree for both variants. |
| <code>&lt;Space&gt;fF</code> | n | global | Find files (cwd) | Find workspace files |
| <code>&lt;Space&gt;fR</code> | n | global | Recent files (cwd) | Quick Open with recent files first |
| <code>&lt;Space&gt;fT</code> | n | global | Terminal (cwd) | Shell in file directory |
| <code>&lt;Space&gt;fb</code> | n | global | Buffers | Open editors |
| <code>&lt;Space&gt;fc</code> | n | global | Find config file | Find file in Neovim configuration |
| <code>&lt;Space&gt;fe</code> | n | global | Explorer (root) | Open or focus file tree |
| <code>&lt;Space&gt;ff</code> | n | global | Find files (root) | Find files in nearest project |
| <code>&lt;Space&gt;fg</code> | n | global | Git files | Find tracked Git files |
| <code>&lt;Space&gt;fn</code> | n | global | New file | New untitled editor |
| <code>&lt;Space&gt;fp</code> | n | global | Projects | Open a recent project or workspace |
| <code>&lt;Space&gt;fr</code> | n | global | Recent files | Quick Open with recent files first |
| <code>&lt;Space&gt;ft</code> | n | global | Terminal (root) | Shell in nearest project |

## Space · Git

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;gD</code> | n | global | Git diff (origin) | Pick a diff against the local origin ref |
| <code>&lt;Space&gt;gG</code> | n | global | Lazygit (cwd) | Lazygit in file directory |
| <code>&lt;Space&gt;gL</code> | n | global | Git history (cwd) | Git graph; select commits or refs to compare |
| <code>&lt;Space&gt;gS</code> | n | global | Git stash | View stash |
| <code>&lt;Space&gt;gY</code> | n, x | global | Copy Git URL | Copy a commit-pinned web link using a GitHub-compatible /blob/ remote. |
| <code>&lt;Space&gt;gb</code> | n | global | Line history | Open file timeline; the original filters by the current line. |
| <code>&lt;Space&gt;gd</code> | n | global | Git diff (hunks) | Open file diff |
| <code>&lt;Space&gt;gf</code> | n | global | File history | File timeline and local history |
| <code>&lt;Space&gt;gg</code> | n | global | Lazygit (worktree) | Lazygit in worktree |
| <code>&lt;Space&gt;ghB</code> | n | Git | Blame buffer | Open file timeline. Use terminal Neovim for the whole-file blame buffer. |
| <code>&lt;Space&gt;ghD</code> | n | Git | Diff previous commit | Compare file with previous commit |
| <code>&lt;Space&gt;ghR</code> | n | Git | Reset buffer | Restore buffer from Git index |
| <code>&lt;Space&gt;ghS</code> | n | Git | Stage buffer | Stage current file |
| <code>&lt;Space&gt;ghb</code> | n | Git | Blame line | Toggle current-line blame |
| <code>&lt;Space&gt;ghd</code> | n | Git | Diff index | Open file diff |
| <code>&lt;Space&gt;ghp</code> | n | Git | Preview hunk inline | Open inline change peek |
| <code>&lt;Space&gt;ghr</code> | n, x | Git | Reset hunk | Revert cursor hunk in Normal mode or selected lines in Visual. Deleted-only hunks use the diff editor. |
| <code>&lt;Space&gt;ghs</code> | n, x | Git | Stage hunk | Stage cursor hunk in Normal mode or selected lines in Visual. Deleted-only hunks use the diff editor. |
| <code>&lt;Space&gt;ghu</code> | n | Git | Undo stage hunk | Unstage selected lines in staged diff |
| <code>&lt;Space&gt;gl</code> | n | global | Git history | Git graph; select commits or refs to compare |
| <code>&lt;Space&gt;gs</code> | n | global | Git status | Source Control |

## Space · Interface

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;uC</code> | n | global | Colorschemes | Select color theme |
| <code>&lt;Space&gt;uD</code> | n | global | Toggle Dimming | Toggle dimming of unused symbols; inactive-scope dimming is terminal-only. |
| <code>&lt;Space&gt;uF</code> | n | global | Toggle Autoformat (buffer) | Toggle formatting on Ctrl+S for this file. Other save routes use VS Code settings. |
| <code>&lt;Space&gt;uG</code> | n | global | Toggle Git signs | Toggle SCM gutter marks |
| <code>&lt;Space&gt;uI</code> | n | global | Inspect syntax tree | Inspect token scopes. Use terminal :InspectTree for the tree viewer. |
| <code>&lt;Space&gt;uL</code> | n | global | Toggle relativenumber | Relative / absolute numbers |
| <code>&lt;Space&gt;uS</code> | n | global | Toggle Smooth Scroll | Toggle smooth scrolling |
| <code>&lt;Space&gt;uT</code> | n | global | Toggle Treesitter Highlight | Toggle semantic tokens. TextMate syntax remains available. |
| <code>&lt;Space&gt;ua</code> | n | global | Toggle Animations | Toggle caret animation |
| <code>&lt;Space&gt;ub</code> | n | global | Toggle background | Select color theme |
| <code>&lt;Space&gt;uc</code> | n | global | Toggle conceallevel | Show/hide control characters. Markdown concealment uses preview. |
| <code>&lt;Space&gt;ud</code> | n | global | Toggle Diagnostics | Toggle diagnostic decorations |
| <code>&lt;Space&gt;uf</code> | n | global | Toggle Autoformat (global) | Toggle format on save for profile |
| <code>&lt;Space&gt;ug</code> | n | global | Toggle Indent Guides | Toggle indent guides |
| <code>&lt;Space&gt;uh</code> | n | global | Toggle Inlay Hints | Toggle inlay hints |
| <code>&lt;Space&gt;ui</code> | n | global | Inspect position | Inspect syntax token and scopes |
| <code>&lt;Space&gt;ul</code> | n | global | Toggle Line Numbers | Hide / show line numbers |
| <code>&lt;Space&gt;um</code> | n | global | Toggle Render Markdown | Open Markdown preview beside the source. Close the preview with Close Editor. |
| <code>&lt;Space&gt;un</code> | n | global | Dismiss notifications | Dismiss notifications |
| <code>&lt;Space&gt;up</code> | n | global | Toggle Auto pairs | Toggle bracket pairing. Quotes have a separate VS Code setting. |
| <code>&lt;Space&gt;ur</code> | n | global | Redraw and update diff | Clear search and redraw |
| <code>&lt;Space&gt;us</code> | n | global | Toggle spell | Toggle spelling (Code Spell Checker extension) |
| <code>&lt;Space&gt;uw</code> | n | global | Toggle wrap | Toggle word wrap |

## Space · Lists

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;xL</code> | n | global | Location list (Trouble) | Workspace Problems |
| <code>&lt;Space&gt;xQ</code> | n | global | Quickfix list (Trouble) | Workspace Problems |
| <code>&lt;Space&gt;xT</code> | n | global | TODO and FIXME list | Search TODO and FIXME |
| <code>&lt;Space&gt;xX</code> | n | global | Buffer diagnostics | Pick diagnostics for current file |
| <code>&lt;Space&gt;xl</code> | n | global | Location list | Workspace Problems |
| <code>&lt;Space&gt;xq</code> | n | global | Quickfix list | Workspace Problems |
| <code>&lt;Space&gt;xt</code> | n | global | TODO list | Search TODO annotations |
| <code>&lt;Space&gt;xx</code> | n | global | Diagnostics | Workspace Problems |

## Space · Notifications and minimap

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;n</code> | n | global | Notification history | Notifications. Wait for the leader timeout because this also prefixes minimap shortcuts. |
| <code>&lt;Space&gt;nbc</code> | n | global | Disable buf minimap | Set minimap off |
| <code>&lt;Space&gt;nbo</code> | n | global | Enable buf minimap | Set minimap on |
| <code>&lt;Space&gt;nbr</code> | n | global | Refresh buf minimap | Refresh editor display |
| <code>&lt;Space&gt;nbt</code> | n | global | Toggle buf minimap | Toggle minimap (profile) |
| <code>&lt;Space&gt;nc</code> | n | global | Disable global minimap | Set minimap off |
| <code>&lt;Space&gt;nf</code> | n | global | Focus minimap | Go to Line. Minimap keyboard focus is unavailable. |
| <code>&lt;Space&gt;nm</code> | n | global | Toggle global minimap | Toggle minimap (profile) |
| <code>&lt;Space&gt;no</code> | n | global | Enable global minimap | Set minimap on |
| <code>&lt;Space&gt;nr</code> | n | global | Refresh global minimap | Refresh editor display |
| <code>&lt;Space&gt;ns</code> | n | global | ToggleFocus minimap | Go to Line. The minimap supports mouse navigation. |
| <code>&lt;Space&gt;ntc</code> | n | global | Disable tab minimap | Set minimap off |
| <code>&lt;Space&gt;nto</code> | n | global | Enable tab minimap | Set minimap on |
| <code>&lt;Space&gt;ntr</code> | n | global | Refresh tab minimap | Refresh editor display |
| <code>&lt;Space&gt;ntt</code> | n | global | Toggle tab minimap | Toggle minimap (profile) |
| <code>&lt;Space&gt;nu</code> | n | global | Unfocus minimap | Return to editor |
| <code>&lt;Space&gt;nwc</code> | n | global | Disable win minimap | Set minimap off |
| <code>&lt;Space&gt;nwo</code> | n | global | Enable win minimap | Set minimap on |
| <code>&lt;Space&gt;nwr</code> | n | global | Refresh win minimap | Refresh editor display |
| <code>&lt;Space&gt;nwt</code> | n | global | Toggle win minimap | Toggle minimap (profile) |

## Space · Other

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;,</code> | n | global | Buffers | Open editors |
| <code>&lt;Space&gt;-</code> | n | global | Split window below | Split below |
| <code>&lt;Space&gt;.</code> | n | global | Toggle scratch buffer | New untitled editor |
| <code>&lt;Space&gt;/</code> | n | global | Grep (root) | Search nearest project |
| <code>&lt;Space&gt;:</code> | n | global | Command history | Command history |
| <code>&lt;Space&gt;&lt;Space&gt;</code> | n | global | Find files (root) | Find files in nearest project |
| <code>&lt;Space&gt;&lt;Tab&gt;&lt;Tab&gt;</code> | n | global | tabnew | New editor group on right |
| <code>&lt;Space&gt;&lt;Tab&gt;[</code> | n | global | tabprevious | Previous group |
| <code>&lt;Space&gt;&lt;Tab&gt;]</code> | n | global | tabnext | Next group |
| <code>&lt;Space&gt;&lt;Tab&gt;d</code> | n | global | tabclose | Close group |
| <code>&lt;Space&gt;&lt;Tab&gt;f</code> | n | global | tabfirst | First group |
| <code>&lt;Space&gt;&lt;Tab&gt;l</code> | n | global | tablast | Last group |
| <code>&lt;Space&gt;&lt;Tab&gt;o</code> | n | global | tabonly | Keep one group and retain open files |
| <code>&lt;Space&gt;?</code> | n | global | Buffer-local keymaps | Browse active Neovim mappings and their descriptions in a Quick Pick. |
| <code>&lt;Space&gt;E</code> | n | global | Explorer (cwd) | Open workspace tree. Explorer roots are the open workspace folders. |
| <code>&lt;Space&gt;S</code> | n | global | Select scratch buffer | Select an open editor, including scratch files |
| <code>&lt;Space&gt;Z</code> | n | global | Toggle Zoom Mode | Maximize or restore group |
| <code>&lt;Space&gt;`</code> | n | global | Other buffer | Alternate editor |
| <code>&lt;Space&gt;e</code> | n | global | Explorer (root) | Open or focus file tree |
| <code>&lt;Space&gt;l</code> | n | global | Local packages | Browse installed Neovim packages |
| <code>&lt;Space&gt;p</code> | n, x | global | Yank history | Pick from yank ring |
| <code>&lt;Space&gt;z</code> | n | global | Toggle Zen Mode | Toggle Zen Mode |
| <code>&lt;Space&gt;&#124;</code> | n | global | Split window right | Split right |

## Space · Profiling

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;dph</code> | n | global | Toggle Profiler Highlights | Inspect running extensions and profiling. No profiler heatmap overlay. |
| <code>&lt;Space&gt;dpp</code> | n | global | Toggle Profiler | Start extension-host CPU profiling. Stop in the Command Palette. |
| <code>&lt;Space&gt;dps</code> | n | global | Profiler scratch buffer | New scratch editor; no profiling instrumentation. |

## Space · RocketLog

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;rD</code> | n | global | Delete RocketLog above | Delete RocketLog above |
| <code>&lt;Space&gt;rE</code> | n | global | Rocket error log word under cursor | Rocket error log word under cursor |
| <code>&lt;Space&gt;rI</code> | n | global | Rocket info log word under cursor | Rocket info log word under cursor |
| <code>&lt;Space&gt;rL</code> | n | global | Rocket log word under cursor | Rocket log word under cursor |
| <code>&lt;Space&gt;rW</code> | n | global | Rocket warn log word under cursor | Rocket warn log word under cursor |
| <code>&lt;Space&gt;ra</code> | n | global | Delete all RocketLogs in buffer | Delete all RocketLogs in buffer |
| <code>&lt;Space&gt;rd</code> | n | global | Delete next RocketLog below | Delete next RocketLog below |
| <code>&lt;Space&gt;re</code> | n | global | Rocket error log motions (motion/textobject) | Rocket error log motions (motion/textobject) |
| <code>&lt;Space&gt;rf</code> | n | global | Find RocketLog entries | Find RocketLog markers. |
| <code>&lt;Space&gt;ri</code> | n | global | Rocket info log motions (motion/textobject) | Rocket info log motions (motion/textobject) |
| <code>&lt;Space&gt;rl</code> | n | global | Rocket log motions (motion/textobject) | Rocket log motions (motion/textobject) |
| <code>&lt;Space&gt;rr</code> | n | global | Open RocketLog dashboard | Workspace search for marked RocketLog entries. |
| <code>&lt;Space&gt;rw</code> | n | global | Rocket warn log motions (motion/textobject) | Rocket warn log motions (motion/textobject) |

## Space · Search

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;s&quot;</code> | n | global | Registers | Read registers |
| <code>&lt;Space&gt;s/</code> | n | global | Search history | Search history |
| <code>&lt;Space&gt;sB</code> | n | global | Search open buffers | Search open editors |
| <code>&lt;Space&gt;sC</code> | n | global | Commands | Command Palette |
| <code>&lt;Space&gt;sD</code> | n | global | Buffer diagnostics | Pick diagnostics for current file |
| <code>&lt;Space&gt;sG</code> | n | global | Grep (cwd) | Find in workspace |
| <code>&lt;Space&gt;sH</code> | n | global | Highlights | Inspect syntax token and scopes |
| <code>&lt;Space&gt;sM</code> | n | global | Manual pages | Look up a manual page where man is installed |
| <code>&lt;Space&gt;sR</code> | n | global | Resume picker | Reopen Quick Open. Snacks picker state is terminal-only. |
| <code>&lt;Space&gt;sS</code> | n | file or language | Workspace symbols | Workspace symbols |
| <code>&lt;Space&gt;sT</code> | n | global | Search TODO and FIXME | Search TODO and FIXME |
| <code>&lt;Space&gt;sW</code> | n, x | global | Word or selection (cwd) | Search for word or selection |
| <code>&lt;Space&gt;sa</code> | n | global | Autocommands | Inspect Neovim autocommands |
| <code>&lt;Space&gt;sb</code> | n | global | Buffer lines | Find in current file |
| <code>&lt;Space&gt;sc</code> | n | global | Command history | Command history |
| <code>&lt;Space&gt;sd</code> | n | global | Workspace diagnostics | Workspace Problems |
| <code>&lt;Space&gt;sg</code> | n | global | Grep (root) | Search nearest project |
| <code>&lt;Space&gt;sh</code> | n | global | Help tags | Look up a Neovim help tag |
| <code>&lt;Space&gt;si</code> | n | global | Icons | Select file icon theme; icon glyph search is terminal-only. |
| <code>&lt;Space&gt;sj</code> | n | global | Jump list | Go back in VS Code navigation history |
| <code>&lt;Space&gt;sk</code> | n | global | Keymaps | Browse active Neovim mappings. See Keyboard Shortcuts for workbench bindings. |
| <code>&lt;Space&gt;sl</code> | n | global | Location list | Workspace Problems |
| <code>&lt;Space&gt;sm</code> | n | global | Marks | Jump to mark |
| <code>&lt;Space&gt;snN</code> | n | global | Notification history | Notification center |
| <code>&lt;Space&gt;sna</code> | n | global | Messages: all | Notification center |
| <code>&lt;Space&gt;snd</code> | n | global | Messages: dismiss | Dismiss notifications |
| <code>&lt;Space&gt;snh</code> | n | global | Messages: history | Notification center |
| <code>&lt;Space&gt;snl</code> | n | global | Messages: last | Notification center |
| <code>&lt;Space&gt;snt</code> | n | global | Messages: pick | Notification center |
| <code>&lt;Space&gt;sq</code> | n | global | Quickfix list | Workspace Problems |
| <code>&lt;Space&gt;sr</code> | n, x | global | Search and replace | Search and replace |
| <code>&lt;Space&gt;ss</code> | n | file or language | Document symbols | Document symbols |
| <code>&lt;Space&gt;st</code> | n | global | Search TODOs | Search TODO annotations |
| <code>&lt;Space&gt;su</code> | n | global | Undo tree | Timeline of saved/local file history. In-memory undo branches are available via Neovim commands. |
| <code>&lt;Space&gt;sw</code> | n, x | global | Word or selection (root) | Search word or selection in nearest project |

## Space · Sessions

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;qS</code> | n | global | Select session | Open a recent project or workspace |
| <code>&lt;Space&gt;qd</code> | n | global | Stop saving this session | Configure VS Code window restoration. Per-session Persistence stop is terminal-only. |
| <code>&lt;Space&gt;ql</code> | n | global | Restore last session | Open Recent and choose the last workspace. |
| <code>&lt;Space&gt;qq</code> | n | global | Quit all | Close this VS Code window |
| <code>&lt;Space&gt;qs</code> | n | global | Restore session | Open Recent and choose the workspace to restore. |

## Space · Tests

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;tO</code> | n | global | Toggle test output panel | Test results panel |
| <code>&lt;Space&gt;tS</code> | n | global | Stop test | Cancel test run |
| <code>&lt;Space&gt;tT</code> | n | global | Run tests in current directory | Run all workspace tests. |
| <code>&lt;Space&gt;ta</code> | n | global | Attach to running test | Debug a new run at the cursor. Attach to an existing process via Run and Debug. |
| <code>&lt;Space&gt;tl</code> | n | global | Run last test | Repeat last test run |
| <code>&lt;Space&gt;to</code> | n | global | Show test output | Peek test output |
| <code>&lt;Space&gt;tr</code> | n | global | Run nearest test | Run nearest test |
| <code>&lt;Space&gt;ts</code> | n | global | Toggle test summary | Testing explorer |
| <code>&lt;Space&gt;tt</code> | n | global | Run test file | Run file tests |
| <code>&lt;Space&gt;tw</code> | n | global | Watch test file | Toggle continuous testing for a selected test in providers that support it. |

## Space · Windows

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>&lt;Space&gt;w-</code> | n | global | Split window below | Split below |
| <code>&lt;Space&gt;wd</code> | n | global | Close window | Close editor group |
| <code>&lt;Space&gt;wm</code> | n | global | Toggle Zoom Mode | Maximize or restore group |
| <code>&lt;Space&gt;ww</code> | n | global | Previous window | Focus previous group in layout |
| <code>&lt;Space&gt;w&#124;</code> | n | global | Split window right | Split right |

## Syntax moves

| Original keys | Mode | Source scope | Original action | VS Code behavior |
|---|---|---|---|---|
| <code>[A</code> | n, o, x | parser | previous parameter end | Vendored Tree-sitter move when the language parser and query load. |
| <code>[C</code> | n, o, x | parser | previous class end | Vendored Tree-sitter move when the language parser and query load. |
| <code>[F</code> | n, o, x | parser | previous function end | Vendored Tree-sitter move when the language parser and query load. |
| <code>[a</code> | n, o, x | parser | previous parameter start | Vendored Tree-sitter move when the language parser and query load. |
| <code>[c</code> | n, o, x | parser | previous class start | Vendored Tree-sitter move when the language parser and query load. |
| <code>[f</code> | n, o, x | parser | previous function start | Vendored Tree-sitter move when the language parser and query load. |
| <code>]A</code> | n, o, x | parser | next parameter end | Vendored Tree-sitter move when the language parser and query load. |
| <code>]C</code> | n, o, x | parser | next class end | Vendored Tree-sitter move when the language parser and query load. |
| <code>]F</code> | n, o, x | parser | next function end | Vendored Tree-sitter move when the language parser and query load. |
| <code>]a</code> | n, o, x | parser | next parameter start | Vendored Tree-sitter move when the language parser and query load. |
| <code>]c</code> | n, o, x | parser | next class start | Vendored Tree-sitter move when the language parser and query load. |
| <code>]f</code> | n, o, x | parser | next function start | Vendored Tree-sitter move when the language parser and query load. |
