# FASM-Win32-Hello-World: A Commented x86 Assembly Tutorial

A thoroughly commented 32-bit Windows Hello World program written in FASM (Flat Assembler). This educational example demonstrates how to build a Windows console executable in x86 assembly and use the Windows API to print text.

The source code explains the program step by step, including FASM directives, PE executable sections, data declarations, x86 registers, function calls, the stdcall calling convention, DLL imports, and Windows API functions. It is intended as a readable learning reference for beginners exploring FASM and Win32 assembly programming.

## Source Code

The complete program is in [FASM-Win32-Hello-World.asm](FASM-Win32-Hello-World.asm). Extensive comments explain the purpose of each major section, instruction, argument, and API call.

## Requirements

- Windows
- FASM (Flat Assembler)
- 32-bit x86 target

## Building

Assemble the source file with FASM:

```bat
fasm FASM-Win32-Hello-World.asm
```

This produces a 32-bit Windows console executable named `FASM-Win32-Hello-World.exe`.

## Windows API Functions

The program imports three functions from `KERNEL32.DLL`:

- `GetStdHandle`: obtains the standard output handle.
- `WriteConsoleA`: writes the message to the console.
- `ExitProcess`: terminates the process with an exit code.

## Concepts Covered

- FASM syntax and assembler directives
- 32-bit x86 registers and instructions
- Data declarations and memory operands
- Windows Portable Executable (PE) format
- PE data, code, and import sections
- Windows API imports from DLLs
- Standard output handles
- Console output with `WriteConsoleA`
- Function arguments and the stdcall calling convention
- Process termination and exit codes

## Expected Output

```text
Hello, World!
```
