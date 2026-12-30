#!/usr/bin/env python3
"""Checks TRANSFORM/Resources/python/check_loops.py of the library on short flattened models. Needs only Python.

    python3 scripts/test_check_loops.py [--library <TRANSFORM-Library>]
"""
import contextlib
import io
import sys
import tempfile
import unittest
from pathlib import Path

LIBRARY = Path(__file__).resolve().parents[2] / "TRANSFORM-Library"
if "--library" in sys.argv:
    at = sys.argv.index("--library")
    LIBRARY = Path(sys.argv[at + 1])
    del sys.argv[at:at + 2]
sys.path.insert(0, str(LIBRARY / "TRANSFORM/Resources/python"))
from check_loops import Loops, Unknown, Values, main  # noqa: E402


def loop(down="-2.0", extra=""):
    """A riser (2 m), a level cooler, a downcomer and a pump that knows no height."""
    return f"""
  parameter Real riser.geometry.dheights[1](unit = "m") = 1.0 "Height";
  parameter Real riser.geometry.dheights[2](unit = "m") = 1.0 "Height";
  parameter Real cooler.pipe.geometry.dheight = 0.0;
  parameter Real down.dheight(min = -10.0) = {down} "Height (port_b) - (port_a)";
  riser.port_b.m_flow + cooler.port_a.m_flow = 0.0;
  cooler.pipe.port_a.m_flow - cooler.port_a.m_flow = 0.0;
  cooler.pipe.port_b.m_flow - cooler.port_b.m_flow = 0.0;
  cooler.port_b.m_flow + down.port_a.m_flow = 0.0;
  down.port_b.m_flow + pump.port_a.m_flow = 0.0;
  pump.port_b.m_flow + riser.port_a.m_flow{extra.split('|')[0]} = 0.0;
  pump.port_a.m_flow + pump.port_b.m_flow = 0.0;
{extra.partition('|')[2]}"""


def ring(*parts, extra=""):
    """Parts connected one after the other in a ring; each is (name, lines that belong to it)."""
    rows = [line for _, lines in parts for line in lines]
    names = [name for name, _ in parts]
    rows += [f"{a}.port_b.m_flow + {b}.port_a.m_flow = 0.0;" for a, b in zip(names, names[1:] + names[:1])]
    return "\n".join("  " + row for row in rows) + "\n" + extra


def pipe(name, rise, variable="dheight"):
    return name, [f"parameter Real {name}.{variable} = {rise};", f"{name}.port_a.m_flow + {name}.port_b.m_flow = 0.0;"]


def errors(text):
    """The height error of every loop; None where it cannot be known."""
    return [None if None in (rises := [rise for _, rise in steps]) else round(sum(rises), 6)
            for steps in Loops(text).closed()]


def run(text, *options):
    """Exit code and printed text of the command."""
    with tempfile.TemporaryDirectory() as folder:
        file, out = Path(folder) / "flat.txt", io.StringIO()
        file.write_text(text)
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
            code = main(["--flat", str(file), *options])
        return code, out.getvalue()


class CheckLoops(unittest.TestCase):
    def test_closed(self):
        self.assertEqual(errors(loop()), [0.0])

    def test_open(self):
        self.assertEqual(errors(loop("-1.5")), [0.5])

    def test_level_part_is_named(self):
        self.assertEqual(Loops(loop()).level, ["pump"])

    def test_unknown_height_is_not_zero(self):
        self.assertEqual((list(Loops(loop("time")).unknown), errors(loop("time"))), (["down"], [None]))

    def test_height_declared_but_not_readable(self):
        for line in ("  c.y + down.dheight = 0.0;", "    down.dheight = 2.0;", "  down.dheight := 2.0;", ""):
            text = ring(pipe("riser", 2.0), ("down", ["Real down.dheight;"]), extra=line)
            self.assertEqual(errors(text), [None], line)

    def test_height_given_from_the_other_side(self):
        text = ring(pipe("riser", 2.0), ("down", ["Real down.dheight;", "Real c.y = -2.0;", "c.y = down.dheight;"]))
        self.assertEqual(errors(text), [0.0])

    def test_names_of_heights(self):
        for name in ("geometry.dheight", "dheight", "height_ab"):
            self.assertEqual(errors(ring(pipe("riser", 2.0, name), pipe("down", -1.5))), [0.5], name)
        both = "  parameter Real riser.geometry.dheights[1] = 1.0;\n"
        self.assertEqual(errors(ring(pipe("riser", 9.0, "geometry.dheight"), pipe("down", -1.0), extra=both)), [0.0])

    def test_part_connected_to_itself(self):
        text = "  parameter Real p.dheight = 2.0;\n" + "  p.port_a.m_flow + p.port_b.m_flow = 0.0;\n" * 2
        self.assertEqual(errors(text), [2.0])
        text = """
  parameter Real plant.up.dheight = 2.0;
  parameter Real plant.down.dheight = -1.0;
  plant.up.port_a.m_flow - plant.port_a.m_flow = 0.0;
  plant.up.port_b.m_flow + plant.down.port_a.m_flow = 0.0;
  plant.down.port_b.m_flow - plant.port_b.m_flow = 0.0;
  plant.port_a.m_flow + plant.port_b.m_flow = 0.0;
"""
        self.assertEqual(errors(text), [1.0])

    def test_closed_only_in_one_branch_of_an_if(self):
        text = ring(pipe("riser", 2.0), pipe("down", -1.0), extra="  if v then\n    down.port_a.m_flow = 0.0;\n  end if;\n")
        self.assertEqual(errors(text), [1.0])

    def test_part_with_a_side_port_wired_inside(self):
        text = ring(pipe("riser", 2.0), pipe("pump", 0.0), pipe("down", -1.0), extra="""
  pump.leak.port.m_flow - pump.fluidPorts[1].m_flow = 0.0;
  pump.fluidPorts[1].m_flow + drain.ports[1].m_flow = 0.0;
""")
        self.assertEqual(errors(text), [1.0])

    def test_half_wired_part_is_not_passed_silently(self):
        text = """
  x.inner.port_a.m_flow - x.port_a.m_flow = 0.0;
  x.port_a.m_flow + p.port_b.m_flow = 0.0;
  x.port_b.m_flow + p.port_a.m_flow = 0.0;
  parameter Real p.dheight = 2.0;
"""
        self.assertEqual(errors(text), [None])

    def test_side_port(self):
        text = ring(pipe("riser", 2.0), pipe("down", -2.0))
        dead_end = "  riser.fluidPorts[1].m_flow + tank.port.m_flow = 0.0;\n"
        self.assertEqual(errors(text + dead_end), [0.0])
        back = "  riser.fluidPorts[1].m_flow + side.port_a.m_flow = 0.0;\n"
        text = text.replace("riser.port_b.m_flow = 0.0", "riser.port_b.m_flow + riser.fluidPorts[1].m_flow = 0.0")
        text = text.replace("down.port_b.m_flow + riser", "side.port_b.m_flow + down.port_b.m_flow + riser") + back
        self.assertEqual(sorted(errors(text), key=str), [0.0, None])

    def test_unknown_branch_beside_a_known_loop(self):
        text = ring(pipe("riser", 2.0), pipe("down", -1.0), extra="  parameter Real a.dheight = time;\n")
        text = text.replace("riser.port_b.m_flow + down", "a.port_a.m_flow + riser.port_b.m_flow + down")
        text = text.replace("down.port_b.m_flow + riser", "a.port_b.m_flow + down.port_b.m_flow + riser")
        self.assertEqual(sorted(errors(text), key=str), [1.0, None])

    def test_two_sides_of_a_heat_exchanger_are_not_connected(self):
        text = "".join(f"""
  x.port_a{k}.m_flow + x.port_b{k}.m_flow = 0.0;
  y.port_a{k}.m_flow + y.port_b{k}.m_flow = 0.0;
  parameter Real u{k}.dheight = {k};
  parameter Real d{k}.dheight = -{k};
  x.port_b{k}.m_flow + u{k}.port_a.m_flow = 0.0;
  u{k}.port_b.m_flow + y.port_a{k}.m_flow = 0.0;
  y.port_b{k}.m_flow + d{k}.port_a.m_flow = 0.0;
  d{k}.port_b.m_flow + x.port_a{k}.m_flow = 0.0;
""" for k in (1, 3))
        self.assertEqual(errors(text), [0.0, 0.0])

    def test_vessel_with_ports_at_different_heights(self):
        text = """
  Real tank.portsData_height[1];
  Real tank.portsData_height[2];
  tank.portsData_height = {0.0, 2.0};
  parameter Real p.dheight = %s;
  tank.ports[1].m_flow + p.port_a.m_flow = 0.0;
  tank.ports[2].m_flow + p.port_b.m_flow = 0.0;
"""
        self.assertEqual((errors(text % 2.0), [abs(e) for e in errors(text % 0.0)]), ([0.0], [2.0]))

    def test_several_ports_on_a_side_and_separate_circuits(self):
        text = """
  parameter Real v.geometry.dheight = 1.0;
  parameter Real p.dheight = -1.0;
  v.ports_b[1].m_flow + p.port_a.m_flow = 0.0;
  v.ports_a[2].m_flow + p.port_b.m_flow = 0.0;
"""
        other = ring(pipe("up", 3.0), pipe("back", -1.0))
        self.assertEqual(sorted(errors(text + other)), [0.0, 2.0])

    def test_command(self):
        def flat(text):
            return f"class M\n{text}end M;\n"
        self.assertEqual(run(flat(loop()))[0], 0)
        for down in ("-1.5", "-2.5"):
            code, printed = run(flat(loop(down)))
            self.assertEqual(code, 1)
            self.assertIn(f"ends {float(down) + 2.0:+.3f} m from where it started", printed)
            self.assertEqual(run(flat(loop(down)), "--tol", "0.6")[0], 0)
        code, printed = run(flat(loop("time")))
        self.assertEqual(code, 2)
        self.assertIn("down: its height cannot be read", printed)
        self.assertEqual(run("within Lib;\nmodel M\n  Pipe p;\nend M;\n")[0], 2)
        with contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(main(["Lib.M", "--omc", "/no/such/omc"]), 2)

    def test_only_one_of_two_branches_is_wrong(self):
        text = loop() + """
  parameter Real b.dheight = -1.0;
"""
        text = text.replace("cooler.port_b.m_flow + down.port_a.m_flow", "cooler.port_b.m_flow + down.port_a.m_flow + b.port_a.m_flow")
        text = text.replace("down.port_b.m_flow + pump.port_a.m_flow", "down.port_b.m_flow + b.port_b.m_flow + pump.port_a.m_flow")
        found = errors(text)
        self.assertEqual(len(found), 2)
        self.assertEqual(sorted(abs(e) for e in found)[-1], 1.0)

    def test_sensor_across_a_riser_is_no_loop(self):
        text = loop(extra=" + sensor.port_a.m_flow|  sensor.port_a.m_flow = 0.0;\n  sensor.port_b.m_flow = 0.0;\n")
        text = text.replace("riser.port_b.m_flow + cooler", "riser.port_b.m_flow + sensor.port_b.m_flow + cooler")
        self.assertEqual(errors(text), [0.0])

    def test_formulas(self):
        v = Values("""
  parameter Real L = 2.0 * 3.0 "a length; with = and (";
  parameter Real n = 2;
  Real a[1] "no value here";
  x.d = {L / 2.0, L / 2.0 * sin(0.5235987755982988)};
  x.e = x.d .* array(cos(ang[$i1]) for $i1 in 1:2);
  ang = {0.0, 1.0471975511965976};
  y = if n > 1 then -L ^ 2.0 else 1.0 / 0.0;
  z = sum(x.e) - 1.0 - 1.0;
  loop1 = loop2;
  loop2 = loop1;
  big = exp(1000.0);
  parameter Real part[1] = 4.0;
  parameter Real part[2] = 5.0;
  whole = part;
  none = max({});
""")
        self.assertAlmostEqual(v["x.d[2]"], 1.5)
        self.assertAlmostEqual(v["x.e[2]"], 0.75)
        self.assertAlmostEqual(v["y"], -36.0)
        self.assertAlmostEqual(v["z"], 1.75)
        self.assertEqual(v["whole"], [4.0, 5.0])
        for name in ("loop1", "missing", "a[1]", "big", "none"):
            with self.assertRaises(Unknown):
                v[name]


if __name__ == "__main__":
    unittest.main()
