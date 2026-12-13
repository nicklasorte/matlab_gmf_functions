function gmf = clean_gmf_rev1(app, gmf)
%clean_gmf_rev1  Clean GMF records the way Nick's GMF_Functions do, vectorized.
%
%   gmf = clean_gmf_rev1(app, gmf) takes the table from read_gmf_excel_rev1
%   and adds cleaned variables, leaving the GMF originals in place:
%     AgencyShort  short agency name (FAA, Commerce, Air Force, ...)
%     EquipName    transmitter equipment name after the G, C, or U prefix,
%                  up to the next comma, spaces removed ("G,WSR 88D,N/A" ->
%                  "WSR88D")
%     XALClean, XSCClean, XAHClean   comma lists made unique, with N/A and
%                  NaN entries dropped ("23,N/A,N/A" -> "23")
%     AntHeightM   first numeric antenna height in XAHClean, m (NaN if none)
%     NumAntHeights  number of distinct heights in XAH (more than 1 is noted)
%     IsStandby    true when SUP contains STANDBY ("STANDBY FOR M..."), the
%                  rev2 driver's note for a WSR-88D standby frequency
%
%   Ports the logic of these GMF_Functions (commit b76ec2a):
%     simplify_gmf_agency_name_rev1  -> AgencyShort
%     clean_gmf_tx_eut_rev1          -> EquipName
%     unique_and_remove_nan_rev1     -> XALClean, XSCClean, XAHClean
%     clean_gmf_tx_latlon_rev1       -> missing XLatDD and XLonDD become NaN
%   Built-ins: replace, extractBetween, split, unique, str2double, rowfun
%   considered; a per-row helper handles the comma lists.

arguments
    app
    gmf table
end

% --- Agency: simplify_gmf_agency_name_rev1 replacement list, same order.
agency_map = [ ...
    "Air Force, Department of the",                 "Air Force"
    "Army, Department of the",                      "Army"
    "Commerce, Department of",                      "Commerce"
    "Energy, Department of",                        "Energy"
    "Health and Human Services, Department of",     "HHS"
    "Interior, Department of the",                  "Interior"
    "National Aeronautics and Space Administration","NASA"
    "National Science Foundation",                  "NSF"
    "Navy, Department of the (U.S. Navy)",          "Navy"
    "Homeland Security, Department of",             "DHS"
    "Navy, Department of the (U.S. Marine Corps)",  "Marine Corps"
    "Federal Aviation Administration",              "FAA"
    "Social Security Administration",               "SSA"
    "Veterans Affairs, Department of",              "VA"
    "Transportation, Department of",                "DOT"
    "State, Department of",                         "State"
    "Agriculture, Department of",                   "Agriculture"
    "Justice, Department of",                       "Justice"
    "Treasury, Department of the",                  "Treasury"
    "---",                                          ","];
agency = gmf.Agency;
for k = 1:height(agency_map)
    agency = replace(agency, agency_map(k, 1), agency_map(k, 2));
end
gmf.AgencyShort = agency;

% --- Equipment: clean_gmf_tx_eut_rev1. Token after the first "G,", "C,",
% or "U," up to the next comma, with spaces removed.
gmf.EquipName = arrayfun(@equipment_name, gmf.XEQ);

% --- Comma lists: unique_and_remove_nan_rev1.
gmf.XALClean = arrayfun(@unique_list, gmf.XAL);
gmf.XSCClean = arrayfun(@unique_list, gmf.XSC);
gmf.XAHClean = arrayfun(@unique_list, gmf.XAH);

% --- Antenna height: numbers in the cleaned XAH list.
heights = arrayfun(@(s) str2double(split(s, ",")), gmf.XAHClean, UniformOutput=false);
heights = cellfun(@(h) h(isfinite(h)), heights, UniformOutput=false);
gmf.NumAntHeights = cellfun(@numel, heights);

% --- Standby frequency note.
gmf.IsStandby = contains(gmf.SUP, "STANDBY", IgnoreCase=true);
gmf.AntHeightM = cellfun(@first_or_nan, heights);

% --- Latitude and longitude: clean_gmf_tx_latlon_rev1 (already double;
% readtable gives NaN for blanks). Nothing to change; checked downstream.

gmf_log_rev1(app, sprintf("Cleaned %d GMF records", height(gmf)));
end

function name = equipment_name(xeq)
% Built-ins considered: regexp with tokens (used).
tok = regexp(xeq, "(?:^|,)\s*[GCU],([^,]*)", "tokens", "once");
if isempty(tok)
    name = "N/A";
    return
end
name = erase(string(tok{1}), " ");
if strlength(name) == 0
    name = "N/A";
end
end

function out = unique_list(s)
% Unique comma-separated entries, dropping NaN and N/A; "" if none remain.
parts = strtrim(split(s, ","));
parts = parts(strlength(parts) > 0 & ~contains(parts, "NaN") & ~contains(parts, "N/A"));
parts = unique(parts, "stable");
out = strjoin(parts, ",");
if isempty(parts)
    out = "";
end
end

function v = first_or_nan(h)
if isempty(h)
    v = NaN;
else
    v = h(1);
end
end
