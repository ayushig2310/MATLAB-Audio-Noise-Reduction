
clc;
clear;
close all;

% STEP 1: Select an audio file
[fileName, folder] = uigetfile( ...
    {'*.wav', 'WAV Audio Files (*.wav)'}, ...
    'Select a noisy voice recording');

% Check whether a file was selected
if isequal(fileName, 0)
    disp('No file selected.');
    return;
end

% STEP 2: Load the audio
filePath = fullfile(folder, fileName);
[audio, Fs] = audioread(filePath);

% STEP 3: Convert stereo audio to mono
if size(audio, 2) == 2
    audio = mean(audio, 2);
end

% STEP 4: Calculate duration and time axis
N = length(audio);
duration = N / Fs;
t = (0:N-1) / Fs;

fprintf('File: %s\n', fileName);
fprintf('Sampling frequency: %d Hz\n', Fs);
fprintf('Duration: %.2f seconds\n', duration);

% STEP 5: Display the waveform
figure;
plot(t, audio);
xlabel('Time (seconds)');
ylabel('Amplitude');
title('Original Noisy Voice Recording');
grid on;

% STEP 6: Play the original audio
disp('Playing the original recording...');
sound(audio, Fs);
