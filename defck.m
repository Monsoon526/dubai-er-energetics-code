function [ck] = defck(t,omega,level,lon,lat,varargin)
% 计算动能转化项CK：CK = -([omega*alpha] - average_[omega*alpha]  )
% var1: 判断是否垂直积分，var1=0则不垂直积分，默认var1=1 垂直积分
% var2: 判断是否时间平均，var2=0则不时间平局，默认var2=0 不时间平均
% usage: defpke(u,v,level,lon,lat,'var1',0,'var2',0) or defpke(u,v,level,lon,lat)
p = inputParser; % 函数的输入解析器
addParameter(p,'var1',1); addParameter(p,'var2',0); % 设置变量名和默认参数
parse(p,varargin{:}); % 对输入变量进行解析，如果检测到前面的变量被赋值，则更新变量取值
%
% 1.计算alpha。2.计算每层的全球加权平均并计算ck。 3.垂直积分得CK。
% airtemp温度；level层数; lon经度; lat纬度
% eg: airtemp: lon*lat*level*time
%     level: 10 hPa, 20 hPa, ..., 900 hPa, 1000hPa
g = 9.8;
[~,~,~,time] = size(omega);
for h = 1:time
    for lev = 1:length(level)                                        % P = rou*R*T
        clear k Cmean
        % 1.计算alpha
        alpha(:,:,lev,h) = 287.05*t(:,:,lev,h)./(level(lev)*100);    % alpha = R*T/P   R: J/ (kg·K)
        %2.计算每层的全球加权平均并计算ck
        k = zeros(length(lat),1);n = 0;
        for j = 1:length(lat)
            k(j) = mean(omega(:,j,lev,h).*alpha(:,j,lev,h))*cosd(lat(j));%纬度加权
            n = n + cosd(lat(j));
        end
        Cmean = sum(k)/n; % 加权平均值
        ckprime(:,:,lev,h) = omega(:,:,lev,h).*alpha(:,:,lev,h) - Cmean; %ck项
    end
    %3.垂直积分得CK
    if p.Results.var1 == 1
        ck(:,:,h) = -trapz(level*100,ckprime(:,:,:,h),3)./g; % 单位换算（气压hPa，垂直积分除以g）unit: W/m^2
        %  量纲 CK = (1/g)*(omega*alpha)*pressure = (1/g)*(pa/s)*(J/ (kg·K)*K/Pa)*Pa
    else
        ck = -ckprime./g;
    end
end
% 时间平均
if p.Results.var2 == 1
    n = size(ck);
    if length(n) > 3
        ck = mean(ck,4); % lon*lat*lev*time
    else
        ck = mean(ck,3); % lon*lat*time
    end
else
    return % 不取时间平均
end

end




