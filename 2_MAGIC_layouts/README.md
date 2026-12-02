# 2_MAGIC_layouts: the layouts (all DRC 0)

One folder per block. Open a layout from inside its folder:

```
cd cla4
magic -T ../SCN6M_DEEP.09.tech27 cla4
```

In Magic press `x` to expand the cells, then type `:drc check` and `:drc count` (it reports 0).

| Folder | Block | Question |
|---|---|---|
| `cla4` | 4-bit CLA | Q1-3 |
| `dff` | D flip-flop | Q1-3 |
| `reg4` | DFF -> CLA -> DFF (full registered circuit) | Q1-5 |
| `simd_gate` | carry-gating cell | Q2-1 |
| `add8_base` | baseline 8-bit adder | Q2-2 |
| `add8_simd` | SIMD 8-bit adder | Q2-2 |

Each folder holds the top layout `<block>.mag`, every cell it uses (`<cell>.mag`; `<cell>_m.mag` is the
cell's metal/pin view), `<block>.tcl` (the Magic batch commands that drew, DRC-checked and extracted it)
and `<block>_flat.spice` (Magic's raw `ext2spice` output). `SCN6M_DEEP.09.tech27` is the technology file.
