function [status, per_band] = gmf_allocation_status_rev1(app, ov, services, groups, alloc)
%gmf_allocation_status_rev1  Allocation status of each record from a table of allocations.
%
%   [status, per_band] = gmf_allocation_status_rev1(app, ov, services,
%   groups, alloc) gives each record "primary", "secondary",
%   "no_allocation", or "out_of_range".
%
%   ov        logical, records by sub-bands (gmf_band_overlap_rev1)
%   services  string per record: its allocation services, ";" separated,
%             already mapped to the names used in alloc
%   groups    string per record: the user groups it belongs to, ";"
%             separated (for example "military" or "nexrad")
%   alloc     table, one row per sub-band and service: sub_band (column
%             index into ov), service, primary (logical), limited_to (""
%             for no limit, else a group name), and optional
%             others_status ("secondary" or "no_allocation"; blank or
%             absent means "secondary")
%
%   In one sub-band, a listed service gives "primary" (primary row) or
%   "secondary" (secondary row) when the row has no limit or the record
%   is in the limit's group. A record outside the limit's group gets the
%   row's others_status: "secondary" for a footnote like "primarily for
%   the military, others secondary", "no_allocation" for one like "limited
%   to NEXRAD". An unlisted service gives "no_allocation". With several services, the
%   most protected status in each sub-band wins. With several sub-bands,
%   the least protected wins. A record that overlaps no sub-band is
%   "out_of_range". per_band holds each sub-band's status ("" where the
%   record doesn't overlap).
%
%   Built-ins: split, ismember, max, min. No toolbox function applies a
%   frequency allocation table.

arguments
    app
    ov logical
    services (:,1) string
    groups (:,1) string
    alloc table
end

[n, n_sub] = size(ov);
if numel(services) ~= n || numel(groups) ~= n
    error("gmf:sizes", "ov, services, and groups must have one row per record.");
end
need = ["sub_band", "service", "primary", "limited_to"];
if ~all(ismember(need, string(alloc.Properties.VariableNames)))
    error("gmf:allocColumns", "alloc must have columns %s.", strjoin(need, ", "));
end
if ~islogical(alloc.primary)
    error("gmf:allocColumns", "alloc.primary must be logical (convert text such as ""true"" first).");
end
names = ["no_allocation", "secondary", "primary"];   % rank 1 < 2 < 3
lim = string(alloc.limited_to);
lim(ismissing(lim)) = "";
if ismember("others_status", string(alloc.Properties.VariableNames))
    others = string(alloc.others_status);
    others(ismissing(others) | others == "") = "secondary";
else
    others = repmat("secondary", height(alloc), 1);
end
if ~all(ismember(others, names(1:2)))
    error("gmf:allocColumns", "others_status must be secondary or no_allocation.");
end
rank = zeros(n, n_sub);
for i = 1:n
    svc = strtrim(split(services(i), ";"));
    grp = strtrim(split(groups(i), ";"));
    for j = find(ov(i, :))
        best = 1;
        rows = find(alloc.sub_band == j & ismember(string(alloc.service), svc));
        for r = rows(:)'
            if lim(r) == "" || any(grp == lim(r))
                best = max(best, 2 + alloc.primary(r));
            else
                best = max(best, find(names == others(r)));
            end
        end
        rank(i, j) = best;
    end
end
per_band = strings(n, n_sub);
per_band(rank > 0) = names(rank(rank > 0));
r = rank;
r(r == 0) = Inf;
least = min(r, [], 2);
status = repmat("out_of_range", n, 1);
status(isfinite(least)) = names(least(isfinite(least)));
gmf_log_rev1(app, sprintf("Allocation status: %d primary, %d secondary, %d no allocation, %d out of range", ...
    sum(status == "primary"), sum(status == "secondary"), sum(status == "no_allocation"), sum(status == "out_of_range")));
end
