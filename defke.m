function [ KE ] = defke(u,v,level,lon,lat,varargin)
% 计算动能ke：
% var1: 判断是否垂直积分，var1=0则不垂直积分，默认var1=1
% var2: 判断是否时间平均，var2=0则不时间平局，默认var2=0
p = inputParser; % 函数的输入解析器
addParameter(p,'var1',1); addParameter(p,'var2',0); % 设置变量名和默认参数
parse(p,varargin{:}); % 对输入变量进行解析，如果检测到前面的变量被赋值，则更新变量取值
% u,v风速；level层数; lon经度; lat纬度
% eg: u,v: lon*lat*level*time
%     level: 10 hPa, 20 hPa, ..., 900 hPa, 1000hPa
% g = 9.80665
% 先算动能，再算时间平均
g = 9.80665;
for h = 1:24
    for lev = 1:length(level)
        ke(:,:,lev,h) = 0.5*(u(:,:,lev,h).^2 + v(:,:,lev,h).^2);
    end
    if var1 == 1
        KE(:,:,h) = trapz(level,ke(:,:,:,h),3)*100/9.8; % 单位换算（气压hPa，垂直积分除以g）unit: J/m^2
    else
        KE = ke*100/g;
    end
end
% 时间平均
if p.Results.var2 == 1
    n = size(KE);
    if n > 3
        KE = mean(KE,4);
    else
        KE = mean(KE,3);
    end
else
    return % 不取时间平均
end
