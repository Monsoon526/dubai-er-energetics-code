function res = defdiff_p(f,level)
% 一维数据，p方向差分
% 内部采用中央差，边界采用前差或后差
% level unit: Pa
if isvector(f)
    tv = zeros(size(f)).*nan;
    n = length(level);
    for h = 1:n
        if h == 1
            tv(h) = (f(h+1)-f(h))./(level(h+1)-level(h));
        elseif h == n
            tv(h) = (f(h)-f(h-1))./(level(h)-level(h-1));
        else
            tv(h) = (f(h+1)-f(h-1))./(level(h+1)-level(h-1));
        end
    end
else
    % 内部采用中央差，边界采用前差或后差
    [a,b,lev,time] = size(f); % lon*lat*level*time
    for t = 1:time
        for h = 1:lev
            if h == 1
                tv(:,:,h,t) = (f(:,:,h+1,t)-f(:,:,h,t))./(level(h+1)-level(h));
            elseif h == lev
                tv(:,:,h,t) = (f(:,:,h,t)-f(:,:,h-1,t))./(level(h)-level(h-1));
            else
                tv(:,:,h,t) = (f(:,:,h+1,t)-f(:,:,h-1,t))./(level(h+1)-level(h-1));
            end
        end
    end
end
res = tv;
end