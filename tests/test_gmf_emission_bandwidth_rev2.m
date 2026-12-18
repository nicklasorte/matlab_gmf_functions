classdef test_gmf_emission_bandwidth_rev2 < matlab.unittest.TestCase
    % gmf_emission_bandwidth_rev2: only a valid ITU bandwidth code (three
    % numerals and one letter H, K, M or G that stands for the decimal
    % point; the first character is neither 0 nor K, M or G; 47 CFR
    % 2.202(b)(1) and ITU RR Appendix 1) gives a bandwidth; anything else
    % gives NaN (red team 2026-12-18 RT-01, RT-02). Made-up designators.
    methods (TestClassSetup)
        function add_path(testCase)
            here = fileparts(mfilename("fullpath"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, "..", "src")));
        end
    end
    methods (Test)
        function validCodes(testCase)
            % By hand: 2M80 = 2.8 MHz; 5M00 (first of the list) = 5 MHz;
            % 500K = 0.5 MHz; 1G20 = 1.2 GHz = 1200 MHz; 12M0 = 12 MHz;
            % 400H = 400 Hz = 0.0004 MHz; 12K5 = 12.5 kHz = 0.0125 MHz;
            % H002 = 0.002 Hz = 2e-9 MHz; lowercase 2m50 is 2M50 = 2.5 MHz.
            ems = ["2M80P0N"; "5M00,1M33"; "500KP0N"; "1G20"; "12M0"; "400H"; "12K5F3E"; "H002"; "2m50P0N"];
            bw = gmf_emission_bandwidth_rev2([], ems);
            testCase.verifyEqual(bw, [2.8; 5; 0.5; 1200; 12; 4e-4; 0.0125; 2e-9; 2.5], RelTol=1e-12);
        end

        function invalidCodesGiveNaN(testCase)
            % No valid 4-character code: a class only (G7W, M0N, K7W, N0N),
            % a leading zero (0H00, 0M00), a fourth character that isn't a
            % numeral or the unit (1M0X5), too short (2M8), blank, N/A,
            % missing. By hand: every one is NaN.
            ems = ["G7W"; "M0N"; "K7W"; "N0N"; "0H00N0N"; "0M00"; "1M0X5"; "2M8"; ""; "N/A"; missing];
            bw = gmf_emission_bandwidth_rev2([], ems);
            testCase.verifyTrue(all(isnan(bw)), compose("%g", bw));
            testCase.verifySize(bw, [11 1]);
        end

        function twoUnitLettersGiveNaN(testCase)
            % Exactly one unit letter: "1MM0" has two. By hand: NaN.
            testCase.verifyTrue(isnan(gmf_emission_bandwidth_rev2([], "1MM0")));
        end
    end
end
