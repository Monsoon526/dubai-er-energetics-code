function [pke] = defpke(u,v,level,lon,lat,varargin)
% 计算扰动动能pke：
% var1: 判断是否垂直积分，var1=0则不垂直积分，默认var1=1 垂直积分
% var2: 判断是否时间平均，var2=0则不时间平局，默认var2=0 不时间平均
% usage: defpke(u,v,level,lon,lat,'var1',0,'var2',0) or defpke(u,v,level,lon,lat)
p = inputParser; % 函数的输入解析器
addParameter(p,'var1',1); addParameter(p,'var2',0); % 设置变量名和默认参数
parse(p,varargin{:}); % 对输入变量进行解析，如果检测到前面的变量被赋值，则更新变量取值
%
% 1.每层的全球动能加权平均kemean。 2.全球动能距平keprime。 3.Ke距平整层积分得pke。
% u,v风速；level层数; lon经度; lat纬度
% eg: u,v: lon*lat*level*time
%     level: 10 hPa, 20 hPa, ..., 900 hPa, 1000hPa
% g = 9.80665
% 先算动能，再算时间平均
g = 9.81;
[~,~,~,time] = size(u);
for h = 1:time
    %1.每层的全球Ke加权平均kemean
    for lev = 1:length(level)
        clear ke kemean
        n = 0;
        for j = 1:length(lat)
            ke(j) = 0.5*mean( ( u(:,j,lev,h).^2 + v(:,j,lev,h).^2 )*cosd(lat(j)) );
            n = n + cosd(lat(j));
        end
        kemean = sum(ke)/n;
        %2.全球Ke距平ke'
        keprime(:,:,lev,h) = 0.5*(u(:,:,lev,h).^2 + v(:,:,lev,h).^2) - kemean;
    end
    %3.Ke距平整层积分
    if p.Results.var1 == 1
        pke(:,:,h) = trapz(level,keprime(:,:,:,h),3)*100/g; % 单位换算（气压hPa，垂直积分除以g）unit: J/m^2
    else
        pke = keprime/g; % 不积分
    end
end
% 时间平均
if p.Results.var2 == 1
    n = size(pke);
    if length(n) > 3
        pke = mean(pke,4); % lon*lat*lev*time
    else
        pke = mean(pke,3); % lon*lat*time
    end
else
    return % 不取时间平均
end

end