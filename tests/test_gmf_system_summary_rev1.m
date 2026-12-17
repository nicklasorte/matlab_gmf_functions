classdef test_gmf_system_summary_rev1 < matlab.unittest.TestCase
    %TEST_GMF_SYSTEM_SUMMARY_REV1 Tests for gmf_system_summary_rev1 (made-up records).

    methods (TestClassSetup)
        function add_paths(testCase)
            here = fileparts(mfilename("fullpath"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, "..", "src")));
        end
    end

    methods (Static)
        function T = records()
            T = table(["SYS-A"; "SYS-A"; "SYS-A"; "SYS-B"; "SYS-B"], ...
                ["Army"; "Army"; "Navy"; "FAA"; "FAA"], ...
                [30; 30.00001; 31; 40; 41], [-90; -90; -91; -100; -101], ...
                [2750; 2760; 2900; 3000; 3050], [2752; 2760; 3100; 3001; 3050], ...
                ["TX"; "TX"; "LA"; "OK"; "KS"], ...
                VariableNames=["system", "agency", "lat", "lon", "lo", "hi", "state"]);
        end
    end

    methods (Test)
        function counts_by_system(testCase)
            T = test_gmf_system_summary_rev1.records();
            S = gmf_system_summary_rev1([], T, "system", lat="lat", lon="lon", lo="lo", hi="hi", ...
                lists=["agency", "state"], site_tol_deg=1e-4);
            % By hand: SYS-A has 3 records; records 1 and 2 are 0.00001 deg
            % apart, inside 1e-4 deg, so 2 sites; band 2750 to 3100 MHz;
            % agencies Army;Navy; states LA;TX (sorted). SYS-B: 2 records,
            % 2 sites, 3000 to 3050 MHz, FAA, KS;OK.
            testCase.verifyEqual(S.system, ["SYS-A"; "SYS-B"]);
            testCase.verifyEqual(S.n_records, [3; 2]);
            testCase.verifyEqual(S.n_sites, [2; 2]);
            testCase.verifyEqual([S.lo_mhz S.hi_mhz], [2750 3100; 3000 3050]);
            testCase.verifyEqual(S.agency, ["Army;Navy"; "FAA"]);
            testCase.verifyEqual(S.state, ["LA;TX"; "KS;OK"]);
        end

        function two_keys_and_missing_location(testCase)
            T = test_gmf_system_summary_rev1.records();
            T.lat(4) = NaN;
            S = gmf_system_summary_rev1([], T, ["system", "agency"], lat="lat", lon="lon", lo="lo", hi="hi");
            % By hand: keys (SYS-A, Army) 2 records 1 site; (SYS-A, Navy) 1;
            % (SYS-B, FAA) 2 records, one without a location -> 1 site and
            % n_no_location 1.
            testCase.verifyEqual(height(S), 3);
            testCase.verifyEqual(S.n_sites, [1; 1; 1]);
            testCase.verifyEqual(S.n_no_location, [0; 0; 1]);
        end

        function rejects_unknown_column(testCase)
            T = test_gmf_system_summary_rev1.records();
            testCase.verifyError(@() gmf_system_summary_rev1([], T, "nope", lat="lat", lon="lon", lo="lo", hi="hi"), "gmf:columns");
        end
    end
end
