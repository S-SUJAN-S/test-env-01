clc; clear; close all;

%% Protocol Stack Visualization
SA_UserPlane = {'PHY-DU', 'MAC-DU', 'RLC-CU', 'PDCP-CU', 'SDAP-CU'};
SA_ControlPlane = {'PHY-DU', 'MAC-DU', 'RLC-CU', 'PDCP-CU', 'RRC-CU', 'NAS'};
NSA_UserPlane = {'PHY-DU', 'MAC-DU', 'RLC-LTE', 'PDCP-LTE', 'SDAP-LTE'};
NSA_ControlPlane = {'PHY-DU', 'MAC-DU', 'RLC-LTE', 'PDCP-LTE', 'RRC-LTE', 'NAS'};

figure('Name','Protocol Stack Visualization','Position',[100, 100, 900, 600]);

subplot(2,2,1);
barh(1:length(SA_UserPlane), ones(1,length(SA_UserPlane)), 'FaceColor', [0 0.4470 0.7410]);
set(gca,'yticklabel',SA_UserPlane,'ytick',1:length(SA_UserPlane));
title('SA User Plane Stack'); xlabel('Layer Activity'); xlim([0 1.5]);

subplot(2,2,2);
barh(1:length(SA_ControlPlane), ones(1,length(SA_ControlPlane)), 'FaceColor', [0.8500 0.3250 0.0980]);
set(gca,'yticklabel',SA_ControlPlane,'ytick',1:length(SA_ControlPlane));
title('SA Control Plane Stack'); xlabel('Layer Activity'); xlim([0 1.5]);

subplot(2,2,3);
barh(1:length(NSA_UserPlane), ones(1,length(NSA_UserPlane)), 'FaceColor', [0.4660 0.6740 0.1880]);
set(gca,'yticklabel',NSA_UserPlane,'ytick',1:length(NSA_UserPlane));
title('NSA User Plane Stack'); xlabel('Layer Activity'); xlim([0 1.5]);

subplot(2,2,4);
barh(1:length(NSA_ControlPlane), ones(1,length(NSA_ControlPlane)), 'FaceColor', [0.4940 0.1840 0.5560]);
set(gca,'yticklabel',NSA_ControlPlane,'ytick',1:length(NSA_ControlPlane));
title('NSA Control Plane Stack'); xlabel('Layer Activity'); xlim([0 1.5]);

sgtitle('5G Base Station Protocol Stack: CU-DU Split in SA vs NSA Modes');
