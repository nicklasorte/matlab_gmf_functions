function gmf = make_synthetic_gmf_rev1()
%make_synthetic_gmf_rev1  Synthetic GMF records for the inventory tests.
%
%   gmf = make_synthetic_gmf_rev1() returns a table shaped like
%   read_gmf_excel_rev1 output. Serials, cities, and locations are
%   invented; no GMF data. The rows cover the GMF shapes the cleaning
%   functions must handle: G, C, and U equipment prefixes, WSR 88D spelled
%   three ways, LAB BUILT, comma lists with N/A, two antenna heights, an
%   NG and a CAN serial, other agencies, and a SUP standby note (row 6).

faa = "Federal Aviation Administration";
doc = "Commerce, Department of";
aero = "Aeronautical Radionavigation";
met = "Meteorological Aids";

rows = {
%   SER            FRQMHz Service XAL            XSC   XAH                XEQ                       XLatDD    XLonDD    Agency  SUP
    "FAA 000001",  2705,  aero,   "TESTVILLE A", "VA", "20,N/A",          "G,ASR-9",                38.00000, -77.00000, faa, ""
    "FAA 000002",  2715,  aero,   "TESTVILLE A", "VA", "20",              "G,ASR-9",                38.00100, -77.00000, faa, ""
    "FAA 000003",  2750,  aero,   "TESTVILLE B", "VA", "15,N/A,N/A,N/A",  "G,ASR-11,N/A,N/A,N/A",   39.00000, -78.00000, faa, ""
    "FAA 000004",  2760,  aero,   "TESTVILLE B", "VA", "15,N/A,N/A,N/A",  "G,ASR-11,N/A",           39.00000, -78.00000, faa, ""
    "C   000005",  2765,  met,    "WXTOWN",      "OK", "30",              "G,WSR 88D,N/A",          35.00000, -97.00000, doc, ""
    "C   000006",  2770,  met,    "WXTOWN",      "OK", "30,N/A",          "G,WSR-88D,N/A",          35.00000, -97.00000, doc, "STANDBY FOR M2765.0"
    "C   000007",  2775,  met,    "LABCITY",     "OK", "10",              "U,LAB BUILT",            35.10000, -97.10000, doc, ""
    "NG  000008",  2780,  aero,   "PRIVATEFIELD","TX", "10",              "G,ASR-9",                30.00000, -95.00000, faa, ""
    "CAN 000009",  2785,  aero,   "NORTHTOWN",   "ON", "10",              "G,ASR-9",                45.00000, -75.00000, faa, ""
    "AF  000010",  2790,  met,    "AIRBASE",     "TX", "25",              "G,WSR 88D,N/A",          31.00000, -98.00000, "Air Force, Department of the", ""
    "FAA 000011",  2720,  aero,   "TESTVILLE C", "MD", "12",              "G,AN/ASR-8,N/A,N/A,N/A", 39.50000, -76.50000, faa, ""
    "FAA 000012",  2725,  aero,   "TESTVILLE D", "MD", "12,14",           "G,ASR-8",                39.60000, -76.60000, faa, ""
    "FAA 000013",  2795,  met,    "FAAWX",       "OK", "25",              "G,UNSWSR88D,N/A",        36.00000, -96.00000, faa, ""
    };

gmf = cell2table(rows, VariableNames=["SER", "FRQMHz", "Service", "XAL", "XSC", ...
    "XAH", "XEQ", "XLatDD", "XLonDD", "Agency", "SUP"]);
for v = ["SER", "Service", "XAL", "XSC", "XAH", "XEQ", "Agency", "SUP"]
    gmf.(v) = string(gmf.(v));
end
gmf.GmfRow = (1:height(gmf))';
end
