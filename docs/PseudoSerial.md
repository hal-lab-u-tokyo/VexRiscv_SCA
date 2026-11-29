# Pseudo Serial

Pseudo Serial exchanges bytes between a VexRiscv application and the host PC
through the memory-mapped AXI Buffer. The target SDK declares the interface
in `serial.h`.

| Function | Behavior |
| --- | --- |
| `serial_send(byte)` | Sends the low eight bits. Waits for space in the transmit buffer. |
| `serial_recv()` | Reads one byte. Waits while the receive buffer is empty. |
| `serial_available()` | Returns the number of bytes currently ready to read. |

This target program echoes each byte back to the host.

```c
#include <serial.h>

int main(void)
{
    for (;;) {
        serial_send(serial_recv());
    }
}
```

After loading and starting the program, use the connected VexRiscv target
object from the Python plugin to send and receive bytes.

```python
payload = b"hello"
target.send_bytes(payload)
reply = target.recv_bytes(len(payload))
assert reply == payload
```

`recv_bytes(length)` waits for exactly that many bytes. Keep the host and
target in agreement on the transfer length. On the target, check
`serial_available()` before calling `serial_recv()` when the application
needs to continue while no input is available.
