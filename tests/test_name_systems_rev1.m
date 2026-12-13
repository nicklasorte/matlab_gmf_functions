classdef test_name_systems_rev1 < matlab.unittest.TestCase
    %TEST_NAME_SYSTEMS_REV1 Unit tests for name_systems_rev1.

    properties
        names
    end

    properties (TestParameter)
        % Cleaned GMF equipment name -> system name (committed table).
        variant = struct( ...
            "wsr_plain",   {{"WSR88D", "WSR-88D"}}, ...
            "wsr_dash",    {{"WSR-88D", "WSR-88D"}}, ...
            "wsr_uns",     {{"UNSWSR88D", "WSR-88D"}}, ...
            "wsr_nexrad",  {{"UNSNEXRADWSR-88D", "WSR-88D"}}, ...
            "asr8_an",     {{"AN/ASR-8", "ASR-8"}}, ...
            "asr9_wes",    {{"WESASR9", "ASR-9"}}, ...
            "gpn30",       {{"AN/GPN-30", "GPN-30"}}, ...
            "lab",         {{"LABBUILT", "LAB BUILT"}}, ...
            "ete_not_wsr", {{"ETEWSR0074S", "WSR-74S"}}, ...
            "lower_case",  {{"asr-11", "ASR-11"}}, ...
            "unknown",     {{"NEWRADAR", ""}})
    end

    methods (TestClassSetup)
        function add_paths(testCase)
            here = fileparts(mfilename("fullpath"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, "..", "src")));
            testCase.names = readtable(fullfile(here, "..", "config", "gmf_system_names_rev1.csv"), ...
                TextType="string", Delimiter=",", ReadVariableNames=true, NumHeaderLines=0, ...
                VariableNamingRule="preserve");
        end
    end

    methods (Test)
        function variants(testCase, variant)
            g = table(variant{1}, VariableNames="EquipName");
            out = name_systems_rev1([], g, testCase.names);
            testCase.verifyEqual(out.SystemName, variant{2});
        end

        function noCommercialWeatherRadarIsWsr88d(testCase)
            ete = testCase.names(startsWith(testCase.names.equip_name, "ETE"), :);
            testCase.verifyNotEmpty(ete);
            testCase.verifyFalse(any(ete.system_name == "WSR-88D"));
        end

        function repeatedNameErrors(testCase)
            bad = [testCase.names; testCase.names(1, :)];
            testCase.verifyError(@() name_systems_rev1([], table("ASR-9", VariableNames="EquipName"), bad), ...
                "gmf:systemNames");
        end

        function tableHasNoRepeats(testCase)
            k = upper(testCase.names.equip_name);
            testCase.verifyEqual(numel(unique(k)), numel(k));
        end
    end
end
