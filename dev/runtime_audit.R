# Source/Rd parser checks; run independently of installed package.
options(warn = 2)
args <- commandArgs(trailingOnly=TRUE); root <- if(length(args)) args[1] else "."
r <- unlist(lapply(c("R","tests","benchmarks","case-studies","dev"),function(d)list.files(file.path(root,d),pattern="[.]R$",full.names=TRUE)))
for(f in r) parse(file=f,keep.source=FALSE)
rd <- list.files(file.path(root,"man"),pattern="[.]Rd$",full.names=TRUE)
for(f in rd) tools::parse_Rd(f)
cat("Parsed",length(r),"R files and",length(rd),"Rd files. Syntax only.\n")
