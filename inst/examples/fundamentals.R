# agriCoDA 1.0.0 RC | local execution pending
# Run in a fresh R session after installation. Optional backends are guarded.
library(agriCoDA)
d <- read.csv(system.file("extdata", "soil_texture_example.csv", package = "agriCoDA"))
parts <- c("sand", "silt", "clay")
x <- as.matrix(d[parts])
obj <- coda_data(d, parts = parts, units = "%", total = 100)
print(obj$original_total)
print(obj$metadata)
print(coda_audit(obj))
print(coda_close(x, total = 1))
stopifnot(all(abs(rowSums(obj$composition) - 100) < 1e-10))

coda_ternary(obj, main = "Four synthetic soil texture samples")

z <- coda_ilr(x)
print(coda_clr(x))
print(z)
print(coda_ilr_inv(z, total = 100))
stopifnot(isTRUE(all.equal(unname(coda_ilr_inv(z, total = 100)), unname(coda_close(x, total = 100)), check.attributes = FALSE)))

ed <- coda_eda(obj, total = 100)
print(ed$center)
print(ed$variation)
print(ed$total_variation)
print(as.matrix(ed$distance))
stopifnot(isTRUE(all.equal(as.matrix(coda_dist(obj)), as.matrix(dist(z)), check.attributes = FALSE)))

print(coda_perturb(x, c(sand = 2, silt = 1, clay = 1), total = 100))
print(coda_power(x, 0, total = 100))
print(coda_subcomposition(x, c("sand", "clay"), total = 100))
print(coda_amalgamation(x, list(coarse = "sand", fines = c("silt", "clay")), total = 100))
