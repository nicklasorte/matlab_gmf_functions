function S = gmf_system_summary_rev2(app, T, keys, opts)
%gmf_system_summary_rev2  Records, sites, and band edges for each group of GMF records.
%
%   S = gmf_system_summary_rev2(app, T, keys, lat=, lon=, lo=, hi=) groups
%   the rows of T by the columns named in keys and returns one row per
%   group with:
%     n_records       rows in the group
%     n_sites         distinct locations, where two locations within
%                     site_tol_deg in both latitude and longitude count as
%                     one site (default 1e-4 deg, about 11 m)
%     n_no_location   rows with no latitude or longitude
%     lo_mhz, hi_mhz  lowest lower edge and highest upper edge
%   plus, for each column named in lists, its distinct values joined
%   with ";" and sorted.
%
%   A blank or missing text key is counted in a group named "(blank)", so
%   n_records adds up to the rows of T; an empty T stops with gmf:empty.
%   Supersedes gmf_system_summary_rev1, which left rows with a missing key
%   out of every group (red team 2026-12-18 RT-03, RT-04).
%
%   Built-ins: findgroups, splitapply, uniquetol (sites), unique.

arguments
    app
    T table
    keys (1,:) string
    opts.lat (1,1) string
    opts.lon (1,1) string
    opts.lo (1,1) string
    opts.hi (1,1) string
    opts.lists (1,:) string = string.empty
    opts.site_tol_deg (1,1) double {mustBePositive} = 1e-4
end

need = [keys, opts.lat, opts.lon, opts.lo, opts.hi, opts.lists];
missing = setdiff(need, string(T.Properties.VariableNames));
if ~isempty(missing)
    error("gmf:columns", "Table is missing columns: %s.", strjoin(missing, ", "));
end

if height(T) == 0
    error("gmf:empty", "The table has no rows.");
end
for c = keys
    v = T.(c);
    if isstring(v) || iscellstr(v) || ischar(v)
        v = string(v);
        v(ismissing(v) | strtrim(v) == "") = "(blank)";
        T.(c) = v;
    end
end
[g, S] = findgroups(T(:, keys));
if any(isnan(g))
    error("gmf:keys", "%d rows have a missing key that isn't text; fill them before summarizing.", sum(isnan(g)));
end
lat = T.(opts.lat);
lon = T.(opts.lon);
has = ~isnan(lat) & ~isnan(lon);
S.n_records = splitapply(@numel, g, g);
S.n_sites = zeros(height(S), 1);
S.n_no_location = zeros(height(S), 1);
for k = 1:height(S)
    m = g == k & has;
    if any(m)
        S.n_sites(k) = size(uniquetol([lat(m) lon(m)], opts.site_tol_deg, ByRows=true, DataScale=1), 1);
    end
    S.n_no_location(k) = sum(g == k & ~has);
end
S.lo_mhz = splitapply(@min, T.(opts.lo), g);
S.hi_mhz = splitapply(@max, T.(opts.hi), g);
for c = opts.lists
    v = string(T.(c));
    S.(c) = splitapply(@(x) strjoin(unique(x(x ~= "" & ~ismissing(x))), ";"), v, g);
end
gmf_log_rev1(app, sprintf("Summarized %d records into %d groups", height(T), height(S)));
end
