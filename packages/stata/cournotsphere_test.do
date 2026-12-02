* Checks the Stata port against the Python results in packages/test_cases.csv.
* Run from the packages folder:  do stata/cournotsphere_test.do
clear all
adopath + "stata"
import delimited using "test_cases.csv", clear varnames(1) asdouble
cournotsphere floor hhi, elasticity(elasticity) costratio(cost_ratio) generate(f)
assert reldif(f_bound, x_bound) < 1e-8
assert reldif(f_reqelast, x_reqelast) < 1e-8
assert f_reject == x_reject
cournotsphere band hhi, price(price) quantity(quantity) n(n) clow(cost_low) chigh(cost_high) ///
    slope(slope) d(d) tolerance(tol) generate(b)
assert b_result == x_result
assert b_direction == x_direction
assert reldif(b_mingain, x_mingain) < 1e-6
assert reldif(b_maxgain, x_maxgain) < 1e-6
cournotsphere band hhi, price(price) quantity(quantity) n(n) clow(cost_low) chigh(cost_high) ///
    slope(slope) d(d) tolerance(tol) nohhi generate(b0)
assert b0_result == x_result_nohhi
cournotsphere gap hhi, quantity(quantity) n(n) slope(slope) d(d) generate(g)
assert reldif(g_gap, x_gap) < 1e-6
assert reldif(g_gapbound, x_gapbound) < 1e-8
display as result "cournotsphere (Stata): all " _N " test cases match"
