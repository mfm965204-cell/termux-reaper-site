# Termux Reaper — website

A single static HTML page for the Termux Reaper APT repository. It shows the one-line setup command, lists the packages, and gives a copy button for each install command. No build step, no dependencies, no external requests — everything (CSS, JS, logo) is inside `index.html`.

## Publish on GitHub Pages

1. Create a repository, e.g. `termux-reaper-site`.
2. Upload `index.html` to the root of the `main` branch.
3. Repo → **Settings → Pages → Build and deployment**: Source **Deploy from a branch**, Branch **main**, Folder **/ (root)**, then **Save**.
4. Wait about a minute. The site is live at `https://<your-username>.github.io/termux-reaper-site/`.

For a root URL (`https://<your-username>.github.io/`) instead, name the repository exactly `<your-username>.github.io`.

## Change the repository it points at

At the top of the `<script>` block in `index.html`:

```js
const CONFIG = {
  owner: "termuxreaper",   // your GitHub username or org
  repo: "repo",            // the APT repository repo
  branch: "main"
};
```

The setup command, uninstall command, GitHub link and issue link are all built from these three values, so nothing else needs editing.

## Add a package

Add an object to the `PACKAGES` array in the same script block:

```js
{
  name: "blutter",
  version: "1.0",
  section: "android",          // becomes a filter chip
  title: "Blutter",
  description: "Flutter/Dart binary analysis and reverse engineering.",
  depends: "git, python, python-pip, cmake, ninja",
  homepage: "https://github.com/dedshit/blutter-termux"
}
```

Copy `version`, `Depends` and `Homepage` straight from the package's `DEBIAN/control` file. The package count, category chips and search index update themselves.

## Notes

- The copy buttons use `navigator.clipboard` on HTTPS (GitHub Pages) and fall back to a hidden textarea on `file://`, so you can test locally by opening the file directly.
- The footer shows a small build stamp (`v1.0.0 · 2026-12-12`). Bump `BUILD` in the script whenever you change the page, so a cached copy is easy to spot.
- Packages listed: `blutter`, `antigravity-cli`.
