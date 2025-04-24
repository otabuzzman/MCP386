# MCP386

A lab in writing an 80386 emulator for the iPad that can be programmed in machine code and execute in protected mode, e.g. [Minix 1.5](https://mirror.math.princeton.edu/pub/oldlinux/Linux.old/Minix/) (surrounded by minimal PC functions).

### References
- Intel 80386 Programmer's Reference Manual ([PDF](https://css.csail.mit.edu/6.858/2019/readings/i386.pdf), [HTML](https://pdos.csail.mit.edu/6.828/2008/readings/i386/toc.htm))
- [Intel 80386 Hardware Reference Manual](https://www.dosdays.co.uk/media/intel/1986_80386_Hardware_Reference_Manual.pdf) (PDF)
- Wikipedia [x86 instruction listings](https://en.wikipedia.org/wiki/X86_instruction_listings) with [references](https://en.wikipedia.org/wiki/X86_instruction_listings#External_links)
- [Bochs](https://bochs.sourceforge.io/) and [VirtualBox](https://www.virtualbox.org/) emulator sources

### Minix 1.5
- Get the Minix 1.5 [floppies](http://download.minix3.org/previous-versions/Intel-1.5/pc/)
- Install (default) [Bochs](https://bochs.sourceforge.io/) and boot Minix

  ```
  bochs -q \
    'floppya: 360k=disk.01, status=inserted' \
    'floppy_bootsig_check: disabled=1'       \
    'panic: action=report'
  ```
