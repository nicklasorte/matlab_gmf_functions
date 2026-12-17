function ov = gmf_band_overlap_rev1(app, lo_mhz, hi_mhz, edges_mhz)
%gmf_band_overlap_rev1  Which sub-bands each record's occupied band overlaps.
%
%   ov = gmf_band_overlap_rev1(app, lo_mhz, hi_mhz, edges_mhz) returns a
%   logical matrix, one row per record and one column per sub-band
%   edges_mhz(k) to edges_mhz(k+1). A band (hi above lo) overlaps a
%   sub-band when they share a positive width, so a band that only
%   touches an edge doesn't overlap the sub-band on the other side. A
%   point (hi equal to lo) belongs to the sub-band it falls in; a point on
%   an inner edge belongs to the sub-band above, and a point on the top
%   edge to the top sub-band.
%
%   Built-ins: discretize (points), implicit expansion (bands).

arguments
    app
    lo_mhz (:,1) double
    hi_mhz (:,1) double
    edges_mhz (1,:) double
end

if numel(lo_mhz) ~= numel(hi_mhz)
    error("gmf:sizes", "lo_mhz and hi_mhz must have the same length.");
end
if numel(edges_mhz) < 2 || any(diff(edges_mhz) <= 0)
    error("gmf:edges", "edges_mhz must have at least 2 strictly increasing values.");
end
n_sub = numel(edges_mhz) - 1;
is_point = hi_mhz == lo_mhz;
ov = (lo_mhz < edges_mhz(2:end)) & (hi_mhz > edges_mhz(1:end-1)) & ~is_point;
% discretize puts an inner-edge value in the bin above and the last edge in the last bin.
bin = discretize(lo_mhz(is_point), edges_mhz);
pt = false(sum(is_point), n_sub);
has = ~isnan(bin);
pt(sub2ind(size(pt), find(has), bin(has))) = true;
ov(is_point, :) = pt;
gmf_log_rev1(app, sprintf("%d of %d records overlap at least one of %d sub-bands", sum(any(ov, 2)), numel(lo_mhz), n_sub));
end
