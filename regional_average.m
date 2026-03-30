function [Y] = regional_average(X,lon,lat,londegree,latdegree,varargin)
% regional_average
% 默认为带权重的区域平均
% X 矩阵或数组, X 必须为 X(lon,lat),
% londegree = [x1 x2]; latdegree = [y1 y2];
% eg: regional_average(t,lon,lat,[110 130],[20 40],'var',1); 默认考虑纬度权重
p = inputParser; % 函数的输入解析器
addParameter(p,'var',1);  % 设置变量名和默认参数
parse(p,varargin{:}); % 对输入变量进行解析，如果检测到前面的变量被赋值，则更新变量取值
if isvector(X)
    Y = mean(X);
else
    [~,~,v1,v2] = size(X);
    a = find(londegree(1)<=lon & lon<=londegree(2));
    b = find(latdegree(1)<=lat & lat<=latdegree(2));
    if p.Results.var == 1
        X = X(a(1):a(end),b(1):b(end),:,:); ra_lat = lat(b(1):b(end));
        ra_tv = zeros(1,length(b),v1,v2); ra_n = 0; 
        for j = 1:length(b)
            ra_tv(1,j,:,:) = mean(X(:,j,:,:),1,'omitnan')*cosd(ra_lat(j)); 
            ra_n = ra_n + cosd(ra_lat(j));
        end
        Y = squeeze(sum(ra_tv,2,'omitnan')/ra_n);
    else
        y = mean(X(a(1):a(end),:,:,:),1,'omitnan');
        Y = squeeze(mean(y(:,b(1):b(end),:,:),2,'omitnan'));
    end
end

end