#!/data/data/com.termux/files/usr/bin/bash
# Creates a GitHub repo from the Termux Reaper website folder and turns on GitHub Pages.
# Usage:  bash create-site-repo.sh
set -euo pipefail

SRC="/storage/emulated/0/apis/termux-reaper-site (1)"
REPO="termux-reaper-site"
BRANCH="main"

# --- 1. tools ---
command -v gh >/dev/null 2>&1 || { echo "GitHub CLI missing. Run: pkg install gh -y"; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git missing. Run: pkg install git -y"; exit 1; }

# --- 2. find the folder that actually holds index.html ---
[ -d "$SRC" ] || { echo "Folder not found: $SRC"; exit 1; }
cd "$SRC"
if [ ! -f index.html ]; then
  INNER="$(find . -maxdepth 3 -name index.html -print -quit)"
  if [ -n "$INNER" ]; then
    cd "$(dirname "$INNER")"
  else
    echo "No index.html found under $SRC"; exit 1
  fi
fi
echo ">> Using source folder: $(pwd)"

# Android shared storage is a FUSE mount; git needs this or it refuses to run
git config --global --add safe.directory "$(pwd)" 2>/dev/null || true

# --- 3. login check ---
if ! gh auth status >/dev/null 2>&1; then
  echo ">> Not logged in, starting gh auth login"
  gh auth login
fi
OWNER="$(gh api user -q .login)"
echo ">> Logged in as: $OWNER"

# --- 4. commit the files ---
[ -d .git ] || git init -b "$BRANCH" >/dev/null
git add -A
git commit -m "Termux Reaper website" >/dev/null 2>&1 || echo ">> Nothing new to commit"

# --- 5. create the repo and push ---
if gh repo view "$OWNER/$REPO" >/dev/null 2>&1; then
  echo ">> Repo $OWNER/$REPO already exists, pushing into it"
  git remote get-url origin >/dev/null 2>&1 \
    || git remote add origin "https://github.com/$OWNER/$REPO.git"
  git push -u origin "$BRANCH"
else
  echo ">> Creating public repo $OWNER/$REPO"
  gh repo create "$REPO" --public --source=. --remote=origin --push
fi

# --- 6. enable GitHub Pages from the branch root ---
if ! gh api "repos/$OWNER/$REPO/pages" >/dev/null 2>&1; then
  gh api -X POST "repos/$OWNER/$REPO/pages" \
    -f "source[branch]=$BRANCH" -f "source[path]=/" >/dev/null
  echo ">> GitHub Pages enabled"
else
  gh api -X PUT "repos/$OWNER/$REPO/pages" \
    -f "source[branch]=$BRANCH" -f "source[path]=/" >/dev/null
  echo ">> GitHub Pages settings refreshed"
fi

URL="https://$OWNER.github.io/$REPO/"
echo ""
echo "Repo:  https://github.com/$OWNER/$REPO"
echo "Site:  $URL"
echo "First build takes about a minute; check status with:"
echo "  gh api repos/$OWNER/$REPO/pages/builds/latest -q .status"
