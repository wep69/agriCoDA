# agriCoDA

**Compositional Data Analysis for Agricultural and Environmental
Sciences**

`agriCoDA` provides a lightweight foundation for compositional data
analysis in agricultural and environmental sciences: auditable data
containers, closure, log-ratio transformations, orthonormal bases and
balances, Aitchison geometry, zero replacement and sensitivity, power
transformations, weighted geometry, compositional distributions,
ordination, clustering, regression and designed experiments, bootstrap
and Bayesian uncertainty, supervised selection and prediction, relative
omics workflows, spatial and temporal models, complete compositions,
size-shape analysis and mixture experiments. The core uses only packages
shipped with R; optional backends are declared in `Suggests` and used
through [`requireNamespace()`](https://rdrr.io/r/base/ns-load.html). The
package exposes **147 exported functions**, 12 vignettes and 441
contrasting help examples, and was validated against R 4.6.2 on Windows
11, GitHub Actions (Ubuntu, Windows, macOS) and win-builder. DRIS/CND
nutrient diagnosis is outside scope.

## Installation

`agriCoDA` is distributed from GitHub (`wep69/agriCoDA`). It requires R
(\>= 4.1.0). The package itself needs only `stats`, `graphics`,
`grDevices`, `utils` and `tools`; the examples, tests and optional
engines use the packages listed in `Suggests` (`compositions`,
`coda.base`, `easyCODA`, `Compositional`, `MASS`, `cluster`,
`elasticnet`, `mclust`, `pls`, `vegan`, `DirichletReg`, `nnet`, `nlme`,
`posterior`, `ranger`, `xgboost`, `e1071`, `robCompositions`,
`zCompositions`, `gstat`, `vars`, `waveslim`, `multiblock`, `knitr`,
`rmarkdown`, `datasets`). Install with dependencies when you want the
complete functionality.

### Option 1 - `remotes` (recommended for most users)

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"remotes"``)`\
`remotes``::`[`install_github`](https://remotes.r-lib.org/reference/install_github.html)`(``"wep69/agriCoDA"``, dependencies ``=`` ``TRUE``, build_vignettes ``=`` ``TRUE``)`

- `dependencies = TRUE` installs the packages in `Suggests` used by the
  examples, tests and optional engines.
- `build_vignettes = TRUE` builds the 12 vignettes during installation
  (requires `knitr`, `rmarkdown` and Pandoc). For a faster installation
  without building vignettes:

\
`remotes``::`[`install_github`](https://remotes.r-lib.org/reference/install_github.html)`(``"wep69/agriCoDA"``, dependencies ``=`` ``TRUE``, build_vignettes ``=`` ``FALSE``)`

### Option 2 - `pak`

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"pak"``)`\
`pak``::`[`pak`](https://pak.r-lib.org/reference/pak.html)`(``"wep69/agriCoDA"``, dependencies ``=`` ``TRUE``)`

`pak` caches downloads and resolves dependencies in parallel. To install
a local clone or a downloaded source tarball with `pak`:

\
`pak``::`[`local_install`](https://pak.r-lib.org/reference/local_install.html)`(``"."``, dependencies ``=`` ``TRUE``)``                    ``# from the cloned agriCoDA directory`\
`pak``::`[`pkg_install`](https://pak.r-lib.org/reference/pkg_install.html)`(``"local::./agriCoDA_1.0.0.tar.gz"``, dependencies ``=`` ``TRUE``)`

### Option 3 - Other `remotes` alternatives

\
`# From a downloaded source tarball or a local source directory`\
`remotes``::`[`install_local`](https://remotes.r-lib.org/reference/install_local.html)`(``"agriCoDA_1.0.0.tar.gz"``, dependencies ``=`` ``TRUE``, build_vignettes ``=`` ``FALSE``)`\
`remotes``::`[`install_local`](https://remotes.r-lib.org/reference/install_local.html)`(``"path/to/agriCoDA"``, dependencies ``=`` ``TRUE``)`\
\
`# From a URL or from a Git clone with a specific ref (branch, tag or commit)`\
`remotes``::`[`install_url`](https://remotes.r-lib.org/reference/install_url.html)`(`\
`  ``"https://github.com/wep69/agriCoDA/archive/refs/heads/main.tar.gz"``,`\
`  dependencies ``=`` ``TRUE`\
`)`\
`remotes``::`[`install_git`](https://remotes.r-lib.org/reference/install_git.html)`(``"https://github.com/wep69/agriCoDA.git"``, dependencies ``=`` ``TRUE``)`\
`remotes``::`[`install_github`](https://remotes.r-lib.org/reference/install_github.html)`(``"wep69/agriCoDA"``, ref ``=`` ``"main"``, dependencies ``=`` ``TRUE``)`

### Option 4 - Base R / command line

\
`# After downloading or building the source tarball`\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"agriCoDA_1.0.0.tar.gz"``, repos ``=`` ``NULL``, type ``=`` ``"source"``)`\
\
`# Or from a terminal, from the cloned repository`\
`# R CMD build agriCoDA`\
`# R CMD INSTALL agriCoDA_1.0.0.tar.gz`

After installation, check that the package is available:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
[`packageVersion`](https://rdrr.io/r/utils/packageDescription.html)`(``"agriCoDA"``)`

Documentation site: <https://wep69.github.io/agriCoDA/>.

------------------------------------------------------------------------

## Five self-contained examples

Each example below can be copied into a fresh R session after installing
`agriCoDA` with `dependencies = TRUE`. Each uses only that code plus the
installed package; the figures and tables shown are the actual outputs
used for interpretation. All simulated data are for illustration and are
not agronomic recommendations. Every code block in this section was
executed in a fresh R 4.6.2 session against agriCoDA 1.0.0 (Windows 11);
the figure and table assets can be regenerated with
[`scripts/README_figures.R`](https://github.com/wep69/agriCoDA/blob/main/scripts/README_figures.R).

### 1. Soil texture: audit, ILR coordinates, variation and ternary plot

A soil texture table gives the relative sand, silt and clay percentages
of six synthetic profiles.
[`coda_data()`](https://wep69.github.io/agriCoDA/reference/coda_data.md)
stores the audited closure;
[`coda_eda()`](https://wep69.github.io/agriCoDA/reference/coda_eda.md)
returns the simplex centroid in percent, the variation matrix (log-ratio
variances between pairs of parts) and the total variation;
[`coda_ilr()`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)
maps the compositions to two orthonormal coordinates without loss of
Aitchison geometry.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
\
`soil`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``, ``"soil_texture_example.csv"``, package ``=`` ``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``soil``[`[`c`](https://rdrr.io/r/base/c.html)`(``"sand"``, ``"silt"``, ``"clay"``)``]``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` ``soil``$``site`\
\
`comp`` ``<-`` `[`coda_data`](https://wep69.github.io/agriCoDA/reference/coda_data.md)`(``x``, units ``=`` ``"%"``, total ``=`` ``100``)`\
`audit`` ``<-`` `[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)`(``comp``)`\
`eda`` ``<-`` `[`coda_eda`](https://wep69.github.io/agriCoDA/reference/coda_eda.md)`(``x``, total ``=`` ``100``)`\
`ilr`` ``<-`` `[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``x``)`\
\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  site ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)``, ``"centroid"``)``,`\
`  sand ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``x``[``, ``"sand"``]``, `[`round`](https://rdrr.io/r/base/Round.html)`(``eda``$``center``[[``"sand"``]``]``, ``2``)``)``,`\
`  silt ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``x``[``, ``"silt"``]``, `[`round`](https://rdrr.io/r/base/Round.html)`(``eda``$``center``[[``"silt"``]``]``, ``2``)``)``,`\
`  clay ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``x``[``, ``"clay"``]``, `[`round`](https://rdrr.io/r/base/Round.html)`(``eda``$``center``[[``"clay"``]``]``, ``2``)``)``,`\
`  ilr1 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``ilr``[``, ``1``]``, ``3``)``, ``0``)``,`\
`  ilr2 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``ilr``[``, ``2``]``, ``3``)``, ``0``)`\
`)`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``part ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``eda``$``variation``)``, `[`round`](https://rdrr.io/r/base/Round.html)`(``eda``$``variation``, ``3``)``, check.names ``=`` ``FALSE``)`\
[`coda_ternary`](https://wep69.github.io/agriCoDA/reference/coda_ternary.md)`(``x``, main ``=`` ``"Soil texture (synthetic samples)"``)`

**Table 1.** Audited texture samples, ILR coordinates and compositional
centroid
([`coda_eda()`](https://wep69.github.io/agriCoDA/reference/coda_eda.md),
total = 100%).

| site     |  sand |  silt |  clay |   ilr1 |   ilr2 |
|:---------|------:|------:|------:|-------:|-------:|
| A        | 50.00 | 30.00 | 20.00 |  0.361 |  0.540 |
| B        | 40.00 | 35.00 | 25.00 |  0.094 |  0.329 |
| C        | 70.00 | 20.00 | 10.00 |  0.886 |  1.077 |
| D        | 25.00 | 35.00 | 40.00 | -0.238 | -0.246 |
| E        | 15.00 | 30.00 | 55.00 | -0.490 | -0.778 |
| F        | 65.00 | 25.00 | 10.00 |  0.676 |  1.138 |
| centroid | 43.44 | 32.06 | 24.51 |  0.000 |  0.000 |

**Table 2.** Variation matrix (`eda$variation`): log-ratio variances
between sand, silt and clay.

| part |  sand |  silt |  clay |
|:-----|------:|------:|------:|
| sand | 0.000 | 0.560 | 1.659 |
| silt | 0.560 | 0.000 | 0.310 |
| clay | 1.659 | 0.310 | 0.000 |

![Ternary diagram of six synthetic soil texture
profiles](reference/figures/readme/fig01-soil-ternary.png)

Ternary diagram of six synthetic soil texture profiles

*Figure 1. Compositions of the six synthetic profiles in the
sand–silt–clay simplex (close to 100%; grid lines every 20%).*

**Interpretation.** All six rows are complete, positive and already sum
to 100 (`audit$logratio_ready = TRUE`, `audit$zeros` all zero). The
centroid (43.44% sand, 32.06% silt, 24.51% clay) is the geometric center
of the simplex, not the arithmetic mean of the rows. The largest
pairwise log-ratio variance is sand versus clay (1.659) and the smallest
is silt versus clay (0.310); total variation is 0.843. The ternary plot
shows the expected gradient from clay-rich sample E to sand-rich samples
C and F.

### 2. Zeros and alternative geometry: replacement sensitivity and benchmark

Synthetic profiles with rounded zeros are audited with
[`coda_zero_audit()`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md),
prepared with explicit multiplicative replacement
([`coda_zero_replace()`](https://wep69.github.io/agriCoDA/reference/coda_zero_replace.md)),
and compared across replacement values with
[`coda_zero_sensitivity()`](https://wep69.github.io/agriCoDA/reference/coda_zero_sensitivity.md).
The same prepared compositions are used to benchmark ALR, alpha and
ChiPower coordinates against the ILR reference geometry
([`coda_transform_benchmark()`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md)).
Zero replacement is a sensitivity baseline, not a missingness model.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
\
`raw`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``0``, C ``=`` ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``4``, B ``=`` ``1``, C ``=`` ``3``)``,`\
`  `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``1``, B ``=`` ``4``, C ``=`` ``8``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``3``, B ``=`` ``2``, C ``=`` ``1``)``,`\
`  `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``0``, B ``=`` ``3``, C ``=`` ``6``)`\
`)`\
`zero_map`` ``<-`` `[`coda_zero_audit`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md)`(``raw``)`\
`prepared`` ``<-`` `[`coda_zero_replace`](https://wep69.github.io/agriCoDA/reference/coda_zero_replace.md)`(``raw``, delta ``=`` ``0.01``, mechanism ``=`` ``"rounded"``)`\
`sensitivity`` ``<-`` `[`coda_zero_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_zero_sensitivity.md)`(``raw``, `[`c`](https://rdrr.io/r/base/c.html)`(``0.001``, ``0.01``, ``0.05``)``, ``"rounded"``)`\
`bench`` ``<-`` `[`coda_transform_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md)`(`\
`  ``prepared``$``composition``,`\
`  methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"ilr"``, ``"clr"``, ``"alr"``, ``"alpha"``, ``"chipower"``)``,`\
`  powers ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.25``, ``0.5``, ``1``)`\
`)`\
\
`sensitivity``$``summary`\
`bench``$``ranking``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"id"``, ``"method"``, ``"power"``, ``"stress"``, ``"unscaled_error"``, ``"procrustes"``, ``"status"``)``]`\
\
[`par`](https://rdrr.io/r/graphics/par.html)`(``mfrow ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``, mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5.2``, ``4.2``, ``3.2``, ``1.2``)``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``sensitivity``$``summary``$``delta``, ``sensitivity``$``summary``$``total_variation``,`\
`     log ``=`` ``"x"``, type ``=`` ``"b"``, pch ``=`` ``19``, col ``=`` ``"#1b6ca8"``, lwd ``=`` ``2``,`\
`     xlab ``=`` ``"Replacement delta (log scale)"``, ylab ``=`` ``"Total variation"``,`\
`     main ``=`` ``"Zero-replacement sensitivity"``)`\
`ok`` ``<-`` ``bench``$``ranking``[``bench``$``ranking``$``status`` ``==`` ``"ok"``, ``]`\
[`barplot`](https://rdrr.io/r/graphics/barplot.html)`(`[`rev`](https://rdrr.io/r/base/rev.html)`(``ok``$``stress``)``, names.arg ``=`` `[`rev`](https://rdrr.io/r/base/rev.html)`(``ok``$``id``)``, las ``=`` ``2``, cex.names ``=`` ``0.75``,`\
`        col ``=`` ``"#246B52"``, ylab ``=`` ``"Procrustes stress"``,`\
`        main ``=`` ``"Distance geometry vs ILR reference"``)`

**Table 3.** Sensitivity to multiplicative replacement with `delta` =
0.001, 0.01 and 0.05 (`sensitivity$summary`).

| delta | mean_shift | max_shift | total_variation |
|------:|-----------:|----------:|----------------:|
| 0.001 |     0.0000 |    0.0000 |         11.4244 |
| 0.010 |     0.7550 |    1.8874 |          4.8447 |
| 0.050 |     1.2941 |    3.2352 |          2.1084 |

**Table 4.** Geometry benchmark of transformations on the prepared
compositions (`bench$ranking`); stress and scaled error measure distance
distortion relative to the ILR (Aitchison) reference and Procrustes
similarity compares configurations.

| id            | method   | power | stress | unscaled_error | procrustes | status |
|:--------------|:---------|------:|-------:|---------------:|-----------:|:-------|
| ilr           | ilr      |    NA | 0.0000 |         0.0000 |     1.0000 | ok     |
| clr           | clr      |    NA | 0.0000 |         0.0000 |     1.0000 | ok     |
| chipower:0.25 | chipower |  0.25 | 0.0587 |         0.1605 |     0.9971 | ok     |
| alpha:0.25    | alpha    |  0.25 | 0.0731 |         0.1793 |     0.9946 | ok     |
| chipower:0.5  | chipower |  0.50 | 0.1430 |         0.3277 |     0.9828 | ok     |
| alr           | alr      |    NA | 0.1638 |         0.3184 |     0.9649 | ok     |
| alpha:0.5     | alpha    |  0.50 | 0.1700 |         0.3527 |     0.9726 | ok     |
| chipower:1    | chipower |  1.00 | 0.3071 |         0.5520 |     0.9166 | ok     |
| alpha:1       | alpha    |  1.00 | 0.3517 |         0.5726 |     0.8857 | ok     |

![Zero-replacement sensitivity and transformation
benchmark](reference/figures/readme/fig02-zeros-sensitivity.png)

Zero-replacement sensitivity and transformation benchmark

*Figure 2. Left: total variation after multiplicative replacement
decreases as `delta` grows from 0.001 to 0.05. Right: Procrustes stress
of each transformation relative to the ILR reference; ILR and CLR
preserve Aitchison distances exactly.*

**Interpretation.** Two zeros occur in the raw table
([`coda_zero_audit()`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md));
replacement changes exactly those two cells. Small `delta` values
produce extreme ratios and inflated total variation (11.42 at 0.001),
whereas 0.01 and 0.05 shrink total variation to 4.84 and 2.11 while
increasing the mean shift of the replacement. Among non-reference
transforms, ChiPower with power 0.25 has the smallest stress (0.0587)
and highest Procrustes similarity (0.9971); larger powers and alpha = 1
distort the geometry more strongly. ILR and CLR tie at zero stress
because CLR followed by Euclidean distance is the same Aitchison
geometry.

### 3. Multivariate analysis: PCA biplot and cluster stability

Thirty synthetic four-part profiles from `reference_030.csv` are
projected by classical PCA in ILR coordinates
([`coda_pca()`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)),
grouped by Ward clustering
([`coda_cluster()`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md),
k = 2) and checked for subsampling stability
([`coda_cluster_stability()`](https://wep69.github.io/agriCoDA/reference/coda_cluster_stability.md)).
The biplot displays observation scores and part loadings in the first
two principal axes.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``, ``"reference_030.csv"``, package ``=`` ``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``, ``"D"``)``]``)`\
\
`pca`` ``<-`` `[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``, ncomp ``=`` ``3``)`\
`cl`` ``<-`` `[`coda_cluster`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md)`(``x``, k ``=`` ``2``, method ``=`` ``"ward"``, seed ``=`` ``42``)`\
`stab`` ``<-`` `[`coda_cluster_stability`](https://wep69.github.io/agriCoDA/reference/coda_cluster_stability.md)`(``cl``, B ``=`` ``100``, seed ``=`` ``42``)`\
\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  component ``=`` `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``pca``$``scores``)``,`\
`  eigenvalue ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(``pca``$``eigenvalues``, ``4``)``,`\
`  variance_fraction ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(``pca``$``variance_fraction``, ``4``)``,`\
`  cumulative ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(`[`cumsum`](https://rdrr.io/r/base/cumsum.html)`(``pca``$``variance_fraction``)``, ``4``)`\
`)`\
`stab``$``summary`\
[`coda_biplot`](https://wep69.github.io/agriCoDA/reference/coda_biplot.md)`(``pca``, group ``=`` ``cl``$``cluster``)`\
[`legend`](https://rdrr.io/r/graphics/legend.html)`(``"topright"``, legend ``=`` `[`paste`](https://rdrr.io/r/base/paste.html)`(``"Cluster"``, `[`sort`](https://rdrr.io/r/base/sort.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``cl``$``cluster``)``)``)``,`\
`       col ``=`` `[`sort`](https://rdrr.io/r/base/sort.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``cl``$``cluster``)``)``, pch ``=`` ``19``, bty ``=`` ``"n"``)`

**Table 5.** PCA eigenvalues and variance fractions in ILR coordinates
(`pca$eigenvalues`, `pca$variance_fraction`).

| component | eigenvalue | variance_fraction | cumulative |
|:----------|-----------:|------------------:|-----------:|
| PC1       |     5.2333 |            0.9908 |     0.9908 |
| PC2       |     0.0329 |            0.0062 |     0.9970 |
| PC3       |     0.0156 |            0.0030 |     1.0000 |

**Table 6.** Subsampling stability of the two Ward clusters (fraction
0.8, B = 100): mean Jaccard similarity per cluster with 2.5–97.5%
quantiles (`stab$summary`).

| cluster | mean_jaccard | valid | q025 | q975 |
|--------:|-------------:|------:|-----:|-----:|
|       1 |            1 |   100 |    1 |    1 |
|       2 |            1 |   100 |    1 |    1 |

![PCA biplot of the 30 synthetic four-part
profiles](reference/figures/readme/fig03-pca-biplot.png)

PCA biplot of the 30 synthetic four-part profiles

*Figure 3. CLR covariance biplot in ILR coordinates. Black and red
points are Ward clusters 1 and 2; blue arrows are part loadings for A–D.
PC1 explains 99.1% of the total ILR variance.*

**Interpretation.** PC1 alone explains 99.08% of the variance and PC2
adds 0.62%, so the 30 profiles are essentially one-dimensional contrast
of part A against B–C–D. The Ward partition separates the 15 A-rich
profiles from the 15 profiles dominated by B/C/D with mean silhouette
0.921; every one of the 100 subsamples recovered both clusters (mean
Jaccard 1, 100 valid replicates). Stability here is internal resampling
stability, not external predictive validation.

### 4. Randomized complete block experiment: MANOVA, adjusted centers and contrasts

A balanced randomized complete block design with three treatments (A, B,
C), 20 blocks and three-part biomass allocation (leaf, stem, root; total
100) is declared with
[`coda_design()`](https://wep69.github.io/agriCoDA/reference/coda_design.md)
and analyzed with
[`coda_experiment()`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md).
[`coda_manova()`](https://wep69.github.io/agriCoDA/reference/coda_manova.md)
gives the Pillai MANOVA table,
[`coda_emmeans()`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md)
the adjusted compositional centers and
[`coda_contrasts()`](https://wep69.github.io/agriCoDA/reference/coda_contrasts.md)
global Hotelling-type contrasts with Holm adjustment.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`d`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``, block ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``20``)``)`\
`d``$``id`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``)`\
`V`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"leaf"``, ``"stem"``, ``"root"``)``)`\
`z`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)`` ``*`` ``2``, sd ``=`` ``0.5``)``, `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``, ``2``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)``)`\
`z``[``, ``1``]`` ``<-`` ``z``[``, ``1``]`` ``+`` ``0.5`` ``*`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``d``$``trt``)`\
`Y`` ``<-`` `[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``, ``V``, total ``=`` ``100``)`\
\
`spec`` ``<-`` `[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``d``, ``"DBC"``, ``"trt"``, ``"id"``, block ``=`` ``"block"``)`\
`fit`` ``<-`` `[`coda_experiment`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md)`(``Y``, ``spec``, total ``=`` ``100``)`\
`man`` ``<-`` `[`coda_manova`](https://wep69.github.io/agriCoDA/reference/coda_manova.md)`(``fit``, test ``=`` ``"Pillai"``)`\
`means`` ``<-`` `[`coda_emmeans`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md)`(``fit``, ``spec``$``data``, group ``=`` ``spec``$``data``$``trt``)`\
`contr`` ``<-`` `[`coda_contrasts`](https://wep69.github.io/agriCoDA/reference/coda_contrasts.md)`(``means``, adjust ``=`` ``"holm"``)`\
\
`man``$``table`\
[`round`](https://rdrr.io/r/base/Round.html)`(``means``$``centers``, ``2``)`\
`contr``$``table`\
\
`trt_cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"#1b9e77"``, ``"#d95f02"``, ``"#7570b3"``)`\
`xy`` ``<-`` `[`coda_ternary`](https://wep69.github.io/agriCoDA/reference/coda_ternary.md)`(``means``$``centers``, col ``=`` ``trt_cols``, pch ``=`` ``19``, cex ``=`` ``1.8``,`\
`                   main ``=`` ``"Adjusted treatment centers (RCBD, total = 100)"``)`\
[`text`](https://rdrr.io/r/graphics/text.html)`(``xy``, labels ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``means``$``centers``)``, pos ``=`` ``3``, font ``=`` ``2``)`\
[`legend`](https://rdrr.io/r/graphics/legend.html)`(``"topright"``, legend ``=`` `[`levels`](https://rdrr.io/r/base/levels.html)`(``d``$``trt``)``, col ``=`` ``trt_cols``, pch ``=`` ``19``, bty ``=`` ``"n"``)`

**Table 7.** Pillai MANOVA table for the fixed model
`leaf/stem/root ~ block + trt` (`man$table`; sequential type I sums of
squares).

| term        |  Df | Pillai | approx.F | num.Df | den.Df |  p.value |
|:------------|----:|-------:|---------:|-------:|-------:|---------:|
| (Intercept) |   1 | 0.8926 |   153.68 |      2 |     37 | 1.19e-18 |
| block       |  19 | 0.5117 |     0.69 |     38 |     76 | 8.97e-01 |
| trt         |   2 | 0.6053 |     8.25 |      4 |     76 | 1.41e-05 |
| Residuals   |  38 |     NA |       NA |     NA |     NA |       NA |

**Table 8.** Adjusted compositional treatment centers in percent
(`means$centers`).

| treatment |  leaf |  stem |  root |
|:----------|------:|------:|------:|
| A         | 48.53 | 21.66 | 29.81 |
| B         | 57.13 | 15.61 | 27.26 |
| C         | 72.74 |  7.08 | 20.17 |

**Table 9.** Global Hotelling-type contrasts between adjusted centers
with Holm adjustment (`contr$table`).

| contrast | distance |      F | df1 | df2 |        p | p_adjusted |
|:---------|---------:|-------:|----:|----:|---------:|-----------:|
| A - B    |   0.3468 |  2.827 |   2 |  37 | 7.20e-02 |   7.20e-02 |
| A - C    |   1.0768 | 27.225 |   2 |  37 | 5.37e-08 |   1.61e-07 |
| B - C    |   0.7300 | 12.506 |   2 |  37 | 7.09e-05 |   1.42e-04 |

![Adjusted treatment centers in the ternary
diagram](reference/figures/readme/fig04-treatment-centers.png)

Adjusted treatment centers in the ternary diagram

*Figure 4. Adjusted treatment centers (percent) in the leaf–stem–root
ternary diagram; A, B and C shift progressively from stem/root toward
leaf.*

**Interpretation.** The block term is not significant (Pillai = 0.512, p
= 0.897) while treatment is (Pillai = 0.605, p = 1.41e-05). Treatment C
has the largest leaf share (72.74%) and the smallest stem share (7.08%);
A is the most balanced. After Holm adjustment, A–B is not significant
(distance 0.347, p_adj = 0.072), whereas A–C (distance 1.077, p_adj =
1.61e-07) and B–C (distance 0.730, p_adj = 1.42e-04) are clearly
separated. These are model-based Gaussian ILR results under independent
errors; the exploratory Shapiro p-values for ILR residuals are 0.632 and
0.531.

### 5. Spatial prediction: variogram, kriging map and spatial cross-validation

Sixteen synthetic three-part compositions with projected coordinates
(`reference_070.csv`) are summarized by a trace variogram
([`coda_variogram()`](https://wep69.github.io/agriCoDA/reference/coda_variogram.md))
and interpolated by separable ordinary kriging
([`coda_kriging()`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md)).
Predictions are evaluated on a 40 × 32 grid with
[`coda_map()`](https://wep69.github.io/agriCoDA/reference/coda_map.md),
on three target locations, and by spatial cross-validation that holds
out entire x-bands
([`coda_spatial_cv()`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md)).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``, ``"reference_070.csv"``, package ``=`` ``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``]``)`\
`xy`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``, ``"y"``)``]``)`\
\
`vg`` ``<-`` `[`coda_variogram`](https://wep69.github.io/agriCoDA/reference/coda_variogram.md)`(``x``, ``xy``, breaks ``=`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``0``, ``10``, by ``=`` ``2.5``)``)`\
`fit`` ``<-`` `[`coda_kriging`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md)`(``x``, ``xy``, range ``=`` ``3``, nugget ``=`` ``0.1``)`\
\
`grid`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(`\
`  x ``=`` `[`seq`](https://rdrr.io/r/base/seq.html)`(`[`min`](https://rdrr.io/r/base/Extremes.html)`(``xy``[``, ``1``]``)``, `[`max`](https://rdrr.io/r/base/Extremes.html)`(``xy``[``, ``1``]``)``, length.out ``=`` ``40``)``,`\
`  y ``=`` `[`seq`](https://rdrr.io/r/base/seq.html)`(`[`min`](https://rdrr.io/r/base/Extremes.html)`(``xy``[``, ``2``]``)``, `[`max`](https://rdrr.io/r/base/Extremes.html)`(``xy``[``, ``2``]``)``, length.out ``=`` ``32``)`\
`)``)`\
`pred_grid`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``fit``, ``grid``, joint ``=`` ``TRUE``)`\
\
`targets`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`\
`  `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``, ``"reference_070_expected.csv"``, package ``=`` ``"agriCoDA"``)`\
`)``[`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``, ``"y"``)``]``)`\
`pred_sites`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``fit``, ``targets``, joint ``=`` ``TRUE``)`\
\
`spatial_groups`` ``<-`` `[`cut`](https://rdrr.io/r/base/cut.html)`(``xy``[``, ``1``]``, `[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``xy``[``, ``1``]``, `[`seq`](https://rdrr.io/r/base/seq.html)`(``0``, ``1``, length.out ``=`` ``4``)``)``,`\
`                      include.lowest ``=`` ``TRUE``)`\
`cv`` ``<-`` `[`coda_spatial_cv`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md)`(``x``, ``xy``, ``spatial_groups``, range ``=`` ``3``, nugget ``=`` ``0.1``)`\
\
`vg``$``table`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  target ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``targets``)``)``,`\
`  `[`round`](https://rdrr.io/r/base/Round.html)`(``pred_sites``$``center``, ``3``)``,`\
`  variance_factor ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(``pred_sites``$``variance_factor``, ``3``)`\
`)`\
`cv``$``rmse`\
`cv``$``by_group`\
\
[`coda_map`](https://wep69.github.io/agriCoDA/reference/coda_map.md)`(``pred_grid``, part ``=`` ``"C"``)`\
[`points`](https://rdrr.io/r/graphics/points.html)`(``xy``, pch ``=`` ``3``, cex ``=`` ``0.7``)`

**Table 10.** Trace variogram of the 16 synthetic sites (`vg$table`).

| bin       |   n | distance |  trace |
|:----------|----:|---------:|-------:|
| \[0,2.5\] |  17 |   1.6372 | 1.5164 |
| (2.5,5\]  |  40 |   3.8552 | 1.6621 |
| (5,7.5\]  |  36 |   6.3447 | 1.7271 |
| (7.5,10\] |  27 |   8.3781 | 1.2962 |

**Table 11.** Kriging predictions at three target locations: center
proportions and variance factor (`pred_sites$center`,
`pred_sites$variance_factor`).

| target |     A |     B |     C | variance_factor |
|-------:|------:|------:|------:|----------------:|
|      1 | 0.474 | 0.228 | 0.298 |           0.414 |
|      2 | 0.359 | 0.135 | 0.506 |           0.291 |
|      3 | 0.470 | 0.368 | 0.162 |           0.709 |

**Table 12.** Spatial cross-validation RMSE by held-out x-band
(`cv$by_group`); the overall RMSE is 1.2853.

| spatial_group  |   rmse |
|:---------------|-------:|
| (2.21,5.91\]   | 1.5096 |
| (5.91,8.98\]   | 1.3281 |
| \[0.277,2.21\] | 1.0180 |

![Kriging map of predicted clay proportion
C](reference/figures/readme/fig05-kriging-map.png)

Kriging map of predicted clay proportion C

*Figure 5. Kriged predicted proportion of part C on the 40 × 32
prediction grid
([`coda_map()`](https://wep69.github.io/agriCoDA/reference/coda_map.md));
black crosses are the 16 observed sampling sites. The colour scale spans
0.06147 to 0.61119.*

**Interpretation.** The trace semivariance increases from 1.516 in the
first distance bin to 1.727 at 5–7.5 units and is 1.296 at 7.5–10 units;
the fitted covariance parameters (range = 3, nugget = 0.1) are fixed in
advance for interpolation. Target 2 has the largest predicted C share
(0.506) and the smallest variance factor (0.291); target 3 has the
largest variance factor (0.709), reflecting its location relative to the
sampling network. The map shows higher predicted C in the north-east and
lower values in the south-west, with observed sites marked by crosses.
Spatial cross-validation by x-bands gives RMSE 1.51, 1.33 and 1.02
(overall 1.285); this is a descriptive fixed-covariance assessment on
synthetic data, not evidence of spatial generalization for a real
survey.

------------------------------------------------------------------------

## Documentation and vignettes

The package ships **12 English vignettes** (source files in
`vignettes/`). Teaching chunks are opt-in: set
`Sys.setenv(AGRICODA_RUN_VIGNETTES = "true")` before rendering to
execute them. All 12 vignettes were rendered with teaching chunks
enabled during validation (63 chunks, 0 errors or warnings).

| Vignette | Contents |
|----|----|
| `00-foundations-to-advanced-tutorial` | Integrative tutorial: from closure and log-ratios to prediction, spatial models and reporting |
| `fundamentals` | Foundations and Aitchison geometry |
| `preprocessing-transformations` | Zeros, censoring, logratios and alternative geometry |
| `multivariate-analysis` | Distributions, ordination and multivariate structure |
| `experiment` | Regression and agricultural experimental design |
| `uncertainty` | Bootstrap, Bayesian inference, uncertainty and sensitivity |
| `prediction` | Selection, balances and compositional machine learning |
| `omics-interpretability` | Omics, relative differential analysis and interpretability |
| `spatial-temporal` | Spatial and temporal compositional workflows |
| `multiblock-mixtures` | Multiblock analysis, size-shape and mixture experiments |
| `real-cases` | Real-data case studies: botanical morphometry and agricultural soils |
| `release-validation` | Scientific validation, diagnostics and reproducible reporting |

- **Help pages and contrasting examples:** all 147 exported functions
  have dedicated Rd pages with three contrasting examples each (441
  cases; run `Rscript inst/examples/contrastive/run_examples.R` after
  installation, or append a function name to run its three cases). The
  installed HTML manual is at
  `system.file("examples", "contrastive", "manual.html", package = "agriCoDA")`.
- **Documentation site:** <https://wep69.github.io/agriCoDA/> (built
  with pkgdown from the same README and reference pages).
- **Standalone example scripts:** `inst/examples/` contains the 12
  tutorial scripts and five workflow scripts (17 files), all executed
  during validation.
- **Method notes and historical reports:** `docs/` in the repository
  holds design notes, method decisions and historical validation
  reports; they are not part of the installed package tarball.

## Validation, scope and responsible use

- **Local validation.** Version 1.0.0 was validated on Windows 11 x64
  with R 4.6.2: `R CMD check` (standard) is `Status: OK`;
  `R CMD check --as-cran` reports 0 ERROR, 0 WARNING and only the CRAN
  incoming feasibility NOTE (`New submission`) expected for a first
  submission. The 10 test scripts, 8 backend comparison benchmarks
  (maximum absolute error 5.7e-14), the Iris and GEMAS case studies, the
  441 contrasting examples, the 17 standalone scripts, the 12 opt-in
  vignettes and the pkgdown site all passed; `NAMESPACE` (147 exports,
  17 S3 methods) is unchanged from the 0.9.0 lineage.
- **Remote validation.** GitHub Actions (`Release qualification`:
  Ubuntu, Windows, macOS release plus a minimal R 4.1.3 job; and
  `pkgdown` deployment to GitHub Pages) passed on the final commit;
  win-builder uploads (R-release, R-oldrelease, R-devel) returned HTTP
  200 for the final tarball. Win-builder check logs are delivered by
  e-mail to the maintainer; see the validation report for the submitted
  SHA-256 and status.
- **Scope and limitations.** Compositional analysis is relative:
  log-ratio methods require explicit zero handling and careful
  interpretation of the simplex geometry. Optional backends are guarded
  with [`requireNamespace()`](https://rdrr.io/r/base/ns-load.html);
  their estimands and assumptions differ. Bootstrap intervals, Bayesian
  summaries, permutation tests, model diagnostics and spatial
  predictions are conditional on the design, model, priors and
  covariance settings. Simulated data and examples illustrate methods
  and are not agronomic recommendations; no claim of demonstrated field
  performance is made. Read the method notes in `docs/` and the help
  pages before applied use.

## Authors and citation

- **Walter Esfrain Pereira** — author, maintainer, copyright holder
  (ORCID `0000-0003-1085-0191`, e-mail `walterufpb@yahoo.com.br`)

\
[`citation`](https://rdrr.io/r/utils/citation.html)`(``"agriCoDA"``)`

## License

GPL-3 © Walter Esfrain Pereira. See `DESCRIPTION`.
