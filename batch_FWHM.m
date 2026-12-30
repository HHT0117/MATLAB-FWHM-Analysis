clc;
clear;
close all;

folderPath = 'x25'; 
files = dir(fullfile(folderPath, '*.dat'));

outputFolder = 'output';
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

results = {};  
halfWidths = [];

for i = 1:length(files)
    filename = fullfile(files(i).folder, files(i).name);
    data = load(filename);

    if size(data, 2) > 1
        x = data(:, 1);
        y = data(:, 2);

        % --------- 保留特定 x 范围的数据 ---------
        validIdx = (x > 2.5) & (x < 4.5);
        x_filtered = x(validIdx);
        y_filtered = y(validIdx);

        % --------- 插值并平滑处理 ---------
        x_dense = linspace(min(x_filtered), max(x_filtered), 2000);
        y_dense = interp1(x_filtered, y_filtered, x_dense, 'pchip');  % 插值：保持曲线形状
        y_dense = smoothdata(y_dense, 'sgolay', 21);  % Savitzky-Golay 平滑窗口=21

        % --------- 计算峰值和半高 ---------
        [peakVal, peakIdx] = max(y_dense);
        x_peak = x_dense(peakIdx);
        halfMax = peakVal / 2;

        % --------- 查找左右半高点 ---------
        leftIdx = find(x_dense < x_peak & y_dense <= halfMax, 1, 'last');
        rightIdx = find(x_dense > x_peak & y_dense <= halfMax, 1, 'first');

        if ~isempty(leftIdx) && ~isempty(rightIdx)
            x1 = interp1(y_dense([leftIdx, leftIdx+1]), x_dense([leftIdx, leftIdx+1]), halfMax);
            x2 = interp1(y_dense([rightIdx-1, rightIdx]), x_dense([rightIdx-1, rightIdx]), halfMax);
            halfWidth = abs(x2 - x1);
        else
            x1 = NaN;
            x2 = NaN;
            halfWidth = NaN;
        end

        % --------- 计算积分面积 ---------
        area = trapz(x_dense, y_dense);

        % --------- 绘图 ---------
        figure;
        plot(x_filtered, y_filtered, 'b.', 'DisplayName', '原始数据');
        hold on;
        plot(x_dense, y_dense, 'r-', 'DisplayName', '插值+平滑曲线');
        yline(halfMax, 'k--', 'DisplayName', '半高');
        if ~isnan(halfWidth)
            plot([x1, x2], [halfMax, halfMax], 'ko', 'MarkerFaceColor', 'k', 'DisplayName', '半高点');
        end
        title(['Origin风格 半高宽计算: ' files(i).name]);
        xlabel('X'); ylabel('Y');
        legend;
        grid on;

        % --------- 存储结果 ---------
        [~, name, ~] = fileparts(files(i).name);
        results(end+1, :) = {name, x_peak, peakVal, halfMax, x1, x2, halfWidth, area};
        halfWidths = [halfWidths, halfWidth];

        % 控制台输出
        fprintf('%s: 峰值=%.3f, 半高宽=%.6f, 面积=%.4f\n', ...
            files(i).name, peakVal, halfWidth, area);
    end
end

% --------- 统计输出 ---------
if ~isempty(halfWidths)
    meanHW = mean(halfWidths);
    stdHW = std(halfWidths);
    fprintf('平均半高宽 = %.6f, 标准差 = %.6f\n', meanHW, stdHW);
else
    meanHW = NaN;
    stdHW = NaN;
end

% --------- 导出结果 ---------
T = cell2table(results, 'VariableNames', ...
    {'FileName', 'PeakX', 'PeakY', 'HalfMaxY', 'HalfX_Left', 'HalfX_Right', 'HalfWidth', 'Area'});
outputFilename = fullfile(outputFolder, 'origin_style_halfwidth.dat');
writetable(T, outputFilename, 'Delimiter', '\t', 'FileType', 'text');

% --------- 保存统计信息 + 各文件半高宽与峰值 ---------
summaryFile = fullfile(outputFolder, 'X25.dat');
fid = fopen(summaryFile, 'w');

% 写统计数据
fprintf(fid, 'Mean HalfWidth: %.6f\n', meanHW);
fprintf(fid, 'Std Dev of HalfWidth: %.6f\n\n', stdHW);

% 写每个文件的结果
fprintf(fid, 'FileName\tPeakY\tHalfWidth\n');
for i = 1:size(results, 1)
    fprintf(fid, '%s\t%.3f\t%.6f\n', ...
        results{i, 1}, results{i, 3}, results{i, 7});
end
