*! cournotdiff 0.2.0  21dec2026
*! Cournot tests with differentiated products and differentiated jobs
*! "The Geometry of Cournot Competition" (differentiated-products version)
program define cournotdiff
    version 14
    gettoken sub 0 : 0, parse(" ,")
    if "`sub'" == "conduct"      cournotdiff_conduct `0'
    else if "`sub'" == "spread"  cournotdiff_spread `0'
    else if "`sub'" == "revenue" cournotdiff_revenue `0'
    else if "`sub'" == "groups"  cournotdiff_groups `0'
    else {
        display as error "subcommand must be conduct, spread, revenue, or groups; see help cournotdiff"
        exit 198
    }
end

* Smallest spread of shares (largest minus smallest) on the HHI sphere: Delta(n, H)
program define cournotdiff_spread, rclass
    version 14
    syntax varname(numeric) [if] [in], N(string) [GENerate(name) replace]
    marksample touse
    if "`generate'" == "" local generate cd
    tempvar nn
    quietly generate double `nn' = `n' if `touse'
    markout `touse' `nn'
    quietly replace `touse' = 0 if `touse' & (`nn' < 2 | `nn' != round(`nn') | `varlist' < 1/`nn' - 1e-12 | `varlist' > 1)
    if "`replace'" != "" capture drop `generate'_spread
    confirm new variable `generate'_spread
    quietly generate double `generate'_spread = .
    mata: cd_spread_run("`varlist'", "`nn'", "`generate'_spread", "`touse'")
    label variable `generate'_spread "Smallest share spread given HHI and n"
    quietly count if `touse'
    return scalar N = r(N)
end

* Market conduct index from the HHI and the share-weighted mean markdown
program define cournotdiff_conduct, rclass
    version 14
    syntax varname(numeric) [if] [in], MEANmarkdown(string) PSI(string) [N(string) ABound(string) GENerate(name) replace]
    marksample touse
    if "`generate'" == "" local generate cd
    tempvar mm ps nn
    quietly generate double `mm' = `meanmarkdown' if `touse'
    quietly generate double `ps' = `psi' if `touse'
    markout `touse' `mm' `ps'
    quietly replace `touse' = 0 if `touse' & (`varlist' <= 0 | `varlist' >= 1 | `ps' <= 0)
    local outs y a cournotmean
    if "`n'" != "" local outs `outs' minspread
    if "`abound'" != "" local outs `outs' abovebound
    foreach v of local outs {
        if "`replace'" != "" capture drop `generate'_`v'
        confirm new variable `generate'_`v'
    }
    quietly generate double `generate'_y = (`mm' - 1 - `ps'*`varlist') / (`ps'*(1 - `varlist')) if `touse'
    quietly generate double `generate'_a = `ps'*`generate'_y if `touse'
    quietly generate double `generate'_cournotmean = 1 + `ps'*`varlist' if `touse'
    label variable `generate'_y "Market conduct index y (0 Cournot, 1 joint hiring)"
    label variable `generate'_a "Within-market inverse elasticity a = psi*y (differentiated Cournot reading)"
    label variable `generate'_cournotmean "Mean markdown under Cournot hiring"
    if "`n'" != "" {
        quietly generate double `nn' = `n' if `touse'
        tempvar sp
        quietly generate double `sp' = .
        mata: cd_spread_run("`varlist'", "`nn'", "`sp'", "`touse'")
        quietly generate double `generate'_minspread = max(1 - `generate'_y, 0)*`ps'*`sp' if `touse'
        label variable `generate'_minspread "Smallest markdown spread the model allows"
    }
    if "`abound'" != "" {
        quietly generate byte `generate'_abovebound = `generate'_a > (`abound') if `touse' & !missing(`generate'_a)
        label variable `generate'_abovebound "Required a exceeds the outside bound"
    }
    quietly count if `touse'
    return scalar N = r(N)
end

* Revenue-share test under CES demand
program define cournotdiff_revenue, rclass
    version 14
    syntax varname(numeric) [if] [in], OWners(string) SIGma(string) EPSilon(string) COSTratio(string) [GENerate(name) replace]
    marksample touse
    if "`generate'" == "" local generate cd
    tempvar no sg ep cr
    foreach p in no:owners sg:sigma ep:epsilon cr:costratio {
        gettoken t o : p, parse(":")
        local o = substr("`o'", 2, .)
        quietly generate double ``t'' = ``o'' if `touse'
    }
    markout `touse' `no' `sg' `ep' `cr'
    quietly replace `touse' = 0 if `touse' & (`sg' <= 1 | `ep' <= 0 | 1/`ep' <= 1/`sg')
    foreach v in cap ceiling reject {
        if "`replace'" != "" capture drop `generate'_`v'
        confirm new variable `generate'_`v'
    }
    quietly generate double `generate'_cap = (1 - `cr' - 1/`sg') / (1/`ep' - 1/`sg') if `touse'
    tempvar b m
    quietly generate double `b' = min(1, `generate'_cap) if `touse'
    quietly generate double `m' = floor(1/`b' + 1e-12) if `touse'
    quietly generate double `generate'_ceiling = cond(`b' >= 1, 1, `m'*`b'^2 + (1 - `m'*`b')^2) if `touse' & `generate'_cap >= 1/`no' - 1e-12
    quietly generate byte `generate'_reject = cond(missing(`generate'_ceiling), 1, `varlist' > `generate'_ceiling + 1e-12) if `touse'
    label variable `generate'_cap "Cap on any owner's revenue share"
    label variable `generate'_ceiling "Largest revenue HHI consistent with Cournot"
    label variable `generate'_reject "Cournot rejected"
    quietly count if `touse'
    return scalar N = r(N)
    quietly count if `generate'_reject == 1 & `touse'
    return scalar N_reject = r(N)
    display as text "Revenue-share test: " as result return(N_reject) as text " of " as result return(N) as text " markets rejected"
end

* One market with products in groups of close substitutes (Props. observed/unobserved totals)
program define cournotdiff_groups, rclass
    version 14
    syntax, HHI(real) N(numlist integer >=1) T(numlist >0) H(numlist >=0) A(numlist >0) [SHares(numlist >=0)]
    local K : word count `n'
    foreach l in t h a {
        if `: word count ``l''' != `K' {
            display as error "n(), t(), h() and a() need one entry per group"
            exit 198
        }
    }
    if "`shares'" != "" & `: word count `shares'' != `K' {
        display as error "shares() needs one entry per group"
        exit 198
    }
    mata: cd_groups_run(`hhi', "`n'", "`t'", "`h'", "`a'", "`shares'")
    return scalar feasible = scalar(__cd_feasible)
    return scalar lower = scalar(__cd_lower)
    return scalar upper = scalar(__cd_upper)
    return scalar reject = scalar(__cd_reject)
    return matrix capacity = __cd_capacity
    if scalar(__cd_feasible) display as text "HHIs consistent with Cournot: [" as result %9.6f scalar(__cd_lower) as text ", " as result %9.6f scalar(__cd_upper) as text "]"
    else display as text "Group totals exceed the capacity Cournot allows"
    display as text "Cournot " as result cond(scalar(__cd_reject), "rejected", "not rejected") as text " at HHI " as result `hhi'
    scalar drop __cd_feasible __cd_lower __cd_upper __cd_reject
end

version 14
mata:
real scalar cd_spread1(real scalar H, real scalar n)
{
    real scalar j, best, k, dk
    j = max((floor(1/H + 1e-12), 1))
    if (abs(1/j - H) < 1e-12) best = 1/j
    else best = (1 + sqrt(max((((j+1)*H - 1)/j, 0))))/(j+1)
    for (k = 1; k < n; k++) {
        dk = sqrt(max((n*H - 1, 0))/(k*(n - k)))
        if (k*dk <= 1 + 1e-12 & dk < best) best = dk
    }
    return(best)
}

void cd_spread_run(string scalar hv, string scalar nv, string scalar out, string scalar tv)
{
    real colvector H, N, R
    real scalar i
    st_view(H, ., hv, tv); st_view(N, ., nv, tv); st_view(R, ., out, tv)
    for (i = 1; i <= rows(H); i++) R[i] = cd_spread1(H[i], N[i])
}

real scalar cd_f(real scalar S, real scalar n, real scalar t, real scalar h, real scalar A)
{
    real scalar b, j, rest
    if (S <= 1e-10) return(0)
    b = (A - h*S)/t
    if (b <= 0) return(.)
    j = min((n, floor(S/b + 1e-12)))
    rest = (j < n ? S - j*b : 0)
    return(j*b^2 + max((rest, 0))^2)
}

void cd_groups_run(real scalar hhi, string scalar ns, string scalar ts, string scalar hs, string scalar as, string scalar ss)
{
    real rowvector n, t, h, A, U, S, idx, others, base, cnt
    real scalar K, k, r, lo, up, zl, zh, z, it, Sr, val, done, i
    n = strtoreal(tokens(ns)); t = strtoreal(tokens(ts)); h = strtoreal(tokens(hs)); A = strtoreal(tokens(as))
    K = cols(n)
    U = n:*A:/(t + n:*h)
    st_matrix("__cd_capacity", U)
    st_numscalar("__cd_lower", .); st_numscalar("__cd_upper", .)
    if (ss != "") {
        S = strtoreal(tokens(ss))
        if (abs(sum(S) - 1) > 1e-8) _error(198, "shares() must sum to one")
        if (any(S :> U :+ 1e-12)) {
            st_numscalar("__cd_feasible", 0); st_numscalar("__cd_reject", 1); return
        }
        lo = sum(S:^2:/n); up = 0
        for (k = 1; k <= K; k++) up = up + cd_f(S[k], n[k], t[k], h[k], A[k])
    }
    else {
        if (sum(U) < 1 - 1e-12) {
            st_numscalar("__cd_feasible", 0); st_numscalar("__cd_reject", 1); return
        }
        zl = 0; zh = 1
        for (it = 1; it <= 200; it++) {
            z = (zl + zh)/2
            if (sum(colmin((U \ n*z))) < 1) zl = z
            else zh = z
        }
        S = colmin((U \ n*zh)); lo = sum(S:^2:/n)
        up = -1
        for (r = 1; r <= K; r++) {
            others = select(1..K, (1..K) :!= r)
            cnt = J(1, cols(others), 0)
            done = 0
            while (!done) {
                S = J(1, K, 0)
                for (i = 1; i <= cols(others); i++) {
                    k = others[i]
                    S[k] = cnt[i]*A[k]/(t[k] + cnt[i]*h[k])
                }
                Sr = 1 - sum(S)
                if (Sr >= -1e-12 & Sr <= U[r] + 1e-12) {
                    S[r] = max((Sr, 0)); val = 0
                    for (k = 1; k <= K; k++) val = val + cd_f(S[k], n[k], t[k], h[k], A[k])
                    if (val > up) up = val
                }
                done = 1
                for (i = 1; i <= cols(others); i++) {
                    if (cnt[i] < n[others[i]]) {
                        cnt[i] = cnt[i] + 1; done = 0; break
                    }
                    cnt[i] = 0
                }
            }
        }
    }
    st_numscalar("__cd_feasible", 1)
    st_numscalar("__cd_lower", lo); st_numscalar("__cd_upper", up)
    st_numscalar("__cd_reject", (hhi < lo - 1e-12) | (hhi > up + 1e-12))
}
end
