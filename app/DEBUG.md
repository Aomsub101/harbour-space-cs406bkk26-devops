# DEBUG — glibc version not found

## Hypotheses (most likely first)

1. **The customer VM's glibc is older than the one on the build machine.**
   The error asks for GLIBC_2.34, and Ubuntu 18.04 ships glibc 2.27. A
   binary built against a newer glibc can't run on an older one.
2. **My binary is dynamically linked to libc at all, because cgo was on
   during the build.** Go binaries don't need libc unless cgo is enabled,
   and cgo is on by default when a C compiler is installed, as it is on
   the jenkins machine.

## Verification

1. On the customer VM: `ldd --version | head -1`. If it prints 2.27, the VM
   is older than 2.34 and hypothesis 1 is confirmed. If it prints 2.34 or
   higher, hypothesis 1 is wrong.
2. On the build machine: `file ./main`. If it says "dynamically linked"
   with an interpreter path, the binary depends on libc and hypothesis 2 is
   confirmed. If it says "statically linked", hypothesis 2 is wrong (and
   the glibc error could not have happened).

## Fix

    CGO_ENABLED=0 go build -o main main.go

With cgo off, Go uses its own pure-Go code (including its DNS resolver)
instead of calling C library functions, and the binary talks to the Linux
kernel directly through syscalls. The linker then produces a static binary
with no dependency on libc.so.6 or the dynamic loader. The kernel syscall
interface is stable, so the binary runs on any Linux of the same
architecture. I can confirm it worked with `ldd ./main`, which should say
"not a dynamic executable".

## Lesson

Go binaries link dynamically against the build machine's glibc by default
when cgo is on, and glibc only works in one direction (new glibc can run
old binaries, but old glibc can't run new ones), so a binary built on a
newer machine breaks on an older one unless I build it static with
CGO_ENABLED=0.