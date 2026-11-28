function p = wektor_do_param(x)
% x = log([f, amax, bmax, lf, lt]). Dodatnie parametry bez ograniczeń fminsearch.

x = x(:);
p.f = exp(x(1));
p.amax = exp(x(2));
p.bmax = exp(x(3));
p.lf = exp(x(4));
p.lt = exp(x(5));
end
