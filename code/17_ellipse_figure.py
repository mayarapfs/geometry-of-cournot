"""Figure for Appendix H: the HHI sphere in shares becomes an ellipse in implied marginal costs.

Four brands in two pairs (eq. brands, Q = 1): Cournot implies marginal costs
    c_i = 2.20 - 3 s_i - 0.5 S_k,   i.e.  c = a - M s,  M = 3 I + 0.5 (same-pair ones),
and the cost floor is c_i >= 1. The figure fixes H = 0.28 and the slice where pair 1 splits
its sales equally (s1 = s2). Orthonormal share coordinates around equal shares:
    X = (s1 + s2 - s3 - s4)/2   (between pairs),   W = (s3 - s4)/sqrt(2)   (within pair 2),
so H - 1/4 = X^2 + W^2: the slice of the HHI sphere is a circle.
M scales between-pair deviations by 4 and within-pair deviations by 3, so in the matching
cost coordinates
    U_b = (c3 + c4 - c1 - c2)/2 = 4X,   U_w = (c4 - c3)/sqrt(2) = 3W
the circle becomes an ellipse with semi-axes 4r and 3r, while the cost floor becomes
    U_b <= 0.40  and  |U_w|/sqrt(2) <= 0.20 + U_b/2,
the set {every c_i >= 1}, which treats all four brands alike.
Output: paper/figures/fig_ellipse.pdf
"""
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
FIG = ROOT / "paper" / "figures"
plt.rcParams.update({"font.family": "STIXGeneral", "mathtext.fontset": "stix", "font.size": 11})

H, FLOOR = 0.28, 1.00
r = np.sqrt(H - 0.25)
same = np.kron(np.eye(2), np.ones((2, 2)))
M = 3 * np.eye(4) + 0.5 * same
a = 2.20
u = np.full(4, .25)
assert np.allclose(a - M @ u, 1.20)
eb = np.array([1, 1, -1, -1]) / 2
ew = np.array([0, 0, 1, -1]) / np.sqrt(2)
assert np.allclose(M @ eb, 4 * eb) and np.allclose(M @ ew, 3 * ew)

t = np.linspace(0, 2 * np.pi, 20001)
X, W = r * np.cos(t), r * np.sin(t)
s = u[:, None] + X * eb[:, None] + W * ew[:, None]
c = a - M @ s
assert np.allclose((s ** 2).sum(0), H)
ok = np.all(c >= FLOOR - 1e-12, axis=0) & np.all(s >= 0, axis=0)
Ub, Uw = (c[2] + c[3] - c[0] - c[1]) / 2, (c[3] - c[2]) / np.sqrt(2)
assert np.allclose(Ub, 4 * X) and np.allclose(Uw, 3 * W)
print("compatible points:", int(ok.sum()))
S1 = (s[0] + s[1])[ok]
print("pair-1 share on compatible arcs: %.4f to %.4f" % (S1.min(), S1.max()))
i = np.argmax(np.where(ok, s[0] + s[1], -1))
print("example compatible shares:", np.round(s[:, i], 4), "costs:", np.round(c[:, i], 4))

# cost-floor region (triangle) in cost coordinates; in share coordinates divide by (4, 3)
tri_c = np.array([[0.40, 0.40 * np.sqrt(2)], [0.40, -0.40 * np.sqrt(2)], [-0.40, 0.0]])
tri_s = tri_c / np.array([4, 3])


def panel(ax, x, y, tri, title, xl, yl, lim):
    ax.fill(tri[:, 0], tri[:, 1], color="#c0392b", alpha=0.12, lw=0)
    ax.plot(*np.r_[tri, tri[:1]].T, color="#c0392b", lw=1.2)
    ax.plot(x, y, color="#1f4e9c", lw=1.8)
    ax.plot(np.where(ok, x, np.nan), np.where(ok, y, np.nan), color="black", lw=3.4,
            solid_capstyle="butt")
    ax.plot(0, 0, "o", color="black", ms=3)
    ax.axhline(0, color="0.8", lw=0.6, zorder=0); ax.axvline(0, color="0.8", lw=0.6, zorder=0)
    ax.set_title(title, fontsize=11.5, fontweight="bold")
    ax.set_xlabel(xl); ax.set_ylabel(yl)
    ax.set_xlim(-lim[0], lim[0]); ax.set_ylim(-lim[1], lim[1]); ax.set_aspect("equal")
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)


fig, axes = plt.subplots(1, 2, figsize=(9.4, 4.3))
panel(axes[0], X, W, tri_s, "A. Shares: the HHI is a circle",
      r"Between pairs: $(s_1+s_2-s_3-s_4)/2$", r"Within pair 2: $(s_3-s_4)/\sqrt{2}$", (0.22, 0.20))
panel(axes[1], Ub, Uw, tri_c, "B. Implied costs: the HHI is an ellipse",
      r"Between pairs: $(c_3+c_4-c_1-c_2)/2$ (\$)", r"Within pair 2: $(c_4-c_3)/\sqrt{2}$ (\$)",
      (0.80, 0.66))
# annotations: what each curve is, and how far the cost map stretches each axis
A, B = axes
kw = dict(color="0.35", lw=0.9, ls=(0, (3, 2)))
A.plot([-r, 0], [0, 0], **kw); A.plot([0, 0], [0, r], **kw)
A.text(-0.137, 0.006, "$r$", ha="center", va="bottom", fontsize=10.5, color="0.2")
A.text(-0.006, 0.135, "$r$", ha="right", va="center", fontsize=10.5, color="0.2")
B.plot([-4 * r, 0], [0, 0], **kw); B.plot([0, 0], [0, 3 * r], **kw)
B.text(-0.55, 0.02, "$4r$", ha="center", va="bottom", fontsize=10.5, color="0.2")
B.text(-0.02, 0.41, "$3r$", ha="right", va="center", fontsize=10.5, color="0.2")
A.text(-0.205, 0.19, "HHI = 0.28", color="#1f4e9c", fontsize=10)
B.text(-0.78, 0.62, "HHI = 0.28", color="#1f4e9c", fontsize=10)
A.text(0.045, -0.03, "every cost\nat least \\$1", color="#c0392b", fontsize=9.5, ha="center", va="top")
B.text(0.18, -0.12, "every cost\nat least \\$1", color="#c0392b", fontsize=9.5, ha="center", va="top")
for ax, (x0, y0), (tx, ty) in [(A, (X[ok][0], W[ok][0]), (0.135, 0.195)), (B, (Ub[ok][0], Uw[ok][0]), (0.50, 0.63))]:
    ax.annotate("both hold", xy=(x0, y0), xytext=(tx, ty), fontsize=9.5,
                arrowprops=dict(arrowstyle="-", color="black", lw=.6))
fig.tight_layout()
FIG.mkdir(parents=True, exist_ok=True)
fig.savefig(FIG / "fig_ellipse.pdf")
print("wrote", FIG / "fig_ellipse.pdf")
