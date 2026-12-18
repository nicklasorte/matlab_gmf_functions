classdef test_setup_matlab_gmf_functions_rev1 < matlab.unittest.TestCase
    %TEST_SETUP_MATLAB_GMF_FUNCTIONS_REV1 setup_matlab_gmf_functions_rev1
    %   puts this repo's src folder on the path, once. The path is
    %   restored after each test.

    properties
        src
    end

    methods (TestMethodSetup)
        function save_path(testCase)
            p = path;
            testCase.addTeardown(@path, p);
            root = string(fullfile(fileparts(mfilename("fullpath")), ".."));
            testCase.src = string(fullfile(char(java.io.File(root).getCanonicalPath()), "src"));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));   % for the setup function
            on = split(string(path), pathsep);
            if ismember(testCase.src, on)
                rmpath(testCase.src);
            end
        end
    end

    methods (Test)
        function addsSrc(testCase)
            testCase.assertFalse(ismember(testCase.src, split(string(path), pathsep)));
            setup_matlab_gmf_functions_rev1();
            on = split(string(path), pathsep);
            % <repo>/src is on the path, at the front (addpath prepends)
            testCase.verifyTrue(ismember(testCase.src, on));
            testCase.verifyEqual(on(1), testCase.src);
            % A src function now resolves to this repo's copy
            testCase.verifyEqual(string(which("gmf_log_rev1")), fullfile(testCase.src, "gmf_log_rev1.m"));
        end

        function runningTwiceAddsOnce(testCase)
            setup_matlab_gmf_functions_rev1();
            setup_matlab_gmf_functions_rev1();
            % addpath of a folder already on the path moves it, not copies it: one entry
            testCase.verifyEqual(sum(split(string(path), pathsep) == testCase.src), 1);
        end

        function takesNoArguments(testCase)
            % Error path: the function has no inputs
            testCase.verifyError(@() setup_matlab_gmf_functions_rev1("x"), "MATLAB:TooManyInputs");
        end
    end
end
