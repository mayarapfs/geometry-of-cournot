{smcl}
{* *! version 0.1.0  23nov2026}{...}
{title:Title}

{p2colset 5 22 24 2}{...}
{p2col:{bf:cournotsphere} {hline 2}}Tests of Cournot competition from a market's price, total sales, number of sellers, and HHI{p_end}
{p2colreset}{...}


{title:Syntax}

{pstd}Cost-floor test

{p 8 16 2}
{cmd:cournotsphere floor} {it:hhivar} {ifin}{cmd:,}
{opt elas:ticity(exp)}
[{opt cost:ratio(exp)} {opt gen:erate(stub)} {opt replace}]

{pstd}Band test

{p 8 16 2}
{cmd:cournotsphere band} {it:hhivar} {ifin}{cmd:,}
{opt p:rice(exp)} {opt q:uantity(exp)} {opt n(exp)} {opt cl:ow(exp)} {opt ch:igh(exp)}
{c -(}{opt sl:ope(exp)} | {opt elas:ticity(exp)}{c )-}
[{opt d(exp)} {opt tol:erance(exp)} {opt nohhi} {opt gen:erate(stub)} {opt replace}]

{pstd}Smallest cost difference consistent with Cournot (level of costs unknown)

{p 8 16 2}
{cmd:cournotsphere gap} {it:hhivar} {ifin}{cmd:,}
{opt q:uantity(exp)} {opt n(exp)} {opt sl:ope(exp)}
[{opt d(exp)} {opt gen:erate(stub)} {opt replace}]

{pstd}
Each observation is one market (or one market in one period). {it:hhivar} holds the HHI
of the sellers' quantity shares on the 0-1 scale; divide a 0-10,000 HHI by 10,000. Every
option written {it:exp} accepts a variable name, a number, or an expression.


{title:Description}

{pstd}
{cmd:cournotsphere} implements the market-level tests of Cournot competition in
"The Geometry of Cournot Competition". With {it:n} sellers of a homogeneous good, total
sales and the HHI place the sellers' quantities on a sphere of dimension {it:n}-2. The
tests ask whether any point of that sphere is consistent with Cournot behaviour, so they
do not require the individual sellers' sales.

{pstd}
{cmd:cournotsphere floor} uses the HHI, an upper bound on the absolute demand elasticity,
and a floor on marginal cost. Under Cournot no seller's share can exceed the elasticity
times one minus the ratio of marginal cost to price, and the HHI implies a smallest
possible share for the largest seller. Cournot is rejected when that share, divided by one
minus the cost ratio, exceeds the elasticity. A rejection is always in the more
competitive direction: some seller sells more than a Cournot best response. This test
cannot detect collusion and has no content when demand is elastic.

{pstd}
{cmd:cournotsphere band} uses the price, total sales, the number of sellers, the HHI, the
slope of inverse demand (or the elasticity), and a band for marginal cost. Seller {it:i}
has marginal cost {it:a_i} + {it:d}*{it:q_i} with {it:a_i} between {opt clow()} and
{opt chigh()}. A market {it:fails} if, at every division of sales consistent with the
data, some seller would gain more than the tolerance by changing its quantity. It is
{it:certified} if at every division no seller would. Otherwise it is {it:unresolved}.

{pstd}
{cmd:cournotsphere gap} applies when the level of marginal cost is unknown. Under Cournot,
sellers' costs differ as their sales do: {it:a_i} - {it:a_j} = -({it:B}+{it:d})({it:q_i} - {it:q_j}),
where {it:B} is the slope of inverse demand. The command computes, from total sales, the
number of sellers, and the HHI, the smallest difference between the highest and the lowest
{it:a_i} consistent with Cournot. Cournot is rejected if sellers' costs are known to differ
by less. The price is not needed. Without the HHI the smallest difference is zero. A
rejection of this kind has no direction: sales more unequal than costs allow are
compatible with conduct more or less competitive than Cournot.


{title:Options for cournotsphere floor}

{phang}{opt elasticity(exp)} upper bound on the absolute price elasticity of market
demand, entered as a positive number. Required.

{phang}{opt costratio(exp)} lower bound on marginal cost divided by price, in [0,1).
The default, 0, uses only that marginal cost is non-negative.

{phang}{opt generate(stub)} prefix of the new variables; default {cmd:cs}.

{phang}{opt replace} overwrite existing variables with the same names.


{title:Options for cournotsphere band}

{phang}{opt price(exp)}, {opt quantity(exp)} market price and total sales of the sellers.

{phang}{opt n(exp)} number of sellers (an integer of at least 2).

{phang}{opt clow(exp)}, {opt chigh(exp)} band for the intercept of marginal cost. Set them
equal if all sellers have the same known cost.

{phang}{opt slope(exp)} absolute slope of inverse demand at the observed outcome.

{phang}{opt elasticity(exp)} alternative to {opt slope()}: the absolute price elasticity.
The slope is then price/(elasticity*quantity).

{phang}{opt d(exp)} slope of marginal cost; default 0.

{phang}{opt tolerance(exp)} tolerance in profit units: the largest gain from a unilateral
change of quantity still counted as Cournot behaviour; default 0.

{phang}{opt nohhi} ignore the HHI and use only the price, total sales, and number of
sellers, for comparison.

{phang}{opt generate(stub)} prefix of the new variables; default {cmd:cs}.

{phang}{opt replace} overwrite existing variables with the same names.


{title:Options for cournotsphere gap}

{phang}{opt quantity(exp)} total sales of the sellers.

{phang}{opt n(exp)} number of sellers (an integer of at least 2).

{phang}{opt slope(exp)} absolute slope of inverse demand at the observed outcome.

{phang}{opt d(exp)} slope of marginal cost; default 0.

{phang}{opt generate(stub)} prefix of the new variables; default {cmd:cs}.

{phang}{opt replace} overwrite existing variables with the same names.


{title:Variables created}

{pstd}{cmd:cournotsphere floor}

{p2colset 9 28 30 2}{...}
{p2col:{it:stub}{cmd:_bound}}smallest share the largest seller can have given the HHI{p_end}
{p2col:{it:stub}{cmd:_reqelast}}smallest elasticity consistent with Cournot{p_end}
{p2col:{it:stub}{cmd:_reject}}1 if Cournot is rejected, 0 otherwise{p_end}

{pstd}{cmd:cournotsphere band}

{p2col:{it:stub}{cmd:_result}}1 fail, 2 unresolved, 3 certified{p_end}
{p2col:{it:stub}{cmd:_direction}}for failures: 1 more competitive (at every division some
seller would gain by selling less), 2 less competitive (at every division some seller
would gain by selling more), 3 both, 4 undetermined{p_end}
{p2col:{it:stub}{cmd:_mingain}}smallest possible value of the largest gain{p_end}
{p2col:{it:stub}{cmd:_maxgain}}largest possible value of the largest gain{p_end}
{p2col:{it:stub}{cmd:_lower}}quantities below this gain more than the tolerance by selling more{p_end}
{p2col:{it:stub}{cmd:_upper}}quantities above this gain more than the tolerance by selling less{p_end}
{p2col:{it:stub}{cmd:_qmin}, {it:stub}{cmd:_qmax}}range of any one seller's quantity implied by the data{p_end}

{pstd}{cmd:cournotsphere gap}

{p2col:{it:stub}{cmd:_gap}}smallest cost difference consistent with Cournot, in the units of the price{p_end}
{p2col:{it:stub}{cmd:_gapbound}}closed-form lower bound, 2({it:B}+{it:d}){it:Q}*sqrt(({it:H}-1/{it:n})/{it:n}){p_end}
{p2colreset}{...}

{pstd}
Observations with missing or invalid inputs (for example an HHI above 1 or below 1/{it:n})
are set to missing.


{title:Remarks}

{pstd}
The HHI must be computed over the firms that decide how much to sell in the market, for
the same good, market, and period as the price and total sales. Demand is treated as
linear at the observed outcome. Sellers are assumed not to be capacity constrained; with
binding capacity, the gains from selling more are overstated. The direction of a failure
describes incentives at the observed outcome and does not by itself identify the conduct
that produced it.

{pstd}
{it:Buyers.} The same commands apply to buyers that compete in quantities for a
homogeneous good. Use the buyers' shares of purchases for the HHI, total purchases for
the quantity, and the slope of inverse supply in {opt slope()}. With {it:W} the price of
the good and buyers' marginal values between {it:v_low} and {it:v_high}, run
{cmd:cournotsphere band} with {opt price(v_high)}, {opt clow(W)}, and
{opt chigh(W + v_high - v_low)}. A failure labelled "less competitive" then means that
some buyer would gain by buying more. {cmd:cournotsphere gap} with the slope of supply
gives the smallest difference in buyers' marginal values consistent with Cournot.


{title:Examples}

{phang2}{cmd:. clear}{p_end}
{phang2}{cmd:. input price quantity hhi clo chi}{p_end}
{phang2}{cmd:  40 60 0.26  8 12}{p_end}
{phang2}{cmd:  18 82 0.26  8 12}{p_end}
{phang2}{cmd:  25 75 0.21 10 10}{p_end}
{phang2}{cmd:  end}{p_end}

{pstd}Cost-floor test with an elasticity of at most 0.25 and marginal cost at least 20 percent of price{p_end}
{phang2}{cmd:. cournotsphere floor hhi, elasticity(0.25) costratio(0.2)}{p_end}

{pstd}Band test with five sellers, demand slope 1, and a tolerance of 5{p_end}
{phang2}{cmd:. cournotsphere band hhi, price(price) quantity(quantity) n(5) clow(clo) chigh(chi) slope(1) tolerance(5)}{p_end}

{pstd}The same without the HHI{p_end}
{phang2}{cmd:. cournotsphere band hhi, price(price) quantity(quantity) n(5) clow(clo) chigh(chi) slope(1) tolerance(5) nohhi generate(nohhi)}{p_end}

{pstd}Smallest cost difference consistent with Cournot, and rejection if costs differ by at most 15 percent of the price{p_end}
{phang2}{cmd:. cournotsphere gap hhi, quantity(quantity) n(5) slope(1)}{p_end}
{phang2}{cmd:. generate reject = cs_gap > 0.15*price if cs_gap < .}{p_end}


{title:Stored results}

{pstd}{cmd:cournotsphere floor} stores {cmd:r(N)} and {cmd:r(N_reject)}.
{cmd:cournotsphere band} stores {cmd:r(N)}, {cmd:r(N_fail)}, {cmd:r(N_unresolved)}, and
{cmd:r(N_certified)}. {cmd:cournotsphere gap} stores {cmd:r(N)}.


{title:Reference}

{pstd}Felix, Mayara. 2026. The Geometry of Cournot Competition. Working paper.
