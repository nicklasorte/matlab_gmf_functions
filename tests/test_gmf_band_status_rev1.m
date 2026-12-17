classdef test_gmf_band_status_rev1 < matlab.unittest.TestCase
    %TEST_GMF_BAND_STATUS_REV1 Tests for gmf_emission_bandwidth_rev1,
    %gmf_occupied_band_rev1, gmf_band_overlap_rev1, and
    %gmf_allocation_status_rev1. Synthetic values only.

    methods (TestClassSetup)
        function add_paths(testCase)
            here = fileparts(mfilename("fullpath"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, "..", "src")));
        end
    end

    methods (Test)
        function bandwidth_parses_first_designator(testCase)
            ems = ["2M80P0N"; "5M00,1M33"; "500KP0N"; "1G20"; "12M0"; "0H00"; "N0N"; ""; "N/A"; missing];
            % By hand: 2.80 MHz; 5.00 (first only); 0.500; 1200; 12.0;
            % 0 (0 Hz); no bandwidth -> NaN for the last four.
            expected = [2.8; 5; 0.5; 1200; 12; 0; NaN; NaN; NaN; NaN];
            bw = gmf_emission_bandwidth_rev1([], ems);
            testCase.verifyEqual(bw, expected, AbsTol=1e-12);
        end

        function occupied_band_point_and_band(testCase)
            frq = [2800; 2900; 2750; 3000];
            fru = [0; 3100; 2750; NaN];
            bw = [4; 2; NaN; 1];
            % By hand: 2800 +/- 2 -> [2798 2802]; band record [2900 3100];
            % fru equal to frq is a point with no bandwidth -> [2750 2750];
            % NaN fru -> point 3000 +/- 0.5 -> [2999.5 3000.5].
            [lo, hi] = gmf_occupied_band_rev1([], frq, fru, bw);
            testCase.verifyEqual([lo hi], [2798 2802; 2900 3100; 2750 2750; 2999.5 3000.5], AbsTol=1e-12);
        end

        function occupied_band_rejects_bad_sizes(testCase)
            % A scalar fru or bw applies to every record (documented), so
            % the mismatch here is bw with 3 values for 2 records.
            testCase.verifyError(@() gmf_occupied_band_rev1([], [1; 2], 0, [1; 1; 1]), "gmf:sizes");
        end

        function overlap_edges_and_points(testCase)
            edges = [2690 2700 2900 3000 3100];
            lo = [2700; 2899; 2900; 3100; 3100; 2600; 2695; 2900];
            hi = [2700; 2901; 3100; 3100; 3200; 2690; 2705; 2900.000];
            % By hand, sub-bands 1..4 = 2690-2700, 2700-2900, 2900-3000, 3000-3100:
            % 1 point at 2700 goes up -> sub-band 2
            % 2 band 2899-2901 -> 2 and 3
            % 3 band 2900-3100 -> 3 and 4 (touches 2900 edge only, not 2)
            % 4 point at 3100 -> last edge inclusive -> 4
            % 5 band 3100-3200 -> touches 3100 only -> none
            % 6 band 2600-2690 -> touches 2690 only -> none
            % 7 band 2695-2705 -> 1 and 2
            % 8 point at 2900 -> 3
            expected = logical([0 1 0 0; 0 1 1 0; 0 0 1 1; 0 0 0 1; 0 0 0 0; 0 0 0 0; 1 1 0 0; 0 0 1 0]);
            testCase.verifyEqual(gmf_band_overlap_rev1([], lo, hi, edges), expected);
        end

        function overlap_rejects_unsorted_edges(testCase)
            testCase.verifyError(@() gmf_band_overlap_rev1([], 1, 2, [3 2 4]), "gmf:edges");
        end

        function status_rules(testCase)
            alloc = table([2; 2; 2; 3; 3; 3; 4], ...
                ["ARNS"; "METAIDS"; "RADIOLOCATION"; "RADIOLOCATION"; "MRNS"; "METAIDS"; "RADIOLOCATION"], ...
                [true; true; false; true; true; true; true], ...
                [""; ""; "military"; "military"; ""; "nexrad"; "military"], ...
                [""; ""; "no_allocation"; "secondary"; ""; "no_allocation"; "secondary"], ...
                VariableNames=["sub_band", "service", "primary", "limited_to", "others_status"]);
            ov = logical([0 1 0 0;   % 1 ARNS in 2: primary
                          0 1 0 0;   % 2 radiolocation military in 2: secondary (lower case)
                          0 0 1 0;   % 3 radiolocation military in 3: primary
                          0 0 1 0;   % 4 radiolocation civil in 3: outside limit, others_status secondary
                          0 0 1 1;   % 5 MRNS band 3 and 4: primary in 3, none in 4 -> least = no_allocation
                          0 0 1 0;   % 6 METAIDS non-NEXRAD in 3: outside limit, others_status no_allocation
                          0 0 1 0;   % 7 METAIDS NEXRAD in 3: primary
                          0 1 0 0;   % 8 two services ARNS;MOBILE in 2: most protected = primary
                          0 0 0 0;   % 9 no sub-band: out_of_range
                          1 0 0 0]); % 10 ARNS in 1 (nothing allocated): no_allocation
            svc = ["ARNS"; "RADIOLOCATION"; "RADIOLOCATION"; "RADIOLOCATION"; "MRNS"; "METAIDS"; "METAIDS"; "ARNS;MOBILE"; "ARNS"; "ARNS"];
            grp = ["civil"; "military"; "military"; "civil"; "military"; "civil"; "nexrad"; "civil"; "civil"; "civil"];
            expected = ["primary"; "secondary"; "primary"; "secondary"; "no_allocation"; "no_allocation"; ...
                "primary"; "primary"; "out_of_range"; "no_allocation"];
            [status, per_band] = gmf_allocation_status_rev1([], ov, svc, grp, alloc);
            testCase.verifyEqual(status, expected);
            % Record 5 per sub-band: "", "", primary, no_allocation.
            testCase.verifyEqual(per_band(5, :), ["", "", "primary", "no_allocation"]);
        end

        function status_others_default_secondary(testCase)
            % No others_status column: a record outside the limit gets
            % "secondary" (documented default). By hand: civil record,
            % primary row limited to military -> secondary.
            alloc = table(1, "RL", true, "military", VariableNames=["sub_band", "service", "primary", "limited_to"]);
            testCase.verifyEqual(gmf_allocation_status_rev1([], true, "RL", "civil", alloc), "secondary");
        end

        function status_rejects_text_primary(testCase)
            % primary read from a CSV as text ("true") must be converted
            % by the caller; the function errors instead of doing string math.
            alloc = table(1, "A", "true", "", VariableNames=["sub_band", "service", "primary", "limited_to"]);
            testCase.verifyError(@() gmf_allocation_status_rev1([], true, "A", "x", alloc), "gmf:allocColumns");
        end

        function status_rejects_size_mismatch(testCase)
            alloc = table(1, "A", true, "", VariableNames=["sub_band", "service", "primary", "limited_to"]);
            testCase.verifyError(@() gmf_allocation_status_rev1([], true(2, 1), "A", "x", alloc), "gmf:sizes");
        end
    end
end
