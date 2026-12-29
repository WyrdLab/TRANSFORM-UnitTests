"""Tests of the command that makes a fluid from tables (TRANSFORM/Resources/python/make_fluid_tables.py --new).

It needs CoolProp, numpy, scipy and a C compiler, but no Modelica tool:

    uv run --no-project --python 3.12 --with coolprop==8.2.0 --with numpy --with scipy --with pytest \\
        pytest scripts/test_make_fluid_tables.py

The library is ../TRANSFORM-Library, or the folder in the environment variable TRANSFORM_LIBRARY.
"""

import contextlib
import io
import os
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

try:
    import CoolProp  # noqa: F401
    import scipy  # noqa: F401
except ImportError as e:
    raise unittest.SkipTest(f"needs CoolProp, numpy and scipy: {e}")

LIBRARY = Path(os.environ.get("TRANSFORM_LIBRARY") or Path(__file__).resolve().parents[2] / "TRANSFORM-Library")
INCLUDE = LIBRARY / "TRANSFORM/Resources/Include"
sys.path.insert(0, str(LIBRARY / "TRANSFORM/Resources/python"))
import make_fluid_tables as mft  # noqa: E402


def command(*args, **env):
    r = subprocess.run([sys.executable, mft.__file__, *map(str, args)], capture_output=True, text=True,
                       env={**os.environ, **env})
    return r.returncode, r.stdout, r.stderr


def values(program_text, folder, *include):
    """Numbers that a small C program with the tables prints"""
    source = Path(folder) / "both.c"
    source.write_text(program_text)
    (Path(folder) / "ModelicaUtilities.h").write_text("void ModelicaError(const char* s);\n")
    flags = [x for i in (folder, *include) for x in ("-I", str(i))]
    subprocess.run([os.environ.get("CC", "gcc"), "-w", *flags, str(source), "-o", str(Path(folder) / "both"), "-lm"],
                   check=True)
    out = subprocess.run([str(Path(folder) / "both")], check=True, capture_output=True, text=True).stdout
    return [float(x) for x in out.split()]


class NewFluid(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory()
        cls.out = Path(cls.temp.name) / "ammonia"
        cls.rc, cls.stdout, cls.stderr = command("--new", "Ammonia", "--package", "MyLib.Media.NH3", "--out", cls.out)

    @classmethod
    def tearDownClass(cls):
        cls.temp.cleanup()

    def test_passes_its_own_check(self):
        self.assertEqual(self.rc, 0, self.stdout + self.stderr)
        self.assertRegex(self.stdout, r"(?m)^temperature +\S+ K \(")
        self.assertIn("follow CoolProp within the limits", self.stdout)

    def test_package(self):
        text = (self.out / "NH3.mo").read_text()
        self.assertTrue(text.startswith("within MyLib.Media;\npackage NH3 "), text[:80])
        self.assertTrue(text.endswith("end NH3;\n"))
        self.assertEqual(set(re.findall(r"modelica://(\w+)/Resources", text)), {"MyLib"})
        self.assertNotRegex(text, r"@\w|\bNAME\b|\bFLUID\b|\bLIBRARY\b")
        number = {k: float(v) for k, v in re.findall(r"(\w+)=([-+.\de]+)[,)]", text)}
        # Gao and others, J. Phys. Chem. Ref. Data 52 (2023); boiling point at 1 atm: NIST Chemistry WebBook, 239.8 K
        self.assertAlmostEqual(number["T_critical"], 405.56, places=2)
        self.assertAlmostEqual(number["p_critical"] / 1e5, 113.634, places=2)
        self.assertAlmostEqual(number["molarMass"], 0.01703, places=5)
        self.assertAlmostEqual(number["normalBoilingPoint"], 239.8, places=1)
        self.assertIn("each hasDipoleMoment=false", text)

    def test_together_with_a_fluid_of_the_library(self):
        """One C file may hold a fluid of the user, with its copy of the reader, and one of TRANSFORM"""
        mine, theirs = values('''#include <stdio.h>
#include <stdlib.h>
#include "TRANSFORM_NH3.h"
#include "%s/TRANSFORM_Nitrogen.h"
void ModelicaError(const char* s) { exit(1); }
int main(void) { printf("%%.9g %%.9g\\n", TRANSFORM_NH3_psat(239.8343), TRANSFORM_Nitrogen_psat(77.3550)); return 0; }
''' % INCLUDE.as_posix(), self.temp.name, self.out)
        self.assertAlmostEqual(mine / 101325, 1, places=4)
        self.assertAlmostEqual(theirs / 101325, 1, places=3)

    def test_damaged_table_is_found(self):
        header = Path(self.temp.name) / "TRANSFORM_NH3.h"
        lines = (self.out / "TRANSFORM_NH3.h").read_text().split("\n")
        k = len(lines) // 2
        # the first of the five characters of one coefficient, in the middle of the tables
        self.assertRegex(lines[k], r'^"[^"]{2000}",$')
        lines[k] = lines[k][:1001] + ("%" if lines[k][1001] != "%" else "N") + lines[k][1002:]
        header.write_text("\n".join(lines))
        (header.parent / "TRANSFORM_FluidTables.h").write_bytes((self.out / "TRANSFORM_FluidTables.h").read_bytes())
        mft.FLUIDS["NH3"] = mft.new_entry("Ammonia")
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(mft.report("NH3", str(self.out / "TRANSFORM_NH3.h")), [])
                bad = mft.report("NH3", str(header))
        finally:
            del mft.FLUIDS["NH3"]
        self.assertTrue(bad)
        self.assertIn("limit", bad[0])

    def test_no_compiler(self):
        with tempfile.TemporaryDirectory() as d:
            rc, _, err = command("--new", "Argon", "--package", "MyLib.Argon", "--out", d, CC="no-such-compiler")
        self.assertEqual(rc, 1)
        self.assertIn("needs a C compiler", err)


class Refused(unittest.TestCase):
    def refused(self, *args):
        with tempfile.TemporaryDirectory() as d:
            rc, _, err = command("--out", d, *args)
            self.assertEqual(rc, 1, err)
            self.assertEqual(os.listdir(d), [])
        self.assertEqual(len(err.strip().split("\n")), 1, err)
        return err

    def test_blends(self):
        for name in ("R410A", "Air", "R410A.mix", "Ethane&Propane"):
            self.assertIn("mixture", self.refused("--new", name, "--package", "MyLib.Blend"), name)

    def test_no_viscosity_or_conductivity(self):
        self.assertIn("no equation for the viscosity of SulfurDioxide",
                      self.refused("--new", "SulfurDioxide", "--package", "MyLib.SO2"))
        self.assertIn("no equation for the thermal conductivity of HydrogenSulfide",
                      self.refused("--new", "HydrogenSulfide", "--package", "MyLib.H2S"))

    def test_unknown_name(self):
        self.assertIn("no pure fluid with the name Amonia", self.refused("--new", "Amonia", "--package", "MyLib.A"))

    def test_package_names(self):
        self.assertIn("'model' cannot be a part", self.refused("--new", "Argon", "--package", "MyLib.model.Argon"))
        self.assertIn("TRANSFORM_Nitrogen already", self.refused("--new", "Nitrogen", "--package", "MyLib.Nitrogen"))
        self.assertEqual(mft.split_package("MyLib.Media.n-Propane"), ("MyLib", "MyLib.Media", "nPropane"))
        self.assertEqual(mft.split_package("MyLib.R1234ze(E)"), ("MyLib", "MyLib", "R1234zeE"))

    def test_range(self):
        self.assertIn("--p-min", self.refused("--new", "Argon", "--package", "MyLib.Argon", "--p-min", "1000"))
        self.assertIn("--p-max", self.refused("--new", "Argon", "--package", "MyLib.Argon", "--p-max", "40e5"))
        self.assertIn("--T-max", self.refused("--new", "Argon", "--package", "MyLib.Argon", "--T-max", "100"))


class FluidOfTheLibrary(unittest.TestCase):
    def test_nitrogen_is_reproduced(self):
        with tempfile.TemporaryDirectory() as d:
            header = Path(d) / "TRANSFORM_Nitrogen.h"
            rc, _, err = command("Nitrogen", header)
            self.assertEqual(rc, 0, err)
            self.assertTrue(header.read_bytes() == (INCLUDE / "TRANSFORM_Nitrogen.h").read_bytes(),
                            "the header differs from the one in Resources/Include")


if __name__ == "__main__":
    unittest.main()
