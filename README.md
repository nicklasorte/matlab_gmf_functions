# matlab_gmf_functions

Reusable MATLAB functions for reading and cleaning Government Master File
(GMF) frequency assignment records. **No GMF data goes in this repo**: no
pulls, extracts, serials, or outputs. Tests use synthetic records only.

## Where things live

| Repo | Holds |
| --- | --- |
| `matlab_gmf_functions` (this repo, public) | Generic GMF reading, cleaning, and system naming |
| [matlab_retuning_linkbudget](https://github.com/nicklasorte/matlab_retuning_linkbudget) (public) | Generic radar retuning link budget code that uses these functions |

The other repos pull this one at a pinned commit with their setup
functions, so you rarely need to clone it yourself.

## Functions

| Function | What it does |
| --- | --- |
| `read_gmf_excel_rev1` | Reads the GMF columns most analyses need from an Excel pull, as typed columns, and adds `GmfRow` (file order) |
| `clean_gmf_rev1` | Short agency names, equipment name from XEQ, comma lists without N/A, first antenna height, standby note from SUP. Vectorized port of `simplify_gmf_agency_name_rev1`, `unique_and_remove_nan_rev1`, `clean_gmf_tx_eut_rev1`, and `clean_gmf_tx_latlon_rev1` from `GMF_Functions` |
| `name_systems_rev1` | Standard system name by exact lookup of the equipment name in a table |
| `gmf_emission_bandwidth_rev1` | Necessary bandwidth (MHz) of the first emission designator in EMS |
| `gmf_occupied_band_rev1` | Lower and upper edge of each record's occupied band: FRQ to FRU for a band record, else FRQ plus or minus half the bandwidth |
| `gmf_band_overlap_rev1` | Which sub-bands each occupied band overlaps (positive width; a point on an inner edge goes to the sub-band above) |
| `gmf_allocation_status_rev1` | Primary, secondary, no allocation, or out of range for each record, from a table of allocations with optional user limits |
| `gmf_system_summary_rev1` | Records, sites (within a tolerance), records with no location, band edges, and value lists for each group of records |
| `gmf_log_rev1` | Progress messages to an app text box or the command window |

`config/gmf_system_names_rev1.csv` maps cleaned GMF equipment names to
system names for 2700-3000 MHz radars. Every row names its source; unsure
rows are marked in `verify_flag`.

## Use

```matlab
setup_matlab_gmf_functions_rev1
gmf = read_gmf_excel_rev1([], "path/to/gmf_pull.xlsx");
gmf = clean_gmf_rev1([], gmf);
names = readtable("config/gmf_system_names_rev1.csv", TextType="string");
gmf = name_systems_rev1([], gmf, names);
```

Pass `app = []` for headless runs.

## Test

```matlab
results = runtests("tests")
```

MATLAB R2025b.
