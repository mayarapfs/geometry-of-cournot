\name{smallest_largest_share}
\alias{smallest_largest_share}
\alias{largest_share_bound}
\alias{quantity_interval}
\alias{box_max_squares}
\title{What the HHI implies about individual sellers}
\description{
Bounds on the largest seller's share and on any seller's quantity implied by the HHI.
}
\usage{
smallest_largest_share(hhi)
largest_share_bound(hhi, n)
quantity_interval(quantity, hhi, n)
box_max_squares(total, n, lo, hi)
}
\arguments{
  \item{hhi}{HHI on the 0-1 scale.}
  \item{n}{Number of sellers.}
  \item{quantity}{Total sales.}
  \item{total, lo, hi}{Scalars: a total and the bounds of an interval.}
}
\value{
\code{smallest_largest_share}: the smallest share the largest seller can have; with
\eqn{j} the integer part of \eqn{1/H}, it is \eqn{(1+\sqrt{((j+1)H-1)/j})/(j+1)} and does
not depend on \code{n}. \code{largest_share_bound}: the largest share it can have,
\eqn{(1+\sqrt{(n-1)(nH-1)})/n}. \code{quantity_interval}: a data frame with the smallest
and largest quantity any one seller can have. \code{box_max_squares}: the largest sum of
squares of \code{n} numbers in \code{[lo, hi]} adding up to \code{total}.
}
\examples{
smallest_largest_share(0.26)      # 0.279
largest_share_bound(0.26, 5)      # 0.419
quantity_interval(100, 0.26, 5)
}
