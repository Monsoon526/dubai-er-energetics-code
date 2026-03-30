function [fy,ry] = ram(var,x)
% RAM 函数
% x为原始序列; var为需要确定次序的变量
%
% [-------!!! var必须在x序列内--------]
%
% fy为var映射后的"次序"(便于画colorbar)；ry为var的真实位次
% 仅考虑首尾5个位次
% 映射规则：f(-1) = -2；f(ry) = -1, ry = -2,-3,-4,-5
%          f(1)  =  2; f(ry) = 1, ry = 2,3,4,5
x = squeeze(x); % 一维序列
var = squeeze(var);
if isnan(var)
    fy = nan; ry = nan;
else
    num = length(x); nx = sort(x,'descend'); % 从大往小排序
    n = find(nx==var); % var在序列nx的位次
    if length(n) ~= 1    % var 存在多个位次
        newnum = num - length(n) + 1; % 去除序列中重复的数(只保留一个)
        if length(n) == num
            fy = nan; ry = nan;
        elseif n(1) <= 5
            ry = n(1);
            if n(1) == 1
                fy = 2;
            else
                fy = 1;
            end
        elseif 0 > n(1)-newnum-1 && n(1)-newnum-1 >= -5  % n-num-1 负位次
            ry = n(1)-newnum-1;
            if n(1)-newnum-1 == -1
                fy = -2;
            else
                fy = -1;
            end
        else
            ry = nan; fy = nan;
        end
    else  % 只存在一个位次
        if n <= 5
            ry = n;
            if n == 1
                fy = 2;
            else
                fy = 1;
            end
        elseif (n-num)-1 >= -5  % n-num-1 负位次
            ry = n-num-1;
            if n-num-1 == -1
                fy = -2;
            else
                fy = -1;
            end
        else
            ry = nan; fy = nan;
        end
    end
end

end

