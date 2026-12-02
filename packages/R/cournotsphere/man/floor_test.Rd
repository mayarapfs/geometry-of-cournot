\name{floor_test}
\alias{floor_test}
\title{Cost-floor test of Cournot competition}
\description{
Under Cournot competition no seller's market share can exceed the demand elasticity times
one minus the ratio of its marginal cost to the price. The HHI implies that the largest
seller's share is at least \code{smallest_largest_share(hhi)}. The test rejects Cournot
when the second number, divided by \code{1 - cost_ratio}, exceeds the elasticity.
}
\usage{
floor_test(hhi, elasticity, cost_ratio = 0)
}
\arguments{
  \item{hhi}{HHI of the sellers' quantity shares, on the 0-1 scale. Vector.}
  \item{elasticity}{Upper bound on the absolute price elasticity of market demand.}
  \item{cost_ratio}{Lower bound on marginal cost divided by price, in [0, 1). Zero uses
  only that marginal cost is non-negative.}
}
\value{
A data frame with one row per market:
  \item{bound}{smallest share the largest seller can have given the HHI}
  \item{required_elasticity}{smallest elasticity consistent with Cournot}
  \item{reject}{\code{TRUE} if \code{elasticity} is below \code{required_elasticity}}
  \item{direction}{\code{"more competitive"} if rejected, otherwise \code{NA}}
}
\details{
A rejection means that some seller sells more than a Cournot best response, as under
price taking. The test cannot detect conduct less competitive than Cournot, and it has no
content when demand is elastic.
}
\examples{
floor_test(hhi = 0.26, elasticity = 0.25, cost_ratio = 0.2)
floor_test(hhi = c(0.15, 0.30, 0.55), elasticity = 0.4)
}
