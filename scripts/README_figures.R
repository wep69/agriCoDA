# Generate the figures and tables used in README.md.
# Run from the repository root after installing agriCoDA with its Suggests:
#   Rscript scripts/README_figures.R
# Optional environment variables:
#   README_LIB     extra library path containing agriCoDA and dependencies
#   README_FIG_DIR output directory (default: man/figures/readme)

lib <- Sys.getenv("README_LIB")
if (nzchar(lib)) {
  .libPaths(c(strsplit(lib, .Platform$path.sep, fixed = TRUE)[[1]], .libPaths()))
}
out_dir <- Sys.getenv("README_FIG_DIR", "man/figures/readme")
tab_dir <- file.path(out_dir, "tables")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tab_dir, recursive = TRUE, showWarnings = FALSE)

suppressPackageStartupMessages({
  library(agriCoDA)
})

save_png <- function(file, expr, width = 1100, height = 800, res = 130) {
  grDevices::png(file.path(out_dir, file), width = width, height = height, res = res)
  on.exit(grDevices::dev.off(), add = TRUE)
  force(expr)
}
save_table <- function(x, stem, digits = 4) {
  x <- as.data.frame(x)
  rownames(x) <- NULL
  utils::write.csv(x, file.path(tab_dir, paste0(stem, ".csv")), row.names = FALSE)
  writeLines(knitr::kable(x, format = "pipe", digits = digits),
             file.path(tab_dir, paste0(stem, ".md")))
  cat("\n--- ", stem, " ---\n", sep = "")
  print(x, row.names = FALSE, digits = digits)
}

# ============================================================================
# Example 1. Soil texture: audit, ILR coordinates, centre and ternary plot
# ============================================================================
soil <- read.csv(system.file("extdata", "soil_texture_example.csv", package = "agriCoDA"))
x1 <- as.matrix(soil[c("sand", "silt", "clay")])
rownames(x1) <- soil$site

comp1 <- coda_data(x1, units = "%", total = 100)
audit1 <- coda_audit(comp1)
eda1 <- coda_eda(x1, total = 100)
ilr1 <- coda_ilr(x1)
tab1 <- data.frame(
  site = c(rownames(x1), "centroid"),
  sand = c(x1[, "sand"], round(eda1$center[["sand"]], 2)),
  silt = c(x1[, "silt"], round(eda1$center[["silt"]], 2)),
  clay = c(x1[, "clay"], round(eda1$center[["clay"]], 2)),
  ilr1 = c(round(ilr1[, 1], 3), 0),
  ilr2 = c(round(ilr1[, 2], 3), 0)
)
save_table(tab1, "table1_soil_texture_ilr")
tab2 <- data.frame(part = rownames(eda1$variation), round(eda1$variation, 3), check.names = FALSE)
save_table(tab2, "table2_soil_variation")
cat(sprintf("Example 1: n=%d, D=%d, total variation=%.4f, logratio_ready=%s\n",
            audit1$n, audit1$D, eda1$total_variation, audit1$logratio_ready))
save_png("fig01-soil-ternary.png", {
  coda_ternary(x1, main = "Soil texture (synthetic samples)")
})

# ============================================================================
# Example 2. Zeros: replacement, sensitivity and transformation geometry
# ============================================================================
raw2 <- rbind(
  c(A = 2, B = 0, C = 5), c(A = 4, B = 1, C = 3),
  c(A = 1, B = 4, C = 8), c(A = 3, B = 2, C = 1),
  c(A = 0, B = 3, C = 6)
)
zero_map2 <- coda_zero_audit(raw2)
prepared2 <- coda_zero_replace(raw2, delta = 0.01, mechanism = "rounded")
sensitivity2 <- coda_zero_sensitivity(raw2, c(0.001, 0.01, 0.05), "rounded")
bench2 <- coda_transform_benchmark(
  prepared2$composition,
  methods = c("ilr", "clr", "alr", "alpha", "chipower"),
  powers = c(0.25, 0.5, 1)
)
tab3 <- sensitivity2$summary
save_table(tab3, "table3_zero_sensitivity")
tab4 <- bench2$ranking[, c("id", "method", "power", "stress", "unscaled_error", "procrustes", "status")]
save_table(tab4, "table4_transform_benchmark")
cat(sprintf("Example 2: zeros=%d, changed cells=%d, best non-reference stress=%.4f\n",
            sum(zero_map2$by_part), nrow(prepared2$changed),
            min(bench2$ranking$stress[bench2$ranking$id != "ilr" & bench2$ranking$id != "clr"])))
save_png("fig02-zeros-sensitivity.png", {
  op <- par(mfrow = c(1, 2), mar = c(5.2, 4.2, 3.2, 1.2))
  plot(sensitivity2$summary$delta, sensitivity2$summary$total_variation,
       log = "x", type = "b", pch = 19, col = "#1b6ca8", lwd = 2,
       xlab = "Replacement delta (log scale)", ylab = "Total variation",
       main = "Zero-replacement sensitivity")
  ok <- bench2$ranking[bench2$ranking$status == "ok", ]
  barplot(rev(ok$stress), names.arg = rev(ok$id), las = 2, cex.names = 0.75,
          col = "#246B52", ylab = "Procrustes stress",
          main = "Distance geometry vs ILR reference")
  par(op)
}, width = 1450, height = 650, res = 130)

# ============================================================================
# Example 3. Multivariate analysis: PCA biplot and cluster stability
# ============================================================================
f3 <- read.csv(system.file("extdata", "reference_030.csv", package = "agriCoDA"))
x3 <- as.matrix(f3[c("A", "B", "C", "D")])
pca3 <- coda_pca(x3, ncomp = 3)
cl3 <- coda_cluster(x3, k = 2, method = "ward", seed = 42)
stab3 <- coda_cluster_stability(cl3, B = 100, seed = 42)
tab5 <- data.frame(
  component = colnames(pca3$scores),
  eigenvalue = round(pca3$eigenvalues, 4),
  variance_fraction = round(pca3$variance_fraction, 4),
  cumulative = round(cumsum(pca3$variance_fraction), 4)
)
save_table(tab5, "table5_pca_variance")
tab6 <- stab3$summary
save_table(tab6, "table6_cluster_stability")
cat(sprintf("Example 3: PC1=%.3f%%, silhouette=%.3f, mean Jaccard=%.3f\n",
            100 * pca3$variance_fraction[1], mean(cl3$silhouette), mean(stab3$summary$mean_jaccard)))
save_png("fig03-pca-biplot.png", {
  coda_biplot(pca3, group = cl3$cluster)
  legend("topright", legend = paste("Cluster", sort(unique(cl3$cluster))),
         col = sort(unique(cl3$cluster)), pch = 19, bty = "n")
}, width = 1100, height = 850, res = 130)

# ============================================================================
# Example 4. Randomized complete block experiment: MANOVA, means, contrasts
# ============================================================================
set.seed(404)
d4 <- expand.grid(trt = factor(c("A", "B", "C")), block = factor(1:20))
d4$id <- seq_len(nrow(d4))
V4 <- coda_basis(c("leaf", "stem", "root"))
z4 <- matrix(rnorm(nrow(d4) * 2, sd = 0.5), nrow(d4), 2,
             dimnames = list(NULL, colnames(V4)))
z4[, 1] <- z4[, 1] + 0.5 * as.integer(d4$trt)
Y4 <- coda_ilr_inv(z4, V4, total = 100)
spec4 <- coda_design(d4, "DBC", "trt", "id", block = "block")
fit4 <- coda_experiment(Y4, spec4, total = 100)
man4 <- coda_manova(fit4, test = "Pillai")
means4 <- coda_emmeans(fit4, spec4$data, group = spec4$data$trt)
contr4 <- coda_contrasts(means4, adjust = "holm")
mt4 <- as.data.frame(man4$table)
mt4$term <- rownames(mt4)
tab7 <- data.frame(
  term = mt4$term,
  Df = mt4$Df,
  Pillai = round(mt4$Pillai, 4),
  approx.F = round(mt4$`approx F`, 2),
  num.Df = mt4$`num Df`,
  den.Df = mt4$`den Df`,
  p.value = format(signif(mt4$`Pr(>F)`, 3), trim = TRUE),
  check.names = FALSE
)
save_table(tab7, "table7_manova_pillai")
tab8 <- data.frame(treatment = rownames(means4$centers), round(means4$centers, 2),
                   check.names = FALSE)
save_table(tab8, "table8_adjusted_centers")
ct4 <- as.data.frame(contr4$table)
ct4$contrast <- rownames(ct4)
tab9 <- data.frame(
  contrast = ct4$contrast,
  distance = round(ct4$distance, 4),
  F = round(ct4$F, 3),
  df1 = ct4$df1,
  df2 = ct4$df2,
  p = format(signif(ct4$p, 3), trim = TRUE),
  p_adjusted = format(signif(ct4$p_adjusted, 3), trim = TRUE)
)
save_table(tab9, "table9_contrasts_holm")
cat(sprintf("Example 4: Pillai trt p=%.3g; A-C p_adj=%.3g; residuals shapiro p=(%.3f, %.3f)\n",
            man4$table["trt", "Pr(>F)"],
            contr4$table["A - C", "p_adjusted"],
            coda_model_diagnostics(fit4)$shapiro_p[1],
            coda_model_diagnostics(fit4)$shapiro_p[2]))
trt_cols <- c("#1b9e77", "#d95f02", "#7570b3")
save_png("fig04-treatment-centers.png", {
  xy <- coda_ternary(means4$centers, col = trt_cols, pch = 19, cex = 1.8,
                     main = "Adjusted treatment centers (RCBD, total = 100)")
  text(xy, labels = rownames(means4$centers), pos = 3, font = 2)
  legend("topright", legend = levels(d4$trt), col = trt_cols, pch = 19, bty = "n")
}, width = 1000, height = 850, res = 130)

# ============================================================================
# Example 5. Spatial prediction: variogram, kriging map and spatial CV
# ============================================================================
f5 <- read.csv(system.file("extdata", "reference_070.csv", package = "agriCoDA"))
x5 <- as.matrix(f5[c("A", "B", "C")])
xy5 <- as.matrix(f5[c("x", "y")])
vg5 <- coda_variogram(x5, xy5, breaks = seq(0, 10, by = 2.5))
fit5 <- coda_kriging(x5, xy5, range = 3, nugget = 0.1)
grid5 <- as.matrix(expand.grid(
  x = seq(min(xy5[, 1]), max(xy5[, 1]), length.out = 40),
  y = seq(min(xy5[, 2]), max(xy5[, 2]), length.out = 32)
))
pred_grid5 <- predict(fit5, grid5, joint = TRUE)
targets5 <- as.matrix(read.csv(system.file("extdata", "reference_070_expected.csv",
                                           package = "agriCoDA"))[c("x", "y")])
pred_sites5 <- predict(fit5, targets5, joint = TRUE)
spatial_groups5 <- cut(xy5[, 1], quantile(xy5[, 1], seq(0, 1, length.out = 4)),
                       include.lowest = TRUE)
cv5 <- coda_spatial_cv(x5, xy5, spatial_groups5, range = 3, nugget = 0.1)
save_table(vg5$table, "table10_variogram")
tab11 <- data.frame(target = seq_len(nrow(targets5)),
                    round(pred_sites5$center, 3),
                    variance_factor = round(pred_sites5$variance_factor, 3),
                    check.names = FALSE)
save_table(tab11, "table11_spatial_predictions")
cvtab5 <- cv5$by_group
names(cvtab5) <- c("spatial_group", "rmse")
cvtab5$spatial_group <- as.character(cvtab5$spatial_group)
save_table(cvtab5, "table12_spatial_cv")
cat(sprintf("Example 5: overall spatial CV RMSE=%.4f; grid predictions=%d; n=%d\n",
            cv5$rmse, nrow(pred_grid5$center), nrow(x5)))
save_png("fig05-kriging-map.png", {
  coda_map(pred_grid5, part = "C")
  points(xy5, pch = 3, cex = 0.7, col = "black")
}, width = 1150, height = 850, res = 130)

cat("\nAll README figures and tables generated in:", normalizePath(out_dir), "\n")
