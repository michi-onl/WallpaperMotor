"""`motor.merge`: branches land on the base ref, merged ones are named, and a conflict leaves no half-merged tree.
`motor.changes`: the README names every branch with its pull request and the branch it is stacked on, and
the fork's branches that are not in the build."""
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import motor


class MergeTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.git("init", "--quiet", "--initial-branch=main")
        for key, value in (("user.name", "t"), ("user.email", "t@example.com"), ("commit.gpgsign", "false"),
                           ("core.hooksPath", "/dev/null")):
            self.git("config", key, value)
        self.commit("file", "base")
        self.git("branch", "base")

    def git(self, *arguments):
        return motor.git(*arguments, root=self.root)

    def commit(self, name, text):
        (self.root / name).write_text(text)
        self.git("add", name)
        self.git("commit", "--quiet", "-m", text)

    def branch(self, name, file, text):
        self.git("checkout", "--quiet", "-b", name, "base")
        self.commit(file, text)

    def test_merges_and_names_a_branch_the_base_already_contains(self):
        self.branch("one", "one", "1")
        self.branch("two", "two", "2")
        self.git("checkout", "--quiet", "main")
        self.commit("two", "2")
        self.git("update-ref", "refs/remotes/origin/main", "main")
        self.assertEqual(motor.merge("origin/main", ["one", "two"], root=self.root), ["two"])
        self.assertEqual((self.root / "one").read_text(), "1")

    def test_a_conflict_stops_clean_and_its_resolution_is_reused(self):
        self.branch("one", "file", "1")
        self.branch("two", "file", "2")
        self.git("update-ref", "refs/remotes/origin/main", "base")
        with self.assertRaisesRegex(motor.MotorError, "two does not merge onto origin/main: file"):
            motor.merge("origin/main", ["one", "two"], root=self.root)
        self.assertEqual(self.git("status", "--porcelain"), "")

        self.git("config", "rerere.enabled", "true")
        motor.git("merge", "two", root=self.root, check=False)
        self.commit("file", "resolved")
        motor.merge("origin/main", ["one", "two"], root=self.root)
        self.assertEqual((self.root / "file").read_text(), "resolved")

    def test_merging_leaves_the_working_tree_alone(self):
        self.branch("one", "one", "1")
        self.git("checkout", "--quiet", "main")
        commit, empty = motor.merged("base", ["one"], root=self.root)
        self.assertEqual((self.git("show", f"{commit}:one"), empty), ("1", []))
        self.assertFalse((self.root / "one").exists())
        self.assertEqual(len(self.git("worktree", "list").splitlines()), 1)

    def test_the_readme_lists_each_branch_and_where_its_pull_request_stands(self):
        self.git("update-ref", "refs/remotes/origin/main", "base")
        base_commit = self.git("rev-parse", "origin/main")
        for name in ("new", "open", "closed", "merged"):
            self.branch(name, name, f"Add {name} | part")
            self.commit(name, "Later fix")
        pulls = [{"number": number, "title": f"feat: {name}", "html_url": f"https://pr/{number}", "state": state,
                  "merged_at": merged, "head": {"label": f"{motor.OWNER}:{name}"}}
                 for number, name, state, merged in ((4, "open", "open", None), (3, "closed", "closed", None),
                                                     (2, "merged", "closed", "2027-01-01"), (1, "old", "closed", "2026-12-01"))]
        text = motor.changes("origin/main", [motor.IDENTITY, "new", "open", "closed", "merged"], pulls, root=self.root)
        self.assertIn(f"Based on upstream [main ({base_commit[:7]})](https://github.com/MMFoundation/WallpaperMachine/commit/{base_commit}).", text)
        rows = {row.split("`")[1]: row for row in text.splitlines() if "`" in row}
        self.assertIn("| Stays here |", rows[motor.IDENTITY])
        self.assertIn("| Add new \\| part |", rows["new"])
        self.assertIn("| Not proposed yet |", rows["new"])
        self.assertIn("| [#4](https://pr/4), open |", rows["open"])
        self.assertIn("| [#3](https://pr/3), closed |", rows["closed"])
        self.assertIn("| [#2](https://pr/2), merged |", rows["merged"])
        self.assertTrue(text.endswith("already in upstream:\n\n- feat: old ([#1](https://pr/1))"))

    def test_the_readme_names_the_closest_branch_that_another_is_stacked_on(self):
        self.branch("landed", "landed", "Landed")
        self.git("update-ref", "refs/remotes/origin/main", "landed")
        self.git("branch", "--force", "base", "landed")
        self.branch("bottom", "bottom", "Bottom")
        for name in ("middle", "top"):
            self.git("checkout", "--quiet", "-b", name)
            self.commit(name, name.title())
        self.branch("alone", "alone", "Alone")
        text = motor.changes("origin/main", ["landed", "top", "bottom", "middle", "alone"], [], root=self.root)
        rows = {row.split("`")[1]: row for row in text.splitlines() if "`" in row}
        self.assertIn(f"| Top | [`top`]({motor.FORK}/compare/middle...top), stacked on `middle` |", rows["top"])
        self.assertIn(f"| Middle | [`middle`]({motor.FORK}/compare/bottom...middle), stacked on `bottom` |", rows["middle"])
        for name in ("landed", "bottom", "alone"):
            self.assertIn(f"/compare/main...{name}) |", rows[name])

    def test_a_branch_that_merges_others_is_titled_by_its_own_commit(self):
        self.git("update-ref", "refs/remotes/origin/main", "base")
        names = [motor.IDENTITY, "one", "two"]
        for name in names:
            self.branch(name, name, name.title())
        self.git("checkout", "--quiet", "-b", "both", "base")
        for name in names:
            self.git("merge", "--quiet", "--no-ff", "-m", f"Merge {name}", name)
        self.commit("both", "Use both")
        self.git("checkout", "--quiet", "one")
        self.commit("one", "Later")
        text = motor.changes("origin/main", [*names, "both"], [], root=self.root)
        rows = {row.split("`")[1]: row for row in text.splitlines() if "`" in row}
        self.assertIn("| Use both |", rows["both"])
        self.assertIn("| One |", rows["one"])
        self.assertIn("| Two |", rows["two"])

    def test_the_readme_lists_the_forks_other_branches_apart(self):
        self.git("update-ref", "refs/remotes/origin/main", "base")
        for name in ("listed", "landed", "draft"):
            self.branch(name, name, name.title())
        self.git("checkout", "--quiet", "-b", "draft-more")
        self.commit("more", "More")
        self.git("checkout", "--quiet", "--orphan", "files")
        self.commit("picture", "Picture")
        self.branch("local", "local", "Local")
        for name in ("base", "listed", "landed", "draft", "draft-more", "files"):
            self.git("update-ref", f"refs/remotes/fork/{name}", name)
        for name in (motor.PRODUCT, motor.IDENTITY):
            self.git("update-ref", f"refs/remotes/fork/{name}", "listed")
        self.git("branch", "--delete", "--force", "draft")
        pulls = [{"number": 1, "title": "feat: landed", "html_url": "https://pr/1", "state": "closed",
                  "merged_at": "2027-01-01", "head": {"label": f"{motor.OWNER}:landed"}}]
        text = motor.changes("origin/main", ["listed"], pulls, root=self.root)
        build, others = text.split("These branches are not in the build:")
        self.assertIn("| Listed |", build)
        self.assertEqual([row.split("`")[1] for row in others.splitlines() if "`" in row], ["draft", "draft-more"])
        self.assertIn(f"| More | [`draft-more`]({motor.FORK}/compare/draft...draft-more), stacked on `draft` |", others)
        self.assertIn("- feat: landed", others)


if __name__ == "__main__":
    unittest.main()
