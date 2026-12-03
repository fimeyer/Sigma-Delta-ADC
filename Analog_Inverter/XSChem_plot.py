from spicelib import RawRead
import matplotlib.pyplot as plt

def ngspice_style(ax, xlabel, ylabel):
    ax.set_facecolor("black")
    ax.figure.set_facecolor("black")
    ax.grid(True, linestyle=":", color="white", alpha=0.7)
    ax.set_xlabel(xlabel, color="white")
    ax.set_ylabel(ylabel, color="white")
    ax.tick_params(colors="white")
    for s in ax.spines.values():
        s.set_color("white")
    leg = ax.legend(facecolor="black", edgecolor="white", loc="upper center")
    for t in leg.get_texts():
        t.set_color("white")

raw = RawRead("simulation/tb_inv_dc.raw")
sweep = raw.get_trace("v(v-sweep)").get_wave(0)

# Fenster 1: Vout
fig1, ax1 = plt.subplots(num="dc1: v(v_out)")
ax1.plot(sweep, raw.get_trace("v(v_out)").get_wave(0), color="red", label="v(v_out)")
ax1.set_xlim(0, 1.5); ax1.set_ylim(0, 1.6)
ngspice_style(ax1, "v-sweep  V", "V")

# Fenster 2: dVout/dVin
fig2, ax2 = plt.subplots(num="dc1: v(dvout)")
ax2.plot(sweep, raw.get_trace("v(dvout)").get_wave(0), color="red", label="v(dvout)")
ax2.set_xlim(0, 1.5)
ngspice_style(ax2, "v-sweep  V", "V")

raw = RawRead("simulation/tb_inv_tran.raw")
t = abs(raw.get_trace("time").get_wave(0) * 1e9)   # s -> ns
vin = raw.get_trace("v(v_in)").get_wave(0)
vout = raw.get_trace("v(v_out)").get_wave(0)

fig, ax = plt.subplots(num="tran1")
ax.plot(t, vout, color="red", label="v(v_out)")
ax.plot(t, vin, color="blue", label="v(v_in)")
ax.set_xlim(0, 20)
ax.set_ylim(-0.2, 1.6)
ngspice_style(ax, "time   ns", "V")

plt.show()