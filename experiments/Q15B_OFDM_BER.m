clc; clear; close all;

%% Parameters
numBits = 1e5;
modSchemes = {'QPSK', '16QAM', '64QAM'};
M_vals = [4, 16, 64];
numSNR = 40;
SNR_dB = linspace(0, 40, numSNR);
numTrials = 100;
N = 64;
CP_len = 16;
numOFDMsymbols = floor(numBits ./ log2(M_vals(1)) / N);
BER = zeros(length(modSchemes), numSNR);

for mIndex = 1:length(modSchemes)
    M = M_vals(mIndex);
    k = log2(M);
    curNumBits = numOFDMsymbols * N * k;
    
    for snrIdx = 1:numSNR
        errCount = 0;
        bitCount = 0;
        for trial = 1:numTrials
            data = randi([0 1], curNumBits, 1);
            if M == 4
                modSymbols = pskmod(bi2de(reshape(data, k, []).','left-msb'), M, pi/4);
            else
                modSymbols = qammod(bi2de(reshape(data, k, []).','left-msb'), M, 'gray');
            end
            modSymbolsMatrix = reshape(modSymbols, N, []);
            txOFDM = ifft(modSymbolsMatrix, N, 1);
            cyclicPrefix = txOFDM(end-CP_len+1:end, :);
            txOFDM_CP = [cyclicPrefix; txOFDM];
            rxSignal = awgn(txOFDM_CP(:), SNR_dB(snrIdx), 'measured');
            rxOFDM_CP = reshape(rxSignal, N+CP_len, []);
            rxOFDM = rxOFDM_CP(CP_len+1:end, :);
            rxSymbolsMatrix = fft(rxOFDM, N, 1);
            rxSymbols = rxSymbolsMatrix(:);
            if M == 4
                rxDec = pskdemod(rxSymbols, M, pi/4);
            else
                rxDec = qamdemod(rxSymbols, M, 'gray');
            end
            rxBitsMat = de2bi(rxDec, k, 'left-msb').';
            rxBits = rxBitsMat(:);
            errCount = errCount + sum(rxBits ~= data);
            bitCount = bitCount + length(data);
        end
        BER(mIndex, snrIdx) = errCount / bitCount;
    end
end

figure;
semilogy(SNR_dB, BER(1,:), '-o', 'LineWidth', 2); hold on;
semilogy(SNR_dB, BER(2,:), '-s', 'LineWidth', 2);
semilogy(SNR_dB, BER(3,:), '-d', 'LineWidth', 2);
grid on; xlabel('SNR (dB)'); ylabel('Bit Error Rate (BER)');
title('BER vs SNR for OFDM with Different Modulation Schemes (Monte Carlo)');
legend(modSchemes, 'Location', 'southwest');
axis([0 40 1e-5 1]); hold off;
