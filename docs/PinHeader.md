# Configurable Pin Header

## library Pin Header Usage

Our library privides a simple way to configure the pin header of the target board.

```c
# include <minilib.h>

void some_function(void)
{
	// Configure 0-th pin of the pin header as output and set it to high.
	pinMode(0, PIN_MODE_OUTPUT);
	pinHeaderWrite(0, 1);

	// Configure 1-th pin of the pin header as input and read its value.
	pinMode(1, PIN_MODE_INPUT);
	int value = pinHeaderRead(1);
	// Do something with the value...
}
```

Available pin number depends on the target board. See below for the pin number mapping of the pin header of the target board.

Use the zero-based number in the `Pin header number` column for `pinMode()`,
`pinHeaderWrite()`, and `pinHeaderRead()`. The valid range is 0–9 on SAKURA-X
and 0–27 on CW305. For an out-of-range number, `pinMode()` and
`pinHeaderWrite()` have no effect, and `pinHeaderRead()` returns 0.

## Pin Header Mapping
### SAKURA-X
SAKURA-X board had 14 pin header (CN8), but some of them are tied to supplied voltages and GND.
Therefore, 10 pins are available for general purpose I/O.
The CN8 GPIO signals use 2.5 V logic (LVCMOS25).
Currently, FMC is not treated as a general-purpose I/O, so the pin header is not available for FMC.
The following table shows the mapping of the pin header.

| CN8 pin | Pin header number | Function |
| --- | --- | --- |
| 1 | 0 | GPIO |
| 2 | 1 | GPIO |
| 3 | 2 | GPIO |
| 4 | 3 | GPIO |
| 5 | 4 | GPIO |
| 6 | 5 | GPIO |
| 7 | 6 | GPIO |
| 8 | 7 | GPIO |
| 9 | 8 | GPIO |
| 10 | 9 | GPIO |
| 11 | - | GND |
| 12 | - | 2.5V |
| 13 | - | GND |
| 14 | - | 12V |

### CW305
CW305 board has 40 pin header (JP3) and 20 pin ChipWhisperer Connector.
Both of them are partially available for general purpose I/O.
Please note that some of the pins are shared between both connectors.
The GPIO signals use 3.3 V logic (LVCMOS33). JP3 pin 33 and TIO4 on the
ChipWhisperer connector carry the same signal and both use SDK pin number 27.
Ensure that only one device drives this shared signal at a time.

**JP3 40 pin header mapping**
|JP 3 (left) pin| Pin header number|Function| JP 3 (right) pin| Pin header number|Function|
| --- | --- | --- | --- | --- | --- |
| 1 | - | VCCIO 3.3V | 2 | - | VCCIO 3.3V |
| 3 | - | GND | 4 | - | GND |
| 5 | 0 | GPIO | 6 | 1 | GPIO |
| 7 | 2 | GPIO | 8 | 3 | GPIO |
| 9 | 4 | GPIO | 10 | 5 | GPIO |
| 11 | 6 | GPIO | 12 | 7 | GPIO |
| 13 | 8 | GPIO | 14 | 9 | GPIO |
| 15 | 10 | GPIO | 16 | 11 | GPIO |
| 17 | 12 | GPIO | 18 | 13 | GPIO |
| 19 | - | VCCIO 3.3V | 20 | - | VCCIO 3.3V |
| 21 | - | GND | 22 | - | GND |
| 23 | 14 | GPIO | 24 | 15 | GPIO |
| 25 | 16 | GPIO | 26 | 17 | GPIO |
| 27 | 18 | GPIO | 28 | 19 | GPIO |
| 29 | 20 | GPIO | 30 | 21 | GPIO |
| 31 | 22 | GPIO | 32 | 23 | GPIO |
| 33 | 27 | TIO4(shared) | 34 | - | EMCCLK |
| 35 | - | GND | 36 | - | GND |
| 37 | - | IOD_P | 38 | - | IOD_N |
| 39 | - | GND | 40 | - | GND |

**GPIO pins of ChipWhisperer Connector**
| ChipWhisperer Connector pin | Pin header number |
| --- | --- |
| TIO1 | 24 |
| TIO2 | 25 |
| TIO3 | 26 |
| TIO4 | 27 |

### CW310

The CW310 design exposes TIO1–TIO4 on the ChipWhisperer connector as
bidirectional GPIO. These signals use 3.3 V logic (LVCMOS33). The USRIOA
and USRIOB connectors have no GPIO assignments in this design.

| ChipWhisperer Connector pin | GPIO bit |
| --- | --- |
| TIO1 | 0 |
| TIO2 | 1 |
| TIO3 | 2 |
| TIO4 | 3 |

