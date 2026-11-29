# Pseudo-Random Numbers

The VexRiscv SDK exposes a 32-bit hardware LFSR through `rand()` and
`srand()` in `minilib.h`.

```c
#include <stdint.h>
#include <minilib.h>

uint32_t sample_lfsr(void)
{
    return (uint32_t)rand();
}
```

`rand()` reads the current LFSR output. Cast its signed `int` result to
`uint32_t` to use the full 32-bit word. The LFSR advances on each hardware
clock cycle, so samples depend on when the reads occur.

`srand(seed)` writes the seed register. Use a nonzero seed. In the current
RTL, the LFSR loads its state during reset, and the same reset restores the
seed register to its default. A call to `srand()` during normal execution
therefore does not restart the sequence.

Use the LFSR for workloads that can tolerate predictable output.
