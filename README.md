# TRANSFORM-UnitTests

This repository holds the reference ("gold") result files for regression
testing of the Modelica library **TRANSFORM**
(`TRANSFORM-Library/TRANSFORM`).

These used to live in the TRANSFORM-Library `Resources` folder but now reside
here to reduce library bloat and avoid file-path-length issues.

## Regression testing (DSTF)

Testing is driven by [DSTF](../DynamicSystemsTestingFramework) (Dynamic
Systems Testing Framework). Everything lives under `ReferenceResults/`:

- `ReferenceResults/testing.json` — configuration (source library, simulators,
  reference root).
- `ReferenceResults/test_spec.json` — test definitions.
- `ReferenceResults/<Backend>/<os>/ref_NNNN.json` — reference baselines,
  partitioned by simulator backend and OS (solvers produce platform-specific
  results). Numeric IDs are stable and never reused.

Install DSTF once (`uv tool install dstf`, or `pipx install dstf`), then:

```bash
# Run + compare against the stored baselines
dstf --config ReferenceResults/testing.json run

# Re-compare the last run's results without re-simulating
dstf --config ReferenceResults/testing.json compare

# Accept results as new baselines — after a run, or from the last run
# without re-simulating:
dstf --config ReferenceResults/testing.json run --accept
dstf --config ReferenceResults/testing.json compare --accept

# Parallel run + per-test interactive HTML reports
dstf --config ReferenceResults/testing.json run --parallel 4 --report
```

OpenModelica runs load the libraries named in TRANSFORM's `uses` annotation
from OpenModelica's own library folder. The look-up table tests
(`Groeneveld2006LUT`, `Groeneveld2006LUT_withKs`,
`Groeneveld2001LUT_FilmBoilingCoefficient`,
`check_Alphas_TwoPhase_3Region_CHFtransition_F1D`) need SDF there; install it
once with `omc` running `installPackage(SDF, "0.4.5")`. Dymola
2026x ships SDF. If `installPackage` fails on Windows ("Failed to open file
for writing"), unzip the archive it downloaded,
`%APPDATA%\.openmodelica\cache\SDF-Modelica-0.4.5.zip`, so that the contents
of its `SDF` folder land in `%APPDATA%\.openmodelica\libraries\SDF 0.4.5`.

OpenModelica baselines are kept for Linux (`ReferenceResults/OpenModelica/linux`,
OpenModelica 1.27.2) and Windows (`ReferenceResults/OpenModelica/windows`,
OpenModelica 1.27.1, the newest Windows build). Each OS is compared with its
own baselines. The OpenModelica backend needs DSTF's `om` extra
(`uv run --extra om ...`). Record a new or changed OpenModelica baseline on
both OSes in the same pull request, as for Dymola.

Tests are discovered directly from the library's `UnitTests` components and
`test_spec.json` — no generated script files. Progress is shown live in
`<work_dir>/dashboard.html`, which becomes the final report after comparison.
See the DSTF repo for the full CLI, comparison modes, and configuration
reference.

## TRANSFORMTest: tests beyond the examples

`TRANSFORMTest/` is a second Modelica library, for tests that are not teaching
examples. It is not shipped with TRANSFORM. TRANSFORM's own examples stay in
TRANSFORM and remain tests; only new tests go here. Its package tree mirrors
TRANSFORM's (a test of `TRANSFORM.Media.Solids` sits in
`TRANSFORMTest.Media.Solids`). Its `uses` annotation carries the version string
of the TRANSFORM it tests; it has no releases of its own. Its DSTF config and
baselines are in `TRANSFORMTest/Resources/ReferenceResults/`; the config loads
TRANSFORM from `../TRANSFORM-Library/TRANSFORM`.

```bash
dstf --config TRANSFORMTest/Resources/ReferenceResults/testing.json run
```

What earns a test, in either library:

1. Every finished example in TRANSFORM is a test. Not: examples in InProgress
   or obsolete packages, or a close copy whose failures always coincide with
   another test's.
2. Every public function runs in at least one test, directly or inside a
   model. An uncovered function gets a small `check_` model only if users call
   it; one used only internally is covered through its caller.
3. Track what would change if the physics broke: for each key component a
   state (temperature, pressure, level) and a flow (heat, mass flow). Not
   inputs, constants or aliases of each other. Aim for 2–6 variables. Remove
   a scored variable only when it no longer exists or another tracked
   variable covers it better, and say which in the PR; any other removal,
   and any loosened tolerance, needs the maintainer's agreement there.
4. A new test needs a reason: a fixed bug (regression test), an uncovered
   public class, or a model option users rely on that no test turns on.
5. No test duplicates another's failure signal, and none exists only to raise
   the count.
6. A test is validated only if it compares against an outside reference that
   its description names: a published case, a textbook or analytic answer,
   measured data, or another code's benchmark. Otherwise it is
   regression-locked only: it shows the model runs and has not changed, not
   that it is right. A test's description says which.

A TRANSFORM change still comes as two PRs: one in TRANSFORM-Library, one here
with any new `TRANSFORMTest` test and the baseline updates. Before merging,
run the affected tests of both suites and the conversion guard; run both
suites in full at milestones. `TRANSFORMTest` has no CHANGELOG: TRANSFORM's
CHANGELOG names a new test by its path.

## Validation pages

`docs/validation/` holds one page per part of the library: what it computes, the equations, the
tests that check it, and figures (some interactive, as HTML files to open from a local checkout).
Pages describe the current method only. Each library fix or improvement adds or updates its page.
See [docs/validation/README.md](docs/validation/README.md).

## Conversion guard

`scripts/check_conversion.py` checks that the current TRANSFORM library still
says how to upgrade models written for its last release. It exports the
release tag's `TRANSFORM/` folder (by default the nearest `v*` tag reachable
from the library's HEAD, found with `git describe`) and runs Dymola's `checkConversion` against it. Run it
by hand before merging any library PR that changes `TRANSFORM/` (needs
Dymola, git, tar and Python 3):

```bash
python3 scripts/check_conversion.py                     # library at ../TRANSFORM-Library
python3 scripts/check_conversion.py --library PATH --tag v1.0 --dymola dymola
```

Exit codes: `0` pass; `1` checkConversion failed (the printed rows name the
classes, e.g. "Old class is missing, without conversion") or the library
`version` was not bumped since the tag, so there is nothing to check; `2` setup
error, Dymola timeout (`--timeout`, default 900 s; a failing script command
shows up as a timeout, and `progress.txt` shows how far it got), the library
failed to open, or no result.

A deliberate removal passes too. When the library removes a deprecated class, it
lists it in `TRANSFORM/Resources/Scripts/Conversion/Removed_<version>.txt`, one
class name per line. A package is named only if the whole package goes. The
guard then accepts a class missing since the tag if three things hold: the
report says only that the class is missing; the class, or a package holding it,
is listed for a version newer than the tag and not newer than the library; and
no listed name still exists. Unit tests for this part need no Dymola:
`python3 -m unittest scripts/test_check_conversion.py`.

The work folder holds `run.mos`, `progress.txt`, `dymola.log`,
`conversion_report.html` and the exported old release (about 85 MB). By default
it is a new temp folder, deleted after a pass or a "not bumped" result and kept
after a failure, error or timeout; `--keep` keeps it always, and a folder given
with `--work` is never deleted.

## OpenModelica load check

`scripts/check_om_load.py` loads TRANSFORM in OpenModelica and fails on any
Warning or Error that names a TRANSFORM file. OpenModelica prints such a
message for every model a user loads; one example is a `package.order` that
lists a package's classes in a different order from its `package.mo`. Run it
with the conversion guard before merging any library PR that changes
`TRANSFORM/` (needs OpenModelica and Python 3; it copies `TRANSFORM/` to a temp
folder first: OpenModelica loads the copy in about 3 s, and copying a library
from `/mnt/...` takes about 40 s):

```bash
python3 scripts/check_om_load.py                        # library at ../TRANSFORM-Library
python3 scripts/check_om_load.py --library PATH --omc omc
```

Exit codes: `0` pass; `1` a Warning or Error names a TRANSFORM file, or an
Error names no file (each is printed once), or `loadFile` failed; `2` setup
error (no `omc`, the Modelica library did not load, the copy failed), timeout
(`--timeout`, default 600 s), `omc` failed, or no result. Its unit tests use a fake `omc` and need no
OpenModelica: `python3 -m unittest scripts/test_check_om_load.py`.

## Package-structure and language check

`scripts/check_package_files.py` fails when a folder under `TRANSFORM/` (outside
`Resources/`) holds Modelica files or a `package.order` but no `package.mo`. No
tool loads such a folder, so its classes cannot be used and it is dead code that
looks alive; eight were removed in TRANSFORM 1.4.0. It also fails on three faults
that Dymola and OpenModelica accept without a message, but stricter tools refuse:
a byte order mark at the start of a file, `each` on a component that is not an
array, and `Evaluate` on a variable that is not a parameter or constant. It
searches the text; what it can miss or report wrongly is in its docstring. Run it
with the conversion guard before merging any library PR that changes `TRANSFORM/`
(Python 3 only):

```bash
python3 scripts/check_package_files.py                  # library at ../TRANSFORM-Library
python3 scripts/check_package_files.py --library PATH
```

Exit codes: `0` pass; `1` one or more such folders or faults (each is printed); `2` setup
error (no `TRANSFORM/package.mo`). Unit tests:
`python3 -m unittest scripts/test_check_package_files.py`.

## Heights around closed loops

`scripts/test_check_loops.py` tests the command of the library that checks the heights around closed
fluid loops, `TRANSFORM/Resources/python/check_loops.py`, on short flattened models: loops that close and
loops that do not, branches, heat exchangers, vessels, side ports, sensors, heights that cannot be known,
the formulas it reads, and the exit codes. Python 3 only:

```bash
python3 scripts/test_check_loops.py                     # library at ../TRANSFORM-Library
python3 scripts/test_check_loops.py --library PATH
```

## Command for a new fluid

`scripts/test_make_fluid_tables.py` tests the command of the library that makes a fluid
from tables, `TRANSFORM/Resources/python/make_fluid_tables.py --new`: a fluid passes its
comparison with CoolProp, mixtures and fluids without viscosity are refused, a damaged table,
a wrong constant and a wrong function call are found, files that are there already stay, and the
table of nitrogen comes out as it is in the library. Run it when the script
or the C reader `TRANSFORM_FluidTables.h` changes. It needs a C compiler and no Modelica tool:

```bash
uv run --no-project --python 3.12 --with coolprop==8.2.0 --with numpy --with scipy --with pytest \
    pytest scripts/test_make_fluid_tables.py
```

The library is `../TRANSFORM-Library`, or the folder in `TRANSFORM_LIBRARY`.
