# Rush'n Attack for FES

**This is the [FES](https://github.com/fes-system/fes) version, for the DE25-Nano.** It builds the arcade games Rush'n Attack (Green Beret) and Mr. Goemon as `mister.rshnatk`, from [MiSTer-devel/Arcade-RushnAttack_MiSTer](https://github.com/MiSTer-devel/Arcade-RushnAttack_MiSTer). The work is on the `fes` branch.

What FES changed:

- The sprite line buffer is rebuilt from block RAM that the DE25 has.
- High scores are not saved. The game ROMs are not in this repository: you supply your own MAME set.

Every change, with its reason, is in [fes/README.md](fes/README.md). Games tested on FES are listed at [fes-system.org](https://fes-system.org/cores/).

Upstream's README, with its credits and the MiSTer instructions, is [README.txt](README.txt).
