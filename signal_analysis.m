
clear;
clc;
close all;

Fs = 1000;
t = (0:1/Fs:1-1/Fs)';

% Clean signal
clean_signal = sin(2*pi*50*t);

% Add unwanted tone and random noise
noise = 0.4*sin(2*pi*250*t) + 0.25*randn(size(t));
noisy_signal = clean_signal + noise;

figure;
subplot(2,1,1);
plot(t, clean_signal);
title('Clean Signal');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
plot(t, noisy_signal);
title('Noisy Signal');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;


N = length(noisy_signal);
X = fft(noisy_signal);

P2 = abs(X/N);
P1 = P2(1:floor(N/2)+1);
P1(2:end-1) = 2*P1(2:end-1);

f = (0:floor(N/2))' * Fs/N;

figure;
plot(f, P1);
title('Frequency Spectrum');
xlabel('Frequency (Hz)');
ylabel('Amplitude');
xlim([0 Fs/2]);
grid on;
