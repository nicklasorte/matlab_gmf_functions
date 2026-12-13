function setup_matlab_gmf_functions_rev1()
%setup_matlab_gmf_functions_rev1  Put this repo's src folder on the path.
%
%   setup_matlab_gmf_functions_rev1() adds src/ to the MATLAB path. It does
%   nothing in a deployed (compiled) app, where the files are packaged.

if isdeployed
    return
end
here = fileparts(mfilename("fullpath"));
addpath(fullfile(here, "src"));
end
