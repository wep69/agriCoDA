# Instalação e reprodução local | agriCoDA 1.0.0 (candidata)

## Núcleo
R >= 4.1; nenhuma dependência externa obrigatória além das bibliotecas distribuídas com R. Extraia o ZIP. No diretório que contém `agriCoDA/`, execute:

```sh
R CMD build --no-build-vignettes agriCoDA
R CMD INSTALL agriCoDA_1.0.0.tar.gz
Rscript agriCoDA/tests/core.R
```

O ZIP contém fontes; não é um binário Windows/macOS nem um tarball gerado por R. Não use `install.packages(zip, type="win.binary")` com esse arquivo. No Windows, acrescente R ao PATH ou use o terminal do RStudio. Para avaliação direta, `R CMD INSTALL agriCoDA` é alternativa; não substitui construção e check.

## Qualificação completa
Na raiz do pacote, instale dependências sugeridas e ferramentas de documentação. Em R:

```r
p <- read.dcf("DESCRIPTION")[1, "Suggests"]
p <- trimws(strsplit(p, ",", fixed = TRUE)[[1]])
p <- sub("[[:space:]]*\\(.*$", "", p)
install.packages(unique(c(p, "pkgdown")), repos = "https://cloud.r-project.org")
```

Instale Pandoc e LaTeX (por exemplo, TinyTeX) de acordo com o sistema; dependências com código compilado podem exigir Rtools no Windows, compiladores no Linux ou ferramentas apropriadas no macOS. Não há garantia de disponibilidade de todas as versões em R 4.1. A qualificação completa é dirigida ao R de release atual; a CI inclui ainda um teste mínimo em R 4.1.3.

```sh
Rscript dev/validate_release.R full
```

A rotina executa parser, build, `R CMD check --as-cran`, instalação em biblioteca própria, dez scripts de teste, oito comparações, casos Iris/GEMAS e construção pkgdown. Registra as versões e os logs; falha/skip/review impedem aprovação técnica completa. Não executa submissão nem publicação. Mesmo `Status: OK` não certifica validade científica, licença ou autorização de autoria. Uma nota pode ser aceitável ao CRAN com justificativa, mas o gate automatizado desta candidata é deliberadamente mais estrito.

`Rscript dev/validate_release.R` executa modo reduzido: omite build de vinhetas, manual e site e admite que opcionais estejam ausentes, mas os resultados ausentes não são aprovados. Em ambos os modos consulte o novo diretório `validation-local/run-*` informado ao final, em especial `gate.txt`, `status.csv`, `dependencies.csv` e `check.log`.

## Instalação sem conexão
Prepare o tarball em máquina com R, e instale com `R CMD INSTALL /caminho/agriCoDA_1.0.0.tar.gz`. Para backends opcionais, prepare um repositório local com dependências transitivas e versões compatíveis com o sistema operacional, arquitetura e versão do R de destino. Use `tools::write_PACKAGES()` no diretório de pacotes e `install.packages(..., repos = "file:///caminho/repositorio", type = "source")` para fontes (compiladores podem ser necessários). Para binários use a estrutura e `type` correspondentes à plataforma. Registre versões e checksums, e teste instalação em máquina limpa sem rede. Nenhum bundle de dependências ou tarball construído foi gerado nesta entrega por indisponibilidade de R e rede no ambiente.

## Reprodução independente
`python dev/reference_validation_100.py` requer NumPy e SciPy. Os scripts anteriores podem exigir pandas e scikit-learn. Execute em cópia temporária para preservar os CSV congelados de referência. A comparação externa depende de R e dos backends correspondentes.
