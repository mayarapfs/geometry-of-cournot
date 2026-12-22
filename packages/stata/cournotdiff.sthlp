{smcl}
{* *! version 0.2.0 21dec2026}{...}
{title:Title}

{p 4 4 2}{bf:cournotdiff} {hline 2} Cournot tests with differentiated products and differentiated jobs ("The Geometry of Cournot Competition", differentiated-products version)

{title:Syntax}

{p 8 8 2}{cmd:cournotdiff spread} {it:hhivar} [{it:if}] [{it:in}]{cmd:,} {opt n(exp)} [{opt gen:erate(stub)} {opt replace}]

{p 8 8 2}{cmd:cournotdiff conduct} {it:hhivar} [{it:if}] [{it:in}]{cmd:,} {opt mean:markdown(exp)} {opt psi(exp)} [{opt n(exp)} {opt ab:ound(exp)} {opt gen:erate(stub)} {opt replace}]

{p 8 8 2}{cmd:cournotdiff revenue} {it:hhivar} [{it:if}] [{it:in}]{cmd:,} {opt ow:ners(exp)} {opt sig:ma(exp)} {opt eps:ilon(exp)} {opt cost:ratio(exp)} [{opt gen:erate(stub)} {opt replace}]

{p 8 8 2}{cmd:cournotdiff groups}{cmd:,} {opt hhi(#)} {opt n(numlist)} {opt t(numlist)} {opt h(numlist)} {opt a(numlist)} [{opt sh:ares(numlist)}]

{title:Description}

{p 4 4 2}HHIs are on the 0-1 scale. A markdown is MRPL/wage.

{p 4 4 2}{cmd:spread} creates {it:stub}{cmd:_spread}, the smallest difference between the largest and smallest share among n shares with the given HHI, Delta(n,H).

{p 4 4 2}{cmd:conduct} takes the payroll or employment HHI, the share-weighted mean markdown, and the market inverse labor supply elasticity psi. Employers that weigh rivals' wage bills by y have markdowns 1+psi(s_i+y(1-s_i)). It creates {it:stub}{cmd:_y} = (mean-1-psi H)/(psi(1-H)) (0 is Cournot hiring, 1 joint hiring), {it:stub}{cmd:_a} = psi*y (the within-market inverse elasticity that Cournot hiring by differentiated employers would need), and {it:stub}{cmd:_cournotmean} = 1+psi H. With {opt n()} it adds {it:stub}{cmd:_minspread}, the smallest markdown spread the model allows; with {opt abound()} it adds {it:stub}{cmd:_abovebound}.

{p 4 4 2}{cmd:revenue} applies the revenue-share test under CES demand with elasticity of substitution sigma, composite elasticity epsilon, and a floor on cost/price. It creates {it:stub}{cmd:_cap}, {it:stub}{cmd:_ceiling} and {it:stub}{cmd:_reject}.

{p 4 4 2}{cmd:groups} treats one market whose products are in K groups; group k has n_k products, t_k = g+h_k+2d_k, h_k and A_k = (a_k-gQ-c_k)/Q. It returns the sharp interval of HHIs consistent with Cournot in {cmd:r(lower)} and {cmd:r(upper)}, {cmd:r(reject)}, {cmd:r(feasible)} and the group capacities in {cmd:r(capacity)}. With {opt shares()} the group totals are taken as observed.

{title:Example}

{p 4 8 2}{cmd:. cournotdiff groups, hhi(0.30) n(2 2) t(3 3) h(.5 .5) a(1.2 1.2)}{p_end}
{p 4 8 2}{cmd:. cournotdiff conduct hhi, meanmarkdown(mubar) psi(1.009) n(nmines) abound(0.14)}{p_end}

{title:Author}

{p 4 4 2}Mayara Felix
