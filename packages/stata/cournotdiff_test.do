* Checks the Stata port of the differentiated tests against Python.
* Run from the packages folder:  do stata/cournotdiff_test.do
clear all
adopath + "stata"
import delimited using "test_cases_differentiated.csv", clear varnames(1) asdouble
cournotdiff spread hhi, n(n) generate(s)
assert reldif(s_spread, x_spread) < 1e-8
cournotdiff conduct hhi, meanmarkdown(mean_markdown) psi(psi) n(n) abound(a_bound) generate(c)
assert reldif(c_y, x_y) < 1e-8
assert reldif(c_a, x_a) < 1e-8
assert reldif(c_minspread, x_minspread) < 1e-8
assert c_abovebound == x_above
cournotdiff revenue hhi, owners(n) sigma(sigma) epsilon(epsilon) costratio(cost_ratio) generate(r)
assert reldif(r_cap, x_cap) < 1e-8
assert (missing(r_ceiling) & missing(x_ceiling)) | reldif(r_ceiling, x_ceiling) < 1e-8
assert r_reject == x_reject
* Four-brand example in the paper
cournotdiff groups, hhi(0.30) n(2 2) t(3 3) h(.5 .5) a(1.2 1.2)
assert reldif(r(upper), 133/450) < 1e-9 & r(reject) == 1
cournotdiff groups, hhi(0.29) n(2 2) t(3 3) h(.5 .5) a(1.2 1.2) shares(.59 .41)
assert reldif(r(upper), .29027777777777775) < 1e-9 & r(reject) == 0
display as result "cournotdiff (Stata): all " _N " test cases and the four-brand example match"
