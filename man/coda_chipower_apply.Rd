\name{coda_chipower_apply}
\alias{coda_chipower_apply}
\title{Apply fitted ChiPower transformation}
\description{Apply fitted ChiPower transformation.}
\usage{
coda_chipower_apply(object, newdata)
}
\arguments{
  \item{object}{Fitted ChiPower transformation.}
  \item{newdata}{Nonnegative compositions with identical part order.}
}
\value{Coordinate matrix.}
\details{Uses training masses and translation; never recalculates from new observations.}
\examples{
# coda_chipower_apply-01: Transform a held-out sample with training masses
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_chipower(x[1:40,],.5); print(head(coda_chipower_apply(f,x[41:60,])))
})

# coda_chipower_apply-02: Apply a zero-compatible transformation to boundary samples
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_chipower(x,.5); print(head(coda_chipower_apply(f,xz)))
})

# coda_chipower_apply-03: Check the frozen mapping reproduces training coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_chipower(x,1); print(max(abs(coda_chipower_apply(f,x)-f$coordinates)))
})
}
