function [lo_mhz, hi_mhz] = gmf_occupied_band_rev1(app, frq_mhz, fru_mhz, bw_mhz)
%gmf_occupied_band_rev1  Lower and upper edge of each record's occupied band.
%
%   [lo_mhz, hi_mhz] = gmf_occupied_band_rev1(app, frq_mhz, fru_mhz, bw_mhz)
%   gives a band record (fru_mhz above frq_mhz) the band frq_mhz to
%   fru_mhz, and a single-frequency record frq_mhz plus or minus half its
%   necessary bandwidth bw_mhz (gmf_emission_bandwidth_rev1). A record
%   with no bandwidth (NaN) is a point. Inputs are column vectors of one
%   length, or a scalar fru_mhz or bw_mhz applied to every record.
%
%   Built-ins: max, min; plain arithmetic, no custom search needed.

arguments
    app
    frq_mhz (:,1) double
    fru_mhz (:,1) double
    bw_mhz (:,1) double
end

n = numel(frq_mhz);
if ~(numel(fru_mhz) == n || isscalar(fru_mhz)) || ~(numel(bw_mhz) == n || isscalar(bw_mhz))
    error("gmf:sizes", "frq_mhz, fru_mhz, and bw_mhz must have the same length.");
end
fru_mhz = fru_mhz .* ones(n, 1);
bw_mhz = bw_mhz .* ones(n, 1);
is_band = fru_mhz > frq_mhz;
half = bw_mhz / 2;
half(isnan(half)) = 0;
lo_mhz = frq_mhz - half;
hi_mhz = frq_mhz + half;
lo_mhz(is_band) = frq_mhz(is_band);
hi_mhz(is_band) = fru_mhz(is_band);
gmf_log_rev1(app, sprintf("Occupied band set for %d records (%d band records)", n, sum(is_band)));
end
