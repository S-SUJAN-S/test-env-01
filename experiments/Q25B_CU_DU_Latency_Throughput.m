clc; clear; close all;

%% Simulation Parameters
fronthaulLatencyRange = 0:0.5:5;
baseDataRateSA = 1e9;
baseDataRateNSA = 1.2e9;
processingLatencyCU = 0.1;
processingLatencyDU = 0.1;

latencySA = zeros(size(fronthaulLatencyRange));
latencyNSA = zeros(size(fronthaulLatencyRange));
throughputSA = zeros(size(fronthaulLatencyRange));
throughputNSA = zeros(size(fronthaulLatencyRange));

for idx = 1:length(fronthaulLatencyRange)
    fhLatency = fronthaulLatencyRange(idx);
    totalLatencySA = processingLatencyCU + processingLatencyDU + fhLatency;
    totalLatencyNSA = processingLatencyCU + processingLatencyDU + fhLatency / 2;
    latencySA(idx) = totalLatencySA;
    latencyNSA(idx) = totalLatencyNSA;
    throughputSA(idx) = baseDataRateSA * (1 - min(totalLatencySA/10, 0.9));
    throughputNSA(idx) = baseDataRateNSA * (1 - min(totalLatencyNSA/10, 0.9));
end

figure;
plot(fronthaulLatencyRange, latencySA, '-o', 'LineWidth', 2, 'DisplayName', 'Standalone (SA)'); hold on;
plot(fronthaulLatencyRange, latencyNSA, '-s', 'LineWidth', 2, 'DisplayName', 'Non-Standalone (NSA)');
grid on; xlabel('Fronthaul Latency (ms)'); ylabel('Total Latency (ms)');
title('Latency vs Fronthaul Latency for SA and NSA 5G Modes');
legend('Location','northwest'); hold off;

figure;
plot(fronthaulLatencyRange, throughputSA/1e9, '-o', 'LineWidth', 2, 'DisplayName', 'Standalone (SA)'); hold on;
plot(fronthaulLatencyRange, throughputNSA/1e9, '-s', 'LineWidth', 2, 'DisplayName', 'Non-Standalone (NSA)');
grid on; xlabel('Fronthaul Latency (ms)'); ylabel('Throughput (Gbps)');
title('Throughput vs Fronthaul Latency for SA and NSA 5G Modes');
legend('Location','northeast'); hold off;
