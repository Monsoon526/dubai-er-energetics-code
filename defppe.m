function [ppe] = defppe(airtemp,level,lon,lat,varargin)
% 计算扰动位能ppe：
% var1: 判断是否垂直积分，var1=0则不垂直积分，默认var1=1 垂直积分
% var2: 判断是否时间平均，var2=0则不时间平局，默认var2=0 不时间平均
% usage: defppe(u,v,level,lon,lat,'var1',0,'var2',0) or defppe(u,v,level,lon,lat)
p = inputParser; % 函数的输入解析器
addParameter(p,'var1',1); addParameter(p,'var2',0); % 设置变量名和默认参数
parse(p,varargin{:}); % 对输入变量进行解析，如果检测到前面的变量被赋值，则更新变量取值
%
% 1.每层的全球温度加权平均tmean。 2.全球温度距平tprime。 3.温度距平整层积分得ppe。
% airtemp温度；level层数; lon经度; lat纬度
% eg: airtemp: lon*lat*level*time
%     level: 10 hPa, 20 hPa, ..., 900 hPa, 1000hPa
Cp = 1.004*1e3;
g = 9.81;
[~,~,~,time] = size(airtemp);

for h = 1:time
    %1.每层的全球温度加权平均
    for lev = 1:length(level)
        clear k tmean
        k = zeros(length(lat),1)*nan;
        n = 0;
        for j = 1:length(lat)
            k(j,:) = mean(airtemp(:,j,lev,h),'omitnan')*cosd(lat(j));
            n = n + cosd(lat(j));
        end
        tmean = sum(k)/n;
        %2.全球温度距平T'
        tprime(:,:,lev) = airtemp(:,:,lev,h) - tmean;
    end

    %3.温度距平整层积分
    if p.Results.var1 == 1
        ppe(:,:,h) = Cp/g*trapz(level*100,tprime(:,:,:),3); % hPa 单位换算
    else
        ppe(:,:,:,h) = Cp/g*tprime; % 不积分
    end
end

% 时间平均
if p.Results.var2 == 1
    n = size(ppe);
    if length(n) > 3
        ppe = mean(ppe,4); % lon*lat*lev*time
    else
        ppe = mean(ppe,3); % lon*lat*time
    end
else
    return; % 不取时间平均
end

end