clc; clear; close all;

%% Parameters
numBits = 1e5;
modSchemes = {'QPSK', '16QAM', '64QAM'};
M_vals = [4, 16, 64];
N = 64;
CP_len = 16;
numOFDMsymbols = floor(numBits ./ log2(M_vals(1)) / N);
txSignalsIFFT = cell(1,length(modSchemes));
txSignalsIFFT_CP = cell(1,length(modSchemes));

for mIndex = 1:length(modSchemes)
    M = M_vals(mIndex);
    k = log2(M);
    curNumBits = numOFDMsymbols * N * k;
    data = randi([0 1], curNumBits, 1);
    if M == 4
        modSymbols = pskmod(bi2de(reshape(data, k, []).','left-msb'), M, pi/4);
    else
        modSymbols = qammod(bi2de(reshape(data, k, []).','left-msb'), M, 'gray');
    end
    modSymbolsMatrix = reshape(modSymbols, N, []);
    txOFDM = ifft(modSymbolsMatrix, N, 1);
    txSignalsIFFT{mIndex} = txOFDM(1:5*N);
    cyclicPrefix = txOFDM(end-CP_len+1:end, :);
    txOFDM_CP = [cyclicPrefix; txOFDM];
    txSignalsIFFT_CP{mIndex} = txOFDM_CP(1:5*(N+CP_len));
end

figure;
colors = ['b','r','k'];
for i = 1:length(modSchemes)
    subplot(3,1,i);
    plot(real(txSignalsIFFT{i}), 'Color', colors(i), 'LineWidth', 1.5); hold on;
    plot(real(txSignalsIFFT_CP{i}), '--', 'Color', colors(i), 'LineWidth', 1.5); hold off;
    title([modSchemes{i} ': OFDM Time-Domain Waveforms']);
    if i == length(modSchemes)
        xlabel('Sample Index');
    end
    ylabel('Amplitude');
    legend('Without CP','With CP'); grid on;
end
