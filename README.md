# gemmi

`gemmi` packages Gemmi for TAFFISH.

Package identity:

- name: `gemmi`
- command: `taf-gemmi`
- kind: `tool`
- version: `0.7.5-r1`
- container image: `ghcr.io/taffish/gemmi:0.7.5-r1`
- upstream tag: `v0.7.5`
- runtime version: `gemmi 0.7.5`
- native platforms: `linux/amd64`, `linux/arm64`
- license: Apache-2.0 for the TAFFISH app packaging
- upstream license: `MPL-2.0 OR LGPL-3.0-only`
- upstream: [project-gemmi/gemmi](https://github.com/project-gemmi/gemmi)

## What This App Packages

Gemmi is a structural-biology and macromolecular-crystallography library. It
works with coordinate models, CIF-family data, reflection data, density maps,
and crystallographic symmetry. This app packages both supported user-facing
runtime layers:

- the complete `gemmi` command-line program and all of its subcommands
- the official Gemmi 0.7.5 Python module for CPython 3.11, including type stubs
  and the optional `gemmi.fetch` helper

The CLI is built from the exact `v0.7.5` source tag. The architecture-specific
Python wheel is supplied by the same upstream project at PyPI and is verified
by SHA256 during the image build.

## Scope

The packaged CLI covers:

- PDB, mmCIF, mmJSON, and generic CIF parsing, validation, conversion, search,
  comparison, and editing
- MTZ and structure-factor mmCIF inspection, conversion, merging, reindexing,
  and map-coefficient operations
- CCP4/MRC map inspection, masking, map-to-reflection, and reflection-to-map
  operations
- structural contacts, residue listing, sequence alignment, secondary
  structure, hydrogen handling, geometry, symmetry, and structure factors
- monomer restraint operations when the user supplies the required CCP4 or
  AceDRG data
- the upstream Python API for models, CIF documents, reflections, maps,
  crystallographic calculations, and symmetry

This app does not package the C++/Fortran development SDK, WebAssembly tools,
CCP4 itself, the Refmac monomer library, AceDRG tables, or a local PDB mirror.

## Container Contents

The default executable is `gemmi`. Its subcommands in 0.7.5 are:

| Group | Subcommands |
| --- | --- |
| Models | `align`, `contact`, `contents`, `convert`, `crd`, `h`, `residues`, `rmsz`, `set`, `ss`, `wcn` |
| CIF and restraints | `cif2json`, `cifdiff`, `drg`, `grep`, `json2cif`, `mondiff`, `tags`, `validate` |
| Reflections and maps | `blobs`, `cif2mtz`, `ecalc`, `map`, `map2sf`, `mask`, `merge`, `mtz`, `mtz2cif`, `reindex`, `sf2map`, `sfcalc`, `xds2mtz` |
| Crystallography | `fprime`, `sg` |

`python3` imports the packaged `gemmi` module without environment activation.
The runtime is installed under `/opt/gemmi`; the exact source archive,
checksums, build metadata, and licenses are retained there for provenance.

## Usage

Show TAFFISH app help:

```sh
taf-gemmi --help
```

Show the upstream command list or version:

```sh
taf-gemmi -- --help
taf-gemmi -- --version
```

Convert a PDB model to mmCIF:

```sh
taf-gemmi gemmi convert model.pdb model.cif
```

Inspect a coordinate model and list its residues:

```sh
taf-gemmi gemmi contents model.cif
taf-gemmi gemmi residues model.cif
```

Validate CIF syntax and convert CIF to JSON:

```sh
taf-gemmi gemmi validate --fast input.cif
taf-gemmi gemmi cif2json input.cif output.json
```

Inspect an MTZ file or a CCP4 map:

```sh
taf-gemmi gemmi mtz reflections.mtz
taf-gemmi gemmi map density.map
```

Use the Python API:

```sh
taf-gemmi python3 analysis.py
```

Example `analysis.py`:

```python
import gemmi

structure = gemmi.read_structure("model.cif")
print(gemmi.__version__)
print(structure.cell.volume)
print(structure[0].count_atom_sites())
```

## Command Mode

`taf-gemmi` uses `gemmi` as its default upstream command. Use `--` for an
option-leading argument to that default command, such as
`taf-gemmi -- --version`.

Because Gemmi workflows normally begin with a subcommand, the recommended
explicit form is `taf-gemmi gemmi SUBCOMMAND ...`. This prevents TAFFISH
automatic command mode from interpreting `convert`, `mtz`, or another
subcommand as a separate executable. Use `taf-gemmi python3 SCRIPT.py` for the
Python layer.

## Inputs and Outputs

Gemmi reads and writes formats including PDB, PDBx/mmCIF, mmJSON, generic
CIF/STAR, MTZ, structure-factor mmCIF, XDS_ASCII, and CCP4/MRC maps. The exact
input/output contract depends on the selected subcommand; inspect it with:

```sh
taf-gemmi gemmi SUBCOMMAND --help
```

Most inspection commands write text to standard output. Conversion and map or
reflection commands usually accept explicit input and output paths. Keep those
paths under a host directory made available to the container runtime.

## External Data

Most Gemmi functionality is self-contained and requires no database. Three
optional data families are intentionally not embedded:

- `gemmi crd` and `gemmi rmsz` need a Refmac/CCP4 monomer library. Pass
  `--monomers=DIR` or set `CLIBD_MON` to a mounted directory.
- `gemmi drg` needs AceDRG statistical tables. Pass `--tables=DIR`, set
  `ACEDRG_TABLES`, or mount a CCP4 tree and set `CCP4`.
- a four-character PDB identifier is resolved against a local divided PDB
  archive through `PDB_DIR`; it is not downloaded automatically by the CLI.

For example:

```sh
taf-gemmi gemmi rmsz --monomers=ccp4-monomers model.cif
taf-gemmi gemmi drg --tables=acedrg-tables ligand.cif ligand-restraints.cif
```

The Python helper `gemmi.fetch` can make an explicit network request to public
PDB services. No fetched file is cached globally by this app, and all release
smoke tests run offline.

## Resources and Platform

The image has native `linux/amd64` and `linux/arm64` builds. The CLI is a
stripped source-built executable with statically linked internal zlib; the
Python extension is an upstream manylinux wheel for the matching architecture.
Routine parsing and conversion are lightweight. Large maps, reflection sets,
assemblies, and Python array operations can require memory proportional to the
input data.

The final image excludes compilers, CMake, headers, static development
libraries, build caches, and upstream test suites. It retains only the runtime,
Python module, documentation, licenses, provenance, and exact source archive.

## Boundaries

Gemmi provides file and crystallographic operations; it is not a refinement,
phasing, docking, or molecular-visualization suite. A syntactically valid CIF
or successfully converted structure is not necessarily scientifically correct.
Users remain responsible for selecting appropriate dictionaries, conventions,
space groups, map coefficients, and validation criteria.

The Python API is the upstream API without a TAFFISH-specific wrapper. The
container is a runtime rather than a C++ SDK; use upstream source or a dedicated
development image when compiling software against Gemmi headers is required.

## Troubleshooting

- If a subcommand is treated as an executable, use the explicit form
  `taf-gemmi gemmi SUBCOMMAND ...`.
- If `crd` or `rmsz` asks for `CLIBD_MON`, mount the CCP4 monomer library and
  pass `--monomers=DIR` or set the variable for that run.
- If `drg` cannot find its tables, pass `--tables=DIR` or configure
  `ACEDRG_TABLES`.
- If a PDB code cannot be expanded, supply a file path or mount a divided PDB
  archive and set `PDB_DIR`.
- If an output is not visible on the host, write it below the mounted working
  directory rather than an internal container-only path.

## Testing

Independent offline smoke tests cover:

- exact CLI and Python 0.7.5 identity plus stable command/help markers
- a real PDB-to-mmCIF-to-PDB model round trip and model-content inspection
- CIF syntax validation, tag enumeration, and CIF-to-JSON conversion
- Python model parsing, mmCIF writing and rereading, unit-cell arithmetic, and
  space-group operations
- native-library resolution for both the CLI and Python extension

These tiny deterministic checks validate packaging and representative runtime
paths. They do not replace scientific validation on production structures,
reflection data, or maps.

## License and Citation

The TAFFISH app repository and wrapper metadata are Apache-2.0. Gemmi is offered
upstream under MPL-2.0 or, at the user's option, LGPL-3.0-only. Its license and
exact corresponding source archive are retained in the image. Bundled and
system dependencies retain their own licenses.

Please cite:

> Wojdyr M. Gemmi: A library for structural biology. Journal of Open Source
> Software. 2022;7(73):4200. https://doi.org/10.21105/joss.04200

Upstream manual: <https://gemmi.readthedocs.io/en/stable/>

Upstream release: <https://github.com/project-gemmi/gemmi/releases/tag/v0.7.5>
