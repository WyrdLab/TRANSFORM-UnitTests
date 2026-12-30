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
import numpy as np  # noqa: E402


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
    """Ammonia for a library of the user; every test changes a copy of the files"""

    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory()
        cls.out = Path(cls.temp.name) / "ammonia"
        cls.rc, cls.stdout, cls.stderr = command("--new", "Ammonia", "--package", "MyLib.Media.NH3", "--out", cls.out)
        cls.key, cls.header = "MyLib_Media_NH3", "TRANSFORM_MyLib_Media_NH3.h"
        mft.FLUIDS[cls.key] = mft.new_entry("Ammonia")

    @classmethod
    def tearDownClass(cls):
        del mft.FLUIDS[cls.key]
        cls.temp.cleanup()

    def wrong(self, change_package=None, change_header=None):
        """What the comparison finds in the files after a change of their text"""
        with tempfile.TemporaryDirectory() as d:
            for file, change in (("NH3.mo", change_package), (self.header, change_header), ("TRANSFORM_FluidTables.h", None)):
                text = (self.out / file).read_text(encoding="utf-8")
                if change:
                    changed = change(text)
                    self.assertNotEqual(changed, text)
                    text = changed
                (Path(d) / file).write_text(text, encoding="utf-8")
            with contextlib.redirect_stdout(io.StringIO()):
                return mft.report(self.key, str(Path(d) / "NH3.mo"), d)

    def test_passes_its_own_check(self):
        self.assertEqual(self.rc, 0, self.stdout + self.stderr)
        self.assertRegex(self.stdout, r"(?m)^speed of sound +\S+ % \(")
        self.assertIn("Ammonia follows CoolProp within the limits", self.stdout)

    def test_package(self):
        text = (self.out / "NH3.mo").read_text()
        self.assertTrue(text.startswith("within MyLib.Media;\npackage NH3 "), text[:80])
        self.assertTrue(text.endswith("end NH3;\n"))
        self.assertEqual(set(re.findall(r"modelica://(\w+)/Resources", text)), {"MyLib"})
        self.assertNotRegex(text, r"@\w|\b(OUTER|NAME|FLUID|LIBRARY|KEY)\b")
        number = {k: float(v) for k, v in re.findall(r"(\w+)=([-+.\de]+)[,)]", text)}
        # Gao and others, J. Phys. Chem. Ref. Data 52 (2023); boiling point at 1 atm: NIST Chemistry WebBook, 239.8 K
        self.assertAlmostEqual(number["T_critical"], 405.56, places=2)
        self.assertAlmostEqual(number["p_critical"] / 1e5, 113.634, places=2)
        self.assertAlmostEqual(number["molarMass"], 0.01703, places=5)
        self.assertAlmostEqual(number["normalBoilingPoint"], 239.8, places=1)
        self.assertIn("each hasDipoleMoment=false", text)

    def test_together_with_other_fluids(self):
        """One C file may hold fluids of two libraries with packages of the same name, and one of TRANSFORM"""
        other = Path(self.temp.name) / "argon"
        rc, _, err = command("--new", "Argon", "--package", "Other.Media.NH3", "--out", other)
        self.assertEqual(rc, 0, err)
        found = values('''#include <stdio.h>
#include <stdlib.h>
#include "TRANSFORM_MyLib_Media_NH3.h"
#include "TRANSFORM_Other_Media_NH3.h"
#include "%s/TRANSFORM_Nitrogen.h"
void ModelicaError(const char* s) { exit(1); }
int main(void) {
  printf("%%.9g ", TRANSFORM_MyLib_Media_NH3_psat(239.8343));
  printf("%%.9g ", TRANSFORM_Other_Media_NH3_psat(87.3028));
  printf("%%.9g", TRANSFORM_Nitrogen_psat(77.3550));
  return 0;
}
''' % INCLUDE.as_posix(), self.temp.name, self.out, other)
        for p in found:  # at the normal boiling points
            self.assertAlmostEqual(p / 101325, 1, places=3)

    def test_wrong_constants(self):
        def change(text):
            text = text.replace("molarMass=0.01", "molarMass=0.011")
            text = re.sub("triplePointTemperature=[^,]+", "triplePointTemperature=215.49", text)
            a, b = re.search(r"sigma_a={(.*?), (.*?)}", text).groups()
            return text.replace("sigma_a={%s, %s}" % (a, b), "sigma_a={%s, %s}" % (b, a))

        mass, triple, tension = self.wrong(change)
        self.assertRegex(mass, "^molarMass is .* has to be 0.0170305")
        self.assertRegex(triple, "^triplePointTemperature is 215.49 in the package and has to be 195.49")
        self.assertRegex(tension, "^surface tension .*, limit 0.5 %")

    def test_wrong_function_call(self):
        bad = self.wrong(lambda t: t.replace("NH3_psat(T)", "NH3_h_pT(1e5, T)"))
        self.assertRegex(" ".join(bad), "^boiling temperature .*, limit 0.01 K")

    def test_damaged_table(self):
        """The logarithm of the liquid density 1e-4 too high at one pressure: too little for the density itself"""

        def damage(text):
            coded = "".join(re.findall(r'^"(.*)",$', text, flags=re.M))
            v = np.frombuffer(coded.encode(), "u1").astype(np.int64)
            v = (v - 35 - (v > 63) - (v > 92)).reshape(-1, 5) @ 85 ** np.arange(4, -1, -1)
            data = v.astype("<u4").tobytes()
            _, nu, _, _, nx, _ = np.frombuffer(data, "<i4", 6)
            # sizes, constants, cubics over the two pressures and the enthalpy, three edges and two cold ends
            at = 24 + 14 * 8 + 17 * 8 * (2 * (nu - 1) + nx - 1) + 5 * 8 * nu
            step = np.frombuffer(data, "<f8", 10, at)[5 + 1]
            c = np.frombuffer(data, "<i4", nu * nx * 5, at + 80).reshape(nu, nx, 5).copy()
            c[nu // 2, :, 1] = np.minimum(c[nu // 2, :, 1] + 1e-4 / step, 2e9)
            data = data[: at + 80] + c.tobytes() + data[at + 80 + c.nbytes:]
            return text[: text.index('{\n"') + 2] + mft.text(data) + text[text.index("0};"):]

        bad = " ".join(self.wrong(change_header=damage))
        self.assertRegex(bad, "slope of density by p .*, limit 5 %")
        self.assertRegex(bad, "speed of sound .*, limit 3 %")
        self.assertNotRegex(bad, "(^|, )density ")

    def test_files_that_are_there_stay(self):
        with tempfile.TemporaryDirectory() as d:
            mine = Path(d) / "NH3.mo"
            mine.write_text("made by hand")
            rc, _, err = command("--new", "Ammonia", "--package", "MyLib.Media.NH3", "--out", d)
            self.assertEqual((rc, mine.read_text(), os.listdir(d)), (1, "made by hand", ["NH3.mo"]))
            self.assertIn("--overwrite", err)

    @unittest.skipIf(os.name == "nt", "uses a shell script")
    def test_compiler_outside_the_path(self):
        # a compiler that needs a program next to it, as gcc on Windows needs its libraries
        with tempfile.TemporaryDirectory() as d:
            for name, text in (("my-cc", 'exec my-helper "$@"'), ("my-helper", 'exec gcc "$@"')):
                (Path(d) / name).write_text("#!/bin/sh\n" + text + "\n")
                (Path(d) / name).chmod(0o755)
            rc, _, err = command("--new", "Ammonia", "--package", "MyLib.NH3", "--out", Path(d) / "out", CC=str(Path(d) / "my-cc"))
        self.assertEqual(rc, 0, err)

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
        for name in ("R410A", "R410A.mix", "Ethane&Propane"):
            self.assertIn("mixture", self.refused("--new", name, "--package", "MyLib.Blend"), name)

    def test_no_viscosity_or_conductivity(self):
        self.assertIn("no equation for the viscosity of SulfurDioxide",
                      self.refused("--new", "SulfurDioxide", "--package", "MyLib.SO2"))
        self.assertIn("no equation for the thermal conductivity of HydrogenSulfide",
                      self.refused("--new", "HydrogenSulfide", "--package", "MyLib.H2S"))

    def test_pressure_next_to_freezing(self):
        # the search for the pressure from density and temperature must not end where isobutane is frozen
        with tempfile.TemporaryDirectory() as folder:
            rc, _, stderr = command("--new", "IsoButane", "--package", "MyLib.IsoButane", "--out", Path(folder) / "out")
        self.assertEqual(rc, 0, stderr)

    def test_unknown_name(self):
        self.assertIn("no pure fluid with the name Amonia", self.refused("--new", "Amonia", "--package", "MyLib.A"))

    def test_package_names(self):
        self.assertIn("Try nPropane", self.refused("--new", "n-Propane", "--package", "MyLib.n-Propane"))
        self.assertIn("MyLibrary.Argon", self.refused("--new", "Argon", "--package", "Argon"))

    def test_range(self):
        for option, value in (("p_min", 0), ("p_min", 69000), ("p_max", 40e5), ("T_min", 50), ("T_max", 100)):
            with self.assertRaisesRegex(mft.Refused, "--" + option.replace("_", "-")):
                mft.new_entry("Argon", **{option: value})
        self.assertIn("--p-min", self.refused("--new", "Argon", "--package", "MyLib.Argon", "--p-min", "0"))

    def test_advice(self):
        # a smaller range is advised only where it can help
        away = "viscosity 3 % (400 bar, 300 K), limit 2 %"
        critical = "conductivity 14 % (46 bar, 190.6 K), limit 5 %, next to the critical point"
        constant = "p_max is 1 in the package and has to be 2"
        for bad in ([away], ["CoolProp gives no state at 3.0 % of the points"], [critical, away]):
            self.assertIn("a smaller range may do", mft.advice(bad), bad)
        for bad in ([critical], [constant], [constant, critical]):
            self.assertEqual("", mft.advice(bad), bad)

    def test_default_pressure_in_range(self):
        key = "Advice_SF6"
        mft.FLUIDS[key] = mft.new_entry("SulfurHexafluoride")
        try:
            package = mft.package_text(key, "MyLib.SF6")
            self.assertEqual([], mft.constants(key, package))
            wrong = re.sub(r"p_default=[^,]*,", "p_default=1000.0,", package)
            self.assertNotEqual(package, wrong)
            self.assertTrue(any(x.startswith("p_default") for x in mft.constants(key, wrong)))
        finally:
            del mft.FLUIDS[key]

    def test_out_is_a_file(self):
        with tempfile.NamedTemporaryFile() as f:
            rc, _, err = command("--new", "Argon", "--package", "MyLib.Argon", "--out", f.name)
        self.assertEqual(rc, 1)
        self.assertIn("is a file", err)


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
