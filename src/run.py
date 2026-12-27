
import tomllib
import json
from pathlib import Path
import subprocess
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import sys

BASE_DIR = Path(__file__).resolve().parent
PROJ_DIR = BASE_DIR.parent
TOML_PATH = Path(__file__).with_name("config.toml")
MATLAB_DIR = BASE_DIR / "Matlab"
RESULTS_DIR = PROJ_DIR / "results"
JSON_PATH = MATLAB_DIR / "config.json"
SPICE_PARAMS_PATH = BASE_DIR / "spice" / "common" / "params.inc"



def load_config():
    with TOML_PATH.open("rb") as f:
        config = tomllib.load(f)

    # adjust input frequency slightly to get coherent sample window
    f = config["sim"]["input"]["f"]
    fs = config["sim"]["settings"]["fs"]
    # adjust for chosen analysis mode (smoke or nominal)
    mode = config["sim"]["settings"]["analysis_mode"]
    try: 
        n_fft = config["analysis"][mode]["n_fft"]
    except KeyError:
        sys.exit(f"Error: Unknown Analysis Profile: {mode} \n Programm terminated")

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
    config["analysis"]["settings"]["cycles"] = cycles
    config["sim"]["settings"]["tstop"] = 1/fs *(n_fft - 1)

    # TODO calculate stop time of simulation and add to config

    with JSON_PATH.open("w", encoding="utf-8") as f:
        json.dump(config, f, indent=2, default=str)
    return config


def gen_spice_params(config):

    # Simulation parameters
    lines = ["* Settings"]
    lines.extend(f".param {name} = {value}" for name, value in config["sim"]["settings"].items())

    lines.append("\n * Input signal Parameter")
    lines.extend(f".param {name} = {value}" for name, value in config["sim"]["input"].items())

    lines.append("\n * Capacitor values")
    lines.extend(f".param {name} = {value}" for name, value in config["sim"]["capacitors"].items())

    lines.append(f"\n .csparam tstop = {config["sim"]["settings"]["tstop"]}")
    SPICE_PARAMS_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")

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

    mask[exclude_mask] = False
    thdp = np.sum(amp[mask]**2)
    return thdp


def calc_fft(config):
    time_data = {}
    freq_data = {}

    fs = config["sim"]["settings"]["fs"]
    A = config["sim"]["input"]["A"]
    vcm = config["sim"]["settings"]["vcm"]
    models = config["model"]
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

        time_data[key] = pd.read_csv(file)

        # ensure that the data points have exactly N measurement points
        # matlab/spice might use variable step size => set to fix step size
        t= time_data[key]["time"]
        if t.size != N:
            sys.exit(f"Error:{t.size} measurement points but needs {N}. Check Step Size in simulator")

    
        # TODO fft for each csv input 
        v = time_data[key]["v"].to_numpy() - vcm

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
def calc_metrics(config, sim, freq_data):
    metrics = {}

    sig_bin = config["cycles"]
    span = config["signal_bins"]
    dc_bins = config["dc_bins"]
    n_harm = config["harmonics"]
    n_fft = config["n"]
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

        metrics[model] = {"sndr": sndr, "snr": snr, "enob": enob, "thd": thd, "sfdr": sfdr}
    return metrics


def save_metrics_csv(metrics, path= RESULTS_DIR / "metrics.csv"):
    df = pd.DataFrame(metrics)
    df.to_csv(path, index_label="metric", float_format="%.2f")
    return



#########################################################################
# MAIN PROGRAMM
#########################################################################

# TODO calculate SNR/SQNR, SNDR, ENOB, DR, SFDR, HD, THD, IMD, MTPR, ERBW

config = load_config()
gen_spice_params(config)
# run matlab simulation
# gen_plots(config["model"], config)
subprocess.run(
    ["matlab", "-batch", "matlab_runner"],   # Skriptname ohne .m
    cwd=MATLAB_DIR,
    check=True,
)
t_data, f_data = calc_fft(config)
metrics = calc_metrics(config["analysis"].get("settings"), config["sim"]["settings"], f_data)
save_metrics_csv(metrics)
# TODO run spice simulations




