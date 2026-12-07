clc; clear; close all;

%% Simulation Parameters
fronthaulLatencyRange = 0:0.5:5;
processingLatencyCU = 0.1;
processingLatencyDU = 0.1;

latencySA = zeros(size(fronthaulLatencyRange));
latencyNSA = zeros(size(fronthaulLatencyRange));

for idx = 1:length(fronthaulLatencyRange)
    fhLatency = fronthaulLatencyRange(idx);
    latencySA(idx) = processingLatencyCU + processingLatencyDU + fhLatency;
    latencyNSA(idx) = processingLatencyCU + processingLatencyDU + fhLatency / 2;
end

figure;
plot(fronthaulLatencyRange, latencySA, '-o', 'LineWidth', 2, 'DisplayName', 'Standalone (SA)'); hold on;
plot(fronthaulLatencyRange, latencyNSA, '-s', 'LineWidth', 2, 'DisplayName', 'Non-Standalone (NSA)');
grid on; xlabel('Fronthaul Latency (ms)'); ylabel('Total Latency (ms)');
title('Latency vs Fronthaul Latency for SA and NSA 5G Modes');
legend('Location','northwest'); hold off;
