%% PIXEL 10: SIMPLE FREQUENCY ANALYZER
% Logic: Magnitude -> Zero-Center -> Window -> FFT -> Hz Plot
clear; clc; close all;

% --- 1. PATH HANDLING ---
% This ensures the code works on any computer without modification
scriptPath = fileparts(mfilename('fullpath'));
projectRoot = fileparts(scriptPath); 

dataFolder = fullfile(projectRoot, 'data');
resultsFolder = fullfile(projectRoot, 'results');

% CHOOSE YOUR FILE HERE: 'walking' or 'idle'
mode = 'idle'; 
fileName = sprintf('sensor_log_%s_pixel10.mat', mode);
fullPath = fullfile(dataFolder, fileName);

% Load the data
if ~exist(fullPath, 'file'), error('Check if %s is in the /data folder!', fileName); end
raw = load(fullPath);
accel = raw.Acceleration; 

% --- 2. SIGNAL PREPARATION ---
% Combine X, Y, Z into one "Strength" line
mag = sqrt(accel.X.^2 + accel.Y.^2 + accel.Z.^2);

% Subtract the average (Remove gravity/9.81)
sig = mag - mean(mag);

% Measure the timing (Fs)
L = length(sig);
dt = median(seconds(diff(accel.Timestamp))); 
Fs = 1/dt; % Usually 100 Hz for Pixel 10

% --- 3. WINDOWING (The "Stitching" Step) ---
% Taper the ends to zero to prevent fake noise (Spectral Leakage)

win = hann(L);
sig_windowed = sig .* win; 

% --- 4. THE FFT (Frequency Math) ---
% Convert the time signal into complex numbers
Y = fft(sig_windowed);

% Convert complex numbers to real "Amplitude" (Strength)
P2 = abs(Y/L);                
P1 = P2(1:floor(L/2)+1);      % Keep only the first half (Positive Frequencies)
P1(2:end-1) = 2*P1(2:end-1);  % Multiply by 2 to get full strength

% Create the Frequency Axis (Hz)
f = Fs * (0:floor(L/2)) / L;

% --- 5. VISUALIZATION ---
figure('Color', 'w');
tiledlayout(2,1);

% Plot 1: The Jerks (Time)
nexttile;
plot(accel.Timestamp, sig_windowed, 'Color', [0 0.44 0.74]);
title(['Pixel 10: ' mode ' (Time Domain)']);
ylabel('m/s^2'); grid on;

% Plot 2: The Waves (Frequency)
nexttile;
plot(f, P1, 'LineWidth', 1.5, 'Color', [0.85 0.32 0.1]);
title('Frequency Spectrum (The "Vibration" Strength)');
xlabel('Frequency (Hz)'); ylabel('Amplitude');
xlim([0 15]); % Zoom in on the 0-15Hz range
grid on;

% --- 6. SAVE THE RESULT ---
if ~exist(resultsFolder, 'dir'), mkdir(resultsFolder); end
savePath = fullfile(resultsFolder, sprintf('Pixel10_%s_Plot.png', mode));
saveas(gcf, savePath);
fprintf('Finished! Plot saved to results folder.\n');