# Shortcuts outside the text editor

The VS Code workbench owns keys when focus is in the file tree, a picker, a test, a dialog or a completion list. A rename field or search box keeps ordinary text entry. Use F1 → “Developer: Toggle Keyboard Shortcuts Troubleshooting” to see which command received a key.

## Installed workbench shortcuts

Each row comes from the actual profile. The condition column is the VS Code focus or mode check. The Explorer and text editor can therefore use the same key for different actions.

| Keys | Command | Active when |
|---|---|---|
| <code>space e</code> | <code>workbench.action.closeSidebar</code> | <code>explorerViewletFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+h</code> | <code>workbench.action.navigateLeft</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; neovim.mode == normal &amp;&amp; editorLangId not in neovim.editorLangIdExclusions &#124;&#124; filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+j</code> | <code>workbench.action.navigateDown</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; neovim.mode == normal &amp;&amp; editorLangId not in neovim.editorLangIdExclusions &#124;&#124; filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+k</code> | <code>workbench.action.navigateUp</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; neovim.mode == normal &amp;&amp; editorLangId not in neovim.editorLangIdExclusions &#124;&#124; filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+l</code> | <code>workbench.action.navigateRight</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; neovim.mode == normal &amp;&amp; editorLangId not in neovim.editorLangIdExclusions &#124;&#124; filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>shift+h</code> | <code>workbench.action.previousEditor</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; neovim.mode == normal &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>shift+l</code> | <code>workbench.action.nextEditor</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; neovim.mode == normal &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>ctrl+w</code> | <code>workbench.action.closeActiveEditor</code> | <code>editorTextFocus</code> |
| <code>j</code> | <code>list.focusDown</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>k</code> | <code>list.focusUp</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>l</code> | <code>list.select</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>h</code> | <code>list.collapse</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>backspace</code> | <code>list.focusParent</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>a</code> | <code>explorer.newFile</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>shift+a</code> | <code>explorer.newFolder</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>c</code> | <code>filesExplorer.copy</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>m</code> | <code>filesExplorer.cut</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>p</code> | <code>filesExplorer.paste</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>y</code> | <code>copyFilePath</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>u</code> | <code>workbench.files.action.refreshFilesExplorer</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>shift+z</code> | <code>workbench.files.action.collapseExplorerFolders</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>space /</code> | <code>filesExplorer.findInFolder</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>shift+p</code> | <code>filesExplorer.openFilePreserveFocus</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>r</code> | <code>renameFile</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus &amp;&amp; !explorerResourceReadonly &amp;&amp; !explorerResourceIsRoot</code> |
| <code>d</code> | <code>moveFileToTrash</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus &amp;&amp; !explorerResourceReadonly &amp;&amp; !explorerResourceIsRoot</code> |
| <code>space shift+e</code> | <code>workbench.action.closeSidebar</code> | <code>explorerViewletFocus &amp;&amp; !inputFocus</code> |
| <code>space f e</code> | <code>workbench.action.closeSidebar</code> | <code>explorerViewletFocus &amp;&amp; !inputFocus</code> |
| <code>space f shift+e</code> | <code>workbench.action.closeSidebar</code> | <code>explorerViewletFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+n</code> | <code>workbench.action.quickOpenSelectNext</code> | <code>inQuickOpen</code> |
| <code>ctrl+p</code> | <code>workbench.action.quickOpenSelectPrevious</code> | <code>inQuickOpen</code> |
| <code>ctrl+c</code> | <code>workbench.action.closeQuickOpen</code> | <code>inQuickOpen</code> |
| <code>ctrl+v</code> | <code>workbench.action.alternativeAcceptSelectedQuickOpenItem</code> | <code>inQuickOpen</code> |
| <code>ctrl+y</code> | <code>acceptSelectedSuggestion</code> | <code>editorTextFocus &amp;&amp; suggestWidgetVisible &amp;&amp; neovim.mode == insert</code> |
| <code>ctrl+n</code> | <code>selectNextSuggestion</code> | <code>editorTextFocus &amp;&amp; suggestWidgetVisible &amp;&amp; neovim.mode == insert</code> |
| <code>ctrl+p</code> | <code>selectPrevSuggestion</code> | <code>editorTextFocus &amp;&amp; suggestWidgetVisible &amp;&amp; neovim.mode == insert</code> |
| <code>ctrl+e</code> | <code>hideSuggestWidget</code> | <code>editorTextFocus &amp;&amp; suggestWidgetVisible &amp;&amp; neovim.mode == insert</code> |
| <code>ctrl+k</code> | <code>editor.action.triggerParameterHints</code> | <code>editorTextFocus &amp;&amp; neovim.mode == insert</code> |
| <code>ctrl+b</code> | <code>editor.action.scrollUpHover</code> | <code>editorHoverVisible &amp;&amp; editorTextFocus</code> |
| <code>ctrl+f</code> | <code>editor.action.scrollDownHover</code> | <code>editorHoverVisible &amp;&amp; editorTextFocus</code> |
| <code>ctrl+/</code> | <code>workbench.action.terminal.toggleTerminal</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; neovim.mode == normal &amp;&amp; editorLangId not in neovim.editorLangIdExclusions &#124;&#124; terminalFocus</code> |
| <code>ctrl+shift+-</code> | <code>workbench.action.terminal.toggleTerminal</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; neovim.mode == normal &amp;&amp; editorLangId not in neovim.editorLangIdExclusions &#124;&#124; terminalFocus</code> |
| <code>ctrl+up</code> | <code>vscode-neovim.send &lt;C-Up&gt;</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; (neovim.mode == normal &#124;&#124; neovim.mode == visual) &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>ctrl+down</code> | <code>vscode-neovim.send &lt;C-Down&gt;</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; (neovim.mode == normal &#124;&#124; neovim.mode == visual) &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>ctrl+left</code> | <code>vscode-neovim.send &lt;C-Left&gt;</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; (neovim.mode == normal &#124;&#124; neovim.mode == visual) &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>ctrl+right</code> | <code>vscode-neovim.send &lt;C-Right&gt;</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; (neovim.mode == normal &#124;&#124; neovim.mode == visual) &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>ctrl+a</code> | <code>vscode-neovim.send &lt;C-a&gt;</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; (neovim.mode == normal &#124;&#124; neovim.mode == visual) &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>ctrl+x</code> | <code>vscode-neovim.send &lt;C-x&gt;</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; (neovim.mode == normal &#124;&#124; neovim.mode == visual) &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>alt+j</code> | <code>vscode-neovim.send &lt;M-j&gt;</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; (neovim.mode == normal &#124;&#124; neovim.mode == visual) &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>alt+k</code> | <code>vscode-neovim.send &lt;M-k&gt;</code> | <code>editorTextFocus &amp;&amp; neovim.init &amp;&amp; (neovim.mode == normal &#124;&#124; neovim.mode == visual) &amp;&amp; editorLangId not in neovim.editorLangIdExclusions</code> |
| <code>ctrl+s</code> | <code>Escape to Normal mode and save with this buffer’s format preference</code> | <code>editorTextFocus &amp;&amp; neovim.init</code> |
| <code>f</code> | <code>workbench.action.quickOpen</code> | <code>activeEditor == workbench.editors.gettingStartedInput &amp;&amp; editorAreaFocus &amp;&amp; !inputFocus &amp;&amp; !inQuickOpen</code> |
| <code>n</code> | <code>workbench.action.files.newUntitledFile</code> | <code>activeEditor == workbench.editors.gettingStartedInput &amp;&amp; editorAreaFocus &amp;&amp; !inputFocus &amp;&amp; !inQuickOpen</code> |
| <code>g</code> | <code>workbench.action.findInFiles</code> | <code>activeEditor == workbench.editors.gettingStartedInput &amp;&amp; editorAreaFocus &amp;&amp; !inputFocus &amp;&amp; !inQuickOpen</code> |
| <code>r</code> | <code>workbench.action.quickOpen</code> | <code>activeEditor == workbench.editors.gettingStartedInput &amp;&amp; editorAreaFocus &amp;&amp; !inputFocus &amp;&amp; !inQuickOpen</code> |
| <code>c</code> | <code>workbench.action.openSettingsJson</code> | <code>activeEditor == workbench.editors.gettingStartedInput &amp;&amp; editorAreaFocus &amp;&amp; !inputFocus &amp;&amp; !inQuickOpen</code> |
| <code>s</code> | <code>workbench.action.openRecent</code> | <code>activeEditor == workbench.editors.gettingStartedInput &amp;&amp; editorAreaFocus &amp;&amp; !inputFocus &amp;&amp; !inQuickOpen</code> |
| <code>l</code> | <code>workbench.extensions.action.installedExtensions</code> | <code>activeEditor == workbench.editors.gettingStartedInput &amp;&amp; editorAreaFocus &amp;&amp; !inputFocus &amp;&amp; !inQuickOpen</code> |
| <code>q</code> | <code>workbench.action.closeActiveEditor</code> | <code>activeEditor == workbench.editors.gettingStartedInput &amp;&amp; editorAreaFocus &amp;&amp; !inputFocus &amp;&amp; !inQuickOpen</code> |
| <code>g g</code> | <code>list.focusFirst</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>shift+g</code> | <code>list.focusLast</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>/</code> | <code>list.find</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>q</code> | <code>workbench.action.closeSidebar</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+t</code> | <code>openInIntegratedTerminal</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+v</code> | <code>explorer.openToSide</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>shift+/</code> | <code>workbench.action.openGlobalKeybindings</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>j</code> | <code>list.focusDown</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>shift+]</code> | <code>list.focusDown</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>k</code> | <code>list.focusUp</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>shift+[</code> | <code>list.focusUp</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>o</code> | <code>problems.action.open</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>enter</code> | <code>problems.action.open</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+v</code> | <code>problems.action.openToSide</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+s</code> | <code>problems.action.openToSide</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>q</code> | <code>workbench.action.closePanel</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>z o</code> | <code>list.expand</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>z c</code> | <code>list.collapse</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>z a</code> | <code>list.toggleExpand</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>z shift+m</code> | <code>list.collapseAll</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>g b</code> | <code>workbench.actions.workbench.panel.markers.view.toggleActiveFile</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>s</code> | <code>problems.action.focusFilter</code> | <code>focusedView == workbench.panel.markers.view &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>r</code> | <code>testing.runSelected</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>shift+r</code> | <code>testing.runSelected</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>d</code> | <code>testing.debugSelected</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>shift+d</code> | <code>testing.debugSelected</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>a</code> | <code>testing.debugSelected</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>i</code> | <code>testing.editFocusedTest</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>u</code> | <code>testing.cancelRun</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>o</code> | <code>testing.showMostRecentOutput</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>shift+o</code> | <code>testing.showMostRecentOutput</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>w</code> | <code>testing.toggleContinuousRunForTest</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>e</code> | <code>list.expand</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>shift+p</code> | <code>list.focusParent</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>m</code> | <code>list.toggleSelection</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>shift+m</code> | <code>list.clear</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>j</code> | <code>list.focusDown</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>k</code> | <code>list.focusUp</code> | <code>focusedView == workbench.view.testing &amp;&amp; listFocus &amp;&amp; !inputFocus</code> |
| <code>ctrl+j</code> | <code>workbench.action.quickOpenSelectNext</code> | <code>inQuickOpen</code> |
| <code>ctrl+k</code> | <code>workbench.action.quickOpenSelectPrevious</code> | <code>inQuickOpen</code> |
| <code>ctrl+s</code> | <code>workbench.action.alternativeAcceptSelectedQuickOpenItem</code> | <code>inQuickOpen</code> |
| <code>shift+enter</code> | <code>vscode-neovim.send-cmdline &lt;S-CR&gt;</code> | <code>neovim.init &amp;&amp; neovim.mode == cmdline</code> |
| <code>ctrl+s</code> | <code>vscode-neovim.send-cmdline &lt;C-s&gt;</code> | <code>neovim.init &amp;&amp; neovim.mode == cmdline</code> |
| <code>ctrl+n</code> | <code>vscode-neovim.send-cmdline &lt;C-n&gt;</code> | <code>neovim.init &amp;&amp; neovim.mode == cmdline</code> |
| <code>ctrl+p</code> | <code>vscode-neovim.send-cmdline &lt;C-p&gt;</code> | <code>neovim.init &amp;&amp; neovim.mode == cmdline</code> |
| <code>shift+h</code> | <code>workbench.action.openSettings</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus</code> |
| <code>shift+i</code> | <code>Toggle Explorer .gitignore filtering</code> | <code>filesExplorerFocus &amp;&amp; !inputFocus &amp;&amp; neovim.init</code> |

## Equivalent workflows

| Terminal UI | VS Code operation and scope |
|---|---|
| Snacks Explorer | In the file tree, j/k move, Enter or l opens, h collapses, Backspace selects the parent, a creates a file and Shift+A creates a folder. r renames, c copies, m cuts, p pastes, y copies an absolute path, d moves to trash, u refreshes and Z collapses the tree. A cut takes effect on paste. Shift+P opens a file while retaining tree focus. H opens exclusion settings and I toggles Git-ignore filtering. Space / searches the selected folder. Ctrl+t opens a terminal there. |
| Explorer roots, previews and annotations | To change the tree root, use File → Open Folder or Add Folder to Workspace. Explorer does not implement cursor jumps between Git or severity annotations inside its tree. Use [h and ]h in a tracked file, the Source Control list, or Problems. Use Ctrl+V to open to the side. |
| Snacks file/search picker | In Quick Open, type to filter, Ctrl+n/j and Ctrl+p/k move, Enter accepts, Ctrl+c or Escape dismisses. Ctrl+s and Ctrl+v both open to the configured side in file Quick Open. Layout shortcuts and multi-selection depend on the widget. Workspace search has its own Search view, flags and Include/Exclude fields. Escape dismisses a native picker in one step. |
| Trouble | Space x x opens Problems and Space x X picks diagnostics for just the active document. In the focused Problems list, j/k move, o/Enter opens, Ctrl+v/Ctrl+s opens to the side, gb toggles active-file filtering, s focuses the filter, za/zo/zc expand or collapse, zM collapses all and q closes the panel. Problems is sourced by language providers. It cannot delete a language diagnostic or edit a Vim quickfix entry. |
| Grug-far | Space s r opens Search and Replace. Tab/Shift+Tab navigate fields. Enter opens a result. Use the replace buttons for one result, a file or all matches. Include/Exclude fields and the regex toggle replace the Grug input controls. Grug’s engine swap, per-line sync, editable results and Vim quickfix export are terminal workflows. |
| Mason | Space c m opens installed VS Code extensions. Open an extension to read its details, enable or disable it, or install a supplied VSIX. Inspect the original Mason receipts by opening terminal Neovim and pressing Space c m. |
| Neotest | In the Testing tree r/d run or debug the focused selection, R/D act on the selected tests, m toggles a list selection, M clears it, i opens source, P selects the parent, e expands, u cancels, o/O shows output and w toggles provider-supported continuous testing. J/K across failed tests, targets and short floating output have different UI controls. Use the Failed filter and Test Results pane. |
| RocketLog | Editing and deleting a marked log still run the vendored Lua plugin. Space r r and Space r f open Search for the exact marker. Open a result and use gcc or the RocketLog delete keys. Folder/result expansion, search, and refresh live in the Search view. The terminal dashboard’s batch comment/delete and rescan keys apply only in that dashboard. |
| Dashboard and WhichKey | With Welcome focused, f/n/g/r/c/s/l/q open files, create a file, search, find recent files, open profile settings, open recent workspaces, show extensions or close Welcome. In an editor, Space ? and Space s k open a searchable binding reference. The terminal’s automatic Helix-style prefix popup, clock, ASCII header and exact status sections belong to its UI. |
| Completion and command line | In an editor suggestion menu, Ctrl+n/p select, Ctrl+y accepts and Ctrl+e cancels. Ctrl+Space requests suggestions, Enter accepts a selected item, Tab/Shift+Tab jump between snippet fields and Ctrl+k in Insert mode shows parameter hints. Ctrl+b/f scroll a visible editor hover. The command-line widget forwards Shift+Enter for Ex output, Ctrl+s for Flash search and Ctrl+n/p to Neovim. Completion filtering and documentation scrolling follow the active widget. |
| Scratch, terminal and help | Space . creates an untitled editor and Space S lists open editors. Name and save scratch files to keep them. Ctrl+/ toggles the integrated terminal, including from terminal focus. Space sh opens Neovim help. For special editors and previews use Close Editor. q keeps its ordinary macro-recording role in a text buffer. |

## Terminal widget key inventory

These are the mode-specific controls observed in the original widgets. Read each group alongside the equivalent workflow above. Widget-specific controls without an installed binding use VS Code’s native buttons or menus. WhichKey trigger hooks and internal Plug targets are omitted. Identical file-picker controls are listed once.

### Dashboard · snacks_dashboard

| Original action | Keys and modes |
|---|---|
| Dashboard action | <code>&lt;CR&gt;</code> (n), <code>c</code> (n), <code>f</code> (n), <code>g</code> (n), <code>l</code> (n), <code>n</code> (n), <code>q</code> (n), <code>r</code> (n), <code>s</code> (n) |

### Files · snacks_picker_input

| Original action | Keys and modes |
|---|---|
| cancel | <code>&lt;C-C&gt;</code> (i), <code>&lt;Esc&gt;</code> (n), <code>q</code> (n) |
| confirm | <code>&lt;CR&gt;</code> (i,n) |
| cycle_win | <code>&lt;M-w&gt;</code> (i,n) |
| delete word | <code>&lt;C-W&gt;</code> (i) |
| edit_split | <code>&lt;C-S&gt;</code> (i,n) |
| edit_vsplit | <code>&lt;C-V&gt;</code> (i,n) |
| history_back | <code>&lt;C-Up&gt;</code> (i,n) |
| history_forward | <code>&lt;C-Down&gt;</code> (i,n) |
| insert_alt | <code>&lt;C-R&gt;#</code> (i) |
| insert_cWORD | <code>&lt;C-R&gt;&lt;C-A&gt;</code> (i) |
| insert_cword | <code>&lt;C-R&gt;&lt;C-W&gt;</code> (i) |
| insert_file | <code>&lt;C-R&gt;&lt;C-F&gt;</code> (i) |
| insert_file_full | <code>&lt;C-R&gt;&lt;C-P&gt;</code> (i) |
| insert_filename | <code>&lt;C-R&gt;%</code> (i) |
| insert_line | <code>&lt;C-R&gt;&lt;C-L&gt;</code> (i) |
| inspect | <code>&lt;M-d&gt;</code> (i,n) |
| layout_bottom | <code>&lt;C-W&gt;J</code> (n) |
| layout_left | <code>&lt;C-W&gt;H</code> (n) |
| layout_right | <code>&lt;C-W&gt;L</code> (n) |
| layout_top | <code>&lt;C-W&gt;K</code> (n) |
| list_bottom | <code>G</code> (n) |
| list_down | <code>&lt;C-J&gt;</code> (i,n), <code>&lt;C-N&gt;</code> (i,n), <code>&lt;Down&gt;</code> (i,n), <code>j</code> (n) |
| list_scroll_down | <code>&lt;C-D&gt;</code> (i,n) |
| list_scroll_up | <code>&lt;C-U&gt;</code> (i,n) |
| list_top | <code>gg</code> (n) |
| list_up | <code>&lt;C-K&gt;</code> (i,n), <code>&lt;C-P&gt;</code> (i,n), <code>&lt;Up&gt;</code> (i,n), <code>k</code> (n) |
| pick_win, jump | <code>&lt;S-CR&gt;</code> (i,n) |
| preview_scroll_down | <code>&lt;C-F&gt;</code> (i,n) |
| preview_scroll_up | <code>&lt;C-B&gt;</code> (i,n) |
| qflist | <code>&lt;C-Q&gt;</code> (i,n) |
| select_all | <code>&lt;C-A&gt;</code> (i,n) |
| select_and_next | <code>&lt;Tab&gt;</code> (i,n) |
| select_and_prev | <code>&lt;S-Tab&gt;</code> (i,n) |
| tab | <code>&lt;C-T&gt;</code> (i,n) |
| toggle_base | <code>&lt;M-c&gt;</code> (i,n) |
| toggle_focus | <code>/</code> (n) |
| toggle_follow | <code>&lt;M-f&gt;</code> (i,n) |
| toggle_help_input | <code>?</code> (n) |
| toggle_hidden | <code>&lt;M-h&gt;</code> (i,n) |
| toggle_ignored | <code>&lt;M-i&gt;</code> (i,n) |
| toggle_live | <code>&lt;C-G&gt;</code> (i,n) |
| toggle_maximize | <code>&lt;M-m&gt;</code> (i,n) |
| toggle_preview | <code>&lt;M-p&gt;</code> (i,n) |
| toggle_regex | <code>&lt;M-r&gt;</code> (i,n) |
| trouble_open | <code>&lt;M-t&gt;</code> (i,n) |

### Files · snacks_picker_list

| Original action | Keys and modes |
|---|---|
| cancel | <code>&lt;Esc&gt;</code> (n), <code>q</code> (n) |
| confirm | <code>&lt;2-LeftMouse&gt;</code> (n), <code>&lt;CR&gt;</code> (n) |
| cycle_win | <code>&lt;M-w&gt;</code> (n) |
| edit_split | <code>&lt;C-S&gt;</code> (n) |
| edit_vsplit | <code>&lt;C-V&gt;</code> (n) |
| focus_input | <code>i</code> (n) |
| inspect | <code>&lt;M-d&gt;</code> (n) |
| layout_bottom | <code>&lt;C-W&gt;J</code> (n) |
| layout_left | <code>&lt;C-W&gt;H</code> (n) |
| layout_right | <code>&lt;C-W&gt;L</code> (n) |
| layout_top | <code>&lt;C-W&gt;K</code> (n) |
| list_bottom | <code>G</code> (n) |
| list_down | <code>&lt;C-J&gt;</code> (n), <code>&lt;C-N&gt;</code> (n), <code>&lt;Down&gt;</code> (n), <code>j</code> (n) |
| list_scroll_bottom | <code>zb</code> (n) |
| list_scroll_center | <code>zz</code> (n) |
| list_scroll_down | <code>&lt;C-D&gt;</code> (n) |
| list_scroll_top | <code>zt</code> (n) |
| list_scroll_up | <code>&lt;C-U&gt;</code> (n) |
| list_top | <code>gg</code> (n) |
| list_up | <code>&lt;C-K&gt;</code> (n), <code>&lt;C-P&gt;</code> (n), <code>&lt;Up&gt;</code> (n), <code>k</code> (n) |
| pick_win, jump | <code>&lt;S-CR&gt;</code> (n) |
| preview_scroll_down | <code>&lt;C-F&gt;</code> (n) |
| preview_scroll_up | <code>&lt;C-B&gt;</code> (n) |
| print_path | <code>&lt;C-G&gt;</code> (n) |
| qflist | <code>&lt;C-Q&gt;</code> (n) |
| select_all | <code>&lt;C-A&gt;</code> (n) |
| select_and_next | <code>&lt;Tab&gt;</code> (n,x) |
| select_and_prev | <code>&lt;S-Tab&gt;</code> (n,x) |
| tab | <code>&lt;C-T&gt;</code> (n) |
| toggle_focus | <code>/</code> (n) |
| toggle_follow | <code>&lt;M-f&gt;</code> (n) |
| toggle_help_list | <code>?</code> (n) |
| toggle_hidden | <code>&lt;M-h&gt;</code> (n) |
| toggle_ignored | <code>&lt;M-i&gt;</code> (n) |
| toggle_maximize | <code>&lt;M-m&gt;</code> (n) |
| toggle_preview | <code>&lt;M-p&gt;</code> (n) |

### Files · snacks_picker_preview

| Original action | Keys and modes |
|---|---|
| cancel | <code>&lt;Esc&gt;</code> (n), <code>q</code> (n) |
| cycle_win | <code>&lt;M-w&gt;</code> (n) |
| focus_input | <code>i</code> (n) |

### Explorer · snacks_picker_list

| Original action | Keys and modes |
|---|---|
| confirm | <code>l</code> (n) |
| explorer_add | <code>a</code> (n) |
| explorer_close | <code>h</code> (n) |
| explorer_close_all | <code>Z</code> (n) |
| explorer_copy | <code>c</code> (n) |
| explorer_del | <code>d</code> (n) |
| explorer_diagnostic_next | <code>]d</code> (n) |
| explorer_diagnostic_prev | <code>[d</code> (n) |
| explorer_error_next | <code>]e</code> (n) |
| explorer_error_prev | <code>[e</code> (n) |
| explorer_focus | <code>.</code> (n) |
| explorer_git_next | <code>]g</code> (n) |
| explorer_git_prev | <code>[g</code> (n) |
| explorer_move | <code>m</code> (n) |
| explorer_open | <code>o</code> (n) |
| explorer_paste | <code>p</code> (n) |
| explorer_rename | <code>r</code> (n) |
| explorer_up | <code>&lt;BS&gt;</code> (n) |
| explorer_update | <code>u</code> (n) |
| explorer_warn_next | <code>]w</code> (n) |
| explorer_warn_prev | <code>[w</code> (n) |
| explorer_yank | <code>y</code> (n,x) |
| picker_grep | <code> /</code> (n) |
| tcd | <code>&lt;C-C&gt;</code> (n) |
| terminal | <code>&lt;C-T&gt;</code> (n) |
| toggle_hidden | <code>H</code> (n) |
| toggle_ignored | <code>I</code> (n) |
| toggle_preview | <code>P</code> (n) |

### Git Status · snacks_picker_input

| Original action | Keys and modes |
|---|---|
| git_restore | <code>&lt;C-R&gt;</code> (i,n) |
| git_stage | <code>&lt;Tab&gt;</code> (i,n) |

### Yank Picker · snacks_picker_input

| Original action | Keys and modes |
|---|---|
| delete | <code>&lt;C-X&gt;</code> (i,n) |
| set_default_register | <code>&lt;C-Y&gt;</code> (i,n) |

### Replace · grug-far

| Original action | Keys and modes |
|---|---|
| Abort | <code>\b</code> (n) |
| Apply Next | <code>\j</code> (n) |
| Apply Prev | <code>\k</code> (n) |
| Close | <code>\c</code> (n) |
| Goto | <code>&lt;CR&gt;</code> (n) |
| Help | <code>g?</code> (n) |
| History Add | <code>\a</code> (n) |
| History Open | <code>\t</code> (n) |
| Next Input | <code>&lt;Tab&gt;</code> (n) |
| Open | <code>\o</code> (n) |
| Open Next | <code>&lt;Down&gt;</code> (n) |
| Open Prev | <code>&lt;Up&gt;</code> (n) |
| Prev Input | <code>&lt;S-Tab&gt;</code> (n) |
| Preview | <code>\i</code> (n) |
| Quickfix | <code>\q</code> (n) |
| Refresh | <code>\f</code> (n) |
| Replace | <code>\r</code> (n) |
| Swap Engine | <code>\e</code> (n) |
| Swap Replacement Interpreter | <code>\x</code> (n) |
| Sync All | <code>\s</code> (n) |
| Sync File | <code>\v</code> (n) |
| Sync Line | <code>\l</code> (n) |
| Sync Next | <code>\n</code> (n) |
| Sync Prev | <code>\p</code> (n) |
| Toggle Show Search Command | <code>\w</code> (n) |
| Widget default | <code>&lt;BS&gt;</code> (i), <code>&lt;C-U&gt;</code> (i), <code>&lt;C-W&gt;</code> (i), <code>&lt;Del&gt;</code> (i), <code>P</code> (n,s,x), <code>o</code> (n), <code>p</code> (n,s,x) |
| blink.cmp: Accept | <code>&lt;CR&gt;</code> (i) |
| blink.cmp: Cancel | <code>&lt;C-E&gt;</code> (i) |
| blink.cmp: Scroll Documentation Down | <code>&lt;C-F&gt;</code> (i) |
| blink.cmp: Scroll Documentation Up | <code>&lt;C-B&gt;</code> (i) |
| blink.cmp: Select And Accept | <code>&lt;C-Y&gt;</code> (i) |
| blink.cmp: Select Next | <code>&lt;C-N&gt;</code> (i), <code>&lt;Down&gt;</code> (i) |
| blink.cmp: Select Prev | <code>&lt;C-P&gt;</code> (i), <code>&lt;Up&gt;</code> (i) |
| blink.cmp: Show Signature, Hide Signature | <code>&lt;C-K&gt;</code> (i,s) |
| blink.cmp: Show, Show Documentation, Hide Documentation | <code>&lt;C-Space&gt;</code> (i) |
| blink.cmp: Snippet Backward | <code>&lt;S-Tab&gt;</code> (i,s) |
| blink.cmp: Snippet Forward | <code>&lt;Tab&gt;</code> (i,s) |

### Mason · mason

| Original action | Keys and modes |
|---|---|
| Close | <code>q</code> (n) |
| Help | <code>g?</code> (n) |
| Inspect package | <code>&lt;CR&gt;</code> (n) |
| Widget default | <code>1</code> (n), <code>2</code> (n), <code>3</code> (n), <code>4</code> (n), <code>5</code> (n), <code>&lt;C-F&gt;</code> (n), <code>&lt;Esc&gt;</code> (n) |

### Additional widget-only keys

| View | Terminal controls |
|---|---|
| Trouble | ? help, r/R refresh or auto-refresh, p/P preview, o jump and close, Escape cancel, }/{ or ]]/[[ next/previous, dd or Visual d remove an entry, i inspect, zo/zO/zc/zC/za/zA/zm/zM/zr/zR/zx/zX/zn/zN/zi control folds, gb filter current buffer, s cycle severity. |
| Neotest summary | Enter/double-click expand, e expand all, P parent, &lt;/&gt; siblings, o/O output, a attach, i jump to source, u stop, r/d run/debug, m mark, R/D act on marked tests, M clear marks, t/T set/clear target, J/K navigate failures, w watch and ? help. |
| RocketLog dashboard | Enter/o open, v split, c/C comment log/file, d/D delete log/file, r refresh file, R rescan, t scope, / filter, x clear, Tab/za toggle fold, zo/zc open/close fold, zR/zM expand/collapse all, q/Escape close and ? help. |
| Picker root and output | Alt+c toggles root/cwd and Alt+t sends results to Trouble in the terminal picker. In VS Code use the root/workspace search variants and the persistent Search or Problems view. |
