fB     = 1e3;            % Nutzbandbreite
fs     = 1e6;            % Abtastfrequenz
OSR    = fs / (2 * fB);  % Oversampling Ratio
Ts     = 1 / fs;         % Abtastperiode

N      = 2^15;           % FFT-Länge (32768 Samples)
cycles = 11;             % Primzahl für Coherent Sampling (kein Leakage)
fx     = cycles * fs / N;% Exakte Eingangsfrequenz im Nutzband (< fB)

T_stop = (N - 1) * Ts;   % Simulationsdauer für exakt N Samples

Vdd = 1.5;
Vref = 1.0;
V_swing = 0.8;
a1 = 0.25;
A = 0.5*Vref;

k_B     = 1.3806e-23;       %Boltzmann
T_kelv  = 300;              %Temperatur
C_S1    = 5.3e-12;          %Abtastkondensator
C_I1    = C_S1 / a1;        %Integrationskondensator
var_kTC = 4*k_B*T_kelv/C_S1; %Rauschvarianz pro Sample

A0_dB = 60;                       % OpAmp DC-Gain in dB (zum Testen z.B. 40, 50, 60, 80)
A0    = 10^(A0_dB / 20);          % Linearer Verstärkungsfaktor
alpha1 = A0 / (A0 + 1 + a1);      % Leakage-Faktor 1. Integrator
alpha2 = A0 / (A0 + 1 + 0.5);     % Leakage-Faktor 2. Integrator

%%
sim('sim_ADC');

% 1. Integrator-Pegel prüfen (Stabilität & Dynamic Range Scaling)
fprintf('Max. |v1|: %.2f V | Max. |v2|: %.2f V\n', ...
    max(abs(ans.v1_out.Data)), max(abs(ans.v2_out.Data)));

% 2. FFT berechnen (Coherent Sampling -> kein Fenster nötig)
y = ans.y_out.Data(1:N).';
Y = abs(fft(y));
Y_hlf = Y(1:N/2) * 2 / N;          % Einseitiges Spektrum, normiert auf FS=1
Y_dBFS = 20*log10(Y_hlf + eps);
f_axis = (0:N/2-1) * fs / N;

% 3. In-Band SQNR & ENOB berechnen (nur bis fB!)
sig_bin = cycles + 1;              % MATLAB-Index startet bei 1 (DC)
inband_bins = 2 : floor(fB / (fs/N)) + 1;
noise_bins = setdiff(inband_bins, sig_bin);

P_sig   = Y_hlf(sig_bin)^2;
P_noise = sum(Y_hlf(noise_bins).^2);
SQNR_dB = 10*log10(P_sig / P_noise);
ENOB    = (SQNR_dB - 1.76) / 6.02;

fprintf('Simuliertes In-Band SNR: %.2f dB (ENOB = %.2f Bit)\n', SQNR_dB, ENOB);

% 4. Spektrum logarithmisch plotten (Noise Shaping +40 dB/Dekade prüfen)
figure;
semilogx(f_axis(2:end), Y_dBFS(2:end)); hold on;
xline(fB, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('Frequenz [Hz]'); ylabel('Magnitude [dBFS]');
title(sprintf('2nd-Order SDM (%d-Punkt FFT, OSR=%d, SQNR=%.1f dB)', N, OSR, SQNR_dB));
legend('Modulator-Ausgang', 'Nutzbandgrenze f_B');
ylim([-150 5]);


%% Digitales Dezimationsfilter (OSR = 500 = 125 * 2 * 2)
M1 = 125; M2 = 2; M3 = 2;

% Stufe 1: Sinc^3-Filter (entspricht CIC 3. Ordnung) -> 1 MHz auf 8 kHz
h1      = ones(1, M1) / M1;
h_sinc3 = conv(conv(h1, h1), h1);        % 3-fache Faltung = Sinc^3
y_s1    = filter(h_sinc3, 1, ans.y_out.Data(1:N));
y_d1    = y_s1(1:M1:end);

% Stufe 2: 1. Halfband-/Tiefpassfilter -> 8 kHz auf 4 kHz
b_hb1   = fir1(32, 0.5, kaiser(33, 11)); % >100 dB Sperrdämpfung
y_s2    = filter(b_hb1, 1, y_d1);
y_d2    = y_s2(1:M2:end);

% Stufe 3: 2. Tiefpassfilter -> 4 kHz auf 2 kHz (Nyquist-Rate)
b_hb2   = fir1(64, 0.45, kaiser(65, 11));
y_s3    = filter(b_hb2, 1, y_d2);
y_adc   = y_s3(1:M3:end);

% Zeitvektor & Gruppenlaufzeit (Filterverzögerung) berechnen
t_in    = (0:N-1) * Ts;
x_orig  = A * sin(2*pi*fx*t_in);
t_adc   = (0:length(y_adc)-1) * (OSR * Ts);

delay_s = (length(h_sinc3)-1)/2 * Ts ...
    + (length(b_hb1)-1)/2   * (M1 * Ts) ...
    + (length(b_hb2)-1)/2   * (M1 * M2 * Ts);

% Plot: Original-Sinus vs. rekonstruierter ADC-Ausgang (eingeschwungener Bereich)
idx_valid = t_adc > 1.5 * delay_s;       % Einschwingvorgang am Anfang ausblenden

figure('Name', 'Rekonstruiertes ADC-Ausgangssignal');
plot(t_in*1e3, x_orig, 'b-', 'LineWidth', 1.2); hold on;
plot((t_adc(idx_valid) - delay_s)*1e3, y_adc(idx_valid), 'ro-', ...
    'LineWidth', 1.2, 'MarkerSize', 5);
grid on;
xlabel('Zeit [ms]'); ylabel('Spannung [V]');
title('Analoger Eingang vs. dezimierter ADC-Ausgang (f_{out} = 2 kHz)');
legend('Original-Eingangssignal', 'ADC-Ausgang (nach Dezimation)');
xlim([delay_s*1e3, (t_adc(end)-delay_s)*1e3]);

y_valid   = y_adc(idx_valid);
x_ref_adc = A * sin(2*pi*fx*(t_adc(idx_valid) - delay_s - 2*Ts));

max_err   = max(abs(y_valid(:) - x_ref_adc(:)));
fprintf('Max. Fehler an den ADC-Punkten: %.3f mV\n', max_err * 1e3);