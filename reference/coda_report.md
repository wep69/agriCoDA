# Export explicitly selected analytical results

Create a portable self-contained HTML or Markdown report from selected
results.

## Usage

``` r
coda_report(sections, file, title = "agriCoDA analysis report",
  format = c("html", "md"), overwrite = FALSE, include_session = TRUE)
```

## Arguments

- sections:

  Named list of printable results or text. Select only information
  intended for disclosure.

- file:

  Output path with matching extension in an existing directory.

- title:

  Report title.

- format:

  HTML or Markdown.

- overwrite:

  Allow replacement of an existing file.

- include_session:

  Include R session information.

## Value

Invisibly, the normalized output path.

## Details

No model fitting or automatic inference is performed. HTML text is
escaped; Markdown output uses indented text blocks. Review results and
session information before sharing.

## Examples

``` r
# coda_report-01: Write a self-contained HTML audit report
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- tempfile(fileext = ".html")
  coda_report(list(Audit = coda_audit(x)), f)
  print(file.exists(f))
  unlink(f)
})
#> [1] TRUE

# coda_report-02: Write a portable Markdown report
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- tempfile(fileext = ".md")
  coda_report(list(Center = coda_center(x)), f, format = "md")
  print(head(readLines(f)))
  unlink(f)
})
#> [1] "# agriCoDA report"            ""                            
#> [3] "    agriCoDA analysis report" ""                            
#> [5] "## Section 1"                 ""                            

# coda_report-03: Record diagnostics and session provenance
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- tempfile(fileext = ".html")
  coda_report(list(Diagnostics = coda_model_diagnostics(coda_lm(x, y))), f, include_session = TRUE)
  print(file.info(f)$size)
  unlink(f)
})
#> [1] 7369
```
