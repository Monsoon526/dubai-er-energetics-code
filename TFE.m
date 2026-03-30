function [output] = TFE(x,y,Alpha)
% Test For Extreme Climate Events
% --------------[存在一种情况是y中有多个与x相同的元素，需要进一步限制！]----------------------
% x为检验样本y中的一个元素； y为总检验样本； yx表示除元素x以外的其他所有元素所组成的序列
% output=1表示显著，output=0表示不显著
yx = y;
% yx(find(yx==x)) = []; % 这一点需要再多考虑一下是否要这么考虑
n = length(yx)-1; % 自由度
cr = tinv([Alpha/2 1-Alpha/2],n);
t = (x-mean(yx))/std(yx)*sqrt(n/(n+1));
if (cr(1)<t) && (t<cr(2))
    output = 0; % 不显著
else
    output = 1; % 显著
end

end