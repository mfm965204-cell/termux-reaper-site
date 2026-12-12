#!/data/data/com.termux/files/usr/bin/bash
# Rewrites the placeholder username "termuxreaper" to your real GitHub account
# inside the Termux Reaper repo, then commits and pushes.
# Run from inside the repo:  bash fix-username.sh
set -euo pipefail

OWNER="mfm965204-cell"
REPO="termux-reaper"
BRANCH="main"

[ -f install.sh ] || { echo "Run this from inside the termux-reaper repo folder."; exit 1; }
git config --global --add safe.directory "$(pwd)" 2>/dev/null || true

FILES=$(git ls-files 2>/dev/null || find . -maxdepth 3 -type f -name '*.md' -o -maxdepth 3 -type f -name '*.sh' -o -maxdepth 3 -type f -name '*.yml')

# Longest patterns first: the placeholder put the repo name "repo" after the
# user name, but your repo is called termux-reaper.
for f in $FILES; do
  [ -f "$f" ] || continue
  case "$f" in *.gpg|*.png) continue;; esac
  sed -i \
    -e "s|termuxreaper\.github\.io/repo|$OWNER.github.io/$REPO|g" \
    -e "s|github\.com/termuxreaper/repo|github.com/$OWNER/$REPO|g" \
    -e "s|raw\.githubusercontent\.com/termuxreaper/repo|raw.githubusercontent.com/$OWNER/$REPO|g" \
    -e "s|termuxreaper\.github\.io|$OWNER.github.io|g" \
    -e "s|github\.com/termuxreaper|github.com/$OWNER|g" \
    -e "s|raw\.githubusercontent\.com/termuxreaper|raw.githubusercontent.com/$OWNER|g" \
    -e "s|owner: \"termuxreaper\"|owner: \"$OWNER\"|g" \
    -e "s|repo: \"repo\"|repo: \"$REPO\"|g" \
    -e "s|termuxreaper/repo|$OWNER/$REPO|g" \
    "$f"
done

echo ">> Remaining placeholder references (suite name 'termuxreaper' is expected):"
grep -rn "termuxreaper" --include='*.md' --include='*.sh' --include='*.yml' --include='*.html' \
  --exclude=fix-username.sh . | grep -v "termuxreaper\.list\|termuxreaper\.gpg\|dists/termuxreaper\|termuxreaper main\|termuxreaper_logo" || echo "   none"

echo ""
echo ">> Key lines now:"
grep -n "deb \[arch" install.sh || true
grep -n "assets/" install.sh || true

git add -A
git commit -m "Point repository URLs at $OWNER/$REPO" || echo ">> Nothing to commit"
git push origin "$BRANCH" 2>/dev/null || git push -u origin "$BRANCH"

echo ""
echo ">> Pushed. Raw install script:"
echo "   https://raw.githubusercontent.com/$OWNER/$REPO/$BRANCH/install.sh"
