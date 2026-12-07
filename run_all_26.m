% Automated headless runner for all 26 EC372IA Part B MATLAB experiments
clc;
clear;
set(0, 'DefaultFigureVisible', 'off');

outBase = fullfile(pwd, 'results');
if ~exist(outBase, 'dir'), mkdir(outBase); end

files = dir(fullfile(pwd, 'experiments', '*.m'));
[~, idx] = sort({files.name});
files = files(idx);

fidLog = fopen(fullfile(outBase, 'summary_report.txt'), 'w');
passCount = 0;
failCount = 0;

for k = 1:length(files)
    fname = files(k).name;
    [~, baseName, ~] = fileparts(fname);
    expOutDir = fullfile(outBase, baseName);
    if ~exist(expOutDir, 'dir'), mkdir(expOutDir); end
    
    close all;
    fprintf('=== RUNNING [%02d/%02d] %s ===\n', k, length(files), fname);
    fprintf(fidLog, '=== [%02d/%02d] %s ===\n', k, length(files), fname);
    
    tStart = tic;
    try
        % Capture diary/console output
        diaryFile = fullfile(expOutDir, 'console.txt');
        if exist(diaryFile, 'file'), delete(diaryFile); end
        diary(diaryFile);
        run(fullfile(pwd, 'experiments', fname));
        diary off;
        
        figs = findall(0, 'Type', 'figure');
        figCount = length(figs);
        for fIdx = 1:figCount
            figH = figs(fIdx);
            set(figH, 'Color', 'w');
            outPng = fullfile(expOutDir, sprintf('fig_%02d.png', fIdx));
            try
                exportgraphics(figH, outPng, 'Resolution', 150);
            catch
                saveas(figH, outPng);
            end
        end
        close all;
        elapsed = toc(tStart);
        passCount = passCount + 1;
        fprintf('  [PASS] %s | %.2fs | %d figure(s) saved\n', fname, elapsed, figCount);
        fprintf(fidLog, 'STATUS: PASS | Time: %.2fs | Figures: %d\n\n', elapsed, figCount);
    catch ME
        diary off;
        close all;
        elapsed = toc(tStart);
        failCount = failCount + 1;
        fprintf('  [FAIL] %s | %s\n', fname, ME.message);
        fprintf(fidLog, 'STATUS: FAIL | Time: %.2fs | Error: %s\n', elapsed, ME.message);
        for st = 1:length(ME.stack)
            fprintf(fidLog, '  at %s (line %d)\n', ME.stack(st).name, ME.stack(st).line);
        end
        fprintf(fidLog, '\n');
    end
end

fprintf('\nSUMMARY: PASS=%d, FAIL=%d, TOTAL=%d\n', passCount, failCount, length(files));
fprintf(fidLog, 'SUMMARY: PASS=%d, FAIL=%d, TOTAL=%d\n', passCount, failCount, length(files));
fclose(fidLog);
