"""Unit tests for check_package_files.py (no Modelica tool needed)."""

import contextlib
import io
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_package_files as cpf  # noqa: E402


def make(root: Path, files):
    for rel in files:
        p = root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text("")


class CheckPackageFiles(unittest.TestCase):
    def run_check(self, files):
        with tempfile.TemporaryDirectory() as d:
            make(Path(d), files)
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                rc = cpf.main(["--library", d])
            return rc, out.getvalue()

    def test_clean_library_passes(self):
        rc, out = self.run_check(["TRANSFORM/package.mo", "TRANSFORM/A/package.mo", "TRANSFORM/A/B.mo",
                                  "TRANSFORM/A/package.order"])
        self.assertEqual(rc, 0, out)

    def test_order_without_package_fails(self):
        rc, out = self.run_check(["TRANSFORM/package.mo", "TRANSFORM/A/package.order"])
        self.assertEqual(rc, 1)
        self.assertIn("TRANSFORM/A", out)

    def test_mo_without_package_fails(self):
        rc, out = self.run_check(["TRANSFORM/package.mo", "TRANSFORM/A/package.mo", "TRANSFORM/A/B/C.mo"])
        self.assertEqual(rc, 1)
        self.assertIn("TRANSFORM/A/B", out)

    def test_resources_are_skipped(self):
        rc, out = self.run_check(["TRANSFORM/package.mo", "TRANSFORM/Resources/Scripts/x.mo"])
        self.assertEqual(rc, 0, out)

    def test_folder_with_only_other_files_passes(self):
        rc, out = self.run_check(["TRANSFORM/package.mo", "TRANSFORM/A/package.mo", "TRANSFORM/A/data/table.txt"])
        self.assertEqual(rc, 0, out)

    def faults(self, text):
        return [(n, m.split()[0]) for n, m in cpf.language_faults(text)]

    def test_byte_order_mark(self):
        self.assertEqual(self.faults("\ufeffmodel A\nend A;\n"), [(1, "byte")])

    def test_each_on_a_scalar_component(self):
        self.assertEqual(self.faults("model A\n  Real x(\n    each start=1);\nend A;\n"), [(3, "'each'")])
        self.assertEqual(self.faults('model A "text (1; 2)"\n  parameter SI.Length L(each min=0)=1;\nend A;'),
                         [(2, "'each'")])
        self.assertEqual(self.faults("model A\nprotected\n  B b(final n=2, each m=3) if use;\nend A;"), [(3, "'each'")])

    def test_right_each_is_not_reported(self):
        for text in ("Real x[3](each start=1);", "Real[3] x(each start=1);", "Real[3] x[2](each start=1);",
                     "B b(x(each start=1));", "replaceable C c[3] constrainedby C(each s=1);",
                     "parameter Real t[:,:]=[0,1;2,3]; Real x[3](each start=1);",
                     "Real x(start=1) \"each\"; // y(each start=1)"):
            self.assertEqual(self.faults(f"model A\n  {text}\nend A;\n"), [], text)

    def test_evaluate(self):
        self.assertEqual(self.faults("model A\n  Real y;\n  input Real x=1\n"
                                     "    annotation (Dialog(tab=\"a\"), Evaluate=true);\nend A;"), [(4, "Evaluate")])
        for text in ("parameter Real x=1 annotation (Evaluate=true);", "constant Real x=1 annotation(Evaluate = true);",
                     "parameter Real t[:,:]=[0,1;2,3] \"table\" annotation(Evaluate=true);",
                     "type Init = enumeration(a, b) annotation (Evaluate=true);",
                     "Real x; // annotation (Evaluate=true)"):
            self.assertEqual(self.faults(f"model A\n  {text}\nend A;\n"), [], text)

    def test_fault_after_a_matrix(self):
        self.assertEqual(self.faults("model A\n  parameter Real t[:,:]=[0,1;2,3];\n  Real x(each start=1);\nend A;"),
                         [(3, "'each'")])

    def test_fault_in_a_file_fails(self):
        with tempfile.TemporaryDirectory() as d:
            make(Path(d), ["TRANSFORM/package.mo", "TRANSFORM/B/package.mo", "TRANSFORM/B/A.mo"])
            (Path(d) / "TRANSFORM/B/A.mo").write_text("model A\n  Real x(each start=1);\nend A;\n")
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                rc = cpf.main(["--library", d])
        self.assertEqual(rc, 1)
        self.assertIn("TRANSFORM/B/A.mo:2: 'each'", out.getvalue())

    def test_no_library_is_setup_error(self):
        with tempfile.TemporaryDirectory() as d:
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(cpf.main(["--library", d]), 2)


if __name__ == "__main__":
    unittest.main()
