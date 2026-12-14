\name{cournotsphere-package}
\alias{cournotsphere-package}
\alias{cournotsphere}
\docType{package}
\title{Tests of Cournot Competition from Price, Total Sales, and the HHI}
\description{
Market-level tests of Cournot competition from "The Geometry of Cournot Competition".
With \eqn{n} sellers, total sales and the Herfindahl index (HHI) place the sellers'
quantities on a sphere of dimension \eqn{n-2}. The tests ask whether any point of that
sphere is consistent with Cournot behaviour.
}
\details{
\code{\link{floor_test}} needs the HHI, an upper bound on the demand elasticity, and a
floor on marginal cost. \code{\link{band_test}} needs the price, total sales, the number
of sellers, the HHI, the demand slope or elasticity, and a band for marginal cost.
\code{\link{min_cost_gap}} needs total sales, the number of sellers, the HHI, and the demand
slope, and applies when the level of costs is unknown.
\code{\link{smallest_largest_share}}, \code{\link{largest_share_bound}} and
\code{\link{quantity_interval}} give what the HHI implies about individual sellers.

Conventions: the HHI is on the 0-1 scale; elasticities are entered as positive numbers;
seller \eqn{i} has marginal cost \eqn{a_i + d q_i} with \eqn{a_i} in
\code{[cost_low, cost_high]}; demand is treated as linear at the observed outcome.
}
\keyword{package}
