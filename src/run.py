
import getpass
import os
import shutil
import tomllib
import json
from pathlib import Path, PurePosixPath
import subprocess
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import sys
import argparse

BASE_DIR = Path(__file__).resolve().parent
PROJ_DIR = BASE_DIR.parent
TOML_PATH = Path(__file__).with_name("config.toml")
MATLAB_DIR = BASE_DIR / "Matlab"
RESULTS_DIR = PROJ_DIR / "results"
JSON_PATH = MATLAB_DIR / "config.json"
SPICE_PARAMS_DIR = BASE_DIR / "spice" / "common"

TB_DIR = BASE_DIR / "spice" / "tb"
NETLIST_DIR = TB_DIR / "simulations"
DOCKER_PROJ_DIR = PurePosixPath("/foss/designs") / PROJ_DIR.name

DEFINED_MODES = {"nominal", "smoke", "extended", "dr-sweep"}



def load_config(models, mode):
    with TOML_PATH.open("rb") as f:
        config = tomllib.load(f)

    # adjust input frequency slightly to get coherent sample window
    f = config["sim"]["input"]["f"]
    fs = config["sim"]["settings"]["fs"]
    # adjust for chosen analysis mode (smoke or nominal)
    if mode not in DEFINED_MODES:
        sys.exit(f"{mode} not defined")

    if mode in {"nominal", "smoke", "extended"}:
        n_fft = 2**config["analysis"][mode]["n_fft_exp"]
        n_settle = config["analysis"][mode]["n_settle"]
    elif mode == "dr-sweep":
        sys.exit(f"{mode} not implemented yet")

    cycles = f/fs*n_fft
    # set number of cycles to nearest uneven number
    if int(cycles) % 2 == 1:
        cycles = int(cycles)
    else:
        cycles = int(cycles) + 1

    # adjust f to chosen number of cycles
    f = cycles*fs/n_fft
    config["sim"]["input"]["f"] = f
    config["analysis"]["settings"]["n"] = n_fft
    config["analysis"]["settings"]["n_settle"] = n_settle
    config["analysis"]["settings"]["cycles"] = cycles

    tstop = 1/fs *(n_fft + n_settle - 1)
    config["sim"]["matlab"] = {"tstop": tstop}

    # spice models sample not on clk edge and need one more clk cycle to get 
    # the same amount of data points 
    sample_point = config["sim"]["spice"]["sample_point"]
    config["sim"]["spice"]["tstop"] = tstop + 1/fs
    config["sim"]["spice"]["tstep"] = 1/fs
    config["sim"]["spice"]["lin_tstart"] = sample_point/fs
    config["sim"]["spice"]["lin_tstop"] = tstop + sample_point/fs
    config["sim"]["spice"]["lin_tstep"] = 1/fs


    # only write selected matlab models to json
    config_models = config["model"]

    matlab_models = {}
    spice_models = {}

    # if no models specified take all models
    if models in ("all", ["all"]):
        models = list(config_models)

    for model in models:
        if model not in config_models:
            print(f"{model} is not listed in config")
            continue

        entry = config_models[model]
        if entry["engine"] == "matlab":
            matlab_models[model] = entry
        elif entry["engine"] == "spice":
            spice_models[model] = entry

    config["run"] = {"mode": mode, "matlab": list(matlab_models), "spice": list(spice_models)}
    
    print("=======Selected Matlab Models:=======")
    if len(matlab_models) == 0:
        print("No Matlab model selected for simulation \n")
    else:
        print(*matlab_models, sep="\n")
        print("")


        matlab_config =  {**config, "model": matlab_models}
        with JSON_PATH.open("w", encoding="utf-8") as f:
            json.dump(matlab_config, f, indent=2, default=str)

    print("======Selected Spice Modells======")
    if len(spice_models) == 0:
        print("No spice models selected")
    else:
        print(*spice_models, sep="\n")
        print("")
    
    return config


def gen_spice_params(config):

    # Simulation parameters
    lines = ["*Boundary Settings"]
    lines.extend(f".param {name.lower()} = {value}" for name, value in config["sim"]["settings"].items())

    lines.append("\n * Input signal Parameter")
    lines.extend(f".param {name.lower()} = {value}" for name, value in config["sim"]["input"].items())

    lines.append("\n * Capacitor values")
    lines.extend(f".param {name.lower()} = {value}" for name, value in config["sim"]["capacitors"].items())

    lines.append("\n * Simulation Time Settings")
    lines.extend(f".csparam {name.lower()} = {value}" for name, value in config["sim"]["spice"].items())
    (SPICE_PARAMS_DIR/"params.inc").write_text("\n".join(lines) + "\n", encoding="utf-8")

    # generate ideal model parameters files
    for module, params in config["spice_ideal"].items():
        lines = [f".param {name.lower()}={val}" for name, val in params.items()]
        (SPICE_PARAMS_DIR/f"ideal_{module}.inc").write_text("\n".join(lines) + "\n", encoding="utf-8")


    # generate real model parameter files
    for module, params in config["spice_real"].items():
        lines = [f".param {name.lower()}={val}" for name, val in params.items()]
        (SPICE_PARAMS_DIR/f"real_{module}.inc").write_text("\n".join(lines) + "\n", encoding="utf-8")
    return

# calculate total harmonic distortion power based on 
# fft size N
# signal bin k
# number of harmonics to include : n_harmonic
# number of bins left and right of harmonic to include : span
# exclude dc and signal bin with exclude_mask
def calc_harmonic_power(N, k, exclude_mask, n_harmonic, span, amp):
    thdp = 0 # total harmonic distortion power
    mask = np.zeros(amp.size, dtype=bool)
    for i in range(2, n_harmonic+1):
        k_harmonic = abs(i*k - round(i*k/N)*N)
        mask[max(k_harmonic-span, 0):k_harmonic + span + 1] = True

    if np.array_equal(mask, exclude_mask):
        print("ERROR MASK AND EXLUDE MASK ARE EQUAL")
    mask[exclude_mask] = False
    thdp = np.sum(amp[mask]**2)
    
    return thdp


def calc_fft(config):
    time_data = {}
    freq_data = {}
    models = {}

    fs = config["sim"]["settings"]["fs"]
    A = config["sim"]["input"]["A"]
    vcm = config["sim"]["settings"]["vcm"]
    n_settle = config["analysis"]["settings"]["n_settle"]

    simulated = config["run"]["matlab"] + config["run"]["spice"]
    models = {key: config["model"][key] for key in simulated}

    N = config["analysis"]["settings"].get("n") # number of bins

    # read in csv for all active models with message for missing ones
    for key, model in models.items():
        try:
            engine = model["engine"]
        except KeyError:
            sys.exit("Engine Parameter missing for model: {key}")

        if engine== "matlab":
            file = RESULTS_DIR / f"mat_{model["name"]}.csv"
        elif engine == "spice":
            file = RESULTS_DIR / f"spice_{model["name"]}.csv"
        
        if not file.is_file():
            print(f"{file.name} is missing")
            continue

        sep = r"\s+" if engine == "spice" else ","
        time_data[key] = pd.read_csv(file, sep=sep)

        # ensure that the data points have exactly N measurement points
        # matlab/spice might use variable step size => set to fix step size
        t= time_data[key]["time"][n_settle:]
        if t.size != N:
            sys.exit(f"Error:{t.size} measurement points but needs {N}. Check Step Size in simulator")

    
        # TODO fft for each csv input 
        v = time_data[key]["v"][n_settle:].to_numpy() - vcm

        window = (config["analysis"]["settings"].get("window") or "").strip().lower()

        if window in ("hann", "hanning"):
            w = np.hanning(v.size)
        elif window == "":
            w = np.ones(v.size)   # rect window is equal to no window
        else:
            sys.exit(f"Window '{window}' is not implemented")

        V = np.fft.rfft(v * w)
        # normalizing amp to Full scale range of A and remove redundant half
        amp = 2 * np.abs(V) / w.sum() / A 
        # np.log10(0) returns -inf => set value to a low value as in lec-04 slide 9
        ampdB = np.maximum(20*np.log10(amp),-150) # 

        amp[0] /= 2             # dc bin and bin at fs/2 are not doubled
        if v.size % 2 == 0:
            amp[-1] /= 2

        freq = np.fft.rfftfreq(v.size, d=1/fs)

        freq_data[key] = {"f": freq, "amp": amp, "ampdB": ampdB}

    return time_data, freq_data

# config: analysis settings of config only 
def calc_metrics(mode, analysis, sim, freq_data):
    metrics = {}

    sig_bin = analysis["cycles"]
    span = analysis["signal_bins"]
    dc_bins = analysis["dc_bins"]
    n_harm = analysis["harmonics"]
    n_fft = analysis["n"]
    fb = sim["fb"]
    fs = sim["fs"]

    fb_bin = int(fb*n_fft/fs)

    sig = slice(sig_bin - span, sig_bin + span + 1)
    exclude_mask = np.zeros(n_fft // 2 + 1, dtype=bool)

    # exclude DC bins
    exclude_mask[0:dc_bins] = True

    # exclude all signal bins
    exclude_mask[sig] = True

    # exclude everything above fb
    exclude_mask[fb_bin + 1:] = True

    for model, data in freq_data.items():
        amp = data["amp"]

        thdp = calc_harmonic_power(n_fft, sig_bin, exclude_mask, n_harm, span, amp)

        sndr = 10*np.log10(np.sum(amp[sig]**2)/np.sum(amp[~exclude_mask]**2))
        snr = 10*np.log10(np.sum(amp[sig]**2)/(np.sum(amp[~exclude_mask]**2)- thdp))
        enob = (sndr - 1.76)/6.02
        thd = 10*np.log10(thdp/np.sum(amp[sig]**2))
        sfdr = 10*np.log10(amp[sig_bin]**2/max(amp[~exclude_mask]**2))

        metrics[model] = {"Mode": mode, "SNDR": sndr, "SNR": snr, "ENOB": enob, "THD": thd, "SFDR": sfdr}
    return metrics


def generate_metrics_csv(metrics, path= RESULTS_DIR / "metrics.csv"):
    df = pd.DataFrame(metrics)
    df.to_csv(path, index_label="metric", float_format="%.2f")
    return

def update_metrics_csv(metrics, path= RESULTS_DIR / "metrics.csv"):
    df = pd.DataFrame(metrics)

    if path.exists():
        old = pd.read_csv(path, index_col="metric")
        order = list(old.columns) + [c for c in df.columns if c not in old.columns]
        old = old.drop(columns=df.columns, errors="ignore")
        df = pd.concat([old, df], axis=1)[order]

    df.to_csv(path, index_label="metric", float_format="%.2f")

def gen_plots(time_data, freq_data, cfg):
    vdd = cfg["sim"]["settings"]["vdd"]
    n_fft = cfg["analysis"]["settings"]["n"]
    fb = cfg["sim"]["settings"]["fb"]
    fs = cfg["sim"]["settings"]["fs"]
    fin = config["sim"]["input"]["f"]
    v_start = cfg["analysis"]["settings"]["n_settle"]
    v_end = round(1/fin *fs/2) + v_start

    for key in time_data:
        t = time_data[key]["time"]
        x = time_data[key]["x"]
        y1 = time_data[key]["y1"]
        y2 = time_data[key]["y2"]
        v = time_data[key]["v"]

        f = freq_data[key]["f"]
        ampdB = freq_data[key]["ampdB"]
        # time data plots
        fig, ax = plt.subplots(nrows=3, ncols=1, figsize=(10, 8))

        # =============== Input signal ===============
        ax[0].set_title("Input Signal")
        ax[0].plot(t, x, label="Input signal")
        ax[0].plot(t, reconstruct_input_signal(v), "--",  label="Reconstructed from PDM")
        ax[0].legend()

        # ===============PDM Signal ===============
        ax[1].set_title("PDM Signal over 1 cycle")
        ax[1].plot(t[v_start:v_end], v[v_start:v_end], label="PDM Output")
        ax[1].plot(t[v_start:v_end], x[v_start:v_end], label="Input signal")
        ax[1].set_xlim(t[v_start], t[v_end])
        ax[1].legend()

        # =============== Integrator signals ===============
        ax[2].set_title("Integrator Outputs")
        ax[2].plot(t, y1, label="Integrator 1")
        ax[2].plot(t, y2, label="Integrator 2")
        ax[2].axhline(vdd, color="r", linestyle="--", label="Limits")
        ax[2].axhline(0, color="r", linestyle="--")
        ax[2].legend()

        for a in ax:
            a.grid()

        fig.suptitle(key.replace("_", " ").title(), fontsize=14, fontweight="bold")
        fig.tight_layout()
        fig.savefig(RESULTS_DIR / f"{key}_t.png", dpi=300, bbox_inches="tight")

        # =============== Spectrum ===============
        fig2, ax2 = plt.subplots(figsize=(10, 4))
        ax2.set_title(f"Spectrum with {n_fft} Samples")
        ax2.semilogx(f, ampdB, label="Spectrum")
        ax2.axvline(fb, color="r", linestyle="--", label=r"$f_b$")
        ax2.grid()
        ax2.legend()

        fig2.suptitle(key.replace("_", " ").title(), fontsize=14, fontweight="bold")
        fig2.tight_layout()
        fig2.savefig(RESULTS_DIR / f"{key}_f.png", dpi=300, bbox_inches="tight")
        
    plt.show()

def run_matlab(script, cwd):
    matlab = os.environ.get("MATLAB_EXE") or shutil.which("matlab")
    if matlab is None:
        raise RuntimeError("MATLAB nicht gefunden: in PATH aufnehmen oder MATLAB_EXE setzen.")

    env = os.environ.copy()
    preload = env.get("MATLAB_LD_PRELOAD")   # nur auf betroffenen Linux-Rechnern gesetzt
    if preload:
        env["LD_PRELOAD"] = preload

    subprocess.run([matlab, "-batch", script], cwd=cwd, env=env, check=True)

def reconstruct_input_signal(v):
    N = 50
    w = np.ones(N) / N
    v_rec = v
    for _ in range(3):
        v_rec = np.convolve(v_rec, w, mode="same")
    return v_rec


# run spice is completly generated by Claude
def run_spice(config, user=None):
    if not config["run"]["spice"]:
        return

    users = config.get("users", {})
    if user is not None and user not in users:
        sys.exit(f"User '{user}' not listed in config")

    # ohne --user: Login-Name nachschlagen, sonst Standard aus [docker]
    settings = config["docker"] | users.get(user or getpass.getuser(), {})
    container = settings["container"]
    if "{uid}" in container:
        if not hasattr(os, "getuid"):
            sys.exit("Windows: add your container under [users.<name>]")
        container = container.format(uid=os.getuid())

    def docker_run(cwd, cmd, check=True):
        docker_cwd = DOCKER_PROJ_DIR / cwd.relative_to(PROJ_DIR).as_posix()
        subprocess.run(["docker", "exec", "-w", str(docker_cwd), container,
                        "bash", "-lc", cmd], check=check)

    NETLIST_DIR.mkdir(exist_ok=True)
    RESULTS_DIR.mkdir(exist_ok=True)

    for key in config["run"]["spice"]:
        name = config["model"][key]["name"]
        netlist = NETLIST_DIR / f"{name}.spice"
        csv = RESULTS_DIR / f"spice_{name}.csv"

        # alte Dateien löschen, damit keine veralteten Daten gelesen werden
        netlist.unlink(missing_ok=True)
        csv.unlink(missing_ok=True)

        # check=False: ERC-Warnungen könnten einen Exit-Code != 0 liefern
        docker_run(TB_DIR, f"xschem -n -s -q -x -o simulations {name}.sch", check=False)
        if not netlist.is_file():
            sys.exit(f"Netlist {netlist.name} was not generated")

        docker_run(NETLIST_DIR, f"ngspice -b {name}.spice")
        if not csv.is_file():
            sys.exit(f"ngspice did not create {csv.name}")
#########################################################################
# MAIN PROGRAMM
#########################################################################

# TODO calculate SNR/SQNR, SNDR, ENOB, DR, SFDR, HD, THD, IMD, MTPR, ERBW

parser = argparse.ArgumentParser()
parser.add_argument("--models", nargs="+", default=["all"],
                    help="list all models to simulate (leave empty for all)")
parser.add_argument("--mode", default="nominal",
                    help="Select Mode: nominal, smoke, dr-sweep (not implemented yet)")
parser.add_argument("--user", default=None,
                    help="Eintrag unter [users.<name>], sonst Login-Name")
args = parser.parse_args()

config = load_config(args.models, args.mode)
gen_spice_params(config)
# run matlab simulation
# gen_plots(config["model"], config)
run_matlab("matlab_runner", MATLAB_DIR)
run_spice(config, args.user)
#if config["run"]["matlab"]:
#    res = subprocess.run(
#        ["matlab", "-batch", "matlab_runner"],   # Skriptname ohne .m
#        cwd=MATLAB_DIR,
#        capture_output=True,                     # Ausgabe einfangen
#        text=True,
#    )                                            # ohne check=True


t_data, f_data = calc_fft(config)
metrics = calc_metrics(config["run"]["mode"], config["analysis"].get("settings"), config["sim"]["settings"], f_data)
if args.models in ("all", ["all"]):
    generate_metrics_csv(metrics)
else:
    update_metrics_csv(metrics)
# TODO run spice simulations

gen_plots(t_data, f_data, config)




