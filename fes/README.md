# Rush’n Attack / Green Beret on the FES DE25

This experimental MiSTer port uses the FES DE25 shell.
The `master` branch mirrors [upstream](https://github.com/MiSTer-devel/Arcade-RushnAttack_MiSTer).
Port changes live on `fes`.

Launch with the game's MRA and your own matching MAME set.
High scores are not saved.

## Changes from upstream

- The top uses `sys/emu_ports.vh` from the shell, declares nets before
  use in Quartus Pro and accepts downloads without wait states.
- The project uses VHDL-2008 for component binding and port maps.
- The sprite line buffer uses an inferred 1024 × 4 RAM with the
  original scan clear and two registered stages. The Cyclone V RAM
  wrapper is excluded from the build.
- The input definitions move from `rtl/HIDDEF.i` to `rtl/HIDDEF.vh`
  so the shell stages them and the licence scan includes them.
- Video and high-score signals are declared before use. The MRA
  selects Green Beret or Mr. Goemon.
