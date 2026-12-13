function gmf = name_systems_rev1(app, gmf, system_names)
%name_systems_rev1  Give each GMF record a standard system name.
%
%   gmf = name_systems_rev1(app, gmf, system_names) adds SystemName to the
%   table from clean_gmf_rev1 by exact lookup of EquipName in system_names
%   (gmf_system_names_rev1.csv, columns equip_name and system_name). The
%   lookup ignores case. A name that isn't in the table gets "".
%
%   The GMF spells one radar several ways (WSR88D, WSR-88D, UNSWSR88D,
%   AN/WSR88D), and a substring test would also catch other radars
%   (ETEWSR0074S is a commercial weather radar, not a WSR-88D), so names
%   are matched exactly. select_radars_rev1 stops on an in-scope record
%   whose name is "".
%
%   Built-ins: ismember, upper.

arguments
    app
    gmf table
    system_names table
end

keys = upper(strtrim(string(system_names.equip_name)));
if numel(unique(keys)) < numel(keys)
    error("gmf:systemNames", "gmf_system_names has a repeated equip_name.");
end
[found, idx] = ismember(upper(gmf.EquipName), keys);
gmf.SystemName = strings(height(gmf), 1);
gmf.SystemName(found) = string(system_names.system_name(idx(found)));

gmf_log_rev1(app, sprintf("Named %d of %d GMF records (%d equipment names not in the table)", ...
    sum(found), height(gmf), numel(unique(gmf.EquipName(~found)))));
end
