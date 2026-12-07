clc; clear; close all;

%% Parameters
N_tx = 4; N_rx = 1; N_sc = 256;
SNR_demo = 10; M = 4;
SNR_dB_range = 0:5:30; N_realizations = 50;

%% Generate CSI-RS pilot (QPSK)
data_symbols = randi([0 M-1],1,N_sc);
pilot = exp(1j*2*pi*data_symbols/M);

%% Rayleigh channel and noise
H_demo = (randn(N_rx,N_tx,N_sc)+1j*randn(N_rx,N_tx,N_sc))/sqrt(2);
noise_demo = (randn(N_rx,N_sc)+1j*randn(N_rx,N_sc))/sqrt(2)*10^(-SNR_demo/20);

rx_signal_demo = zeros(N_rx,N_sc);
rx_signal_BF_demo = zeros(N_rx,N_sc);
for sc=1:N_sc
    tx_signal_demo = repmat(pilot,N_tx,1);
    rx_signal_demo(:,sc) = H_demo(:,:,sc)*tx_signal_demo(:,sc) + noise_demo(:,sc);
    w_bf = exp(1j*angle(H_demo(:,:,sc)')); w_bf = w_bf/norm(w_bf);
    rx_signal_BF_demo(:,sc) = H_demo(:,:,sc)*w_bf.*pilot(sc);
end

figure('Name','Transmitted Signal','NumberTitle','off');
plot(real(pilot),'b'); hold on; plot(imag(pilot),'r');
title('Original Transmitted CSI-RS Signal'); xlabel('Subcarrier'); ylabel('Amplitude');
legend('Real','Imag'); grid on;

figure('Name','Noise','NumberTitle','off');
plot(real(noise_demo),'k'); hold on; plot(imag(noise_demo),'m');
title('Noise Signal'); xlabel('Subcarrier'); ylabel('Amplitude');
legend('Real','Imag'); grid on;

figure('Name','Received Signal','NumberTitle','off');
plot(real(rx_signal_demo),'b'); hold on; plot(imag(rx_signal_demo),'r');
title('Received Signal = Transmitted + Noise'); xlabel('Subcarrier'); ylabel('Amplitude');
legend('Real','Imag'); grid on;

figure('Name','EGT Beamforming','NumberTitle','off');
plot(real(rx_signal_BF_demo),'b'); hold on; plot(imag(rx_signal_BF_demo),'r');
title('EGT (Phase-only) Beamformed Signal'); xlabel('Subcarrier'); ylabel('Amplitude');
legend('Real','Imag'); grid on;

figure('Name','Constellations','NumberTitle','off');
subplot(1,2,1);
plot(pilot,'ko','MarkerFaceColor','k'); hold on;
plot(rx_signal_demo,'ro'); title('Before Beamforming'); grid on; axis equal;
xlabel('Re'); ylabel('Im'); legend('Ideal','Received');

subplot(1,2,2);
plot(pilot,'ko','MarkerFaceColor','k'); hold on;
plot(rx_signal_BF_demo,'bo'); title('EGT Beamformed'); grid on; axis equal;
xlabel('Re'); ylabel('Im'); legend('Ideal','Received');

%% SER vs SNR
SER_before = zeros(size(SNR_dB_range));
SER_BF = zeros(size(SNR_dB_range));
for idx_snr = 1:length(SNR_dB_range)
    SNR_dB = SNR_dB_range(idx_snr);
    errors_before = 0; errors_BF = 0;
    for r = 1:N_realizations
        tx_signal = repmat(pilot,N_tx,1);
        H = (randn(N_rx,N_tx,N_sc)+1j*randn(N_rx,N_tx,N_sc))/sqrt(2);
        noise = (randn(N_rx,N_sc)+1j*randn(N_rx,N_sc))/sqrt(2)*10^(-SNR_dB/20);
        rx_signal = zeros(N_rx,N_sc); rx_signal_BF = zeros(N_rx,N_sc);
        for sc = 1:N_sc
            rx_signal(:,sc) = H(:,:,sc)*tx_signal(:,sc) + noise(:,sc);
            w_bf = exp(1j*angle(H(:,:,sc)')); w_bf = w_bf/norm(w_bf);
            rx_signal_BF(:,sc) = H(:,:,sc)*w_bf.*pilot(sc) + noise(:,sc);
        end
        errors_before = errors_before + sum(pskdemod(rx_signal,M,0,'bin') ~= data_symbols);
        errors_BF = errors_BF + sum(pskdemod(rx_signal_BF,M,0,'bin') ~= data_symbols);
    end
    SER_before(idx_snr) = errors_before/(N_sc*N_realizations);
    SER_BF(idx_snr) = errors_BF/(N_sc*N_realizations);
end

figure('Name','SER vs SNR','NumberTitle','off');
semilogy(SNR_dB_range,SER_before,'r-o','LineWidth',1.5); hold on;
semilogy(SNR_dB_range,SER_BF,'b-s','LineWidth',1.5);
grid on; xlabel('SNR (dB)'); ylabel('Symbol Error Rate (SER)');
title('SER vs SNR: Before BF vs EGT');
legend('Before BF','EGT');
