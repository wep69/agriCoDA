# Descriptive compositional mean-change scan

Descriptive compositional mean-change scan.

## Usage

``` r
coda_changepoint(x, min_size = 5)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- min_size:

  Minimum segment size for change scan.

## Value

Selected index, time and score table.

## Details

Maximizes weighted squared distance between segment ILR means. No
significance test; serial dependence can create large scores.

## Examples

``` r
# coda_changepoint-01: Search for a descriptive change in a stationary series
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_changepoint(ts1))
})
#> $index
#> [1] 25
#> 
#> $time
#> [1] 25
#> 
#> $score
#>    index      score
#> 1      5 0.12001772
#> 2      6 0.09490612
#> 3      7 0.40935005
#> 4      8 0.20885395
#> 5      9 0.39147139
#> 6     10 0.41733200
#> 7     11 0.13257213
#> 8     12 0.16542728
#> 9     13 0.23995951
#> 10    14 0.08042845
#> 11    15 0.22460553
#> 12    16 0.17228167
#> 13    17 0.20974137
#> 14    18 0.02186258
#> 15    19 0.31197657
#> 16    20 0.24349161
#> 17    21 0.45020586
#> 18    22 0.21175599
#> 19    23 0.20681730
#> 20    24 0.42754689
#> 21    25 0.50432151
#> 22    26 0.09107593
#> 23    27 0.13122741
#> 
#> $note
#> [1] "Descriptive single change in mean; no p-value or serial-dependence correction."
#> 

# coda_changepoint-02: Inspect a synthetic step change
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-xt; a[17:32,1]<-a[17:32,1]*4; print(coda_changepoint(coda_ts(a,1:32)))
})
#> $index
#> [1] 16
#> 
#> $time
#> [1] 16
#> 
#> $score
#>    index     score
#> 1      5  1.086071
#> 2      6  2.184304
#> 3      7  2.265575
#> 4      8  2.715976
#> 5      9  2.617179
#> 6     10  3.328293
#> 7     11  6.077775
#> 8     12  4.331964
#> 9     13  5.660733
#> 10    14  7.582908
#> 11    15  8.614731
#> 12    16 11.241132
#> 13    17 10.221840
#> 14    18  7.782480
#> 15    19  4.625642
#> 16    20  4.004758
#> 17    21  3.173037
#> 18    22  2.977047
#> 19    23  5.503584
#> 20    24  3.334105
#> 21    25  3.180745
#> 22    26  2.226972
#> 23    27  2.889776
#> 
#> $note
#> [1] "Descriptive single change in mean; no p-value or serial-dependence correction."
#> 

# coda_changepoint-03: Enforce longer segments in a change search
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_changepoint(ts1,min_size=10))
})
#> $index
#> [1] 21
#> 
#> $time
#> [1] 21
#> 
#> $score
#>    index      score
#> 1     10 0.41733200
#> 2     11 0.13257213
#> 3     12 0.16542728
#> 4     13 0.23995951
#> 5     14 0.08042845
#> 6     15 0.22460553
#> 7     16 0.17228167
#> 8     17 0.20974137
#> 9     18 0.02186258
#> 10    19 0.31197657
#> 11    20 0.24349161
#> 12    21 0.45020586
#> 13    22 0.21175599
#> 
#> $note
#> [1] "Descriptive single change in mean; no p-value or serial-dependence correction."
#> 
```
