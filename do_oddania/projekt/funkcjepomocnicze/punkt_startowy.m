function p0 = punkt_startowy(t, xk, yk, xa, ya)
% Start do fminsearch: f z maksimów alfa, amax i bmax z ekstremów kątów.

t = t(:);
[alfa, beta, lf_t, lt_t] = geometria(xk(:), yk(:), xa(:), ya(:));

p0.lf = median(lf_t, 'omitnan');
p0.lt = median(lt_t, 'omitnan');

% Krótkie wygładzenie tylko do odczytu ekstremów.
n = max(3, round(0.05 / median(diff(t))));
if mod(n, 2) == 0
    n = n + 1;
end
alfa_s = movmean(alfa, n);
beta_s = movmean(beta, n);

p0.amax = max(alfa_s);
p0.bmax = max(beta_s);
p0.f = f_z_maksimow(t, alfa_s);
p0.alfa = alfa;
p0.beta = beta;
end

function f = f_z_maksimow(t, alfa)
dt = median(diff(t));
min_odl = max(2, round(0.55 / dt));
idx = [];
for i = 2:numel(alfa) - 1
    if alfa(i) >= alfa(i - 1) && alfa(i) > alfa(i + 1)
        if isempty(idx) || (i - idx(end)) >= min_odl
            idx(end + 1) = i; %#ok<AGROW>
        end
    end
end

f_max = 0.95;
if numel(idx) >= 2
    f_max = 1 / median(diff(t(idx)));
end

f_fft = f_z_fft(t, alfa);
kand = [f_max, f_fft, f_max / 2, f_fft / 2];
kand = kand(kand >= 0.4 & kand <= 2.2);
if isempty(kand)
    f = 0.95;
    return
end

% Częstość, przy której alfa jest najbliższa jednej fali.
koszt = zeros(size(kand));
for i = 1:numel(kand)
    c = cos(2 * pi * kand(i) * t);
    s = sin(2 * pi * kand(i) * t);
    coef = [c, s] \ alfa;
    r = [c, s] * coef - alfa;
    koszt(i) = r' * r;
end
[~, j] = min(koszt);
f = kand(j);
end

function f = f_z_fft(t, alfa)
dt = median(diff(t));
fs = 1 / dt;
n = numel(alfa);
Y = abs(fft(alfa - mean(alfa)));
fr = (0:n - 1).' * fs / n;
ok = fr >= 0.4 & fr <= 2.2;
if ~any(ok)
    f = 0.95;
    return
end
[~, i] = max(Y(ok));
fr_ok = fr(ok);
f = fr_ok(i);
end
