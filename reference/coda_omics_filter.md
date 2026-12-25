# Filter omics parts without losing raw totals

Filter omics parts without losing raw totals.

## Usage

``` r
coda_omics_filter(object,
  min_prevalence=0.1,
  min_mean=0,
  max_parts=NULL,
  delta=NULL,
  mechanism=NULL)
```

## Arguments

- object:

  Fitted agriCoDA model or omics object appropriate to the function.

- min_prevalence:

  Minimum fraction of rows in which a part is positive (0 to 1).
  All-zero parts are excluded.

- min_mean:

  Minimum arithmetic mean relative abundance in the original closed
  composition (0 to 1).

- max_parts:

  Optional maximum retained parts, ranked by CLR variance within the
  prevalence-filtered training data.

- delta:

  Optional fixed positive replacement fraction on unit closure. Required
  with explicit mechanism if using logratios on zeros.

- mechanism:

  Explicit zero mechanism: rounded or sampling. Structural zeros are not
  supported by replacement.

## Value

Filtered raw data, original and retained totals, metadata and selection
record.

## Details

Errors if a row loses all mass; never silently drops a row. Fit
filtering within training folds for prediction.

## Examples

``` r
# \donttest{
# coda_omics_filter-01: Screen intensity profiles by abundance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_omics_filter(coda_omics(x4,type="intensity"),min_mean=.1))
})
#> $raw
#>               A         B         C         D
#>  [1,] 0.9149312 0.8609894 0.6190002 0.4996213
#>  [2,] 0.9197468 0.7900471 1.2512262 0.4125961
#>  [3,] 1.7059769 1.3608548 1.1844685 0.4525465
#>  [4,] 1.7477249 1.1765461 1.7085801 1.1556906
#>  [5,] 2.7939891 2.4300853 0.9587155 1.2731274
#>  [6,] 1.1068041 1.0992262 3.1980992 0.7616957
#>  [7,] 1.4108956 0.4531517 1.0929117 0.2875432
#>  [8,] 1.6625797 2.3372239 1.2751406 0.7004258
#>  [9,] 2.0643940 0.9098717 1.0846361 0.4661174
#> [10,] 0.8399332 0.7585430 0.9425758 2.0577128
#> [11,] 0.4440016 3.1092102 1.6460683 3.8079876
#> [12,] 3.6894727 1.0148937 0.3439770 2.0949322
#> [13,] 0.5016666 0.3556968 1.1368031 1.4362784
#> [14,] 0.6222094 1.5497324 0.9275227 1.3038542
#> [15,] 1.6114961 0.9588797 1.9228569 0.5603589
#> [16,] 0.6376681 1.5741333 1.1295811 1.3790981
#> [17,] 1.8204936 1.8221795 1.9396580 1.4354613
#> [18,] 2.8301552 2.4126088 0.7168008 1.6015725
#> [19,] 2.2505053 0.8977490 0.1933376 0.5119664
#> [20,] 1.6504097 1.3948563 2.1054213 0.5070393
#> [21,] 1.2750133 1.4831390 0.5499387 0.4856270
#> [22,] 1.0193477 1.0318310 2.1923499 0.7830677
#> [23,] 0.2491268 3.6475368 1.7887479 1.5141107
#> [24,] 1.5386912 0.6055397 0.1965166 0.2734101
#> [25,] 0.9505254 1.2419261 1.0202151 0.3874573
#> [26,] 1.2189538 0.5485553 2.1334154 0.6015543
#> [27,] 0.4948137 1.0485449 1.4297161 0.5175149
#> [28,] 0.5811710 1.7174973 0.9191427 1.6529021
#> [29,] 1.2049542 1.1617108 0.9291411 0.6647782
#> [30,] 2.2592036 0.4307418 1.1752482 1.1493643
#> [31,] 1.4054600 1.0279169 1.8252616 1.2889131
#> [32,] 1.8271482 1.2734423 0.7386571 1.6977218
#> [33,] 4.1468361 0.4615712 1.0590355 1.4610498
#> [34,] 7.5996981 0.7700538 0.5895014 2.3211750
#> [35,] 1.4422771 1.0722782 2.0136690 1.2777890
#> [36,] 0.5405434 0.9009653 1.3668802 0.7693664
#> [37,] 0.4661014 1.2968265 0.6845548 2.7301197
#> [38,] 1.1587372 0.8251708 1.2980540 0.3890570
#> [39,] 0.8322511 0.4141125 1.1229169 0.6829077
#> [40,] 0.6329244 0.5825391 0.7526504 1.7955530
#> [41,] 1.9094332 2.8249514 0.9174545 0.8556329
#> [42,] 1.6619104 0.6939280 1.0272119 1.0987695
#> [43,] 0.4808041 0.7064194 3.5901830 1.2073774
#> [44,] 1.4456504 0.7358208 0.5282773 1.6289489
#> [45,] 1.4459209 0.3854739 2.1328414 0.7272388
#> [46,] 1.1126335 0.6523529 2.0941239 0.9347080
#> [47,] 1.5719631 0.6019771 2.6582682 1.0439713
#> [48,] 1.9286698 0.4841781 0.7797842 0.5767712
#> [49,] 1.0938188 0.5628082 1.6413369 0.9313991
#> [50,] 1.1436147 0.4017022 1.7814319 0.4731981
#> [51,] 1.2004826 1.0296472 1.7914998 1.2568847
#> [52,] 1.7557393 1.0720151 0.3732911 1.4752881
#> [53,] 2.9243538 0.5943317 1.2058150 0.9560891
#> [54,] 3.6753630 0.2500613 2.0547461 0.3676888
#> [55,] 1.2615237 1.3308621 0.8159172 1.5318947
#> [56,] 3.3517938 0.7567563 0.6635364 0.4590628
#> [57,] 0.9950167 0.9702312 1.3958867 1.3907569
#> [58,] 1.3102082 1.1923528 1.9790179 0.6339720
#> [59,] 1.1841014 1.7831120 0.8816290 1.0597690
#> [60,] 2.0357242 1.1244079 0.8272714 0.9587490
#> 
#> $metadata
#> NULL
#> 
#> $type
#> [1] "intensity"
#> 
#> $original_total
#>  [1]  2.894542  3.373616  4.703847  5.788542  7.455917  6.165825  3.244502
#>  [8]  5.975370  4.525019  4.598765  9.007268  7.143276  3.430445  4.403319
#> [15]  5.053592  4.720481  7.017792  7.561137  3.853558  5.657727  3.793718
#> [22]  5.026596  7.199522  2.614158  3.600124  4.502479  3.490590  4.870713
#> [29]  3.960584  5.014558  5.547552  5.536969  7.128493 11.280428  5.806013
#> [36]  3.577755  5.177602  3.671019  3.052188  3.763667  6.507472  4.481820
#> [43]  5.984784  4.338697  4.691475  4.793818  5.876180  3.769403  4.229363
#> [50]  3.799947  5.278514  4.676334  5.680590  6.347859  4.940198  5.231149
#> [57]  4.751891  5.115551  4.908611  4.946153
#> 
#> $retained_total
#>  [1]  2.894542  3.373616  4.703847  5.788542  7.455917  6.165825  3.244502
#>  [8]  5.975370  4.525019  4.598765  9.007268  7.143276  3.430445  4.403319
#> [15]  5.053592  4.720481  7.017792  7.561137  3.853558  5.657727  3.793718
#> [22]  5.026596  7.199522  2.614158  3.600124  4.502479  3.490590  4.870713
#> [29]  3.960584  5.014558  5.547552  5.536969  7.128493 11.280428  5.806013
#> [36]  3.577755  5.177602  3.671019  3.052188  3.763667  6.507472  4.481820
#> [43]  5.984784  4.338697  4.691475  4.793818  5.876180  3.769403  4.229363
#> [50]  3.799947  5.278514  4.676334  5.680590  6.347859  4.940198  5.231149
#> [57]  4.751891  5.115551  4.908611  4.946153
#> 
#> $selection
#> $selection$parts
#> [1] "A" "B" "C" "D"
#> 
#> $selection$original_parts
#> [1] "A" "B" "C" "D"
#> 
#> $selection$table
#>   part prevalence mean_relative clr_variance selected
#> 1    A          1     0.3073603           NA     TRUE
#> 2    B          1     0.2184724           NA     TRUE
#> 3    C          1     0.2651536           NA     TRUE
#> 4    D          1     0.2090136           NA     TRUE
#> 
#> $selection$criteria
#> $selection$criteria$min_prevalence
#> [1] 0.1
#> 
#> $selection$criteria$min_mean
#> [1] 0.1
#> 
#> $selection$criteria$max_parts
#> NULL
#> 
#> 
#> $selection$reference
#> [1] "Training prevalence and original full-composition mean; optional CLR variance within retained parts."
#> 
#> 
#> $interpretation
#> [1] "Descriptive full-data filter unless fit on training rows only; no rows dropped."
#> 
# }

# \donttest{
# coda_omics_filter-02: Screen counts by prevalence and maximum size
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_omics_filter(coda_omics(counts),min_prevalence=.9,max_parts=2))
})
#> $raw
#>        A  C
#>  [1,] 13 22
#>  [2,] 18 15
#>  [3,] 28 19
#>  [4,] 14 23
#>  [5,] 20 20
#>  [6,] 23 18
#>  [7,] 19 22
#>  [8,] 25 24
#>  [9,] 21 18
#> [10,] 18 17
#> [11,] 21 20
#> [12,] 19 28
#> [13,] 22 15
#> [14,] 24 27
#> [15,] 26 16
#> [16,] 27 22
#> [17,] 16 20
#> [18,] 18 19
#> [19,] 13 26
#> [20,] 19 17
#> [21,] 19 17
#> [22,] 21 21
#> [23,] 25 20
#> [24,] 27 18
#> [25,] 19 26
#> [26,] 17 19
#> [27,] 20 26
#> [28,] 20 24
#> [29,] 19 18
#> [30,] 19 22
#> [31,] 23 13
#> [32,] 26 17
#> [33,] 20 20
#> [34,] 16 21
#> [35,] 19 15
#> [36,] 19 25
#> [37,] 22 23
#> [38,] 22 22
#> [39,] 18 22
#> [40,] 18 17
#> [41,] 18 16
#> [42,] 22 23
#> [43,] 18 17
#> [44,] 18 18
#> [45,] 22 23
#> [46,] 21 22
#> [47,] 22 35
#> [48,] 17 24
#> [49,] 14 28
#> [50,] 19 30
#> [51,] 24 21
#> [52,] 18 17
#> [53,] 10 16
#> [54,] 22 17
#> [55,] 19 21
#> [56,] 28 19
#> [57,] 24 16
#> [58,] 16 15
#> [59,] 17 23
#> [60,] 12 24
#> 
#> $metadata
#> NULL
#> 
#> $type
#> [1] "counts"
#> 
#> $original_total
#>  [1] 49 58 64 53 61 67 70 76 54 58 59 63 52 77 58 69 50 54 59 52 60 61 63 66 66
#> [26] 56 68 71 58 63 68 56 68 62 51 72 70 66 64 56 53 61 58 55 62 61 77 61 60 67
#> [51] 65 60 43 59 61 69 56 57 70 60
#> 
#> $retained_total
#>  [1] 35 33 47 37 40 41 41 49 39 35 41 47 37 51 42 49 36 37 39 36 36 42 45 45 45
#> [26] 36 46 44 37 41 36 43 40 37 34 44 45 44 40 35 34 45 35 36 45 43 57 41 42 49
#> [51] 45 35 26 39 40 47 40 31 40 36
#> 
#> $selection
#> $selection$parts
#> [1] "A" "C"
#> 
#> $selection$original_parts
#> [1] "A" "B" "C"
#> 
#> $selection$table
#>   part prevalence mean_relative clr_variance selected
#> 1    A          1     0.3247682   0.03040498     TRUE
#> 2    B          1     0.3386600   0.02654949    FALSE
#> 3    C          1     0.3365718   0.02817461     TRUE
#> 
#> $selection$criteria
#> $selection$criteria$min_prevalence
#> [1] 0.9
#> 
#> $selection$criteria$min_mean
#> [1] 0
#> 
#> $selection$criteria$max_parts
#> [1] 2
#> 
#> 
#> $selection$reference
#> [1] "Training prevalence and original full-composition mean; optional CLR variance within retained parts."
#> 
#> 
#> $interpretation
#> [1] "Descriptive full-data filter unless fit on training rows only; no rows dropped."
#> 
# }

# \donttest{
# coda_omics_filter-03: Declare sampling-zero replacement when filtering
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-counts; a[1:5,1]<-0; print(coda_omics_filter(coda_omics(a),delta=.001,mechanism="sampling"))
})
#> $raw
#>        A  B  C
#>  [1,]  0 14 22
#>  [2,]  0 25 15
#>  [3,]  0 17 19
#>  [4,]  0 16 23
#>  [5,]  0 21 20
#>  [6,] 23 26 18
#>  [7,] 19 29 22
#>  [8,] 25 27 24
#>  [9,] 21 15 18
#> [10,] 18 23 17
#> [11,] 21 18 20
#> [12,] 19 16 28
#> [13,] 22 15 15
#> [14,] 24 26 27
#> [15,] 26 16 16
#> [16,] 27 20 22
#> [17,] 16 14 20
#> [18,] 18 17 19
#> [19,] 13 20 26
#> [20,] 19 16 17
#> [21,] 19 24 17
#> [22,] 21 19 21
#> [23,] 25 18 20
#> [24,] 27 21 18
#> [25,] 19 21 26
#> [26,] 17 20 19
#> [27,] 20 22 26
#> [28,] 20 27 24
#> [29,] 19 21 18
#> [30,] 19 22 22
#> [31,] 23 32 13
#> [32,] 26 13 17
#> [33,] 20 28 20
#> [34,] 16 25 21
#> [35,] 19 17 15
#> [36,] 19 28 25
#> [37,] 22 25 23
#> [38,] 22 22 22
#> [39,] 18 24 22
#> [40,] 18 21 17
#> [41,] 18 19 16
#> [42,] 22 16 23
#> [43,] 18 23 17
#> [44,] 18 19 18
#> [45,] 22 17 23
#> [46,] 21 18 22
#> [47,] 22 20 35
#> [48,] 17 20 24
#> [49,] 14 18 28
#> [50,] 19 18 30
#> [51,] 24 20 21
#> [52,] 18 25 17
#> [53,] 10 17 16
#> [54,] 22 20 17
#> [55,] 19 21 21
#> [56,] 28 22 19
#> [57,] 24 16 16
#> [58,] 16 26 15
#> [59,] 17 30 23
#> [60,] 12 24 24
#> 
#> $metadata
#> NULL
#> 
#> $type
#> [1] "counts"
#> 
#> $original_total
#>  [1] 36 40 36 39 41 67 70 76 54 58 59 63 52 77 58 69 50 54 59 52 60 61 63 66 66
#> [26] 56 68 71 58 63 68 56 68 62 51 72 70 66 64 56 53 61 58 55 62 61 77 61 60 67
#> [51] 65 60 43 59 61 69 56 57 70 60
#> 
#> $retained_total
#>  [1] 36 40 36 39 41 67 70 76 54 58 59 63 52 77 58 69 50 54 59 52 60 61 63 66 66
#> [26] 56 68 71 58 63 68 56 68 62 51 72 70 66 64 56 53 61 58 55 62 61 77 61 60 67
#> [51] 65 60 43 59 61 69 56 57 70 60
#> 
#> $selection
#> $selection$parts
#> [1] "A" "B" "C"
#> 
#> $selection$original_parts
#> [1] "A" "B" "C"
#> 
#> $selection$table
#>   part prevalence mean_relative clr_variance selected
#> 1    A  0.9166667     0.2980153           NA     TRUE
#> 2    B  1.0000000     0.3516607           NA     TRUE
#> 3    C  1.0000000     0.3503240           NA     TRUE
#> 
#> $selection$criteria
#> $selection$criteria$min_prevalence
#> [1] 0.1
#> 
#> $selection$criteria$min_mean
#> [1] 0
#> 
#> $selection$criteria$max_parts
#> NULL
#> 
#> 
#> $selection$reference
#> [1] "Training prevalence and original full-composition mean; optional CLR variance within retained parts."
#> 
#> 
#> $interpretation
#> [1] "Descriptive full-data filter unless fit on training rows only; no rows dropped."
#> 
# }
```
