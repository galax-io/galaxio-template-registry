#!/usr/bin/env bash
# release_workflow_test.sh — what the release workflow promises (BCKLG-1297): a pushed vX.Y.Z tag publishes a
# GitHub Release with git-cliff's notes, a tag off main and release/X.Y.0 is refused, only the newest version is
# the latest release, and the phases of release-build.yml are gone. Hermetic: the steps run against a local repository.
# shellcheck disable=SC2016 # the patterns hold the text of a workflow, `${{ }}` and `$VAR` as written there
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
RELEASE="$ROOT/.github/workflows/release.yml"

pass=0
fail=0
check() {
  local description=$1
  shift
  if "$@"; then
    printf '  PASS %s\n' "$description"
    pass=$((pass + 1))
  else
    printf '  FAIL %s\n' "$description" >&2
    fail=$((fail + 1))
  fi
}
contains() { [ -f "$1" ] && grep -Eq -- "$2" "$1"; }
lacks() { [ -f "$1" ] && ! grep -Eq -- "$2" "$1"; }

check 'the release workflow exists' test -f "$RELEASE"
check 'a pushed version tag starts it' contains "$RELEASE" "^    tags: \\['v\\[0-9\\]\\*\\.\\[0-9\\]\\*\\.\\[0-9\\]\\*'\\]$"
check 'it can be started by hand for an existing tag' contains "$RELEASE" '^  workflow_dispatch:'
check 'the tag comes from the input or from the pushed ref' contains "$RELEASE" 'inputs\.tag \|\| github\.ref_name'
check 'no other workflow calls it' lacks "$RELEASE" '^  workflow_call:'
check 'one publication per tag, so a waiting tag is not replaced by a newer one' contains "$RELEASE" '^  group: release-\$\{\{ inputs\.tag \|\| github\.ref_name \}\}$'
check 'the default token only reads' contains "$RELEASE" '^  contents: read$'
# A private repository names its own runner in CI_RUNNER; a public one sets none and runs on GitHub's VM, as in the
# other workflows of the template (rules.yml, speckit.yml).
check 'it runs on the runner the repository names in CI_RUNNER, else on a GitHub VM' contains "$RELEASE" "^    runs-on: \\$\\{\\{ vars\\.CI_RUNNER \\|\\| 'ubuntu-latest' \\}\\}$"
check 'the job that makes the release may write it' contains "$RELEASE" '^      contents: write$'
check 'the job reads pull requests, which git-cliff asks the API for' contains "$RELEASE" '^      pull-requests: read$'
check 'it asks for no other permission' lacks "$RELEASE" '^[[:space:]]+(issues|packages|id-token|actions|checks|deployments):'
check 'the name of the tag is checked before a ref of it is fetched' contains "$RELEASE" '\^v\[0-9\]\+\\\.\[0-9\]\+\\\.\[0-9\]\+\$'
check 'the release branch is compared as text, not as a pattern' contains "$RELEASE" 'grep -qxF "\$release_branch"'
check 'git-cliff is pinned and checksum-verified' contains "$RELEASE" 'GIT_CLIFF_SHA512'
check 'the notes are those of the tag, from the release before it on its own line' contains "$RELEASE" 'git-cliff --config cliff\.toml --tag "\$TAG" --strip header'
check 'git-cliff asks the API for the login and the pull request of each commit, with the token of the run' contains "$RELEASE" 'GITHUB_TOKEN: \$\{\{ github\.token \}\}'
check 'the notes step does not work offline' lacks "$RELEASE" 'git-cliff .*--offline'
check 'the newest tag by date is not taken for the tag that was pushed' lacks "$RELEASE" 'git-cliff .*--latest'
check 'the release is made by gh, not by a third-party action' contains "$RELEASE" 'gh release create "\$TAG" --verify-tag --title "\$TAG"'
check 'no third-party action makes the release' lacks "$RELEASE" 'softprops/'
check 'no step of a pull request runs here' lacks "$RELEASE" 'pull_request'
check 'release-build.yml and the phase script are gone' test ! -e "$ROOT/.github/workflows/release-build.yml" -a ! -e "$ROOT/scripts/release-phase.sh" -a ! -e "$ROOT/scripts/release-phase_test.sh"

# The steps that decide the release, run as written in the workflow against a repository with a remote.
step_of() { # <step name> -> the script of that step, unindented
  awk -v n="- name: $1" 'index($0, n) { on = 1; next } on && /^      - name:/ { exit } on && /run: \|/ { run = 1; next } on && run { sub(/^          /, ""); print }' "$RELEASE"
}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/tmp"
step_of 'Validate the tag name' >"$tmp/name.sh"
step_of 'Validate the tag placement and choose the latest release' >"$tmp/place.sh"
step_of 'Generate the release notes' >"$tmp/notes.sh"
step_of 'Create the GitHub release' >"$tmp/create.sh"
step_of 'Check the version of the registry' >"$tmp/registry.sh"
check 'the steps are found in the workflow' test -s "$tmp/registry.sh" -a -s "$tmp/name.sh" -a -s "$tmp/place.sh" -a -s "$tmp/notes.sh" -a -s "$tmp/create.sh"

git init -q --bare -b main "$tmp/origin.git"
git init -q -b main "$tmp/work"
(
  cd "$tmp/work"
  git config user.name tester && git config user.email t@example.com
  git remote add origin "$tmp/origin.git"
  # [remote.github] is the last section of the file: the steps run here with no network, so the copy has none and
  # git-cliff falls back to the author's name and the commit.
  [ ! -f "$ROOT/cliff.toml" ] || cp "$ROOT/cliff.toml" cliff.toml
  sed -i.bak '/^\[remote\.github\]/,$d' cliff.toml && rm -f cliff.toml.bak
  echo a >a && git add -A && git commit -q -m 'feat: first' && git tag v0.1.0
  echo r >r && git add -A && git commit -q -m 'feat: second, a candidate' && git tag v0.2.0-rc1
  echo b >b && git add -A && git commit -q -m 'feat: second' -m 'Refs: BCKLG-7' -m '* feat: inner one' -m '* fix: inner two' && git tag v0.2.0
  git push -q origin main --tags
  git branch release/0.1.0 v0.1.0
  git checkout -q release/0.1.0
  echo p >p && git add -A && git commit -q -m 'fix: patch of the old line' -m 'Refs: BCKLG-8, BCKLG-9' && git tag v0.1.1
  git push -q origin release/0.1.0 --tags
  git checkout -q -b stray v0.1.1
  echo s >s && git add -A && git commit -q -m 'fix: off the branches' && git tag v0.1.2
  git push -q origin refs/tags/v0.1.2
  git checkout -q main
)
run_step() { # <script> <tag> -> its status; the output of the step is in $tmp/out
  : >"$tmp/out"
  (cd "$tmp/work" && git checkout -q --detach "refs/tags/$2" && env TAG="$2" GITHUB_OUTPUT="$tmp/out" RUNNER_TEMP="$tmp/tmp" bash "$1" >"$tmp/log" 2>&1)
}
out_has() { [ "$1" -eq 0 ] && grep -qx "$2" "$tmp/out"; }
placed() { run_step "$tmp/place.sh" "$1"; }
placed v0.2.0 && rc=0 || rc=$?
check 'the newest version on main is the latest release, though a candidate sorts after it' out_has "$rc" 'latest=true'
placed v0.1.1 && rc=0 || rc=$?
check 'a patch on release/X.Y.0 is made, and is not the latest release' out_has "$rc" 'latest=false'
placed v0.1.2 && rc=0 || rc=$?
check 'a tag on neither main nor its release branch is refused' test "$rc" -ne 0
run_name() { env TAG="$1" bash "$tmp/name.sh" >"$tmp/log" 2>&1; }
run_name 'v1.2' && rc=0 || rc=$?
check 'a tag that is not vX.Y.Z is refused by its name' test "$rc" -ne 0
run_name v0.2.0 && rc=0 || rc=$?
check 'a tag shaped like vX.Y.Z passes the name check' test "$rc" -eq 0
# The version of galaxio-registry.yaml is moved by a pull request, so a tag must name it.
registry_of() { # <tag> <version in the manifest> -> its status
  mkdir -p "$tmp/registry" && printf 'apiVersion: galaxio.io/v1\nkind: TemplateRegistry\nversion: %s\npacks: []\n' "$2" >"$tmp/registry/galaxio-registry.yaml"
  (cd "$tmp/registry" && env TAG="$1" bash "$tmp/registry.sh" >"$tmp/log" 2>&1)
}
registry_of v0.2.0 0.2.0 && rc=0 || rc=$?
check 'a tag that names the version of the registry passes' test "$rc" -eq 0
registry_of v0.2.1 0.2.0 && rc=0 || rc=$?
check 'a tag that does not name the version of the registry is refused' test "$rc" -ne 0
if command -v git-cliff >/dev/null 2>&1; then
  notes_of() { # <tag> -> its status; the notes are in $tmp/tmp/notes.md
    rm -f "$tmp/tmp/notes.md"
    (cd "$tmp/work" && git checkout -q --detach "refs/tags/$1" && env TAG="$1" GITHUB_REPOSITORY=galax-io/example RUNNER_TEMP="$tmp/tmp" bash "$tmp/notes.sh" >"$tmp/log" 2>&1)
  }
  notes_say() { [ "$1" -eq 0 ] && grep -qi -- "$2" "$tmp/tmp/notes.md"; }
  notes_not() { [ "$1" -eq 0 ] && ! grep -qi -- "$2" "$tmp/tmp/notes.md"; }
  notes_of v0.2.0 && rc=0 || rc=$?
  check 'the notes of the newest tag are its own, with a link from the release before it, not from a candidate' notes_say "$rc" 'compare/v0.1.0\.\.\.v0.2.0'
  check 'the notes of v0.2.0 name v0.2.0' notes_say "$rc" '^# .* 0\.2\.0$'
  check 'the notes have the heading of GitHub: what changed' notes_say "$rc" "^## What's Changed$"
  check 'the changes are in groups' notes_say "$rc" '^### Features$'
  check 'a change names its author' notes_say "$rc" 'second by tester'
  check 'the notes name no task of the backlog' notes_not "$rc" 'BCKLG'
  check 'the notes link nothing of the backlog' notes_not "$rc" 'galaxio-sdlc-backlog'
  check 'the notes have no block of delivered tasks' notes_not "$rc" 'Delivered tasks'
  check 'the lines a squash merge lists under a commit are not notes of their own' notes_not "$rc" 'inner one'
  check 'no list of the people apart from the new ones' notes_not "$rc" '^## Contributors$'
  notes_of v0.1.1 && rc=0 || rc=$?
  check 'a patch tagged after a newer version is published with its own notes' notes_say "$rc" '^# .* 0\.1\.1$'
  check 'the notes of a patch name the patch, not the newer version' notes_say "$rc" 'patch of the old line'
  check 'the link of a patch starts at the release of its own line' notes_say "$rc" 'compare/v0.1.0\.\.\.v0.1.1'
  check 'a patch that carries tasks in its Refs names none of them' notes_not "$rc" 'BCKLG'
  notes_of v0.1.0 && rc=0 || rc=$?
  check 'the notes of the first version are its own and have no link' notes_not "$rc" 'compare/'
  check 'the notes of the first version name it' notes_say "$rc" '^# .* 0\.1\.0$'
  notes_of v0.2.0 && rc=0 || rc=$?
  check 'a tag run again, with newer tags in the repository, gets its own notes, not theirs' notes_not "$rc" 'patch of the old line'
  # The first-time contributors come from the API; the fixtures have none, so the context of the notes is given one.
  # A contributor with no login (an e-mail GitHub does not know) and a bot must not reach the list, nor its heading.
  contributors_notes() { # <JSON list of contributors> -> the notes of v0.2.0 with them, on stdout
    (cd "$tmp/work" && git-cliff --config cliff.toml --context -o "$tmp/ctx0.json" --tag v0.2.0 v0.1.0..v0.2.0 >/dev/null 2>&1 &&
      python3 -I -c 'import json,sys; c=json.load(open(sys.argv[1])); c[0]["github"]={"contributors":json.loads(sys.argv[3])}; json.dump(c,open(sys.argv[2],"w"))' "$tmp/ctx0.json" "$tmp/ctx.json" "$1" &&
      git-cliff --config cliff.toml --from-context "$tmp/ctx.json" --strip header)
  }
  people='[{"username":"dependabot[bot]","pr_number":1,"pr_labels":[],"is_first_time":true},{"username":null,"pr_number":2,"pr_labels":[],"is_first_time":true},{"username":"alice","pr_number":3,"pr_labels":[],"is_first_time":true},{"username":"bob","pr_number":4,"pr_labels":[],"is_first_time":false}]'
  contributors_notes "$people" >"$tmp/people.md" 2>&1 && rc=0 || rc=$?
  people_say() { [ "$1" -eq 0 ] && grep -qi -- "$2" "$tmp/people.md"; }
  people_not() { [ "$1" -eq 0 ] && ! grep -qi -- "$2" "$tmp/people.md"; }
  check 'a first-time contributor is named with the pull request' people_say "$rc" '^- @alice made their first contribution in \[#3\]'
  check 'a bot is not a new contributor' people_not "$rc" 'dependabot'
  check 'a contributor with no login is not named' people_not "$rc" '#2'
  check 'one who contributed before is not new' people_not "$rc" '@bob'
  contributors_notes '[{"username":"dependabot[bot]","pr_number":1,"pr_labels":[],"is_first_time":true},{"username":null,"pr_number":2,"pr_labels":[],"is_first_time":true}]' >"$tmp/people.md" 2>&1 && rc=0 || rc=$?
  check 'the heading of the new contributors is not there when there are none to name' people_not "$rc" 'New Contributors'
else
  printf '  SKIP the notes of the release (git-cliff is not installed)\n'
fi

# The step that makes the release, with a gh that only says what it was asked: a new release is created, one that
# exists is edited, and only the newest version is the latest.
mkdir -p "$tmp/bin"
cat >"$tmp/bin/gh" <<'STUB'
#!/usr/bin/env bash
echo "gh $*" >>"$GH_LOG"
if [ "$1 $2" = "release view" ]; then [ -f "$GH_EXISTS" ]; exit; fi
STUB
chmod +x "$tmp/bin/gh"
create() { # <tag> <latest> -> its status; what gh was asked is in $tmp/gh.log
  : >"$tmp/gh.log"
  env PATH="$tmp/bin:$PATH" GH_LOG="$tmp/gh.log" GH_EXISTS="$tmp/exists" TAG="$1" LATEST="$2" RUNNER_TEMP="$tmp/tmp" bash "$tmp/create.sh" >"$tmp/log" 2>&1
}
gh_asked() { [ "$1" -eq 0 ] && grep -q -- "$2" "$tmp/gh.log"; }
rm -f "$tmp/exists"
create v0.2.0 true && rc=0 || rc=$?
check 'a release that does not exist is created for the tag, as the latest one' gh_asked "$rc" 'release create v0.2.0 --verify-tag --title v0.2.0 --notes-file .*notes.md --latest=true'
create v0.1.1 false && rc=0 || rc=$?
check 'a patch of an older line is created and is not the latest one' gh_asked "$rc" 'release create v0.1.1 .*--latest=false'
: >"$tmp/exists"
create v0.2.0 true && rc=0 || rc=$?
check 'a release that exists is edited, not created again' gh_asked "$rc" 'release edit v0.2.0 --title v0.2.0 --notes-file .*notes.md --latest=true'
check 'a release that exists is not created again' bash -c '! grep -q "release create" "$1"' _ "$tmp/gh.log"

printf '%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
