function bw_mhz = gmf_emission_bandwidth_rev1(app, ems)
%gmf_emission_bandwidth_rev1  Necessary bandwidth of a record's first emission designator.
%   Superseded by gmf_emission_bandwidth_rev2 (red team 2026-12-18); kept for reproducibility.
%
%
%   bw_mhz = gmf_emission_bandwidth_rev1(app, ems) reads the first
%   designator in each GMF emission list (EMS, comma separated) and
%   returns its necessary bandwidth in MHz. The bandwidth code is digits
%   with one letter, H, K, M, or G, standing for the decimal point and the
%   unit (Hz, kHz, MHz, GHz): "2M80" is 2.8 MHz, "500K" 0.5 MHz. A
%   designator with no bandwidth code ("N0N"), a blank, or "N/A" gives
%   NaN.
%
%   Built-ins: split, regexp (names tokens), str2double. No MATLAB
%   function decodes ITU emission designators.

arguments
    app
    ems string
end

ems = ems(:);
first = strings(numel(ems), 1);
ok = ~ismissing(ems);
parts = arrayfun(@(s) strtrim(extractBefore(s + ",", ",")), ems(ok));
first(ok) = parts;
tok = regexp(first, "^(?<a>\d*)(?<u>[HKMG])(?<b>\d*)", "names", "once");
if ~iscell(tok), tok = {tok}; end
bw_mhz = NaN(numel(ems), 1);
scale = dictionary(["H" "K" "M" "G"], [1e-6 1e-3 1 1e3]);
for k = 1:numel(ems)
    t = tok{k};
    if isempty(t) || (t.a == "" && t.b == "")
        continue
    end
    a = t.a; if a == "", a = "0"; end
    b = t.b; if b == "", b = "0"; end
    bw_mhz(k) = str2double(a + "." + b) * scale(t.u);
end
gmf_log_rev1(app, sprintf("Emission bandwidth read for %d of %d records", sum(~isnan(bw_mhz)), numel(ems)));
end
