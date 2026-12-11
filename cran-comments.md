## Submission

This is a new submission. llmsa has not been on CRAN before.

## Test environments

| Environment | R | Result |
| --- | --- | --- |
| Local: Ubuntu 26.04 LTS, x86_64 | 4.6.2 | 0 errors, 0 warnings, 2 notes (new submission; HTML Tidy is not installed on this machine) |
| win-builder: Windows Server 2022, x86_64 | R-devel (2026-12-10 r91053) | 0 errors, 0 warnings, 1 note (new submission) |
| win-builder: Windows Server 2022, x86_64 | R-release (4.6.2) | 0 errors, 0 warnings, 1 note (new submission) |
| mac-builder: macOS 26.6, arm64 | R-release (4.6.1 Patched, 2026-07-27 r90311) | 0 errors, 0 warnings, 0 notes |
| R-hub container `ubuntu-clang`, run locally with Docker | R-devel (2026-12-09 r91045) | 0 errors, 0 warnings, 1 note (new submission) |
| GitHub Actions: ubuntu-24.04, windows-latest, macos-latest | R-release (4.6.2) | 0 errors, 0 warnings, 0 notes on each platform |

The local check ran `R CMD check --as-cran` on the submitted tarball;
win-builder and mac-builder checked the same tarball. GitHub Actions checked
the commit the tarball was built from, without the PDF manual and with
`NOT_CRAN=true`.

## R CMD check results

0 errors | 0 warnings | 1 note

```
* checking CRAN incoming feasibility ... NOTE
New submission
```

This is the first submission of the package.

On win-builder the same note also lists:

```
Possibly misspelled words in DESCRIPTION:
  Borror (17:65)
  Burdick (17:56)
  Burman (14:27, 19:5)
  Krippendorff's (13:41)
  Lenth (19:50)
  Plackett (14:18, 18:61)
  Westgard (16:5, 20:46)
  al (20:58)
  et (20:55)
```

These words are spelled as intended. They are surnames (Borror, Burdick,
Burman, Krippendorff, Lenth, Plackett, Westgard): the Description cites these
authors and names methods after them. "et al." is part of one of the
references.

## Notes for the reviewer

* **Random seeds.** `msa_design()`, `msa_simulate()`, `msa_plan()`,
  `pb_design()` and `msa_boot()` call `set.seed()` only when the user passes
  the argument `seed` (default `NULL`). They restore the caller's random
  number state on exit. `backend_mock()`, a simulated backend for examples and
  tests, draws from a private stream and also restores the caller's state.

* **Console output and a default path in unexported code.** `R/acmg.R` holds
  unexported functions that drive the package's own validation study. They are
  reachable only through `inst/validation/ap1/run.R`, which is run by hand with
  `Rscript` from a checkout of the package sources and stops anywhere else. In
  that script, `acmg_run_cli()` prints its result to the console, and without
  a `--store` argument it keeps its result store in a directory next to the
  source checkout. Examples, tests and vignettes do not use this default path.
  In all other code `cat()` and `print()` occur only in print and summary
  methods. `msa_run()` stores nothing unless `store` is given, and
  `msa_report()` writes to `tempdir()` with a warning unless `output_file` is
  given.

* **Test time.** On win-builder with R-devel, the check of the submitted
  tarball took 428 seconds, of which the tests took 78 seconds. To keep the
  check short, the longer-running test blocks (166 of 472) call
  `skip_in_cran_like_check()` (`tests/testthat/helper-cran-check.R`). They do
  not run inside `R CMD check` unless `NOT_CRAN=true` is set. The checks that
  remain (tests, examples and vignettes) still execute all 22 exported
  functions and 150 of the 151 functions that the complete test suite
  executes; the one exception is an unexported helper of the validation
  script. Two of the remaining tests render a report, one as Markdown and one
  as HTML. The complete test suite runs on GitHub Actions on three platforms,
  and it ran in a local `R CMD check --as-cran` with `NOT_CRAN=true` on the
  submitted tarball: no failures and no warnings; 10 blocks were skipped
  because they need files that are not part of the built package or apply
  only when ellmer is not installed.

* **Third-party data.** The data under `inst/extdata/` are frozen subsets of
  public data sets. `inst/COPYRIGHTS` names the source and licence of each
  subset. One subset is under the Apache License 2.0; a copy of that licence
  is included as `inst/extdata/Apache-2.0.txt`.

## Reverse dependencies

There are none: this is a new package.
