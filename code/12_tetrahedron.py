"""Four firms: the HHI spheres inside the share tetrahedron (Figure in Section 2).

With four firms the shares lie in a regular tetrahedron, which is three-dimensional, and the
divisions of sales with a given HHI form an ordinary sphere around the point of equal shares.
Embedding: x = sum_i s_i v_i with v_i the four vertices below, so that s_i = (1 + v_i.x)/4 and
|x| = 2 sqrt(H - 1/4).  The sphere is inside the tetrahedron when H < 1/3 (Proposition 2);
for larger H the faces cut it along circles, and at H = 1/2 the pieces meet at the midpoints
of the edges.  The programme checks these facts numerically before drawing.

Redrawn from an earlier sketch in 0_GPT_Playground/01_geometry/plot_simplex_hhi.py, with the
cuts drawn exactly.  Output: paper/figures/fig_tetrahedron.pdf (surfaces rasterized to keep the file small).
"""
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
V = np.array([[1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1]], float)


def shares(x):
    return (1 + x @ V.T) / 4


# --- checks of the embedding -------------------------------------------------
rng = np.random.default_rng(0)
s = rng.dirichlet(np.ones(4), 20000)
x = s @ V
assert np.allclose(shares(x), s)
assert np.allclose(np.linalg.norm(x, axis=1), 2 * np.sqrt((s ** 2).sum(1) - 0.25))
u = rng.normal(size=(200000, 3)); u /= np.linalg.norm(u, axis=1, keepdims=True)
for H in (0.28, 0.30, 0.33):                       # inside when H < 1/3
    assert shares(2 * np.sqrt(H - 0.25) * u).min() > 0
assert shares(2 * np.sqrt(0.34 - 0.25) * u).min() < 0   # cut when H > 1/3

SHELLS = [(0.28, "#1b7f79"), (0.36, "#c8641b"), (0.50, "#5b3f99")]
INK, MUTED = "#1f2a36", "#8a94a0"

fig = plt.figure(figsize=(6.2, 5.6))
ax = fig.add_subplot(111, projection="3d")
ax.add_collection3d(Poly3DCollection([V[[a, b, c]] for a, b, c in
                                      [(0, 1, 2), (0, 1, 3), (0, 2, 3), (1, 2, 3)]],
                                     facecolor="#9fb3c8", alpha=0.05, edgecolor="none"))
for i in range(4):
    for j in range(i + 1, 4):
        ax.plot(*np.c_[V[i], V[j]], color=INK, lw=1.1)

th, ph = np.meshgrid(np.linspace(0, 2 * np.pi, 721), np.linspace(0, np.pi, 361))
unit = np.stack([np.sin(ph) * np.cos(th), np.sin(ph) * np.sin(th), np.cos(ph)], -1)
t = np.linspace(0, 2 * np.pi, 2001)
for H, col in SHELLS:
    r = 2 * np.sqrt(H - 0.25)
    xyz = r * unit
    ok = shares(xyz.reshape(-1, 3)).min(1).reshape(th.shape) >= 0
    xyz = np.where(ok[..., None], xyz, np.nan)
    ax.plot_surface(xyz[..., 0], xyz[..., 1], xyz[..., 2], rstride=2, cstride=2, color=col,
                    alpha=0.22, linewidth=0, antialiased=False, shade=False, rasterized=True)
    for k in range(0, th.shape[0], 30):            # a few parallels and meridians
        ax.plot(xyz[k, :, 0], xyz[k, :, 1], xyz[k, :, 2], color=col, lw=0.35, alpha=0.7)
    for k in range(0, th.shape[1], 60):
        ax.plot(xyz[:, k, 0], xyz[:, k, 1], xyz[:, k, 2], color=col, lw=0.35, alpha=0.7)
    if r ** 2 > 1 / 3 + 1e-12:                       # exact cuts: circles on the faces s_i = 0
        rho = np.sqrt(r ** 2 - 1 / 3)
        for i in range(4):
            n = V[i] / np.sqrt(3)
            e1 = np.cross(n, [1, 0, 0.3]); e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
            c = -V[i] / 3 + rho * (np.outer(np.cos(t), e1) + np.outer(np.sin(t), e2))
            assert np.allclose(shares(c)[:, i], 0) and np.allclose(np.linalg.norm(c, axis=1), r)
            c[shares(c).min(1) < -1e-9] = np.nan
            ax.plot(c[:, 0], c[:, 1], c[:, 2], color=col, lw=1.3)

ax.scatter([0], [0], [0], s=14, color=INK, depthshade=False)
for i, v in enumerate(V, 1):
    ax.text(*(1.13 * v), rf"$s_{i}=1$", color=INK, ha="center", va="center", fontsize=13)
ax.legend(handles=[Line2D([0], [0], color=c, lw=2.5, label=rf"$H={h:.2f}$") for h, c in SHELLS],
          frameon=False, loc="upper left", fontsize=13)
ax.set_xlim(-1, 1); ax.set_ylim(-1, 1); ax.set_zlim(-1, 1)
ax.set_box_aspect((1, 1, 1)); ax.view_init(elev=14, azim=24); ax.set_axis_off()
fig.subplots_adjust(0, 0, 1, 1)
fig.savefig(os.path.join(ROOT, "paper", "figures", "fig_tetrahedron.pdf"), dpi=400)
print("checks passed; wrote paper/figures/fig_tetrahedron.pdf")
