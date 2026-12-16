% Batch FWHM for 1X25-27.zip (MATLAB R2016b or newer, base MATLAB).
% Run this script and select the ZIP. No smoothing or baseline subtraction.
% xWindow = [-Inf Inf] uses all samples. Change to [xmin xmax] if needed.
xWindow = [-Inf Inf];
savePlots = true;
[zipName,baseDir] = uigetfile('*.zip','Select histogram ZIP');
if isequal(zipName,0), return; end
[results,outputFolder] = runFWHM(fullfile(baseDir,zipName),xWindow,savePlots);
disp(results);
fprintf('Output: %s\n',outputFolder);

function [T,out] = runFWHM(zipPath,win,savePlots)
assert(numel(win)==2 && win(1)<win(2),'Invalid xWindow');
tmp=tempname; mkdir(tmp);
cleanup=onCleanup(@() rmdir(tmp,'s'));
unzip(zipPath,tmp);
files=dir(fullfile(tmp,'**','*.txt'));
files=files(~startsWith({files.name},'._'));
assert(~isempty(files),'No TXT files found.');
[base,stem]=fileparts(zipPath);
out=fullfile(base,[stem '_FWHM_' datestr(now,'yyyymmdd_HHMMSS')]);
while exist(out,'dir'), out=[out '_1']; end
mkdir(out);
n=numel(files);
v=nan(n,9); status=repmat({'OK'},n,1);
for k=1:n
    try
        a=dlmread(fullfile(files(k).folder,files(k).name),',',1,0);
        assert(size(a,2)==2 && all(isfinite(a(:))),'Expected two finite columns.');
        a=a(a(:,1)>=win(1) & a(:,1)<=win(2),:);
        x=a(:,1); y=a(:,2);
        assert(numel(x)>=3 && all(diff(x)>0),'Need at least 3 increasing x values.');
        [peak,p]=max(y); % First maximum, i.e. smallest x in a tie
        assert(peak>0,'No positive peak.');
        h=peak/2;
        L=find(y(1:p)<=h,1,'last');
        R=find(y(p:end)<=h,1,'first')+p-1;
        x1=NaN; x2=NaN;
        if ~isempty(L), x1=crossAt(x,y,L,h); end
        if ~isempty(R), x2=crossAt(x,y,R-1,h); end
        w=abs(x2-x1);
        count=sum(y==peak);
        v(k,:)=[numel(x),x(p),peak,h,x1,x2,w,count,nnz(diff(double(y>h)))];
        if ~isfinite(w)
            status{k}='Missing crossing';
        elseif count>1
            status{k}='Tied maximum: first used';
        end
    catch ME
        status{k}=['Error: ' ME.message]; continue
    end
    if savePlots
        try
            plotTrace(x,y,p,h,x1,x2,w,files(k).name,out,k);
        catch ME
            warning('Could not save plot for %s: %s',files(k).name,ME.message);
        end
    end
end
T=array2table(v,'VariableNames',{'N','X_peak','Y_peak','Y_half','X1','X2','FWHM','MaxCount','HalfTransitions'});
T=[table({files.name}','VariableNames',{'File'}), T];
T.Status=status;
writetable(T,fullfile(out,'FWHM_results.csv'));
end

function xc=crossAt(x,y,j,h)
xc=x(j)+(h-y(j))*(x(j+1)-x(j))/(y(j+1)-y(j));
end

function plotTrace(x,y,p,h,x1,x2,w,name,out,k)
f=figure('Visible','off','Color','w','Position',[100 100 950 450]);
closeFig=onCleanup(@() close(f));
plot(x,y,'Color',[0.12 0.31 0.52]); hold on
plot([x(1) x(end)],[h h],'--','Color',[.5 .5 .5]);
plot(x(y==y(p)),y(y==y(p)),'ko');
plot(x(p),y(p),'ro','MarkerFaceColor','r');
plot([x1 x2],[h h],'r.-','LineWidth',2,'MarkerSize',18);
xlabel('X-Value'); ylabel('Histogram'); grid on
title(sprintf('%s   FWHM = %.8g',name,w),'Interpreter','none');
print(f,fullfile(out,sprintf('%02d_%s.png',k,name(1:end-4))),'-dpng','-r130');
end
