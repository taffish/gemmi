gemmi 0.7.5-r1

Purpose
  Structural-biology and crystallography runtime containing the complete
  Gemmi command-line program and the upstream Python 3.11 module.

Usage
  taf-gemmi --help
  taf-gemmi -- --help
  taf-gemmi -- --version
  taf-gemmi gemmi SUBCOMMAND [OPTIONS...]
  taf-gemmi python3 SCRIPT.py [ARGS...]

Common workflows
  Convert PDB to mmCIF:
    taf-gemmi gemmi convert model.pdb model.cif

  Inspect a model and list residues:
    taf-gemmi gemmi contents model.cif
    taf-gemmi gemmi residues model.cif

  Validate CIF syntax and convert to JSON:
    taf-gemmi gemmi validate --fast input.cif
    taf-gemmi gemmi cif2json input.cif output.json

  Inspect reflection or map data:
    taf-gemmi gemmi mtz reflections.mtz
    taf-gemmi gemmi map density.map

  Run the Python API:
    taf-gemmi python3 analysis.py

Command mode
  gemmi is the default upstream command. Use -- for option-leading arguments
  to it. For subcommands, prefer the explicit form:
    taf-gemmi gemmi convert ...

  This keeps convert, mtz, map, and other subcommand names from being treated
  as separate container executables by automatic command mode.

Packaged capabilities
  Models: align, contact, contents, convert, crd, h, residues, rmsz, set,
  ss, and wcn.

  CIF/restraints: cif2json, cifdiff, drg, grep, json2cif, mondiff, tags,
  and validate.

  Reflections/maps: blobs, cif2mtz, ecalc, map, map2sf, mask, merge, mtz,
  mtz2cif, reindex, sf2map, sfcalc, and xds2mtz.

  Crystallography: fprime and sg.

  Python: upstream gemmi 0.7.5 API, type stubs, and gemmi.fetch helper.

Inputs and outputs
  Supported families include PDB, mmCIF, mmJSON, CIF/STAR, MTZ,
  structure-factor mmCIF, XDS_ASCII, and CCP4/MRC maps. Run:
    taf-gemmi gemmi SUBCOMMAND --help
  for the exact contract of a subcommand.

External data
  Most functions need no database. Optional data-dependent commands are:

  crd/rmsz
    Mount a Refmac/CCP4 monomer library and use --monomers=DIR or CLIBD_MON.

  drg
    Mount AceDRG tables and use --tables=DIR, ACEDRG_TABLES, or CCP4.

  Four-character PDB IDs
    The CLI resolves these against a mounted divided PDB archive via PDB_DIR;
    it does not download entries automatically.

  gemmi.fetch
    This optional Python helper performs explicit network retrieval. The app
    does not bundle or globally cache downloaded structures.

Platform and boundaries
  Native platforms: linux/amd64 and linux/arm64.
  No C++/Fortran SDK, CCP4 suite, monomer library, AceDRG tables, PDB mirror,
  refinement suite, phasing suite, docking tool, or molecular viewer is bundled.
  Successful parsing or conversion does not establish scientific validity.

Documentation
  Manual: https://gemmi.readthedocs.io/en/stable/
  Release: https://github.com/project-gemmi/gemmi/releases/tag/v0.7.5
  Full TAFFISH package guide: README.md

TAFFISH wrapper options
  --help       Show this package guide.
  --version    Show the TAFFISH package version.
  --compile    Print generated shell code instead of running it.
  --           Pass following option-leading arguments to gemmi.
