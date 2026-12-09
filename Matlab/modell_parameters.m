clear; clc; close all;
fs = 1e6; % sample rate of 1 MHz
fb = 1e3;
vdd = 1.5;

A = 0.5;
C12 = 0.5; % ratio of switched capacitor C1 and feedback capacitor c2 of opamp 


N  = 2^18;
cycles = 7;
fin = cycles*fs/N;   % kohärente Eingangsfrequenz 

out = sim("sdm1_simple.slx", 'StopTime', num2str((N-1)/fs, '%.10f'));
% nach der Simulation:
y = out.pdm;
if isa(y,'timeseries'), y = y.Data; end
y = y(:);  y = y(end-N+1:end);  % genau N Samples
y = y - mean(y);

Y  = fft(y);
Y  = Y(1:N/2+1);
f  = (0:N/2)'*fs/N;

% auf Vollaussteuerung (vdd/2) normieren -> dBFS
mag = 2*abs(Y)/N / (vdd/2);
semilogx(f(2:end), 20*log10(mag(2:end))); grid on
xline(fb,'r--','f_B'); xlabel('f [Hz]'); ylabel('dBFS')
xline(fin,'g--','f_in'); xlabel('f [Hz]'); ylabel('dBFS')
title('PDM-Spektrum')