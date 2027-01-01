# MCP386

An 80386 emulator app for iPadOS and iOS to write machine code programs. Byte by byte. Strictly for nerds.
## Overview and quick start

The display shows most CPU registers up top and main memory with pseudo-physical addresses in the lower half. In between is the inspector: two 8-digit displays for data I/O and a binary display for the EFLAGS register.

When the app starts, it scrolls the register area off the top so the inspector’s at the top. Swipe down to bring the registers back. The CPU starts in reset state. The lower inspector display shows the byte at the physical address of the current instruction pointer in the upper display.

Tapping in the lower display enable byte-wise input. Submitting stores the byte entered in lower at the address in the upper display and auto-increments for the next entry.

The button to the right of the mnemonic runs the instruction at the current instruction pointer.
