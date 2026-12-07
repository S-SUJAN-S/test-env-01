function run_all_26()
% Automated headless runner for all 26 EC372IA Part B MATLAB experiments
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

    fprintf('=== RUNNING [%02d/%02d] %s ===\n', k, length(files), fname);
    fprintf(fidLog, '=== [%02d/%02d] %s ===\n', k, length(files), fname);

    tStart = tic;
    [ok, figCount, errMsg] = runOneScript(fullfile(pwd, 'experiments', fname), expOutDir);
    elapsed = toc(tStart);

    if ok
        passCount = passCount + 1;
        fprintf('  [PASS] %s | %.2fs | %d figure(s) saved\n', fname, elapsed, figCount);
        fprintf(fidLog, 'STATUS: PASS | Time: %.2fs | Figures: %d\n\n', elapsed, figCount);
    else
        failCount = failCount + 1;
        fprintf('  [FAIL] %s | %.2fs | %s\n', fname, elapsed, errMsg);
        fprintf(fidLog, 'STATUS: FAIL | Time: %.2fs | Error: %s\n\n', elapsed, errMsg);
    end
end

fprintf('\nSUMMARY: PASS=%d, FAIL=%d, TOTAL=%d\n', passCount, failCount, length(files));
fprintf(fidLog, 'SUMMARY: PASS=%d, FAIL=%d, TOTAL=%d\n', passCount, failCount, length(files));
fclose(fidLog);
if failCount > 0
    error('One or more MATLAB experiments failed (%d failed).', failCount);
end
end

function [ok, figCount, errMsg] = runOneScript(scriptPath, expOutDir)
setappdata(0, 'EXP_OUT_DIR', expOutDir);
close all;
try
    diaryFile = fullfile(expOutDir, 'console.txt');
    if exist(diaryFile, 'file'), delete(diaryFile); end
    diary(diaryFile);
    run(scriptPath);
    diary off;

    outDir = getappdata(0, 'EXP_OUT_DIR');
    figs = findall(0, 'Type', 'figure');
    figCount = length(figs);
    for fIdx = 1:figCount
        figH = figs(fIdx);
        set(figH, 'Color', 'w');
        outPng = fullfile(outDir, sprintf('fig_%02d.png', fIdx));
        try
            exportgraphics(figH, outPng, 'Resolution', 150);
        catch
            saveas(figH, outPng);
        end
    end
    close all;
    ok = true;
    errMsg = '';
catch ME
    try diary off; catch, end
    close all;
    ok = false;
    figCount = 0;
    errMsg = ME.message;
end
end
