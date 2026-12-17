function gmf = read_gmf_excel_rev1(app, xlsx_file, opts)
%read_gmf_excel_rev1  Read the GMF columns the link budget needs from an Excel pull.
%
%   gmf = read_gmf_excel_rev1(app, xlsx_file) returns a table with one row
%   per GMF record and these variables (GMF field names kept):
%     SER      agency serial number (string)
%     FRQMHz   assigned frequency, MHz (double)
%     Service  station class service (string)
%     XAL      transmitter city (string)
%     XSC      transmitter state (string)
%     XAH      transmitter antenna height field, as text (string)
%     XEQ      transmitter equipment field (string)
%     XLatDD   transmitter latitude, decimal degrees (double)
%     XLonDD   transmitter longitude, decimal degrees (double)
%     Agency   agency name (string)
%     SUP      supplementary details, where standby frequencies are noted (string)
%     GmfRow   row number in the pull, which keeps the GMF file order (double)
%
%   The pull's other columns are not read, except text columns named in
%   opts.extra_text (for example ["AGN", "NOT"]), read when the pull has
%   them and left out when it doesn't. Errors with gmf:columns if a
%   needed column is missing.
%
%   Ported from the GMF read in init_start_retuning_2dot7ghz_rev2_linkbudget
%   (pull_gmf_excel_onedrive_rev2). Built-ins: detectImportOptions,
%   setvartype, readtable.

arguments
    app
    xlsx_file (1,1) string {mustBeFile}
    opts.extra_text (1, :) string = string.empty
end

text_vars = ["SER", "Service", "XAL", "XSC", "XAH", "XEQ", "Agency", "SUP"];
num_vars = ["FRQMHz", "XLatDD", "XLonDD"];
need = [text_vars, num_vars];

extra = opts.extra_text;
opts = detectImportOptions(xlsx_file, VariableNamingRule="preserve", TextType="string");
extra = extra(ismember(extra, string(opts.VariableNames)) & ~ismember(extra, need));
text_vars = [text_vars, extra];
missing = setdiff(need, string(opts.VariableNames));
if ~isempty(missing)
    error("gmf:columns", "GMF file %s is missing columns: %s", ...
        xlsx_file, strjoin(missing, ", "));
end

opts.SelectedVariableNames = cellstr([need, extra]);
opts = setvartype(opts, cellstr(text_vars), "string");
opts = setvartype(opts, cellstr(num_vars), "double");
gmf = readtable(xlsx_file, opts);

for v = text_vars
    gmf.(v) = strtrim(fillmissing(gmf.(v), "constant", ""));
end
gmf.GmfRow = (1:height(gmf))';

gmf_log_rev1(app, sprintf("Read %d GMF records from %s", height(gmf), xlsx_file));
end
