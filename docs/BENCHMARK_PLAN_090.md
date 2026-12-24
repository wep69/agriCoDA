# Benchmark matrix (0.9.0)

Compare estimands, not merely labels. All R comparisons are pending execution. The script `benchmarks/compare.R` records version, error, elapsed time and failure/skip for each comparison. Single-call timings are smoke measurements, not reliable performance rankings.

| Comparator | Comparison | Status |
|---|---|---|
| compositions | CLR and ILR distances | Script ready |
| easyCODA | ChiPower distance matrix, not origin | Script ready |
| stats | PCA eigenvalues and log-contrast fitted values via ALR | Script ready |
| waveslim | Haar total energy | Script ready |
| vars | VAR(1) one-step ILR forecast | Script ready |
| gstat | Scalar ordinary kriging prediction under same exponential range/nugget | Script ready |
| robCompositions | MCD/PCA and GEMAS | Case script only; comparator pending |
| zCompositions | Zero treatments matched by mechanism | Pending |
| gmGeostats | General multivariate spatial model vs separable special case | Pending |
| multiblock | Block weights and PCA scores under matched normalization | Pending |
| mixexp | Scheffe designs/coefficients | Pending |
| codacore | Sparse ratio predictive risk under same grouped outer folds | Pending |
| posterior | R-hat, ESS and MCSE | Existing optional tests, full calibration pending |

Further simulations must evaluate heterogeneity, temporal/spatial dependence, missing/censored data, high-dimensional regularization, coverage of predictive intervals, and computational scaling. Do not interpret differences between methods with different target quantities as numerical errors. Timing benchmark design: warm-up, repeat at least 20 times, report hardware, versions, median and IQR, memory, sample dimensions; pending.
