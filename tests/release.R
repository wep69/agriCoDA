library(agriCoDA)
stopifnot(as.character(utils::packageVersion("agriCoDA")) == "1.0.0")
registry <- coda_methods()
stopifnot(nrow(registry)==147L, setequal(registry$function_name,getNamespaceExports("agriCoDA")))
# Joint equivalence: independent formula and rotation of contrast and covariance.
d <- c(.12,-.05); C <- matrix(c(.004,.001,.001,.008),2)
nu <- 28; q <- length(d); margin <- .5
r2 <- q*nu/(nu-q+1)*stats::qf(.95,q,nu-q+1)
expected <- sqrt(sum(d^2))+sqrt(r2*max(eigen(C,symmetric=TRUE,only.values=TRUE)$values))
a <- coda_equivalence(d,margin,df=nu,covariance=C)
Q <- matrix(c(cos(.7),sin(.7),-sin(.7),cos(.7)),2)
b <- coda_equivalence(drop(t(Q)%*%d),margin,df=nu,covariance=t(Q)%*%C%*%Q)
stopifnot(isTRUE(all.equal(a$upper_bound,expected,tolerance=1e-12)),
          isTRUE(all.equal(a$upper_bound,b$upper_bound,tolerance=1e-12)),
          identical(a$equivalent,expected<margin))
stopifnot(!coda_equivalence(c(.5,0),margin,df=nu,covariance=C)$equivalent)
cat("Release metadata and equivalence reference checks completed.\n")
