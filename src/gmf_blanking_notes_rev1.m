function B = gmf_blanking_notes_rev1(app, T)
%gmf_blanking_notes_rev1  Blanking notes in GMF text fields, parsed into sectors.
%
%   B = gmf_blanking_notes_rev1(app, T) reads the text fields of the GMF
%   records in T (SER and SUP required; AGN and NOT read when present) and
%   returns one row per record with:
%     blank_note            the text fields that mention blanking, as
%                           written, joined with " | " ("" when none)
%     blank_kind            sectors (azimuth sectors given), toward_point
%                           (a half-width toward a latitude and longitude),
%                           half_width (a half-width, no point),
%                           toward_named (a direction named, no angles),
%                           qualitative (blanking with nothing to compute),
%                           or "" (no blanking note)
%     blank_condition       required, conditional (MAY, IF, RECOMMEND, AS
%                           NECESSARY, DEPENDING), or ""
%     blank_sectors_deg     "a-b;c-d" in degrees true, clockwise from a to b
%     blank_half_width_deg  half-width of a toward_point or half_width note
%     blank_toward_lat_deg, blank_toward_lon_deg  the point (NaN otherwise)
%     blank_target          what the note names (after TO PROTECT, TOWARD
%                           THE, or DIRECTION OF THE)
%
%   GMF text wraps lines with commas, sometimes inside a word or a number,
%   and agency remark lines start with "+"; both are undone before parsing.
%   Parsing is a reading aid: blank_note keeps the text as written.
%
%   Errors: gmf:columns (no SER or SUP column).
%
%   Built-ins: regexp, regexprep, strjoin, str2double (textscan considered;
%   the notes are free text, so regular expressions fit better).
arguments
    app %#ok<INUSA> headless-first signature
    T table
end
v = string(T.Properties.VariableNames);
if ~all(ismember(["SER", "SUP"], v))
    error("gmf:columns", "gmf_blanking_notes_rev1 needs columns SER and SUP.");
end
fields = intersect(["SUP", "AGN", "NOT"], v, "stable");
n = height(T);
note = strings(n, 1); kind = strings(n, 1); cond = strings(n, 1); sect = strings(n, 1); tgt = strings(n, 1);
hw = NaN(n, 1); lat = NaN(n, 1); lon = NaN(n, 1);
for i = 1:n
    raw = strings(0, 1); txt = strings(0, 1);
    for f = fields
        t = upper(string(T.(f)(i)));
        if ismissing(t), t = ""; end
        if contains(t, "BLANK"), raw(end + 1) = strtrim(t); end %#ok<AGROW> a few fields
        txt(end + 1) = normalize_text(t); %#ok<AGROW>
    end
    if isempty(raw), continue, end
    note(i) = strjoin(raw, " | ");
    t = strjoin(txt, " . ");
    s = strings(0, 1);
    tc = char(t);
    dig = isstrprop(tc, "digit");
    stop = find(tc == '.');
    stop = stop(~(stop > 1 & stop < numel(tc) & dig(max(stop - 1, 1)) & dig(min(stop + 1, numel(tc)))));   % a decimal point isn't a sentence end (red team RT-05)
    for k = strfind(t, "BLANK")
        a = stop(find(stop < k, 1, "last")); if isempty(a), a = 0; end
        b = stop(find(stop > k, 1)); if isempty(b), b = numel(tc) + 1; end
        s(end + 1) = strtrim(string(tc(a + 1:b - 1))); %#ok<AGROW>
    end
    s = strjoin(unique(s, "stable"), " | ");
    cond(i) = "required";
    if ~isempty(regexp(s, '\<(MAY|IF|RECOMMEND\w*|AS NECESSARY|DEPENDING)\>', "once")), cond(i) = "conditional"; end
    pt = regexp(s, '(?:\+/-|\+-|PLUS/MINUS)\s*(\d+(?:\.\d+)?)\s*DEG\w*.*?(\d{2})(\d{2})(\d{2})([NS])\s*(\d{3})(\d{2})(\d{2})([EW])', "tokens", "once");
    hw_only = regexp(s, '(?:\+/-|\+-|PLUS/MINUS)\s*(\d+(?:\.\d+)?)', "tokens", "once");
    sec = regexp(s, '(?<![\d.])(\d{1,3}(?:\.\d+)?)\s*(?:DEGREES?|DGREES|DEG)?\s*(?:-|TO|AND)\s*(\d{1,3}(?:\.\d+)?)(?![\d.])', "tokens");
    if ~isempty(pt)
        kind(i) = "toward_point";
        hw(i) = str2double(pt{1});
        g = str2double(string(pt([2:4 6:8])));
        lat(i) = (g(1) + g(2) / 60 + g(3) / 3600) * (1 - 2 * (pt{5} == "S"));
        lon(i) = (g(4) + g(5) / 60 + g(6) / 3600) * (1 - 2 * (pt{9} == "W"));
    else
        keep = strings(0, 1);
        for q = 1:numel(sec)
            ab = str2double(string(sec{q}));
            if all(ab <= 360), keep(end + 1) = ab(1) + "-" + ab(2); end %#ok<AGROW>
        end
        if ~isempty(keep)
            kind(i) = "sectors"; sect(i) = strjoin(keep, ";");
        elseif ~isempty(hw_only)
            kind(i) = "half_width"; hw(i) = str2double(hw_only{1});
        elseif ~isempty(regexp(s, 'DIRECTION OF|TOWARDS?\>|RADAR DIRECTION', "once"))
            kind(i) = "toward_named";
        else
            kind(i) = "qualitative";
        end
    end
    tk = regexp(s, '(?:TO PROTECT|TOWARDS? THE|DIRECTION OF THE)\s+([A-Z0-9 ,/-]{3,60})', "tokens", "once");
    if ~isempty(tk), tgt(i) = strtrim(regexprep(string(tk{1}), '[ ,]+$', "")); end
end
B = table(string(T.SER), note, kind, cond, sect, hw, lat, lon, tgt, VariableNames=["SER", "blank_note", "blank_kind", ...
    "blank_condition", "blank_sectors_deg", "blank_half_width_deg", "blank_toward_lat_deg", "blank_toward_lon_deg", "blank_target"]);
end

function t = normalize_text(t)
% Undo GMF line wraps: ",+" and a leading "+" start a new remark line (but
% keep "+/-" and "+-"); a comma between two letters or two digits split a
% word or number; a comma between a letter and a digit was a space.
t = regexprep(t, ',\+', " ");
t = regexprep(t, '(?<!/)\+(?![/-])', " ");
t = regexprep(t, '(?<=[A-Z]),(?=[A-Z])', "");
t = regexprep(t, '(?<=\d),(?=\d)', "");
t = regexprep(t, '(?<=[A-Z]),(?=\d)|(?<=\d),(?=[A-Z])', " ");
t = strtrim(regexprep(t, '\s+', " "));
end
