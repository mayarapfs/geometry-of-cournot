\name{band_test}
\alias{band_test}
\title{Band test of (approximate) Cournot competition}
\description{
Classifies a market as failing, certified, or unresolved, using the price, total sales,
the number of sellers, the HHI, the demand slope, and a band for marginal cost.
}
\usage{
band_test(price, quantity, hhi, n, cost_low, cost_high, slope = NULL,
          elasticity = NULL, d = 0, tol = 0, use_hhi = TRUE)
}
\arguments{
  \item{price, quantity}{Market price and total sales of the \code{n} sellers.}
  \item{hhi}{HHI of the sellers' quantity shares, on the 0-1 scale.}
  \item{n}{Number of sellers.}
  \item{cost_low, cost_high}{Band for the intercept of marginal cost: seller \eqn{i} has
  marginal cost \eqn{a_i + d q_i} with \eqn{a_i} in \code{[cost_low, cost_high]}.}
  \item{slope}{Absolute slope of inverse demand at the observed outcome.}
  \item{elasticity}{Alternative to \code{slope}: the absolute price elasticity; the slope
  is then \code{price / (elasticity * quantity)}.}
  \item{d}{Slope of marginal cost. Default 0.}
  \item{tol}{Tolerance in profit units: the largest gain from a unilateral change of
  quantity still counted as Cournot behaviour.}
  \item{use_hhi}{If \code{FALSE}, ignore the HHI, for comparison.}
}
\value{
A data frame with one row per market:
  \item{result}{\code{"fail"}: at every division of sales consistent with the data some
  seller gains more than \code{tol}; \code{"certified"}: at every division no seller
  does; \code{"unresolved"} otherwise.}
  \item{direction}{For failures: \code{"more competitive"} (at every division some seller
  would gain by selling less), \code{"less competitive"} (at every division some seller
  would gain by selling more), \code{"both"}, or \code{"undetermined"}.}
  \item{min_gain, max_gain}{Smallest and largest possible value of the largest gain.}
  \item{lower, upper}{Quantities below \code{lower} or above \code{upper} gain more than
  \code{tol}.}
  \item{q_min, q_max}{Range of any one seller's quantity implied by the data.}
}
\details{
All arguments except \code{use_hhi} are vectorised. Sellers are assumed not to be capacity
constrained; with binding capacity the gains from selling more are overstated. The
direction describes incentives at the observed outcome and does not by itself identify the
conduct that produced it.
}
\examples{
band_test(price = 40, quantity = 60, hhi = 0.26, n = 5, cost_low = 8, cost_high = 12,
          slope = 1, tol = 5)
# total sales at the Cournot level, unequal sales: only the HHI rejects
band_test(25, 75, 0.21, 5, 10, 10, slope = 1, tol = 1)
band_test(25, 75, 0.21, 5, 10, 10, slope = 1, tol = 1, use_hhi = FALSE)
}
