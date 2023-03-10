# i80386

The project is considered an exercise in writing an 80386 emulator. The approach is to follow the [INTEL 80386
PROGRAMMER'S REFERENCE MANUAL](https://css.csail.mit.edu/6.858/2019/readings/i386.pdf) from start to finish, jumping back and forth as needed, and finally getting a functional emulation that can run code in protected mode, e.g. [Minix 1.5](https://mirror.math.princeton.edu/pub/oldlinux/Linux.old/Minix/) (surrounded by minimal PC functions).

### Minix 1.5
- Get the Minix 1.5 [floppies](http://download.minix3.org/previous-versions/Intel-1.5/pc/)
- Install (default) [Bochs](https://bochs.sourceforge.io/) and boot Minix

  ```
  bochs -q \
    'floppya: 360k=disk.01, status=inserted' \
    'floppy_bootsig_check: disabled=1'       \
    'panic: action=report'
  ```
