function dane = przesun_do_szczytu(t, xk, yk, xa, ya)
% t = 0 w pierwszym szczycie wychylenia uda do tyłu.

t = t(:);
[alfa, ~] = geometria(xk(:), yk(:), xa(:), ya(:));
dt = median(diff(t));
min_odl = max(2, round(0.35 / dt));

idx = [];
for i = 2:numel(alfa) - 1
    if alfa(i) <= alfa(i - 1) && alfa(i) < alfa(i + 1)
        if isempty(idx) || (i - idx(end)) >= min_odl
            idx(end + 1) = i; %#ok<AGROW>
        end
    end
end
if isempty(idx)
    [~, i0] = min(alfa);
else
    i0 = idx(1);
end

dane.t = t(i0:end) - t(i0);
dane.xk = xk(i0:end);
dane.yk = yk(i0:end);
dane.xa = xa(i0:end);
dane.ya = ya(i0:end);
end
