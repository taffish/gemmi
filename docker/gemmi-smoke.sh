#!/bin/sh
set -eu

mode=${1:-all}

make_pdb() {
  output=$1
  cat > "${output}" <<'EOF'
HEADER    TAFFISH GEMMI SMOKE
TITLE     TWO-RESIDUE PEPTIDE
CRYST1   20.000   20.000   20.000  90.00  90.00  90.00 P 1           1
ATOM      1  N   GLY A   1       2.000   3.000   4.000  1.00 20.00           N
ATOM      2  CA  GLY A   1       3.200   3.500   4.500  1.00 18.00           C
ATOM      3  C   GLY A   1       4.300   2.500   4.100  1.00 17.00           C
ATOM      4  O   GLY A   1       5.400   2.900   3.800  1.00 16.00           O
ATOM      5  N   ALA A   2       4.000   1.200   4.100  1.00 19.00           N
ATOM      6  CA  ALA A   2       5.000   0.200   3.800  1.00 18.00           C
ATOM      7  C   ALA A   2       6.300   0.800   3.200  1.00 17.00           C
ATOM      8  O   ALA A   2       7.300   0.100   3.100  1.00 16.00           O
ATOM      9  CB  ALA A   2       4.500  -1.000   2.900  1.00 21.00           C
TER      10      ALA A   2
END
EOF
}

identity() {
  test "$(gemmi --version)" = "gemmi 0.7.5"
  gemmi --help 2>&1 | grep -F "Command-line utility that accompanies the GEMMI library" >/dev/null
  gemmi --help 2>&1 | grep -F "drg" >/dev/null
  gemmi --help 2>&1 | grep -F "mtz2cif" >/dev/null
  gemmi convert --help 2>&1 | grep -F "PDB, mmCIF, and mmJSON" >/dev/null
  python3 -c 'import importlib.metadata as md; import gemmi; assert md.version("gemmi") == "0.7.5"; assert gemmi.__version__ == "0.7.5"'
}

model() {
  tmp=$(mktemp -d /tmp/taf-gemmi-model.XXXXXX)
  trap 'rm -rf "${tmp}"' EXIT HUP INT TERM
  make_pdb "${tmp}/input.pdb"
  gemmi convert "${tmp}/input.pdb" "${tmp}/model.cif"
  test -s "${tmp}/model.cif"
  grep -F "_atom_site.Cartn_x" "${tmp}/model.cif" >/dev/null
  gemmi contents "${tmp}/model.cif" > "${tmp}/contents.txt"
  grep -E "Residue count excl\. solvent and buffer:[[:space:]]+2$" \
    "${tmp}/contents.txt" >/dev/null
  gemmi convert --minimal "${tmp}/model.cif" "${tmp}/roundtrip.pdb"
  test -s "${tmp}/roundtrip.pdb"
  grep -F " GLY A   1" "${tmp}/roundtrip.pdb" >/dev/null
  grep -F " ALA A   2" "${tmp}/roundtrip.pdb" >/dev/null
  rm -rf "${tmp}"
  trap - EXIT HUP INT TERM
}

cif() {
  tmp=$(mktemp -d /tmp/taf-gemmi-cif.XXXXXX)
  trap 'rm -rf "${tmp}"' EXIT HUP INT TERM
  cat > "${tmp}/sample.cif" <<'EOF'
data_demo
_entry.id DEMO
_cell.length_a 10.0
_cell.length_b 11.0
_cell.length_c 12.0
loop_
_demo.id
_demo.value
1 alpha
2 beta
EOF
  gemmi validate --fast "${tmp}/sample.cif"
  gemmi tags "${tmp}/sample.cif" > "${tmp}/tags.txt"
  grep -F "_cell.length_a" "${tmp}/tags.txt" >/dev/null
  gemmi cif2json "${tmp}/sample.cif" "${tmp}/sample.json"
  test -s "${tmp}/sample.json"
  grep -F '"_entry.id"' "${tmp}/sample.json" >/dev/null
  grep -F '"alpha"' "${tmp}/sample.json" >/dev/null
  rm -rf "${tmp}"
  trap - EXIT HUP INT TERM
}

python_api() {
  tmp=$(mktemp -d /tmp/taf-gemmi-python.XXXXXX)
  trap 'rm -rf "${tmp}"' EXIT HUP INT TERM
  make_pdb "${tmp}/input.pdb"
  python3 - "${tmp}/input.pdb" "${tmp}/python-output.cif" <<'PY'
import math
import sys

import gemmi

source, output = sys.argv[1:]
structure = gemmi.read_structure(source)
assert len(structure) == 1
assert structure[0].count_atom_sites() == 9
assert structure[0]["A"][0].name == "GLY"
assert structure.spacegroup_hm == "P 1"
assert math.isclose(structure.cell.volume, 8000.0, rel_tol=1e-12)

document = structure.make_mmcif_document()
document.write_file(output)
reread = gemmi.read_structure(output)
assert reread[0].count_atom_sites() == 9

spacegroup = gemmi.find_spacegroup_by_name("P 21 21 21")
assert spacegroup is not None
assert spacegroup.number == 19
assert len(spacegroup.operations()) == 4
print(gemmi.__version__)
PY
  test -s "${tmp}/python-output.cif"
  grep -F "_atom_site.Cartn_x" "${tmp}/python-output.cif" >/dev/null
  rm -rf "${tmp}"
  trap - EXIT HUP INT TERM
}

case "${mode}" in
  buildtime)
    identity
    model
    ;;
  identity)
    identity
    ;;
  model)
    model
    ;;
  cif)
    cif
    ;;
  python)
    python_api
    ;;
  all)
    identity
    model
    cif
    python_api
    ;;
  *)
    echo "unknown smoke mode: ${mode}" >&2
    exit 2
    ;;
esac
