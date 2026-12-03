"""The cost-dispersion test for one four-trader market, drawn two ways (figure in Section 7).

Illustrative values close to the medians of the maize sample: four traders, an HHI of 0.40,
a demand elasticity of 2.5, and marginal costs that differ by at most 15% of the price.
Under Cournot with constant marginal costs, (c_j - c_i)/P = (s_i - s_j)/elasticity, so the
cost bound allows no two shares to be more than W = 2.5 x 0.15 = 0.375 apart.

Panel (a): two divisions of the market with the same HHI, on a line.  The first is an
arbitrary one; the second is the division in which the widest gap between two shares is as
small as the HHI allows, 2 sqrt((H - 1/n)/n) (Proposition "Costs in a band at an unknown
level").  Panel (b): the same comparison in the share tetrahedron.  Divisions with the given
HHI form a sphere of radius sqrt(H - 1/4) around equal shares (distances measured in shares);
the divisions in which no two shares differ by more than W form a solid with twelve faces,
one for each ordered pair of traders, whose farthest vertices are at distance W.  Cournot is
consistent with the data only if the sphere meets the solid.

The programme checks these facts numerically before drawing.
Output: paper/figures/fig_maize_geometry.pdf (surfaces rasterized to keep the file small).
"""
import os
import itertools
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, FancyArrowPatch
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from scipy.spatial import ConvexHull, HalfspaceIntersection

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
N, ETA, WCOST = 4, 2.5, 0.15
W = ETA * WCOST                                   # widest share gap the cost bound allows
S0 = np.array([0.58, 0.20, 0.13, 0.09])           # an arbitrary division
H = float((S0 ** 2).sum())                        # 0.4014, "0.40" in the text
GAP = 2 * np.sqrt((H - 1 / N) / N)                # smallest possible widest gap given H
S1 = np.array([0.25 + GAP / 2] * 2 + [0.25 - GAP / 2] * 2)
RADIUS = np.sqrt(H - 1 / N)                       # of the HHI sphere, in shares

# --- checks -------------------------------------------------------------------
assert abs(S1.sum() - 1) < 1e-12 and abs((S1 ** 2).sum() - H) < 1e-12 and S1.min() > 0
assert abs(GAP - RADIUS) < 1e-12                  # with four traders the two coincide
rng = np.random.default_rng(0)                    # no division with this HHI has a smaller range
e = np.linalg.qr(np.c_[np.ones(4), rng.normal(size=(4, 3))])[0][:, 1:]   # basis of sum = 0
u = rng.normal(size=(400000, 3)); u /= np.linalg.norm(u, axis=1, keepdims=True)
s = 0.25 + RADIUS * u @ e.T
assert np.allclose((s ** 2).sum(1), H)
rng_s = s.max(1) - s.min(1)
assert rng_s.min() >= GAP - 1e-9 and rng_s.min() < GAP + 2e-3
assert GAP > W                                    # so Cournot is rejected at these values
# the solid {s : sum = 1, s >= 0, |s_i - s_j| <= W}: twelve faces from the pairs, and four small
# ones where a trader's share reaches zero
V = np.array([[1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1]], float) / 2   # distances in shares


def shares(x):
    return 0.25 + x @ V.T


CONS = [V[i] - V[j] for i in range(4) for j in range(4) if i != j]      # s_i - s_j <= W
half = [np.r_[a, -W] for a in CONS] + [np.r_[-V[i], -0.25] for i in range(4)]
P = HalfspaceIntersection(np.array(half), np.zeros(3)).intersections
P = P[np.unique(np.round(P, 9), axis=0, return_index=True)[1]]
verts = shares(P)
assert np.allclose(verts.sum(1), 1) and verts.min() > -1e-12
assert (verts.max(1) - verts.min(1)).max() < W + 1e-9
dist = np.linalg.norm(verts - 0.25, axis=1)
assert np.allclose(np.linalg.norm(P, axis=1), dist)
ties = np.array([0.25 + W / 2 * np.array(p) for p in set(itertools.permutations((1, 1, -1, -1)))])
assert all(np.abs(verts - t).sum(1).min() < 1e-9 for t in ties)   # the tie points are vertices
assert abs(dist.max() - W) < 1e-9 and dist.max() < RADIUS       # the sphere misses the solid
print(f"H = {H:.4f}; widest gap allowed by costs W = {W:.3f}; smallest widest gap given H = {GAP:.4f}")
print(f"required cost difference: {100 * (S0.max() - S0.min()) / ETA:.1f}% of price for the first "
      f"division, {100 * GAP / ETA:.1f}% at the least")
print(f"sphere radius {RADIUS:.4f}; farthest vertices of the solid {dist.max():.4f}")

INK, MUTED = "#1f2a36", "#8a94a0"
BLUE, GREEN, RED, BAND = "#2f5da8", "#3e9c6b", "#c8453b", "#c8641b"

fig = plt.figure(figsize=(9.0, 4.3))

# --- panel (a): two divisions with the same HHI ---------------------------------
ax = fig.add_axes((0.02, 0.02, 0.43, 0.88))
ax.set_xlim(-0.04, 0.70); ax.set_ylim(-0.45, 3.05); ax.axis("off")
fig.text(0.03, 0.945, "(a) Two divisions with an HHI of 0.40", fontsize=12, color=INK, ha="left")
rows = [(1.95, S0, "An arbitrary division"),
        (0.25, S1, "Smallest widest gap")]
for y, sh, lab in rows:
    lo = min(sh.min(), 0.25 - W / 2) if sh is S1 else sh.max() - W
    lo = sh.min() if sh is S1 else lo
    ax.add_patch(Rectangle((lo, y - 0.2), W, 0.4, facecolor=BAND, alpha=0.13, edgecolor="none"))
    for xx in (lo, lo + W):
        ax.plot([xx, xx], [y - 0.2, y + 0.2], color=BAND, lw=1.0, ls=(0, (4, 3)))
    ax.plot([0, 0.66], [y, y], color=INK, lw=1.0)
    for tck in np.arange(0, 0.61, 0.1):
        ax.plot([tck, tck], [y - 0.04, y + 0.04], color=INK, lw=0.8)
        ax.text(tck, y - 0.27, f"{100 * tck:.0f}%", ha="center", va="top", fontsize=8.5, color=MUTED)
    order = np.argsort(-sh)
    used = {}
    for rank, i in enumerate(order):
        k = used.get(round(sh[i], 6), 0); used[round(sh[i], 6)] = k + 1
        ax.scatter([sh[i]], [y + 0.16 * k], s=150, color=BLUE, zorder=5, edgecolor="white", lw=1.0)
        ax.text(sh[i], y + 0.16 * k, str(rank + 1), color="white", fontsize=8.5, ha="center",
                va="center", zorder=6, fontweight="bold")
    gap = sh.max() - sh.min()
    ax.add_patch(FancyArrowPatch((sh.min(), y + 0.47), (sh.max(), y + 0.47), arrowstyle="<->",
                                 mutation_scale=10, color=RED, lw=1.2))
    ax.text((sh.min() + sh.max()) / 2, y + 0.53,
            f"widest gap {100 * gap:.1f} points: costs differ by {100 * gap / ETA:.1f}%",
            ha="center", va="bottom", fontsize=9.5, color=RED)
    ax.text(-0.02, y + 0.86, lab + ": " + ", ".join(f"{100 * v:.1f}" for v in sh[order]).replace(".0", ""),
            ha="left", va="bottom", fontsize=10, color=INK)
ax.text(-0.02, -0.3, "Shaded: the widest gap that costs allow, 37.5 points",
        ha="left", va="top", fontsize=9.5, color=BAND)

# --- panel (b): the sphere and the solid in the share tetrahedron -----------------
assert np.allclose(shares((s - 0.25) @ V), s)
assert np.allclose(np.linalg.norm((s - 0.25) @ V, axis=1), RADIUS)
ax3 = fig.add_axes((0.48, -0.12, 0.54, 1.10), projection="3d", computed_zorder=False)
ELEV, AZIM = 14, 24
CAM = np.array([np.cos(np.radians(ELEV)) * np.cos(np.radians(AZIM)),
                np.cos(np.radians(ELEV)) * np.sin(np.radians(AZIM)), np.sin(np.radians(ELEV))])
for i in range(4):                                      # edges nearer the viewer are drawn on top
    for j in range(i + 1, 4):
        ax3.plot(*np.c_[V[i], V[j]], color=INK, lw=1.0, zorder=7 if (V[i] + V[j]) @ CAM > 0 else 1)
hull = ConvexHull(P)
ax3.add_collection3d(Poly3DCollection([P[sx] for sx in hull.simplices], facecolor=GREEN,
                                      edgecolor="none", alpha=0.8, rasterized=True, zorder=2))
A = np.array(half)                                       # edges: two vertices sharing two faces
tight = np.abs(P @ A[:, :3].T + A[:, 3]) < 1e-9
for a, b in itertools.combinations(range(len(P)), 2):
    both = tight[a] & tight[b]
    if both.sum() >= 2 and (A[both, :3] @ CAM > 0).any():   # edges of faces turned to the viewer
        ax3.plot(*np.c_[P[a], P[b]], color="white", lw=0.9, zorder=4)
th, ph = np.meshgrid(np.linspace(0, 2 * np.pi, 361), np.linspace(0, np.pi, 181))
unit = np.stack([np.sin(ph) * np.cos(th), np.sin(ph) * np.sin(th), np.cos(ph)], -1)
xyz = RADIUS * unit
ok = shares(xyz.reshape(-1, 3)).min(1).reshape(th.shape) >= 0
xyz = np.where(ok[..., None], xyz, np.nan)
ax3.plot_surface(xyz[..., 0], xyz[..., 1], xyz[..., 2], rstride=4, cstride=4, color=BLUE, alpha=0.10,
                 linewidth=0, edgecolor="none", antialiased=True, shade=False, rasterized=True, zorder=5)
for k in range(0, th.shape[0], 30):
    ax3.plot(xyz[k, :, 0], xyz[k, :, 1], xyz[k, :, 2], color=BLUE, lw=0.4, alpha=0.6, zorder=6)
for k in range(0, th.shape[1], 60):
    ax3.plot(xyz[:, k, 0], xyz[:, k, 1], xyz[:, k, 2], color=BLUE, lw=0.4, alpha=0.6, zorder=6)
tt = np.linspace(0, 2 * np.pi, 1201)                      # cuts by the faces s_i = 0
rho = np.sqrt(RADIUS ** 2 - 1 / 12)
for i in range(4):
    nrm = V[i] / np.linalg.norm(V[i])
    e1 = np.cross(nrm, [1, 0, 0.3]); e1 /= np.linalg.norm(e1); e2 = np.cross(nrm, e1)
    c = -nrm / np.sqrt(12) + rho * (np.outer(np.cos(tt), e1) + np.outer(np.sin(tt), e2))
    assert np.allclose(shares(c)[:, i], 0) and np.allclose(np.linalg.norm(c, axis=1), RADIUS)
    c[shares(c).min(1) < -1e-9] = np.nan
    ax3.plot(c[:, 0], c[:, 1], c[:, 2], color=BLUE, lw=1.1, zorder=6)
for p in set(itertools.permutations((1, 1, -1, -1))):       # where the sphere comes closest
    q = (RADIUS / 2 * np.array(p)) @ V
    ax3.scatter(*q, s=22, color=RED, depthshade=False, zorder=10, alpha=1.0 if q @ CAM > 0 else 0.35)
ax3.scatter(*((S0 - 0.25) @ V), s=26, color=INK, depthshade=False, zorder=10)
for i, v in enumerate(V, 1):
    ax3.text(*(1.12 * v), rf"$s_{i}=1$", color=INK, ha="center", va="center", fontsize=11)
L = 0.5
ax3.set_xlim(-L, L); ax3.set_ylim(-L, L); ax3.set_zlim(-L, L)
ax3.set_box_aspect((1, 1, 1)); ax3.view_init(elev=ELEV, azim=AZIM); ax3.set_axis_off()
fig.text(0.52, 0.945, "(b) The same test in the share tetrahedron", fontsize=12, color=INK, ha="left")
fig.savefig(os.path.join(ROOT, "paper", "figures", "fig_maize_geometry.pdf"), dpi=400)
print("checks passed; wrote paper/figures/fig_maize_geometry.pdf")
