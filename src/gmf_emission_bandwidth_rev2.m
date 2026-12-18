function bw_mhz = gmf_emission_bandwidth_rev2(app, ems)
%gmf_emission_bandwidth_rev2  Necessary bandwidth of a record's first emission designator.
%
%   bw_mhz = gmf_emission_bandwidth_rev2(app, ems) reads the first
%   designator in each GMF emission list (EMS, comma separated) and
%   returns its necessary bandwidth in MHz. The bandwidth code is the
%   designator's first four characters: three numerals and one letter, H,
%   K, M, or G, which stands for the decimal point and the unit (Hz, kHz,
%   MHz, GHz), and the first character is neither 0 nor K, M, or G (47 CFR
%   2.202(b)(1); ITU Radio Regulations Appendix 1). "2M80" is 2.8 MHz,
%   "500K" 0.5 MHz, "H002" 0.002 Hz. Letters are read in upper case.
%   Anything else gives NaN: a designator with no bandwidth code ("N0N",
%   "G7W"), a leading zero ("0H00"), a malformed code ("1M0X"), a blank,
%   or "N/A".
%
%   Supersedes gmf_emission_bandwidth_rev1, which read any digits around
%   one unit letter, so "G7W" gave 700 MHz and "0H00" 0 MHz (red team
%   2026-12-18 RT-01, RT-02).
%
%   Built-ins: extractBefore, upper, isstrprop, str2double. No MATLAB
%   function decodes ITU emission designators.

arguments
    app
    ems string
end

ems = ems(:);
bw_mhz = NaN(numel(ems), 1);
units = "HKMG";
scale = [1e-6 1e-3 1 1e3];
for k = 1:numel(ems)
    if ismissing(ems(k))
        continue
    end
    code = upper(strtrim(extractBefore(ems(k) + ",", ",")));
    if strlength(code) < 4
        continue
    end
    c = char(extractBefore(code, 5));
    u = find(ismember(c, units));
    if ~isscalar(u) || sum(isstrprop(c, "digit")) ~= 3 || ismember(c(1), '0KMG')
        continue
    end
    bw_mhz(k) = str2double([c(1:u-1) '.' c(u+1:end)]) * scale(units == c(u));
end
gmf_log_rev1(app, sprintf("Emission bandwidth read for %d of %d records", sum(~isnan(bw_mhz)), numel(ems)));
end
