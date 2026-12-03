%% run_sdm1_uebung.m – Parameter, Simulink-Start & Auswertung (1. Ordnung, 1.5 V)
clear; clc; close all;

% 1. Systemparameter (1:1 passend für xschem/ngspice)
Vdd    = 1.5;              % Versorgungsspannung [V]
Vcm    = Vdd / 2;          % Gleichtaktspannung (0.75 V)
Vref_p = 1.25;             % DAC-Pegel für Bit = 1
Vref_n = 0.25;             % DAC-Pegel für Bit = 0
a1     = 0.5;              % Kondensatorverhältnis C_S / C_I

fs     = 1e6;              % Abtastfrequenz (1 MHz)
fB     = 4e3;              % Nutzbandbreite (4 kHz)
OSR    = fs / (2 * fB);    % OSR = 125
Ts     = 1 / fs;

% Coherent Sampling (4096 Samples = 4.1 ms -> später gut in ngspice simulierbar)
N      = 2^12;
cycles = 7;                % Primzahl -> fx = 1708.98 Hz (< 4 kHz)
fx     = cycles * fs / N;
A      = 0.3;              % Amplitude um Vcm (0.45 V bis 1.05 V)
T_stop = (N - 1) * Ts;

% 2. Simulink-Modell starten
modellname = 'sig_del_ord_one.slx';
out = sim(modellname, 'StopTime', num2str(T_stop, '%.10f'));

y_sim  = out.y_out.Data(1:N).';
v1_sim = out.v1_out.Data(1:N).';

% 3. Kontrolle des OpAmp-Ausgangshubs
fprintf('OpAmp-Ausgang v1: Min = %.2f V | Max = %.2f V (Soll: 0.25..1.25 V)\n', ...
    min(v1_sim), max(v1_sim));

% 4. FFT & In-Band SQNR (DAC-Spannung 0.25/1.25 V auf +/-1 normieren)
y_norm = (y_sim - Vcm) / (Vref_p - Vcm);
Y      = abs(fft(y_norm));
Y_hlf  = Y(1:N/2) * 2 / N;
Y_dBFS = 20*log10(Y_hlf + eps);
f_axis = (0:N/2-1) * fs / N;

sig_bin     = cycles + 1;
inband_bins = 2 : floor(fB / (fs/N)) + 1;
noise_bins  = setdiff(inband_bins, sig_bin);

SQNR_dB = 10*log10(Y_hlf(sig_bin)^2 / sum(Y_hlf(noise_bins).^2));
ENOB    = (SQNR_dB - 1.76) / 6.02;
fprintf('Simuliertes In-Band SQNR: %.2f dB (ENOB = %.2f Bit)\n', SQNR_dB, ENOB);

% 5. Plots
t = (0:N-1) * Ts;
x = Vcm + A * sin(2*pi*fx*t);

figure('Name', '1st-Order Übungs-ADC (Simulink, 1.5 V)');
subplot(2,1,1);
idx = 1:150;
plot(t(idx)*1e6, v1_sim(idx), 'b', 'LineWidth', 1.2); hold on;
plot(t(idx)*1e6, x(idx), 'r--', 'LineWidth', 1.2);
yline([0.25 1.25], 'k:');
grid on;
xlabel('Zeit [\mus]'); ylabel('Spannung [V]');
title('Integrator-Ausgang v1 vs. Eingangssignal x');
legend('Integrator v1', 'Eingang x', 'OpAmp-Grenzen');

subplot(2,1,2);
semilogx(f_axis(2:end), Y_dBFS(2:end)); hold on;
xline(fB, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('Frequenz [Hz]'); ylabel('Magnitude [dBFS]');
title(sprintf('Spektrum 1.-Ordnung SDM (N=%d, OSR=%d, SQNR=%.1f dB)', N, OSR, SQNR_dB));
legend('Modulator-Ausgang', 'Nutzbandgrenze f_B');
ylim([-120 5]);

%% 6. Vergleichsfenster für xschem / ngspice (0 bis 50 us)
t_end_us = 50;                      % Gleiche Zeitspanne wie "tran 10n 50u"
idx_cmp  = (t * 1e6) <= t_end_us;

figure('Name', 'Vergleich mit xschem / ngspice (0 - 50 us)');

% Plot 1: entspricht "plot v(v1) v(vin)" in ngspice
subplot(2,1,1);
stairs(t(idx_cmp)*1e6, v1_sim(idx_cmp), 'b', 'LineWidth', 1.2); hold on;
plot(t(idx_cmp)*1e6, x(idx_cmp), 'r', 'LineWidth', 1.2);
grid on;
xlabel('Zeit [\mus]'); ylabel('Spannung [V]');
title('Simulink: v(v1) und v(vin) (0 - 50 \mus)');
legend('v(v1) Integrator', 'v(vin) Eingang');
xlim([0 t_end_us]);
ylim([0.2 1.3]);

% Plot 2: entspricht "plot v(vdac)" in ngspice
subplot(2,1,2);
stairs(t(idx_cmp)*1e6, y_sim(idx_cmp), 'm', 'LineWidth', 1.2);
grid on;
xlabel('Zeit [\mus]'); ylabel('Spannung [V]');
title('Simulink: v(vdac) Bitstrom (0 - 50 \mus)');
legend('v(vdac)');
xlim([0 t_end_us]);
ylim([0 1.5]);