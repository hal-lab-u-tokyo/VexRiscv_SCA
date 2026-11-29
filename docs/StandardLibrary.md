# Standard Library-Style Functions

Include `minilib.h` in VexRiscv SDK applications for formatted I/O,
character and line I/O, string operations, and integer conversion.
Input and output go through the [Pseudo Serial](PseudoSerial.md) byte buffers.

```c
#include <minilib.h>

void print_value(void)
{
    int value = 42;
    printf("Value: %d (0x%08x)\n", value, value);
}
```

## Formatted I/O

- `printf()` supports `%d`, `%x`, `%X`, `%o`, `%b`, `%c`, `%s`, and
  `%%`, as well as field widths, zero padding, and left alignment.
  Use `%ud` for unsigned decimal. Floating-point formats are unsupported.
- `scanf()` reads from the host. Use a conversion-only format such as
  `scanf("%d", &value)` and send a whitespace-terminated token such as
  `42\n`. The current implementation can stall on literal text or
  spaces in the format string and does not use a field width to limit
  `%s` writes.

## Character, line, and string operations

- `getchar()` waits for one byte. `putchar(ch)` sends one byte.
- `puts(s)` sends a string followed by a newline. `gets(buf)` reads a line
  without a buffer size limit. Use a bounded loop with `getchar()` for
  variable-length host input.
- `strlen()`, `strcmp()`, `strcpy()`, and `strcat()` operate on
  NUL-terminated strings. Size destination buffers for the complete string
  and its terminator.
- `atoi()` parses decimal text. `xtoi()` parses hexadecimal digits
  without a `0x` prefix. Use `itoa()` with nonnegative integers and radix
  2 through 10.
