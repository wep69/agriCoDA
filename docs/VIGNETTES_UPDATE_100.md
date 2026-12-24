# agriCoDA 1.0.0 RC: English teaching collection

Start with `html/00-foundations-to-advanced-tutorial.html` (offline reading) or its corresponding Markdown source. The eleven focused tutorials are linked from the main document. The R Markdown originals belong in the package `vignettes/` directory; use the full source ZIP to install or build the package. The static HTML edition was rendered with Pandoc and contains embedded images and MathML; it is not an executed R notebook.

## Contents

- 12 tutorials, 73,763 whitespace-separated source tokens, including code, tables and reference cards.
- 17 unique English-language statistical figures, with provenance in `figure_provenance.csv`. The same figures are reused by the main tutorial.
- 147 exported functions assigned to focused reference cards, with an index in the main tutorial.
- 17 local R teaching scripts, including five separate workflows.
- `vignette_inventory.csv` records size ratios and evaluation status.

## Use and limitations

The teaching examples target the original 1.0.0 release candidate. R was unavailable here. All R scripts, R Markdown knitting, optional backends, pkgdown and R CMD check remain untested. Static checks verified the export registry, figure paths, referenced function names in teaching scripts and preservation of the 27 implementation files. To evaluate the opt-in teaching chunks after installing the full source package, set `Sys.setenv(AGRICODA_RUN_VIGNETTES="true")` and render from its `vignettes/` directory with rmarkdown. For a lightweight reading build, leave that variable unset. Run the scripts with `Rscript` after installing the package and optional engines where applicable.

The figures are independently computed in Python from formulas, teaching fixtures, frozen simulation CSVs or Iris observations. They are not image-generated infographics or outputs of the unexecuted R implementation. The earlier Portuguese infographic collection is not embedded because its API labels and method diagrams require review. No specialized DRIS/CND module is included. No new public microbiome, land-cover or mixture dataset is claimed; those examples are synthetic. GEMAS is a conditional local real-data exercise, not an executed analysis. The reference registry and existing datasets are reused; a complete independent bibliographic and R-runtime audit remains pending.
