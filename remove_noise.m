
clc;
clear;
close all;

% 1. Select the noisy voice recording
[fileName, folder] = uigetfile('*.wav', ...
    'Select noisy voice recording');

if isequal(fileName, 0)
    disp('No file selected.');
    return;
end

[x, Fs] = audioread(fullfile(folder, fileName));

% Convert stereo to mono
if size(x, 2) > 1
    x = mean(x, 2);
end

x = x(:);

% 2. Set processing parameters
frameLength = round(0.032 * Fs);  % 32 ms
hopLength = round(0.016 * Fs);    % 16 ms
nfft = 2^nextpow2(frameLength);

% Add padding so all frames can be processed
xPad = [zeros(frameLength, 1); x; zeros(frameLength, 1)];
numFrames = floor((length(xPad)-frameLength)/hopLength) + 1;

% Window used to reduce spectral leakage
win = hann(frameLength, 'periodic');


% 3. Load a separate recording containing background noise only
[noiseFile, noiseFolder] = uigetfile('*.wav', ...
    'Select noise-only recording');

if isequal(noiseFile, 0)
    disp('No noise sample selected.');
    return;
end

[noiseAudio, noiseFs] = audioread( ...
    fullfile(noiseFolder, noiseFile));

% Convert noise recording to mono
if size(noiseAudio, 2) > 1
    noiseAudio = mean(noiseAudio, 2);
end

noiseAudio = noiseAudio(:);

% Both recordings must use the same sampling frequency
if noiseFs ~= Fs
    error(['Sampling frequencies differ. Record both files ' ...
        'using the same device and settings.']);
end

if length(noiseAudio) < frameLength
    error('Noise sample is too short.');
end

% Divide the noise recording into overlapping frames
noiseFrames = buffer(noiseAudio, frameLength, ...
    frameLength-hopLength, 'nodelay');

% Estimate the average noise magnitude spectrum
noiseFFT = fft(noiseFrames .* win, nfft, 1);
noiseMagnitude = mean(abs(noiseFFT), 2);

disp('Background noise profile estimated.');


% 4. Process each audio frame
yPad = zeros(size(xPad));
weight = zeros(size(xPad));

for k = 1:numFrames
    idx = (k-1)*hopLength + (1:frameLength);
    frame = xPad(idx);

    X = fft(frame .* win, nfft);
    magnitude = abs(X);
    phase = angle(X);

    % Spectral subtraction
    cleanMagnitude = max(magnitude - 1.2*noiseMagnitude, ...
                         0.08*magnitude);

    Y = cleanMagnitude .* exp(1j*phase);
    processedFrame = real(ifft(Y, nfft));
    processedFrame = processedFrame(1:frameLength);

    yPad(idx) = yPad(idx) + processedFrame .* win;
    weight(idx) = weight(idx) + win.^2;
end

% 5. Reconstruct the cleaned audio
valid = weight > 1e-8;
yPad(valid) = yPad(valid) ./ weight(valid);

y = yPad(frameLength + (1:length(x)));

% Keep output from clipping
peak = max(abs(y));
if peak > 0.99
    y = 0.99 * y / peak;
end

% 6. Compare original and cleaned waveforms
t = (0:length(x)-1)/Fs;

figure;
subplot(2,1,1);
plot(t, x);
title('Original Noisy Voice');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
plot(t, y);
title('Noise-Reduced Voice');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid on;

% 7. Listen to both versions
disp('Playing original audio...');
soundsc(x, Fs);
pause(length(x)/Fs + 1);

disp('Playing noise-reduced audio...');
soundsc(y, Fs);

% 8. Save cleaned audio
[~, name, ~] = fileparts(fileName);
outputFile = fullfile(folder, [name '_cleaned.wav']);
audiowrite(outputFile, y, Fs);

fprintf('Cleaned audio saved to:\n%s\n', outputFile);
