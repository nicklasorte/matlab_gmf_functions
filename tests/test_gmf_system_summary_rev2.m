classdef test_gmf_system_summary_rev2 < matlab.unittest.TestCase
    % gmf_system_summary_rev2: rows with a blank or missing group key are
    % counted in a "(blank)" group instead of dropped, so the counts add up
    % to the rows of the table; an empty table stops with gmf:empty (red
    % team 2026-12-18 RT-03, RT-04). Made-up records.
    methods (TestClassSetup)
        function add_path(testCase)
            here = fileparts(mfilename("fullpath"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, "..", "src")));
        end
    end
    methods (Test)
        function blankKeysAreCounted(testCase)
            % 4 rows: system "A" twice, one missing, one "". By hand: two
            % groups, "(blank)" with 2 rows and "A" with 2; total 4.
            T = table(["A"; "A"; missing; ""], [30; 30.5; 31; 32], [-90; -91; -92; -93], ...
                [2700; 2710; 2720; 2730], [2705; 2715; 2725; 2735], ...
                VariableNames=["system", "lat", "lon", "lo", "hi"]);
            S = gmf_system_summary_rev2([], T, "system", lat="lat", lon="lon", lo="lo", hi="hi");
            testCase.verifyEqual(sum(S.n_records), 4);
            testCase.verifyEqual(sort(S.system), ["(blank)"; "A"]);
            testCase.verifyEqual(S.n_records(S.system == "(blank)"), 2);
            testCase.verifyEqual(S.lo_mhz(S.system == "(blank)"), 2720);
            testCase.verifyEqual(S.hi_mhz(S.system == "(blank)"), 2735);
        end

        function sameAsRev1WithoutBlanks(testCase)
            % With no blank key the result equals rev1's. By hand: same table.
            T = table(["A"; "B"; "A"], ["x"; "y"; "x"], [30; 31; 30], [-90; -91; -90], [2700; 2800; 2710], [2705; 2805; 2715], ...
                VariableNames=["system", "agency", "lat", "lon", "lo", "hi"]);
            a = gmf_system_summary_rev1([], T, ["system", "agency"], lat="lat", lon="lon", lo="lo", hi="hi");
            b = gmf_system_summary_rev2([], T, ["system", "agency"], lat="lat", lon="lon", lo="lo", hi="hi");
            testCase.verifyEqual(b, a);
        end

        function emptyTableStops(testCase)
            T = table(strings(0, 1), zeros(0, 1), zeros(0, 1), zeros(0, 1), zeros(0, 1), VariableNames=["system", "lat", "lon", "lo", "hi"]);
            testCase.verifyError(@() gmf_system_summary_rev2([], T, "system", lat="lat", lon="lon", lo="lo", hi="hi"), "gmf:empty");
        end
    end
end
