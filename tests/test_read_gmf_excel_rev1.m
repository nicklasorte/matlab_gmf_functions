classdef test_read_gmf_excel_rev1 < matlab.unittest.TestCase
    %TEST_READ_GMF_EXCEL_REV1 Tests for read_gmf_excel_rev1 on synthetic Excel files.

    properties
        tmp
    end

    methods (TestClassSetup)
        function add_paths(testCase)
            here = fileparts(mfilename("fullpath"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, "..", "src")));
        end
    end

    methods (TestMethodSetup)
        function make_tmp(testCase)
            f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            testCase.tmp = string(f.Folder);
        end
    end

    methods (Test)
        function keepsNeededColumns(testCase)
            gmf = make_synthetic_gmf_rev1();
            gmf.CLA = repmat("X", height(gmf), 1);     % a column the reader must ignore
            f = fullfile(testCase.tmp, "g.xlsx");
            writetable(gmf, f);
            out = read_gmf_excel_rev1([], f);
            testCase.verifyEqual(height(out), 13);
            testCase.verifyFalse(ismember("CLA", out.Properties.VariableNames));
            testCase.verifyClass(out.FRQMHz, "double");
            testCase.verifyClass(out.XAH, "string");
            testCase.verifyEqual(out.GmfRow, (1:13)');
        end

        function numericHeightReadAsText(testCase)
            % Excel stores a lone height such as 25 as a number.
            gmf = make_synthetic_gmf_rev1();
            c = table2cell(gmf);
            c{1, 6} = 25;                              % XAH as a number
            f = fullfile(testCase.tmp, "n.xlsx");
            writecell([gmf.Properties.VariableNames; c], f);
            out = read_gmf_excel_rev1([], f);
            testCase.verifyEqual(out.XAH(1), "25");
        end

        function blanksBecomeEmptyOrNaN(testCase)
            gmf = make_synthetic_gmf_rev1();
            c = table2cell(gmf);
            c{2, 4} = [];                              % XAL blank
            c{2, 8} = [];                              % XLatDD blank
            f = fullfile(testCase.tmp, "b.xlsx");
            writecell([gmf.Properties.VariableNames; c], f);
            out = read_gmf_excel_rev1([], f);
            testCase.verifyEqual(out.XAL(2), "");
            testCase.verifyTrue(isnan(out.XLatDD(2)));
        end

        function extraTextColumnsWhenPresent(testCase)
            % extra_text: AGN is read (made-up remark), NOT isn't in the
            % file so it's left out without an error.
            gmf = make_synthetic_gmf_rev1();
            gmf.AGN = repmat("+TEST REMARK", height(gmf), 1);
            f = fullfile(testCase.tmp, "x.xlsx");
            writetable(gmf, f);
            out = read_gmf_excel_rev1([], f, extra_text=["AGN", "NOT"]);
            testCase.verifyEqual(out.AGN(1), "+TEST REMARK");
            testCase.verifyFalse(ismember("NOT", out.Properties.VariableNames));
            out0 = read_gmf_excel_rev1([], f);
            testCase.verifyFalse(ismember("AGN", out0.Properties.VariableNames));
        end

        function missingColumnErrors(testCase)
            gmf = make_synthetic_gmf_rev1();
            gmf.XEQ = [];
            f = fullfile(testCase.tmp, "bad.xlsx");
            writetable(gmf, f);
            testCase.verifyError(@() read_gmf_excel_rev1([], f), "gmf:columns");
        end
    end
end
