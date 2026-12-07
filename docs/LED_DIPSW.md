# User LEDs and DIP Switches

The SDK provides functions in `minilib.h` to control the FPGA user LEDs and
read the DIP switches. Both sets of SDK indices start at zero.

| Board | LED indices | DIP switch indices |
| --- | --- | --- |
| SAKURA-X | 0–9 | 0–7 |
| CW305 | 0–2 | 0–3 |
| CW310 | 0-7 | 0-7 |

## Usage

```c
#include <minilib.h>

void show_switches(void)
{
    led_all_off();

    if (dipSwitchRead(0))
        led_on(0);
    if (dipSwitchRead(1))
        led_on(1);
}
```

Use `led_on(index)` and `led_off(index)` to control one LED.
`led_all_on()` and `led_all_off()` control all user LEDs.
`dipSwitchRead(index)` returns the switch input level as `0` or `1`.

For an out-of-range index, `led_on()` and `led_off()` have no effect, and
`dipSwitchRead()` returns `0`.
