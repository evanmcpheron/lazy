-- Package entry points finish defining their commands before after/plugin is sourced.
for _, name in ipairs({
  "MasonInstall", "MasonUpdate", "MasonUninstall", "MasonUninstallAll",
  "LspInstall", "LspUninstall", "TSInstall", "TSInstallFromGrammar", "TSUpdate", "TSUninstall",
}) do
  vim.api.nvim_create_user_command(name, function()
    vim.notify("Offline profile. Use approved local tools (docs/LOCALTOOLS.md).")
  end, { nargs = "*", bang = true, force = true })
end
