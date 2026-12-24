# Shared synthetic teaching fixtures for the contrastive examples.
# A, B, C and D denote commensurable positive parts, not actual measured data.
# The Iris examples use the observed dataset from the standard datasets package.
set.seed(100147)
n <- 60L
d <- expand.grid(trt=factor(c("a","b","c")), block=factor(seq_len(20)))
d$id <- seq_len(n)
d$dose <- runif(n)
x <- matrix(exp(rnorm(n*3,sd=.6)), n, 3, dimnames=list(NULL,c("A","B","C")))
x[,1] <- x[,1]*exp(.25*(as.integer(d$trt)-1))
x4 <- cbind(x,D=exp(rnorm(n,sd=.6)))
xz <- x; xz[c(1,4,7),"B"] <- 0
xm <- x; xm[c(1,4,7),"B"] <- NA_real_
two <- cbind(A=c(1,2,3,20,22,25), B=c(20,22,25,1,2,3))
w <- c(A=1,B=4,C=2)
sbp <- cbind(first=c(1,1,-1),second=c(1,-1,0)); rownames(sbp)<-colnames(x)
y <- 5+1.2*log(x[,1]/x[,2])+.4*d$dose+rnorm(n,sd=.5)
binary <- rep(c(0,1),length.out=n)
# Binary teaching labels start with alternating classes and receive random flips.
# They are not observed disease responses or a calibrated classification benchmark.
flip <- sample.int(n,12); binary[flip] <- 1-binary[flip]
counts <- matrix(rpois(n*3,lambda=20),n,3,dimnames=list(NULL,colnames(x)))+1L
g2 <- factor(rep(c("control","treated"),each=30))
gamma_x <- matrix(rgamma(600,shape=rep(c(2,4,6),each=200)),200,3,dimnames=list(NULL,colnames(x)))
gamma_tight <- matrix(rgamma(600,shape=rep(c(10,20,30),each=200)),200,3,dimnames=list(NULL,colnames(x)))
# A separate positive response has block-level relative effects.
u <- matrix(rnorm(40,sd=.6),20,2)
xb <- x; xb[,1:2] <- xb[,1:2]*exp(u[as.integer(d$block),])
dfact <- expand.grid(a=factor(c("low","high")),b=factor(c("off","on")),block=factor(1:15)); dfact$id<-seq_len(nrow(dfact))
dr <- expand.grid(time=1:4,unit=factor(1:20)); dr$trt<-factor(ifelse(as.integer(dr$unit)<=10,"a","b"))
ur <- matrix(rnorm(40,sd=.7),20,2)
er <- matrix(0,nrow(dr),2)
for (j in 1:20) {
  ix <- which(as.integer(dr$unit)==j)
  for (k in 1:2) er[ix,k] <- as.numeric(stats::arima.sim(list(ar=.4),n=4,sd=.4))
}
xr <- cbind(A=exp(ur[as.integer(dr$unit),1]+er[,1]+.12*dr$time),B=exp(ur[as.integer(dr$unit),2]+er[,2]+.2*(dr$trt=="b")),C=rep(1,nrow(dr)))
# Equally spaced independent synthetic observations for geometry demonstrations.
# Temporal examples interpret them as one stationary series, not actual climate data.
xt <- x[1:32,,drop=FALSE]; xy<-cbind(seq_len(32),sin(seq_len(32)))
newxy<-rbind(c(3.5,0),c(8.5,0),c(20.5,0))
blocks <- list(soil=x,plant=cbind(leaf=exp(rnorm(n)),stem=exp(rnorm(n)),root=exp(rnorm(n))))
# Finite simplex-lattice built without requiring any package estimator.
mix <- as.matrix(expand.grid(A=0:4,B=0:4)); mix<-mix[rowSums(mix)<=4,,drop=FALSE]; mix<-cbind(mix,C=4-rowSums(mix))/4; rownames(mix)<-NULL
mix_y <- drop(mix %*% c(2,3,4))+8*mix[,1]*mix[,2]
balances <- list(ab=list(numerator="A",denominator="B"),ac=list(numerator="A",denominator="C"),ab_c=list(numerator=c("A","B"),denominator="C"))
candidates <- list(ridge=list(method="ridge",params=list(lambda=.1)),sparse=list(method="logcontrast",params=list(lambda=.1,alpha=.5)))
bincandidates <- list(ridge01=list(method="ridge",params=list(lambda=.1)),ridge1=list(method="ridge",params=list(lambda=1)))
strategies <- list(ridge=list(a=candidates$ridge),sparse=list(a=candidates$sparse))
