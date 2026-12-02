*! cournotsphere 0.1.0  23nov2026
*! Tests of Cournot competition from price, total sales, number of sellers, and HHI
*! "The Geometry of Cournot Competition"
program define cournotsphere
    version 14
    gettoken sub 0 : 0, parse(" ,")
    if "`sub'" == "floor" {
        cournotsphere_floor `0'
    }
    else if "`sub'" == "band" {
        cournotsphere_band `0'
    }
    else if "`sub'" == "gap" {
        cournotsphere_gap `0'
    }
    else {
        display as error "subcommand must be floor, band, or gap; see help cournotsphere"
        exit 198
    }
end

program define cournotsphere_floor, rclass
    version 14
    syntax varname(numeric) [if] [in], ELASticity(string) [COSTratio(string) GENerate(name) replace]
    marksample touse
    if "`costratio'" == "" local costratio 0
    if "`generate'" == "" local generate cs
    tempvar eta cr
    quietly generate double `eta' = `elasticity' if `touse'
    quietly generate double `cr' = `costratio' if `touse'
    markout `touse' `eta' `cr'
    quietly replace `touse' = 0 if `touse' & (`varlist' <= 0 | `varlist' > 1 | `eta' <= 0 | `cr' < 0 | `cr' >= 1)
    foreach v in bound reqelast reject {
        if "`replace'" != "" capture drop `generate'_`v'
        confirm new variable `generate'_`v'
    }
    quietly generate double `generate'_bound = .
    quietly generate double `generate'_reqelast = .
    quietly generate byte `generate'_reject = .
    mata: cs_floor_run("`varlist'", "`eta'", "`cr'", "`generate'_bound `generate'_reqelast `generate'_reject", "`touse'")
    label variable `generate'_bound "Smallest possible largest share given HHI"
    label variable `generate'_reqelast "Smallest elasticity consistent with Cournot"
    label variable `generate'_reject "Cournot rejected (more competitive direction)"
    quietly count if `touse'
    return scalar N = r(N)
    quietly count if `generate'_reject == 1 & `touse'
    return scalar N_reject = r(N)
    display as text "Cost-floor test of Cournot: " as result return(N_reject) as text " of " as result return(N) as text " markets rejected (more competitive direction)"
    display as text "Markets with invalid inputs (HHI outside (0,1], elasticity <= 0, cost ratio outside [0,1)) are set to missing."
end

program define cournotsphere_band, rclass
    version 14
    syntax varname(numeric) [if] [in], Price(string) Quantity(string) N(string) ///
        CLow(string) CHigh(string) [SLope(string) ELASticity(string) D(string) ///
        TOLerance(string) NOHhi GENerate(name) replace]
    marksample touse
    if ("`slope'" == "") == ("`elasticity'" == "") {
        display as error "specify exactly one of slope() and elasticity()"
        exit 198
    }
    if "`d'" == "" local d 0
    if "`tolerance'" == "" local tolerance 0
    if "`generate'" == "" local generate cs
    tempvar vp vq vn vcl vch vb vd vt
    quietly generate double `vp' = `price' if `touse'
    quietly generate double `vq' = `quantity' if `touse'
    quietly generate double `vn' = `n' if `touse'
    quietly generate double `vcl' = `clow' if `touse'
    quietly generate double `vch' = `chigh' if `touse'
    if "`slope'" != "" quietly generate double `vb' = `slope' if `touse'
    else quietly generate double `vb' = `vp' / ((`elasticity') * `vq') if `touse'
    quietly generate double `vd' = `d' if `touse'
    quietly generate double `vt' = `tolerance' if `touse'
    markout `touse' `vp' `vq' `vn' `vcl' `vch' `vb' `vd' `vt'
    quietly replace `touse' = 0 if `touse' & (`varlist' <= 0 | `varlist' > 1 | `vn' < 2 | `vn' != round(`vn') ///
        | `varlist' < 1/`vn' - 1e-9 | `vb' <= 0 | `vq' <= 0 | `vd' < 0 | `vt' < 0 | `vch' < `vcl')
    local outs result direction mingain maxgain lower upper qmin qmax
    foreach v of local outs {
        if "`replace'" != "" capture drop `generate'_`v'
        confirm new variable `generate'_`v'
    }
    local outvars
    foreach v of local outs {
        quietly generate double `generate'_`v' = .
        local outvars `outvars' `generate'_`v'
    }
    local usehhi = ("`nohhi'" == "")
    mata: cs_band_run("`varlist'", "`vp' `vq' `vn' `vcl' `vch' `vb' `vd' `vt'", "`outvars'", "`touse'", `usehhi')
    capture label define cs_result 1 "fail" 2 "unresolved" 3 "certified"
    capture label define cs_direction 1 "more competitive" 2 "less competitive" 3 "both" 4 "undetermined"
    label values `generate'_result cs_result
    label values `generate'_direction cs_direction
    label variable `generate'_result "Cournot test result"
    label variable `generate'_direction "Direction of failure"
    label variable `generate'_mingain "Smallest possible largest deviation gain"
    label variable `generate'_maxgain "Largest possible largest deviation gain"
    label variable `generate'_lower "Quantities below gain more than tolerance by selling more"
    label variable `generate'_upper "Quantities above gain more than tolerance by selling less"
    label variable `generate'_qmin "Smallest quantity any seller can have"
    label variable `generate'_qmax "Largest quantity any seller can have"
    quietly count if `touse'
    return scalar N = r(N)
    quietly count if `generate'_result == 1 & `touse'
    return scalar N_fail = r(N)
    quietly count if `generate'_result == 2 & `touse'
    return scalar N_unresolved = r(N)
    quietly count if `generate'_result == 3 & `touse'
    return scalar N_certified = r(N)
    display as text "Band test of Cournot" cond(`usehhi', "", " (HHI ignored)")
    tabulate `generate'_result `generate'_direction if `touse', missing
    display as text "Markets with missing or invalid inputs are set to missing."
end

program define cournotsphere_gap, rclass
    version 14
    syntax varname(numeric) [if] [in], Quantity(string) N(string) SLope(string) ///
        [D(string) GENerate(name) replace]
    marksample touse
    if "`d'" == "" local d 0
    if "`generate'" == "" local generate cs
    tempvar vq vn vb vd
    quietly generate double `vq' = `quantity' if `touse'
    quietly generate double `vn' = `n' if `touse'
    quietly generate double `vb' = `slope' if `touse'
    quietly generate double `vd' = `d' if `touse'
    markout `touse' `vq' `vn' `vb' `vd'
    quietly replace `touse' = 0 if `touse' & (`varlist' <= 0 | `varlist' > 1 | `vn' < 2 | `vn' != round(`vn') ///
        | `varlist' < 1/`vn' - 1e-9 | `vb' <= 0 | `vq' <= 0 | `vd' < 0)
    foreach v in gap gapbound {
        if "`replace'" != "" capture drop `generate'_`v'
        confirm new variable `generate'_`v'
    }
    quietly generate double `generate'_gap = .
    quietly generate double `generate'_gapbound = .
    mata: cs_gap_run("`varlist'", "`vq' `vn' `vb' `vd'", "`generate'_gap `generate'_gapbound", "`touse'")
    label variable `generate'_gap "Smallest cost difference consistent with Cournot"
    label variable `generate'_gapbound "Closed-form lower bound on the cost difference"
    quietly count if `touse'
    return scalar N = r(N)
    display as text "Smallest difference in marginal cost consistent with Cournot: " as result return(N) as text " markets"
    summarize `generate'_gap if `touse', detail
end

version 14
mata:
mata set matastrict off

real scalar cs_smin(real scalar H)
{
    real scalar j
    j = max((floor(1/H + 1e-12), 1))
    if (abs(1/j - H) < 1e-12) return(1/j)
    return((1 + sqrt(max((((j + 1)*H - 1)/j, 0))))/(j + 1))
}

real scalar cs_boxmax(real scalar total, real scalar n, real scalar lo, real scalar hi)
{
    real scalar w, r, m, rest
    w = hi - lo
    r = total - n*lo
    if (w <= 0) return(n*lo*lo)
    m = min((n, floor(r/w + 1e-12)))
    rest = 0
    if (m < n) rest = max((r - m*w, 0))
    return(n*lo*lo + 2*lo*r + m*w*w + rest*rest)
}

real rowvector cs_limits(real scalar P, real scalar B, real scalar d, real scalar clo, real scalar chi, real scalar tol)
{
    real scalar k, s, ell, u, x, qs
    k = 2*(2*B + d)
    s = sqrt(k*tol)
    ell = max((0, (P - chi - s)/(B + d)))
    if (P >= clo) {
        u = (P - clo + s)/(B + d)
    }
    else {
        x = clo - P
        qs = x/B
        if (tol <= x*qs + 0.5*d*qs*qs) {
            if (d == 0) u = tol/x
            else u = (-x + sqrt(x*x + 2*d*tol))/d
        }
        else u = (P - clo + s)/(B + d)
    }
    return((ell, u))
}

real scalar cs_gain(real scalar q, real scalar P, real scalar B, real scalar d, real scalar clo, real scalar chi)
{
    real scalar k, x, y
    k = 2*(2*B + d)
    x = P - chi - (B + d)*q
    if (x > 0) return(x*x/k)
    y = (B + d)*q - (P - clo)
    if (y <= 0) return(0)
    if (P < clo) {
        if (q < (clo - P)/B) return((clo - P)*q + 0.5*d*q*q)
    }
    return(y*y/k)
}

real scalar cs_compat(real scalar P, real scalar Q, real scalar H, real scalar n, real scalar B, real scalar d, real scalar clo, real scalar chi, real scalar tol, real scalar usehhi)
{
    real rowvector lu
    real scalar e
    lu = cs_limits(P, B, d, clo, chi, tol)
    e = 1e-9*max((Q, 1))
    if (lu[2] < lu[1]) return(0)
    if (n*lu[1] > Q + e) return(0)
    if (Q > n*lu[2] + e) return(0)
    if (usehhi == 0) return(1)
    return(Q*Q*H <= cs_boxmax(Q, n, lu[1], lu[2]) + 1e-9*max((Q*Q, 1)))
}

real rowvector cs_band_one(real scalar P, real scalar Q, real scalar H, real scalar n, real scalar clo, real scalar chi, real scalar B, real scalar d, real scalar tol, real scalar usehhi)
{
    real scalar r, qmin, qmax, gmax, gmin, lo, hi, mid, i, ell, u, fail, cert, e, e2, target, oklow, okhigh, res, drn
    real rowvector lu
    if (usehhi) {
        r = Q*sqrt(max((H - 1/n, 0))*(n - 1)/n)
        qmin = max((0, Q/n - r))
        qmax = min((Q, Q/n + r))
    }
    else {
        qmin = 0
        qmax = Q
    }
    gmax = max((cs_gain(qmin, P, B, d, clo, chi), cs_gain(qmax, P, B, d, clo, chi)))
    if (cs_compat(P, Q, H, n, B, d, clo, chi, 0, usehhi)) gmin = 0
    else {
        lo = 0
        hi = gmax
        for (i = 1; i <= 100; i++) {
            mid = 0.5*(lo + hi)
            if (cs_compat(P, Q, H, n, B, d, clo, chi, mid, usehhi)) hi = mid
            else lo = mid
        }
        gmin = hi
    }
    lu = cs_limits(P, B, d, clo, chi, tol)
    ell = lu[1]
    u = lu[2]
    fail = 1 - cs_compat(P, Q, H, n, B, d, clo, chi, tol, usehhi)
    e = 1e-9*max((Q, 1))
    cert = 0
    if (fail == 0) {
        if (qmin >= ell - e) {
            if (qmax <= u + e) cert = 1
        }
    }
    drn = .
    if (fail) {
        e2 = 1e-9*max((Q*Q, 1))
        target = Q*Q*H
        oklow = 0
        if (n*ell <= Q + e) {
            oklow = 1
            if (usehhi) oklow = (target <= cs_boxmax(Q, n, ell, max((Q - (n - 1)*ell, ell))) + e2)
        }
        okhigh = 0
        if (Q <= n*u + e) {
            okhigh = 1
            if (usehhi) okhigh = (target <= cs_boxmax(Q, n, 0, min((u, Q))) + e2)
        }
        if (oklow == 0 & okhigh == 1) drn = 2
        else if (okhigh == 0 & oklow == 1) drn = 1
        else if (oklow == 0 & okhigh == 0) drn = 3
        else drn = 4
    }
    res = 2
    if (fail) res = 1
    else if (cert) res = 3
    return((res, drn, gmin, gmax, ell, u, qmin, qmax))
}

void cs_floor_run(string scalar hvar, string scalar evar, string scalar cvar, string scalar outvars, string scalar touse)
{
    real matrix X, Y
    real scalar i, b, req
    st_view(X = ., ., (hvar, evar, cvar), touse)
    st_view(Y = ., ., tokens(outvars), touse)
    for (i = 1; i <= rows(X); i++) {
        b = cs_smin(X[i, 1])
        req = b/(1 - X[i, 3])
        Y[i, 1] = b
        Y[i, 2] = req
        Y[i, 3] = (X[i, 2] < req - 1e-9)
    }
}

void cs_band_run(string scalar hvar, string scalar invars, string scalar outvars, string scalar touse, real scalar usehhi)
{
    real matrix X, Y
    real colvector Hh
    real scalar i
    st_view(Hh = ., ., hvar, touse)
    st_view(X = ., ., tokens(invars), touse)
    st_view(Y = ., ., tokens(outvars), touse)
    for (i = 1; i <= rows(X); i++) {
        Y[i, .] = cs_band_one(X[i, 1], X[i, 2], Hh[i], X[i, 3], X[i, 4], X[i, 5], X[i, 6], X[i, 7], X[i, 8], usehhi)
    }
}
real scalar cs_fitsw(real scalar Q, real scalar H, real scalar n, real scalar W)
{
    real scalar e2, lomin, lomax, k, lo, j
    real rowvector cands
    e2 = 1e-12*max((Q*Q, 1))
    if (W <= 0) return(H <= 1/n + 1e-12)
    lomin = max((0, Q/n - W))
    lomax = Q/n
    cands = (lomin, lomax)
    for (k = 0; k <= n; k++) cands = (cands, Q/n - k*W/n)
    for (j = 1; j <= cols(cands); j++) {
        lo = cands[j]
        if (lo >= lomin - 1e-12 & lo <= lomax + 1e-12) {
            lo = max((lo, 0))
            if (Q*Q*H <= cs_boxmax(Q, n, lo, lo + W) + e2) return(1)
        }
    }
    return(0)
}

real rowvector cs_gap_one(real scalar Q, real scalar H, real scalar n, real scalar B, real scalar d)
{
    real scalar kk, simple, W, a, b, mid, i
    kk = B + d
    simple = 2*kk*Q*sqrt(max((H - 1/n, 0))/n)
    if (cs_fitsw(Q, H, n, 0)) W = 0
    else {
        a = 0
        b = Q
        for (i = 1; i <= 100; i++) {
            mid = 0.5*(a + b)
            if (cs_fitsw(Q, H, n, mid)) b = mid
            else a = mid
        }
        W = b
    }
    return((kk*W, simple))
}

void cs_gap_run(string scalar hvar, string scalar invars, string scalar outvars, string scalar touse)
{
    real matrix X, Y
    real colvector Hh
    real scalar i
    st_view(Hh = ., ., hvar, touse)
    st_view(X = ., ., tokens(invars), touse)
    st_view(Y = ., ., tokens(outvars), touse)
    for (i = 1; i <= rows(X); i++) {
        Y[i, .] = cs_gap_one(X[i, 1], Hh[i], X[i, 2], X[i, 3], X[i, 4])
    }
}

end
