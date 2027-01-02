#!/usr/bin/env python3
"""Keep WallpaperMotor, a personal build of WallpaperMachine, on upstream's main branch.

    python3 scripts/motor.py update     # origin/main + identity + branches -> merge, build, test
    python3 scripts/motor.py install    # sign that build, replace the installed app and open it

`update` rebuilds the `wallpapermotor` branch from upstream's `main`, `wallpapermotor-base`
(name, bundle IDs, this script) and the branches in scripts/motor_branches.txt. Nothing is
committed on `wallpapermotor` by hand: the next update would drop it. The branch only moves when
the merge, the tests and the build pass; its last state stays as `wallpapermotor-previous`.
Every run also refreshes the list of changes in .github/README.md, which GitHub shows before README.md,
and force-pushes `wallpapermotor` to the `fork` remote.
`install` quits the running copy, and the first time backs up the library and copies the settings.
"""
import argparse
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import urllib.request

from lib.paths import ROOT, app_bundle

UPSTREAM = "https://github.com/MMFoundation/WallpaperMachine.git"
BASE = "origin/main"
PRODUCT = "wallpapermotor"
IDENTITY = "wallpapermotor-base"
BRANCHES = "scripts/motor_branches.txt"
BUILT = "motor.built"
README = ".github/README.md"
START, END = "<!-- changes:start -->", "<!-- changes:end -->"
FORK, OWNER = "https://github.com/michi-onl/WallpaperMotor", "michi-onl"
PULLS = "https://api.github.com/repos/MMFoundation/WallpaperMachine/pulls?state=all&per_page=100&page="
OLD_DOMAIN, DOMAIN = "app.wallpapermachine", "onl.michi.wallpapermotor"
INSTALLED = Path("/Applications/WallpaperMotor.app")
RUNNING = r"^/Applications/Wallpaper(Machine|Motor)\.app/Contents/MacOS/WallpaperMachine"
SUPPORT = Path.home() / "Library/Application Support/WallpaperMachine"
BACKUP = SUPPORT.with_name("WallpaperMachine-before-WallpaperMotor")


class MotorError(Exception):
    """The update or installation stopped; the message says what to do."""


def git(*arguments, root=ROOT, check=True):
    done = subprocess.run(["git", "-C", str(root), *arguments], capture_output=True, text=True)
    if check and done.returncode:
        raise MotorError(f"git {' '.join(arguments)}: {done.stderr.strip() or done.stdout.strip()}")
    return done.stdout.strip() if check else done


def run(*command):
    print("→", *command, flush=True)
    if subprocess.run(list(map(str, command)), cwd=ROOT).returncode:
        raise MotorError(f"{' '.join(map(str, command))} failed")


def fetch_upstream():
    # Without the user's settings: a rewrite of GitHub URLs to SSH would wait for a key in the scheduled job.
    environment = os.environ | {"GIT_CONFIG_GLOBAL": "/dev/null", "GIT_TERMINAL_PROMPT": "0"}
    try:
        done = subprocess.run(
            ["git", "-C", str(ROOT), "fetch", "--quiet", "--no-tags", UPSTREAM, f"refs/heads/main:refs/remotes/{BASE}"],
            env=environment, capture_output=True, text=True, timeout=300)
    except subprocess.TimeoutExpired:
        raise MotorError(f"Fetching {BASE} took over five minutes.") from None
    if done.returncode:
        raise MotorError(f"Could not fetch {BASE}: {done.stderr.strip()}")


def branches(root=ROOT):
    lines = git("show", f"{IDENTITY}:{BRANCHES}", root=root).splitlines()
    return [IDENTITY, *(line.strip() for line in lines if line.strip() and not line.startswith("#"))]


def merge(base, names, root=ROOT):
    """Check out `base` and merge `names`; returns the branches that added nothing."""
    empty = []
    git("checkout", "--quiet", "--detach", base, root=root)
    for name in names:
        before = git("rev-parse", "HEAD^{tree}", root=root)
        done = git("-c", "rerere.enabled=true", "-c", "rerere.autoupdate=true", "merge", "--no-ff", "--quiet",
                   "-m", f"Merge {name}", name, root=root, check=False)
        if done.returncode:
            conflicts = git("diff", "--name-only", "--diff-filter=U", root=root)
            merging = git("rev-parse", "--verify", "--quiet", "MERGE_HEAD", root=root, check=False).returncode == 0
            if conflicts or not merging:
                head = git("rev-parse", "--short", "HEAD", root=root)
                git("merge", "--abort", root=root, check=False)
                raise MotorError(
                    f"{name} does not merge onto {base}: {' '.join(conflicts.split()) or done.stderr.strip()}\n"
                    f"If {base} already contains it, remove it from {BRANCHES} on {IDENTITY}. Otherwise resolve it once; "
                    f"git remembers the result for the next update:\n  git config rerere.enabled true\n"
                    f"  git checkout --detach {head} && git merge {name}\n  (fix, git add, git commit)\n  git checkout {PRODUCT}")
            git("commit", "--quiet", "--no-edit", root=root)
        if git("rev-parse", "HEAD^{tree}", root=root) == before:
            empty.append(name)
    return empty


def merged(base, names, root=ROOT):
    """Merge in a temporary worktree; returns the merge commit and the branches that added nothing.

    In `root` the merges would rewrite every file the branches touch, and the builds would
    recompile files that end up as they were.
    """
    with tempfile.TemporaryDirectory() as directory:
        worktree = Path(directory) / "merge"
        git("worktree", "add", "--quiet", "--detach", worktree, base, root=root)
        try:
            empty = merge(base, names, root=worktree)
            return git("rev-parse", "HEAD", root=worktree), empty
        finally:
            git("worktree", "remove", "--force", worktree, root=root)


def own_pulls():
    """The fork's pull requests to upstream, newest first."""
    found, page = [], 1
    while True:
        with urllib.request.urlopen(f"{PULLS}{page}", timeout=30) as response:
            pulls = json.load(response)
        found += [pull for pull in pulls if (pull["head"]["label"] or "").startswith(f"{OWNER}:")]
        if len(pulls) < 100:
            return found
        page += 1


def contains(branch, other, root=ROOT):
    return git("merge-base", "--is-ancestor", other, branch, root=root, check=False).returncode == 0


def unlisted(base, names, root=ROOT):
    """The fork's other branches with changes to `base`: {name: ref}. One without shared history holds files, not a change."""
    refs = git("for-each-ref", "--format=%(refname)", "refs/remotes/fork", root=root).splitlines()
    found = {ref.removeprefix("refs/remotes/fork/"): ref for ref in refs}
    return {name: ref for name, ref in found.items() if name not in (*names, "HEAD", PRODUCT, IDENTITY)
            and not contains(base, ref, root) and git("merge-base", base, ref, root=root, check=False).returncode == 0}


def stacked_on(base, name, refs, root=ROOT):
    """The closest other branch in `refs` whose commits `name` contains, without those already in `base`."""
    parents = [other for other, ref in refs.items() if other not in (name, IDENTITY)
               and contains(refs[name], ref, root) and not contains(ref, refs[name], root) and not contains(base, ref, root)]
    return max(parents, key=lambda other: int(git("rev-list", "--count", f"{base}..{refs[other]}", root=root)), default=None)


def changes(base, names, pulls, root=ROOT):
    """The README's list: what each branch changes, which one it is stacked on and where its pull request stands.

    The fork's branches that are not in the build follow in a table of their own.
    """
    def link(pull):
        return f"[#{pull['number']}]({pull['html_url']})"

    def pull_of(name):
        return next((pull for pull in pulls if pull["head"]["label"] == f"{OWNER}:{name}"), None)

    def row(name):
        parent = None
        if name == IDENTITY:
            title, state = "Own name, bundle IDs and build script, without upstream's update feed", "Stays here"
        else:
            parent = stacked_on(base, name, refs, root=root)
            # The first commit of its own: not one of a branch that it starts from or merges.
            own = [f"{base}..{refs[name]}", *(f"^{ref}" for ref in refs.values()
                                              if contains(refs[name], ref, root) and not contains(ref, refs[name], root))]
            title = (git("log", "--reverse", "--first-parent", "--no-merges", "--format=%s", *own, "--", root=root).splitlines() or [name])[0]
            pull = pull_of(name)
            if pull is None:
                state = "Not proposed yet"
            elif pull["merged_at"]:
                state = f"{link(pull)}, merged"
            else:
                state = f"{link(pull)}, {pull['state']}"
        branch = f"[`{name}`]({FORK}/compare/{parent or 'main'}...{name})" + (f", stacked on `{parent}`" if parent else "")
        return f"| {title.replace('|', chr(92) + '|')} | {branch} | {state} |"

    # A merged pull request's branch is in the last list instead.
    others = {name: ref for name, ref in unlisted(base, names, root).items() if not (pull_of(name) or {}).get("merged_at")}
    refs = {name: name for name in names} | others
    header = ["| Change | Branch | Upstream |", "|---|---|---|"]
    commit = git("rev-parse", f"{base}^{{commit}}", root=root)
    lines = [f"Based on upstream [main ({commit[:7]})]({UPSTREAM.removesuffix('.git')}/commit/{commit}).", "",
             *header, *map(row, names)]
    if others:
        lines += ["", "These branches are not in the build:", "", *header, *map(row, others)]
    listed = {f"{OWNER}:{name}" for name in names}
    merged = [pull for pull in pulls if pull["merged_at"] and pull["head"]["label"] not in listed]
    if merged:
        lines += ["", "These changes of mine are already in upstream:", "", *(f"- {pull['title']} ({link(pull)})" for pull in merged)]
    return "\n".join(lines)


def refresh_readme(base, names):
    try:
        pulls = own_pulls()
    except (OSError, ValueError) as error:
        print(f"Left {README} as it was; GitHub did not list the pull requests: {error}", file=sys.stderr)
        return
    path = ROOT / README
    before, rest = path.read_text(encoding="utf-8").split(START)
    path.write_text(f"{before}{START}\n{changes(base, names, pulls)}\n{END}{rest.split(END)[1]}", encoding="utf-8")
    if git("status", "--porcelain", "--", README):
        git("commit", "--quiet", "-m", "Update the list of changes in the README", "--", README)


def publish():
    # Forced, as every update rebuilds the branch. BatchMode: the scheduled job cannot answer a prompt.
    try:
        done = subprocess.run(["git", "-C", str(ROOT), "push", "--quiet", "--force", "fork", f"{PRODUCT}:{PRODUCT}"],
                              env=os.environ | {"GIT_SSH_COMMAND": "ssh -o BatchMode=yes"}, capture_output=True, text=True, timeout=300)
    except subprocess.TimeoutExpired:
        raise MotorError(f"Pushing {PRODUCT} took over five minutes; the next update tries again.") from None
    if done.returncode:
        raise MotorError(f"Could not push {PRODUCT}; the next update tries again: {done.stderr.strip()}")


def update():
    if git("status", "--porcelain"):
        raise MotorError(f"{ROOT} has uncommitted changes; commit them on their own branch first.")
    fetch_upstream()
    short = git("rev-parse", "--short=7", BASE)
    names = branches()
    wanted = " ".join(git("rev-parse", "--short=12", f"{name}^{{commit}}") for name in [BASE, *names])
    built = git("config", "--get", BUILT, check=False).stdout.strip()
    if built == wanted:
        if git("branch", "--show-current") == PRODUCT:
            refresh_readme(BASE, names)
            publish()
        print(f"Up to date with {BASE} ({short}).")
        return None
    start = git("symbolic-ref", "--quiet", "--short", "HEAD", check=False).stdout.strip() or git("rev-parse", "HEAD")
    git("config", "--unset-all", BUILT, check=False)
    try:
        commit, empty = merged(BASE, names)
        git("checkout", "--quiet", "--detach", commit)
        refresh_readme(BASE, names)
        run("xcodegen", "generate", "--quiet")
        if git("status", "--porcelain", "--", "WallpaperMachine.xcodeproj"):
            git("commit", "--quiet", "-m", "Regenerate the Xcode project", "--", "WallpaperMachine.xcodeproj")
        # Packaging changes the built app in place, so the next one starts without it.
        products = app_bundle("Release").parent
        shutil.rmtree(app_bundle("Release"), ignore_errors=True)
        for image in products.glob("*.dmg*"):
            image.unlink()
        # Recompiles only changed Swift files. Upstream's whole-module Release recompiles the app for any change.
        run(sys.executable, "scripts/build.py", "--configuration", "Release", "--xcode-setting", "SWIFT_COMPILATION_MODE=singlefile")
        run(sys.executable, "scripts/package.py", "--configuration", "Release", "--check")
        # After the build: the tests link the renderer that it compiles.
        run(sys.executable, "scripts/test.py")
    except BaseException:
        git("checkout", "--quiet", "--force", start)
        raise
    if git("rev-parse", "--verify", "--quiet", PRODUCT, check=False).returncode == 0:
        git("branch", "--force", f"{PRODUCT}-previous", PRODUCT)
    git("checkout", "--quiet", "-B", PRODUCT)
    git("config", BUILT, wanted)
    for name in empty:
        print(f"{BASE} already contains {name}; remove it from {BRANCHES} on {IDENTITY}.")
    publish()
    return f"{BASE} ({short}) is built. Install it: python3 {ROOT}/scripts/motor.py install"


def quit_running():
    def pids():
        return [int(pid) for pid in subprocess.run(["pgrep", "-f", RUNNING], capture_output=True, text=True).stdout.split()]
    for pid in pids():
        os.kill(pid, signal.SIGTERM)  # The app turns it into an ordinary quit.
    for _ in range(120):
        if not pids():
            return
        time.sleep(0.5)
    raise MotorError("The running app did not quit within a minute; quit it and run install again.")


def adopt_data():
    """First installation: keep a copy of the library, and start with the official app's settings."""
    if INSTALLED.exists() or BACKUP.exists() or not SUPPORT.exists():
        return
    staging = BACKUP.with_name(BACKUP.name + ".partial")
    shutil.rmtree(staging, ignore_errors=True)
    run("cp", "-Rcp", SUPPORT, staging)  # APFS clone: takes no space until files change.
    settings = staging / f"{OLD_DOMAIN}.plist"
    run("defaults", "export", OLD_DOMAIN, settings)
    run("defaults", "import", DOMAIN, settings)
    staging.rename(BACKUP)
    print(f"Backed up the library and settings to {BACKUP}")


def install():
    if not git("config", "--get", BUILT, check=False).stdout.strip():
        raise MotorError("There is no finished build; run update first.")
    app = app_bundle("Release")
    if not list(app.parent.glob("*.dmg.sha256")):  # package.py writes it last.
        try:
            run(sys.executable, "scripts/package.py", "--configuration", "Release", "--sign-identity", "Apple Development")
        except MotorError:
            git("config", "--unset-all", BUILT, check=False)
            raise MotorError("Packaging failed and left the build half signed; run update again, then install.") from None
    quit_running()
    adopt_data()
    staging, old = INSTALLED.with_suffix(".new"), INSTALLED.with_suffix(".old")
    for leftover in (staging, old):
        shutil.rmtree(leftover, ignore_errors=True)
    run("ditto", app, staging)
    if INSTALLED.exists():
        INSTALLED.rename(old)
    staging.rename(INSTALLED)
    shutil.rmtree(old, ignore_errors=True)
    run("open", INSTALLED)
    return f"Installed {INSTALLED}"


def notify(message):
    subprocess.run(["osascript", "-e", "on run argv", "-e", 'display notification (item 1 of argv) with title "WallpaperMotor"',
                    "-e", "end run", message], check=False)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=["update", "install"])
    parser.add_argument("--notify", action="store_true", help="Also show the result as a notification (the scheduled job).")
    args = parser.parse_args()
    try:
        message = {"update": update, "install": install}[args.command]()
    except (MotorError, OSError) as error:
        print(error, file=sys.stderr)
        if args.notify:
            notify(f"{args.command} failed: {str(error).splitlines()[0]}")
        return 1
    if message:
        print(message)
        if args.notify:
            notify(message)
    return 0


if __name__ == "__main__":
    sys.exit(main())
