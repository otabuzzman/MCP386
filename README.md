# MCP386

An 80386 emulator app for iPadOS to write machine code programs for real mode and protected mode. Programming in machine code is to be taken literally, as one must enter opcodes and data byte by byte. Hardcore - strictly for nerds.

The two large 8-digit displays, *upper* and *lower*, form the inspector panel. Upon launching the app, upper shows the instruction pointer, while lower displays the stored byte. Tap lower to select and enter opcodes and data bytes. Confirm each entry by pressing the enter key. The address in upper will increment automatically.

Drag down inspector to put the registers panel in view.

Below the inspector panel is the mnemonic panel. Tap the button on the right edge of the panel to execute the opcode at the current instruction pointer. Tap on the EIP register on the registers panel to update the displayed mnemonic after bytes entry. Mnemonics are in Intel’s assembly syntax. The button at the left edge of the mnemonic panel steps to the next opcode without executing.
