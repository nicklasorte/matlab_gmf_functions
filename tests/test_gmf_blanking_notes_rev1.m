classdef test_gmf_blanking_notes_rev1 < matlab.unittest.TestCase
    %TEST_GMF_BLANKING_NOTES_REV1 Blanking notes parsed from GMF text fields.
    %   Every note is made up in the shapes GMF text takes: line wraps
    %   written as commas (sometimes inside a word or number), "+" at the
    %   start of an agency remark line, sectors as "a-b", "a TO b", or
    %   "BETWEEN a DEGREES AND b DEGREES", and a half-width toward a point
    %   given as DDMMSS N / DDDMMSS W. Expected values worked out by hand.

    methods (TestClassSetup)
        function add_paths(testCase)
            here = fileparts(mfilename("fullpath"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, "..", "src")));
        end
    end

    methods (Test)
        function parsesEachShape(testCase)
            sup = ["SECTOR BLANKING FROM 175 TO 185 DEGREES"
                "BLANKING TO OCCUR BETWEEN 10-20,,30-40, AND 200-210 DEGREES"
                "TRANSMISSIONS MUST BE BLANKED BETWEEN 139 AND 1,44 DEGREES TO PROTECT TEST RADAR AT TESTTOWN"
                "BLANKING REQUIRED +/- 10 DEGREES TOWARDS THE TEST RADAR AT,TESTTOWN (350000N 0973000W)"
                "TRANSMISSIONS MAY NEED TO BE BLANKED BETWEEN 076 DEGREES AND 088 DEGREES"
                "TRANSMISSIONS WILL BE BLANKED IN THE DIRECTION OF THE ASR-11"
                ""
                "REQUIRED FOR TESTING"
                "SYSTEM BLANKING WILL NOTCH BETWEEN 330-010 DEGREES"
                "BLANK +-7"];
            agn = ["", "", "", "", "", "", "+BLANKED BETWEEN 301 DEGREES AND,+311 DEGREES TRUE NORTH", "", "", ""]';
            T = table("S" + (1:10)', sup, agn, VariableNames=["SER", "SUP", "AGN"]);
            B = gmf_blanking_notes_rev1([], T);
            % By hand:
            testCase.verifyEqual(B.blank_kind, ["sectors"; "sectors"; "sectors"; "toward_point"; "sectors"; ...
                "toward_named"; "sectors"; ""; "sectors"; "half_width"]);
            testCase.verifyEqual(B.blank_sectors_deg, ["175-185"; "10-20;30-40;200-210"; "139-144"; ""; "76-88"; ""; ...
                "301-311"; ""; "330-10"; ""]);
            testCase.verifyEqual(B.blank_condition, ["required"; "required"; "required"; "required"; "conditional"; ...
                "required"; "required"; ""; "required"; "required"]);
            % 35 deg 00' 00" N, 97 deg 30' 00" W
            testCase.verifyEqual(B.blank_half_width_deg([4 10]), [10; 7]);
            testCase.verifyEqual(B.blank_toward_lat_deg(4), 35, AbsTol=1e-9);
            testCase.verifyEqual(B.blank_toward_lon_deg(4), -97.5, AbsTol=1e-9);
            testCase.verifyTrue(all(isnan(B.blank_toward_lat_deg([1:3 5:10]))));
            testCase.verifySubstring(B.blank_target(3), "TEST RADAR AT TESTTOWN");
            testCase.verifySubstring(B.blank_target(4), "TEST RADAR AT");
            testCase.verifyEqual(B.blank_note(8), "");
            testCase.verifySubstring(B.blank_note(7), "BLANKED BETWEEN 301");
        end

        function decimalSectorsKeepTheirDecimals(testCase)
            % Red team 2026-12-16 RT-05: a decimal point is not a sentence
            % end, and a sector may have decimals. By hand: two sectors,
            % 9.5-19.5 and 172.3-182.3; required.
            T = table("S1", "BLANKING IS REQUIRED 9.5-19.5 AND 172.3-182.3 TRUE NORTH.", VariableNames=["SER", "SUP"]);
            B = gmf_blanking_notes_rev1([], T);
            testCase.verifyEqual(B.blank_kind, "sectors");
            testCase.verifyEqual(B.blank_sectors_deg, "9.5-19.5;172.3-182.3");
            testCase.verifyEqual(B.blank_condition, "required");
        end

        function onlySupIsEnough(testCase)
            % Without AGN or NOT columns the SUP text alone is read.
            T = table("S1", "SECTOR BLANKING FROM 5 TO 15 DEGREES", VariableNames=["SER", "SUP"]);
            B = gmf_blanking_notes_rev1([], T);
            testCase.verifyEqual(B.blank_sectors_deg, "5-15");
        end

        function needsSerialAndSup(testCase)
            T = table("S1", VariableNames="SER");
            testCase.verifyError(@() gmf_blanking_notes_rev1([], T), "gmf:columns");
        end
    end
end
