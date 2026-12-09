# MCP386

An 80386 emulator app for iPadOS and iOS to write machine code programs. Byte by byte. Strictly for nerds.

## Overview and quick start

The display is made up of various panels: the Registers, the Inspector, the Mnemonic, and the Memory panel (in top-down order). The Registers panel automatically scrolls across the top of the screen after startup. A drag-down gesture on Inspector puts it back in view.

The two large 8-digit displays, *upper* and *lower*, form the Inspector panel. Upon launching the app, upper shows the first instruction's physical address, while lower displays the stored byte. Tap lower to select and enter opcodes and data bytes. Confirm each entry by pressing the enter key. The address in upper will increment automatically.

Below Inspector is the Mnemonic panel. It shows the mnemonic (Intel assembly syntax) of the instruction at the current instruction's address. The button on the right side of the panel executes the current instruction, and eventually updates the current instruction's address in upper to point at the next instruction to be executed. The button on the left updates the panel with the next instruction in memory without changing the current instruction's address.

The buttons between the Mnemonic and Memory panels are for loading user-defined programs and for issuing RESET, NMI, and maskable interrupts (INTR). Load addresses for programs are expected in upper and interrupt vectors in lower. Select any segement register and tap on upper or lower for input.

After startup, a simple machine program is stored in memory. It switches the processor to protected mode and allows to get familiar with the various controls.
