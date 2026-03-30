function [t_value, df, p_value, is_significant] = ram_test(X, X0, alpha)
% 显著性检验函数（匹配文献2.3节公式）
% 输入参数:
%   X        - 历史数据数组 (n×1向量，如1979-2020年数据)
%   X0       - 待检验的观测值 (标量，如2021年数据)
%   alpha    - 显著性水平 (默认0.05，可选)
% 输出参数:
%   t_value       - t统计量
%   df            - 自由度
%   p_value       - 双尾检验p值
%   is_significant- 是否显著 (true/false)

% 参数校验
if nargin < 3
    alpha = 0.05; % 默认显著性水平
end
assert(isvector(X), '输入X必须是向量');
assert(isscalar(X0), '输入X0必须是标量');

% 计算基本统计量
n = numel(X);                   % 历史数据量
X_bar = mean(X);                % 样本均值 (式1)
s_squared = sum((X - X_bar).^2)/n; % 样本方差 (式2，分母为n)

% 计算修正后的t统计量 (式3)
t_value = (X0 - X_bar)/sqrt(s_squared) * sqrt((n-1)/(n+1));

% 计算自由度与p值
df = n - 1;                     % 自由度
p_value = 2 * (1 - tcdf(abs(t_value), df)); % 双尾检验

% 显著性判断
is_significant = p_value < alpha;

end