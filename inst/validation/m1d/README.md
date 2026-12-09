# M1d offline resources

`prepare.R` supplies the data preparation scripts with strict label parsing,
ClinVar selection, deterministic UTF-8 CSV/gzip writing and staged publication.
It does not load llmsa. Run from the repository root:

```sh
Rscript data-raw/make_llm_stability.R
Rscript data-raw/make_clinvar_subsets.R
Rscript data-raw/make_validation_m1d.R
```

The first two commands require the original sibling `quellen/daten/` folders
and verify their anchored SHA-256 hashes before writing. They never download
data. Their complete selection and parsing rules, exclusions and missingness
counts are in the respective `extdata/` folder's `QUELLE.txt`; `SHA256SUMS`
covers every delivered file except itself. ADR-049 records the choices.

`anchors/` holds whole, byte-identical copies of ANK-06, ANK-40 through ANK-47,
ANK-63 and ANK-TOL. `reference/anchors/` remains the authority; `SOURCES.json`
records original and installed paths and SHA-256 hashes. The third command
reproduces the copies; `--out <package-root>` writes them elsewhere. The reader
checks the exact file set, hashes, provenance and required anchor fields.
Neither source documents nor protected per-variant annotations are included.

`findings.R` reads those resources and presents findings from the existing
result readers, and supplies the convergence-result writer below. It never
loads a simulation generator, refits models or changes existing full-run
result, replicate or session files. Reporting thresholds come from
ANK-TOL. Nominal coverage is the 95% interval level specified in docs/02 M1c.
Zero MCSE does not hide a deviation from that level. Each two-level scenario
reports bias and MCSE even when the report threshold resolves no direction.

The separate ordinal convergence sensitivity uses its own replicate
file when present, retaining all finite estimates in the main group and selecting
`converged == TRUE` in the comparison group. Singular estimates stay in both
eligible groups. Each group reports its observed n, bias, relative bias,
EmpSE and MCSE using the ADEMP formulas in the project's formula collection
section 9. Fewer than two finite estimates produce an explicit unavailable
MCSE. Diagnostic fractions use actual outer repetitions as denominator and
show missing convergence/singularity flags separately. No comparison with
the independent results table is made. When the replicate file is absent,
the reader uses the two derived convergence files described below. Full-run
acceptance still requires the original replicates.

## Packaged convergence results and reproduction

The repository and the package's [Zenodo archive](https://doi.org/10.5281/zenodo.24143758)
(Concept DOI 10.5281/zenodo.24143758) contain the full-run replicate and session
files. The source tarball and installed package omit those eight files for
`binary_recovery`, `boot_coverage`, `ordinal_recovery` and `two_level`. They
retain the full-run summary tables, short-run files and these two derived CSVs
under `validation/sim/`:

* `ordinal_recovery_convergence.csv`: `scenario`, `estimand`, `selection`,
  `n`, `bias`, `bias_mcse`, `rel_bias`, `rel_bias_mcse`, `empse`, `empse_mcse`,
  `status`, `replicates_sha256`.
* `ordinal_recovery_convergence_diagnostics.csv`: `scenario`, `n`,
  `nonconverged`, `convergence_unknown`, `nonconverged_share`,
  `nonconverged_mcse`, `singular`, `singular_unknown`, `singular_share`,
  `singular_mcse`, `replicates_sha256`.

Counts are integer columns; performance measures, proportions and MCSEs are
numeric; identifiers, selection/status labels and SHA-256 are character
columns. The source SHA-256 is computed from the actual replicate-file bytes
and is repeated in every row. Tables sort by `scenario`, `estimand`,
`selection`, diagnostics by `scenario`, using radix order independently of
the collation locale. Each key is unique.

To reproduce both CSVs from the repository root with the frozen dependencies:

```r
source("inst/validation/m1d/findings.R")
m1d_write_convergence_sensitivity(
  "inst/validation/sim/ordinal_recovery_replicates.csv",
  "inst/validation/sim"
)
```

The source and output directory must exist. This only re-evaluates recorded
replicates; it performs no simulation and leaves all full-run files unchanged.
The writer uses `write.csv(row.names = FALSE)` with numeric columns intact,
unquoted `NA` and `scipen = 0` for the duration of writing. It restores the
caller's option even on error, then verifies each reread numeric cell against
`format(x, digits = 15)` of the calculated cell. Formatting a whole numeric
column as text before writing would change both missingness and precision.

The reader first uses an existing replicate file; an invalid source gives a
named error rather than silently selecting stored results. Otherwise it reads
the complete CSV pair beside the requested path, or from installed
`validation/sim/` when the default `system.file()` finds no replicates. It
validates columns, types, keys and a single shared `replicates_sha256`; it does
not search for an unrelated repository. Returned `tables` and `diagnostics`
have their original columns and classes, with provenance returned separately
as `source`, `source_files` and, for the CSV pair, `replicates_sha256`.
The vignette names the source files without displaying or verifying hashes;
the acceptance test verifies provenance against the original replicates.
An incomplete pair leaves the analysis unavailable and names the missing
files and archive. An unreadable or malformed pair produces a named error.

The installed vignettes use only packaged data and these resources. The
`llm-stability` and `clinvar-raters` articles perform their specified fits
at build time; `validation` reads the four studies without rerunning them.
