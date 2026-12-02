\name{min_cost_gap}
\alias{min_cost_gap}
\title{Smallest difference in marginal cost consistent with Cournot}
\description{
Under Cournot with marginal costs \eqn{a_i + d q_i}, sellers' costs differ as their sales
do: \eqn{a_i - a_j = -(B + d)(q_i - q_j)}, where \eqn{B} is the slope of inverse demand.
Given total sales, the number of sellers, and the HHI, \code{min_cost_gap} returns the
smallest difference between the highest and the lowest \eqn{a_i} over all divisions of
sales consistent with the data. Cournot is rejected if sellers' costs are known to differ
by less. Neither the level of costs nor the price is needed.
}
\usage{
min_cost_gap(quantity, hhi, n, slope, d = 0)
}
\arguments{
  \item{quantity}{Total sales of the \code{n} sellers.}
  \item{hhi}{HHI of the sellers' quantity shares, on the 0-1 scale.}
  \item{n}{Number of sellers.}
  \item{slope}{Absolute slope of inverse demand at the observed outcome.}
  \item{d}{Slope of marginal cost. Default 0.}
}
\value{
A data frame with one row per market:
  \item{gap}{the smallest cost difference, in the units of the price}
  \item{simple_bound}{the closed-form lower bound
  \eqn{2(B+d)Q\sqrt{(H-1/n)/n}}{2(B+d)Q sqrt((H-1/n)/n)}}
  \item{width}{\code{gap/(slope + d)}, the corresponding range of quantities}
}
\details{
All arguments are vectorised. Without the HHI the smallest difference is zero, so in this
version of the test all the information comes from the HHI. A rejection has no direction:
sales more unequal than costs allow are compatible with conduct more or less competitive
than Cournot. Sellers are assumed not to be capacity constrained.
}
\examples{
g <- min_cost_gap(quantity = 100, hhi = 0.26, n = 5, slope = 1)
g$gap                 # 22.36
# reject Cournot if costs differ by at most 15 percent of a price of 40
g$gap > 0.15 * 40
}
