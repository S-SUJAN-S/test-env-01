clc; clear; close all;

%% Parameters
numBits = 1e5;
M = 16;                                % 16QAM
k = log2(M);
SNR_dB = 20;
N = 64;                               % Number of subcarriers (FFT size)
CP_len = 16;                          % Cyclic prefix length
numOFDMsymbols = floor(numBits / k / N);
curNumBits = numOFDMsymbols * N * k;

% Generate random bits and modulate
data = randi([0 1], curNumBits, 1);
modSymbols = qammod(bi2de(reshape(data, k, []).','left-msb'), M, 'gray');

% Transmit Constellation Diagram (before IFFT)
figure;
scatterplot(modSymbols(1:min(5000,numel(modSymbols))));
title('Transmit Constellation - 16QAM');
grid on;

% OFDM Modulation (IFFT + Cyclic Prefix)
modSymbolsMatrix = reshape(modSymbols, N, []);
txOFDM = ifft(modSymbolsMatrix, N, 1);
cyclicPrefix = txOFDM(end-CP_len+1:end, :);
txOFDM_CP = [cyclicPrefix; txOFDM];

% AWGN Channel
rxSignal = awgn(txOFDM_CP(:), SNR_dB, 'measured');

% OFDM Demodulation (Remove CP + FFT)
rxOFDM_CP = reshape(rxSignal, N+CP_len, []);
rxOFDM = rxOFDM_CP(CP_len+1:end, :);
rxSymbolsMatrix = fft(rxOFDM, N, 1);
rxSymbols = rxSymbolsMatrix(:);
rxDec = qamdemod(rxSymbols, M, 'gray');

% Received Constellation Plot
figure;
validSymbols = rxSymbols(~isnan(rxSymbols) & ~isinf(rxSymbols));
scatterplot(validSymbols(1:min(5000,numel(validSymbols))));
title('Received Constellation - 16QAM OFDM');
grid on;

% Time-Domain OFDM Waveform (With and Without CP)
txSigIFFT = txOFDM(:);
txSigIFFT_CP = txOFDM_CP(:);
figure;
plot(real(txSigIFFT(1:min(5*N,numel(txSigIFFT)))), 'b', 'LineWidth', 1.5); hold on;
plot(real(txSigIFFT_CP(1:min(5*(N+CP_len),numel(txSigIFFT_CP)))), '--r', 'LineWidth', 1.5); hold off;
title('16QAM: OFDM Time-Domain Waveforms');
xlabel('Sample Index'); ylabel('Amplitude');
legend('Without CP','With CP'); grid on;
