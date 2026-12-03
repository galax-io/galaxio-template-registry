#!/usr/bin/env bash
#
# pre-commit_test.sh — tests for what pre-commit does with an unformatted file of a commit.
#
# Hermetic: a repository in a temp directory, and a stub of shfmt whose one rule is "no two spaces in a row"
# (a file that says SYNTAX cannot be parsed). The hook runs as git runs it, through `git commit` with core.hooksPath.

set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

pass=0
fail=0
check() {
  if [ "$2" = "$3" ]; then
    printf '  ✓ %s\n' "$1"
    pass=$((pass + 1))
  else
    printf '  ✗ %s\n     expected [%s], got [%s]\n' "$1" "$3" "$2"
    fail=$((fail + 1))
  fi
}

mkdir -p "$tmp/bin" "$tmp/repo/.githooks"
# shfmt -i 2 -ci [-w] [<file>]: prints the formatted text (of stdin without a file), or writes it; a text that says SYNTAX is refused
cat >"$tmp/bin/shfmt" <<'STUB'
#!/usr/bin/env bash
file="${!#}"
if [ -f "$file" ]; then text="$(cat "$file")"; else text="$(cat)"; fi
case "$text" in *SYNTAX*) exit 2 ;; esac
out="$(printf '%s\n' "$text" | sed 's/  */ /g')"
case " $* " in *' -w '*) printf '%s\n' "$out" >"$file" ;; *) printf '%s\n' "$out" ;; esac
STUB
chmod +x "$tmp/bin/shfmt"
cp "$here/pre-commit" "$here/format-check" "$tmp/repo/.githooks/"
chmod +x "$tmp/repo/.githooks/"*
export PATH="$tmp/bin:$PATH" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
cd "$tmp/repo" || exit 1
git init -q
git config user.email t@t
git config user.name t
echo 'one two' >kept.sh
git add kept.sh
git commit -qm base
git config core.hooksPath .githooks

commit() { # <git commit args...> -> exit code in $rc, output in $tmp/out
  rc=0
  git commit -qm c "$@" >"$tmp/out" 2>&1 || rc=$?
}
reset() {
  git reset -q --hard
  git clean -fdq -e .githooks
}
tracked_changes() { git status --short --untracked-files=no | tr -d '\n'; }

echo "pre-commit:"

printf 'a   b\n' >bad.sh
printf 'c   d\n' >'bad one.sh'
git add bad.sh 'bad one.sh'
commit
check "unformatted files: committed" "$rc" 0
check "unformatted shell: formatted in the commit" "$(git show HEAD:bad.sh 2>/dev/null)" 'a b'
check "unformatted shell, a space in its name: formatted in the commit" "$(git show 'HEAD:bad one.sh' 2>/dev/null)" 'c d'
check "unformatted files: the working copy is the commit" "$(tracked_changes)" ""
check "unformatted files: said" "$(grep -c 'bad.sh' "$tmp/out")" 1
reset

printf 'x y\n' >good.sh
git add good.sh
commit
check "formatted file: committed" "$rc" 0
check "formatted file: nothing said" "$(cat "$tmp/out")" ""
reset

printf 'p   q\n' >part.sh
git add part.sh
printf 'p   q\nnot staged\n' >part.sh
commit
check "unformatted file staged in part: refused" "$rc" 1
check "unformatted file staged in part: named" "$(grep -c '  part.sh' "$tmp/out")" 1
check "unformatted file staged in part: the index is untouched" "$(git show :part.sh)" 'p   q'
check "unformatted file staged in part: the working copy is untouched" "$(cat part.sh)" "$(printf 'p   q\nnot staged')"
reset

printf 'p q\n' >part-good.sh
git add part-good.sh
printf 'p q\nnot   staged\n' >part-good.sh
commit
check "formatted file staged in part: committed as staged" "$rc:$(git show HEAD:part-good.sh 2>/dev/null)" '0:p q'
reset

printf 'one   three\n' >kept.sh
commit -a
check "commit -a: formatted in the commit" "$rc:$(git show HEAD:kept.sh)" '0:one three'
check "commit -a: the index and the working copy are the commit" "$(tracked_changes)" ""
reset

# `git commit <path>` commits from an index of its own: what the hook adds there never reaches the repository's index.
printf 'one   four\n' >kept.sh
commit kept.sh
check "commit <path> of an unformatted file: refused" "$rc" 1
check "commit <path> of an unformatted file: the working copy is untouched" "$(cat kept.sh)" 'one   four'
reset

printf 'SYNTAX   x\n' >broken.sh
git add broken.sh
commit
check "file the formatter cannot read: refused" "$rc" 1
reset

mkdir -p .specify
printf 'a   b\n' >.specify/kit.sh
git add .specify/kit.sh
commit
check "a file under the excluded paths: committed as it is" "$rc:$(git show HEAD:.specify/kit.sh)" '0:a   b'
reset

printf 'a   b\n' >outside.sh
printf 'x y\n' >fresh.sh
git add fresh.sh
commit
check "a formatted file staged, an unformatted file not staged: committed" "$rc" 0
check "an unformatted file not staged: left as it is and unstaged" "$(cat outside.sh):$(git status --short outside.sh)" 'a   b:?? outside.sh'
reset

printf 'a   b\n' >only.sh
git add only.sh
rc=0
bash .githooks/format-check --all >/dev/null 2>&1 || rc=$?
check "format-check --all, as CI runs it: refuses" "$rc" 1
check "format-check --all, as CI runs it: changes nothing" "$(cat only.sh)" 'a   b'

echo "pre-commit: $pass passed, $fail failed"
[ "$fail" = 0 ]
