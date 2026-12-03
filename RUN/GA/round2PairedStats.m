function result = round2PairedStats(values)
% Descriptive, unadjusted Student-t 95% interval across independent seeds.
assert(isvector(values) && all(isfinite(values)) && numel(values) >= 2);
values = values(:);
result.n = numel(values);
result.mean = mean(values);
result.sd = std(values, 0);
nu = result.n - 1;
x = betaincinv(0.05, nu / 2, 0.5);
critical = sqrt(nu * (1 / x - 1));
halfWidth = critical * result.sd / sqrt(result.n);
result.ci95 = result.mean + [-halfWidth, halfWidth];
end
