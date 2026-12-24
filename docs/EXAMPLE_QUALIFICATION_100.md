# agriCoDA 1.0.0 RC: contrastive example qualification

## Documentation coverage

The previous snapshot had one Rd examples block per exported function, with one direct target call per function. The updated manual and individual Rd files contain three numbered teaching scenarios per export. All 147 exported functions are covered, regardless of actual user frequency (no usage telemetry was available). This includes 46 optional-backend cases and 395 cases without an explicitly required optional backend. The scenarios contrast data structures, methods, parameters with scientific consequences, or properties. Distinct scenario labels and code strings are necessary structural criteria, not a full pedagogical or computational certification.

## Completed checks

- Export registry, case IDs, three distinct scenario labels and code strings per function, direct calls to the intended function and presence in both the Markdown manual and Rd files: passed static checks (147 exports; 441 cases).
- HTML manual: 441 example headings verified.
- Formal arguments and documentation: 147 checked, zero lexical name/order mismatches and zero missing argument descriptions detected.
- New R scripts: lexical delimiter scan passed; no R parser was available.
- Previous implementation: all 27 R source files preserved byte for byte. All 30 files in the previous `vignettes/` directory preserved byte for byte, including the 12 Rmd files and supporting materials.
- No specialized DRIS/CND functions introduced.

## Local qualification

After extracting the ZIP, build and install the updated snapshot. Execute from the package source directory:

```sh
R CMD build --no-build-vignettes .
R CMD INSTALL agriCoDA_1.0.0.tar.gz
Rscript inst/examples/contrastive/run_examples.R coda_ilr
Rscript inst/examples/contrastive/run_examples.R
```

A fresh directory `examples-*` contains `results.csv`, `summary_by_function.csv`, `session.txt`, individual logs and graphics files. The result CSV is checkpointed after each case. CLI exit codes: 0 means all selected cases completed without caught errors or warnings; 1 means at least one failure; 2 means review is required because a warning or missing dependency was detected. The executor does not automatically install dependencies. Reduced resampling sizes and simulations demonstrate syntax rather than publication-grade inference. Some computationally intensive and optional Rd examples use `\donttest`; the standalone runner still selects all 441 by default.

From R, open the installed manual using `utils::browseURL(system.file("examples", "contrastive", "manual.html", package="agriCoDA"))` and `help("coda_ilr", package="agriCoDA")` for the corresponding examples.

## Pending

All 441 runtime statuses remain NOT_RUN. R and Rscript were unavailable in the preparation environment. Package installation, parsing Rd, execution of examples, inspection of their actual outputs, backend compatibility and R CMD check remain required. A PASS in the executor is not proof of correctness, convergence, or scientific adequacy; inspect warnings, diagnostic fields and scientific outputs, including any internal statuses returned by estimators. Author/maintainer metadata remain provisional. No release or CRAN submission occurred.
