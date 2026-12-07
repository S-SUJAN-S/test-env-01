% BER vs SNR Comparison using Monte Carlo Simulation
clc; clear; close all;

% Simulation parameters
Nsym = 1e5;                   % Symbols per trial
Ntrials = 100;                % Monte Carlo trials
SNR_dB = 0:2:30;              % SNR range
modSchemes = {'BPSK','BPSK'};
titles = {'1G (Analog~BPSK)','2G (GSM~BPSK)'};
BER = zeros(length(modSchemes),length(SNR_dB));

for gen = 1:length(modSchemes)
    switch modSchemes{gen}
        case 'BPSK'
            M = 2;
        case 'QPSK'
            M = 4;
        case '16QAM'
            M = 16;
        case '64QAM'
            M = 64;
    end
    
    for i = 1:length(SNR_dB)
        errCount = 0;
        bitCount = 0;
        for t = 1:Ntrials
            data = randi([0 M-1],Nsym,1);
            txSig = qammod(data,M,'UnitAveragePower',true);
            rxSig = awgn(txSig,SNR_dB(i),'measured');
            rxData = qamdemod(rxSig,M,'UnitAveragePower',true);
            errCount = errCount + sum(rxData~=data);
            bitCount = bitCount + length(data)*log2(M);
        end
        BER(gen,i) = errCount/bitCount;
    end
end

figure;
semilogy(SNR_dB,BER(1,:),'-o','LineWidth',1.5); hold on;
semilogy(SNR_dB,BER(2,:),'-s','LineWidth',1.5); hold on;
grid on; axis([0 30 1e-5 1]);
xlabel('SNR (dB)'); ylabel('Bit Error Rate (BER)');
title('BER vs SNR for 1G and 2G');
legend(titles,'Location','southwest');
