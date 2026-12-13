classdef test_clean_gmf_rev1 < matlab.unittest.TestCase
    %TEST_CLEAN_GMF_REV1 Unit tests for clean_gmf_rev1.
    %   Expected values come from reading GMF_Functions (b76ec2a) by hand,
    %   not from clean_gmf_rev1.

    properties (TestParameter)
        % Raw XEQ -> cleaned name, per clean_gmf_tx_eut_rev1.
        xeq = struct( ...
            "wsr_space",   {{"G,WSR 88D,N/A", "WSR88D"}}, ...
            "wsr_dash",    {{"G,WSR-88D,N/A", "WSR-88D"}}, ...
            "asr11_long",  {{"G,ASR-11,N/A,N/A,N/A", "ASR-11"}}, ...
            "asr8_an",     {{"G,AN/ASR-8,N/A", "AN/ASR-8"}}, ...
            "asr9_only",   {{"G,ASR-9", "ASR-9"}}, ...
            "lab_built",   {{"U,LAB BUILT", "LABBUILT"}}, ...
            "c_prefix",    {{"C,ASR-9", "ASR-9"}}, ...
            "no_prefix",   {{"ASR-9", "N/A"}}, ...
            "blank",       {{"", "N/A"}})
        % Raw comma list -> cleaned list, per unique_and_remove_nan_rev1.
        xah = struct( ...
            "trailing_na", {{"23,N/A,N/A,N/A", "23"}}, ...
            "single",      {{"99", "99"}}, ...
            "only_na",     {{"N/A", ""}}, ...
            "nan_text",    {{"NaN", ""}}, ...
            "repeat",      {{"12,12,N/A", "12"}}, ...
            "two_values",  {{"12,14", "12,14"}}, ...
            "blank",       {{"", ""}})
    end

    methods (TestClassSetup)
        function add_paths(testCase)
            here = fileparts(mfilename("fullpath"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(here, "..", "src")));
        end
    end

    methods (Test)
        function equipmentName(testCase, xeq)
            gmf = one_row(XEQ=xeq{1});
            out = clean_gmf_rev1([], gmf);
            testCase.verifyEqual(out.EquipName, xeq{2});
        end

        function commaList(testCase, xah)
            gmf = one_row(XAH=xah{1});
            out = clean_gmf_rev1([], gmf);
            testCase.verifyEqual(out.XAHClean, xah{2});
        end

        function agencyShortNames(testCase)
            names = ["Federal Aviation Administration"; "Commerce, Department of"; ...
                "Air Force, Department of the"; "NON-GOVERNMENT"];
            gmf = one_row();
            gmf = repmat(gmf, 4, 1);
            gmf.Agency = names;
            out = clean_gmf_rev1([], gmf);
            testCase.verifyEqual(out.AgencyShort, ["FAA"; "Commerce"; "Air Force"; "NON-GOVERNMENT"]);
        end

        function antennaHeightFirstNumber(testCase)
            gmf = repmat(one_row(), 3, 1);
            gmf.XAH = ["23,N/A"; "12,14"; "N/A"];
            out = clean_gmf_rev1([], gmf);
            testCase.verifyEqual(out.AntHeightM, [23; 12; NaN]);
            testCase.verifyEqual(out.NumAntHeights, [1; 2; 0]);
        end

        function originalsKept(testCase)
            gmf = one_row(XEQ="G,WSR 88D,N/A", XAH="30,N/A");
            out = clean_gmf_rev1([], gmf);
            testCase.verifyEqual(out.XEQ, "G,WSR 88D,N/A");
            testCase.verifyEqual(out.XAH, "30,N/A");
        end

        function standbyNote(testCase)
            gmf = repmat(one_row(), 3, 1);
            gmf.SUP = ["STANDBY FOR M2760.0"; "standby for m2760.0"; "OPERATIONAL"];
            out = clean_gmf_rev1([], gmf);
            testCase.verifyEqual(out.IsStandby, [true; true; false]);
        end

        function syntheticTableShape(testCase)
            gmf = make_synthetic_gmf_rev1();
            out = clean_gmf_rev1([], gmf);
            testCase.verifyEqual(height(out), height(gmf));
            testCase.verifyClass(out.EquipName, "string");
            testCase.verifyClass(out.AntHeightM, "double");
        end
    end
end

function gmf = one_row(opts)
arguments
    opts.XEQ (1,1) string = "G,ASR-9"
    opts.XAH (1,1) string = "20"
    opts.SUP (1,1) string = ""
end
gmf = table("FAA 000001", 2705, "Aeronautical Radionavigation", "TOWN", "VA", ...
    opts.XAH, opts.XEQ, 38, -77, "Federal Aviation Administration", opts.SUP, ...
    VariableNames=["SER", "FRQMHz", "Service", "XAL", "XSC", "XAH", "XEQ", ...
    "XLatDD", "XLonDD", "Agency", "SUP"]);
end
