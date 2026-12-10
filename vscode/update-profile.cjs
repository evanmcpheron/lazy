// Run with the settings.json path copied from the active VS Code profile tab.
// The Neovim distribution already includes Microsoft's JSON-with-comments parser.
const fs = require("node:fs");
const path = require("node:path");
const os = require("node:os");
const { isDeepStrictEqual } = require("node:util");
const { randomUUID } = require("node:crypto");

function main(settingsFile) {
  if (!settingsFile || path.basename(settingsFile).toLowerCase() !== "settings.json")
    throw Error("Pass the full path to the User Settings (JSON) file from the LazyVim profile.");
  const dir = path.dirname(path.resolve(settingsFile));
  if (path.basename(dir).toLowerCase() === ".vscode")
    throw Error("This path is a workspace. Open Preferences: Open User Settings (JSON) in the LazyVim profile.");
  const config = process.platform === "win32" ? path.join(process.env.LOCALAPPDATA, "nvim") :
    path.join(process.env.XDG_CONFIG_HOME || path.join(os.homedir(), ".config"), "nvim");
  const jsonc = require(path.join(config, "vendor/vtsls/node_modules/jsonc-parser"));
  const profile = JSON.parse(fs.readFileSync(path.join(__dirname, "../LazyVim.code-profile"), "utf8"));
  const settings = JSON.parse(JSON.parse(profile.settings).settings);
  const bindings = JSON.parse(JSON.parse(profile.keybindings).keybindings);
  const read = file => fs.existsSync(file) ? fs.readFileSync(file, "utf8") : null;
  const parse = (text, file) => {
    const errors = [];
    const value = jsonc.parse(text, errors, { allowTrailingComma: true });
    if (errors.length) throw Error("Invalid JSON in " + file + " at offset " + errors[0].offset);
    return value;
  };
  function plan(file, fallback, merge) {
    const original = read(file);
    const bom = original?.startsWith("\ufeff") ? "\ufeff" : "";
    let text = original?.slice(bom.length).trim() ? original.slice(bom.length) : fallback;
    const current = parse(text, file);
    const formattingOptions = { insertSpaces: true, tabSize: 4, eol: text.includes("\r\n") ? "\r\n" : "\n" };
    function edit(parts, value, extra = {}) {
      text = jsonc.applyEdits(text, jsonc.modify(text, parts, value, { formattingOptions, ...extra }));
    }
    merge(current, edit);
    parse(text, file);
    return { file, original, next: bom + text };
  }
  const object = value => value && typeof value === "object" && !Array.isArray(value);
  const changes = [
    plan(path.join(dir,"settings.json"), "{}", (current, edit) => {
      if (!object(current)) throw Error("Expected a settings object");
      function visit(old, fresh, parts) {
        if (isDeepStrictEqual(old, fresh)) return;
        if (object(old) && object(fresh)) {
          for (const [key, value] of Object.entries(fresh)) visit(old[key], value, [...parts, key]);
        } else edit(parts, fresh);
      }
      visit(current, settings, []);
    }),
    plan(path.join(dir,"keybindings.json"), "[]", (current, edit) => {
      if (!Array.isArray(current)) throw Error("Expected a keyboard shortcut array");
      // Put the managed shortcuts last so their VS Code priority is predictable.
      if (isDeepStrictEqual(current.slice(-bindings.length), bindings)) return;
      for (let i = current.length - 1; i >= 0; i--) {
        if (bindings.some(b => b.key === current[i]?.key && b.when === current[i]?.when))
          edit([i], undefined);
      }
      for (const b of bindings) edit([-1], b, { isArrayInsertion: true });
    }),
  ].filter(c => c.original !== c.next);
  if (!changes.length) return console.log("This profile is already current.");
  fs.mkdirSync(dir, { recursive: true });
  const backup = fs.mkdtempSync(path.join(dir, "before-lazyvim-"));
  const installed = [];
  try {
    for (const c of changes) {
      const name = path.basename(c.file);
      if (c.original !== null) fs.writeFileSync(path.join(backup,name), c.original, "utf8");
      c.temp = path.join(dir, "." + name + "." + randomUUID());
      fs.writeFileSync(c.temp,c.next,{flag:"wx"});
    }
    for (const c of changes) {
      if (read(c.file) !== c.original) throw Error(c.file + " changed while updating. Run again.");
      fs.renameSync(c.temp,c.file);
      installed.push(c);
    }
  } catch (error) {
    for (const c of installed.reverse()) {
      if (read(c.file) !== c.next) continue;
      if (c.original === null) fs.unlinkSync(c.file);
      else fs.copyFileSync(path.join(backup,path.basename(c.file)),c.file);
    }
    throw error;
  } finally {
    for (const c of changes) if (c.temp && fs.existsSync(c.temp)) fs.unlinkSync(c.temp);
  }
  console.log("Updated " + dir + "\nPrevious files: " + backup + "\nIn VS Code run Developer: Reload Window.");
}
try { main(process.argv[2]); } catch (error) { console.error(error.message); process.exitCode = 1; }
