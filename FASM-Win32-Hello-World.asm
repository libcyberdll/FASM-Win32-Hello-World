; ============================================================
; PROGRAM: Hello World
; LANGUAGE: FASM (Flat Assembler)
; PLATFORM: 32-bit Windows
; OUTPUT: Windows Console
;
; DESCRIPTION:
; This program prints "Hello, World!" to the Windows console
; using the Windows API.
;
; The program performs these operations:
;   1. Defines the executable file format.
;   2. Imports Windows API macros.
;   3. Declares variables and message data.
;   4. Obtains the standard output handle.
;   5. Writes a message to the console.
;   6. Terminates the process.
;   7. Declares the Windows API functions it uses.
;
; ============================================================


; ============================================================
; SECTION 1: EXECUTABLE CONFIGURATION
; ============================================================

; Tell FASM which executable file format to generate.
;
; PE = Portable Executable.
; This is the executable format used by Windows.
;
; console = Create a console application.
; Windows will associate the program with a console window
; when it is launched in the normal console environment.
;
; 32-bit = Generate an x86 executable that uses 32-bit
; registers, instructions, and calling conventions.

format PE console


; Tell Windows where execution should begin.
;
; The label "start" is the entry point of our program.
; When Windows loads the executable and transfers control
; to our program, execution begins at this label.
;
; The label itself will be defined later in the code section.

entry start


; Import FASM's Windows API macro library.
;
; win32ax.inc contains useful definitions and macros for
; writing Windows programs in 32-bit assembly.
;
; Among other things, it provides:
;
;   invoke  = Macro for calling functions using the
;             appropriate calling convention.
;
;   library = Macro for declaring imported DLL libraries.
;
;   import  = Macro for declaring imported API functions.
;
; It also provides definitions that help FASM understand
; Windows-related declarations and structures.

include 'win32ax.inc'



; ============================================================
; SECTION 2: DATA SECTION
; ============================================================

; A PE executable can contain different sections.
;
; The data section stores information used by the program,
; rather than executable instructions.
;
; '.data' = Name of the section.
;
; data = Mark this as a data section.
;
; readable = Windows can read the memory.
;
; writeable = Windows can write to the memory.
;
; We need writable memory because some variables will
; receive values while the program is running.

section '.data' data readable writeable


; ------------------------------------------------------------
; VARIABLE 1: msg
; ------------------------------------------------------------

; Define the message that we want to print.
;
; msg = Label representing the memory address of the message.
;
; db = Define Byte.
; Each character is stored as one byte.
;
; 'Hello, World!' = The actual text.
;
; 13 = ASCII carriage return (CR).
;
; 10 = ASCII line feed (LF).
;
; Together, 13 and 10 represent the Windows-style newline.
;
; This means that after printing the message, the console
; moves the cursor to the beginning of the next line.
;
; IMPORTANT:
; There is no zero terminator (0) at the end of this string.
; That is perfectly fine because WriteConsoleA receives
; the message length separately.

msg db 'Hello, World!', 13, 10


; ------------------------------------------------------------
; VARIABLE 2: msg_len
; ------------------------------------------------------------

; Calculate the total size of the message in bytes.
;
; The equals sign defines an assembly-time constant.
; It does not allocate a separate variable in memory.
;
; '$' is a special FASM symbol representing the current
; assembly address.
;
; '$' - msg calculates the distance between:
;
;   Current address = Address immediately after msg.
;   msg             = Starting address of the message.
;
; The difference gives the total number of bytes.
;
; Let's calculate it:
;
;   "Hello, World!" = 13 bytes
;   CR              =  1 byte
;   LF              =  1 byte
;   -------------------------
;   Total           = 15 bytes
;
; Therefore, msg_len evaluates to 15.
;
; This value tells Windows exactly how many bytes
; we want to write to the console.

msg_len = $ - msg


; ------------------------------------------------------------
; VARIABLE 3: hOut
; ------------------------------------------------------------

; Reserve 4 bytes of memory for the console output handle.
;
; dd = Define Doubleword.
; A doubleword contains 4 bytes (32 bits).
;
; '?' tells FASM to reserve the memory without assigning
; an explicitly initialized value.
;
; hOut will eventually contain the handle returned by
; the Windows GetStdHandle function.
;
; A HANDLE is a Windows value used to refer to a system
; resource, such as a file, process, or console stream.
;
; We need this handle to tell Windows where to send
; our console output.

hOut dd ?


; ------------------------------------------------------------
; VARIABLE 4: written
; ------------------------------------------------------------

; Reserve another 4 bytes of memory.
;
; WriteConsoleA expects a pointer to a DWORD where Windows
; can store the number of characters successfully written.
;
; Therefore, this variable acts as an output parameter.
;
; Before the API call:
;   Its contents are unspecified.
;
; After a successful API call:
;   Windows stores the number of characters written here.
;
; For our message, the expected count is 15.
;
; We do not actually need this result to print the message,
; but the API requires a valid pointer for this parameter.

written dd ?



; ============================================================
; SECTION 3: CODE SECTION
; ============================================================

; This section contains the machine instructions executed
; by the CPU.
;
; '.code' = Name of the section.
;
; code = Marks this as a code section.
;
; readable = Instructions can be read from memory.
;
; executable = CPU can execute instructions in this section.
;
; Unlike the data section, this section contains executable
; instructions rather than ordinary message data.

section '.code' code readable executable


; ------------------------------------------------------------
; PROGRAM ENTRY POINT
; ------------------------------------------------------------

; This label identifies the first instruction of our program.
;
; It matches the entry point declared earlier:
;
;     entry start
;
; Execution begins here after Windows loads the executable.

start:


    ; ========================================================
    ; STEP 1: OBTAIN THE STANDARD OUTPUT HANDLE
    ; ========================================================

    ; Call the Windows API function GetStdHandle.
    ;
    ; GetStdHandle retrieves a handle for one of the
    ; standard input/output streams associated with
    ; the current process.
    ;
    ; Its function prototype is conceptually:
    ;
    ;     HANDLE GetStdHandle(DWORD nStdHandle);
    ;
    ; Parameter:
    ;
    ;     -11 = STD_OUTPUT_HANDLE
    ;
    ; STD_OUTPUT_HANDLE identifies the standard output
    ; stream, which is normally the console output.
    ;
    ; invoke is a FASM macro that prepares and performs
    ; a function call using the required calling convention.
    ;
    ; On 32-bit Windows, the Windows API normally uses
    ; the stdcall calling convention.
    ;
    ; Under stdcall, function arguments are passed on
    ; the stack, and the called function cleans up
    ; its arguments before returning.
    ;
    ; The returned HANDLE is placed in the EAX register.
    ;
    ; EAX is a 32-bit general-purpose CPU register.

    invoke GetStdHandle, -11


    ; ========================================================
    ; STEP 2: SAVE THE OUTPUT HANDLE
    ; ========================================================

    ; Copy the value returned by GetStdHandle into hOut.
    ;
    ; mov = Move instruction.
    ;
    ; EAX = Source operand.
    ;      Contains the handle returned by Windows.
    ;
    ; [hOut] = Destination memory location.
    ;
    ; Square brackets mean that we are accessing the
    ; contents of a memory address rather than using
    ; the address itself as an ordinary value.
    ;
    ; In other words:
    ;
    ;     EAX       = Value returned by Windows.
    ;     [hOut]    = Memory location storing our handle.
    ;
    ; After this instruction:
    ;
    ;     hOut contains the console output handle.
    ;
    ; We save it because the next API call needs it.

    mov [hOut], eax


    ; ========================================================
    ; STEP 3: WRITE THE MESSAGE TO THE CONSOLE
    ; ========================================================

    ; Call the Windows API function WriteConsoleA.
    ;
    ; WriteConsoleA writes characters to a console screen
    ; buffer using the ANSI character interface.
    ;
    ; Its function prototype is conceptually:
    ;
    ; BOOL WriteConsoleA(
    ;     HANDLE  hConsoleOutput,
    ;     LPCVOID lpBuffer,
    ;     DWORD   nNumberOfCharsToWrite,
    ;     LPDWORD lpNumberOfCharsWritten,
    ;     LPVOID  lpReserved
    ; );
    ;
    ; The function has FIVE parameters.
    ;
    ; Let's examine every argument separately.
    ;
    ;
    ; ARGUMENT 1: [hOut]
    ; ------------------
    ;
    ; This is the handle of the console output device.
    ;
    ; The brackets mean that we pass the VALUE stored
    ; in the hOut variable.
    ;
    ; We are not passing the address of hOut.
    ;
    ;
    ; ARGUMENT 2: msg
    ; ----------------
    ;
    ; This is the address of the first byte of our message.
    ;
    ; Notice that there are no square brackets.
    ;
    ; We want to pass the address of the message itself,
    ; not the first character as an integer value.
    ;
    ;
    ; ARGUMENT 3: msg_len
    ; -------------------
    ;
    ; This specifies how many characters to write.
    ;
    ; Our message contains:
    ;
    ;     Hello, World! = 13 characters
    ;     CR            =  1 character
    ;     LF            =  1 character
    ;
    ; Total = 15 characters.
    ;
    ; WriteConsoleA therefore receives 15 as this argument.
    ;
    ;
    ; ARGUMENT 4: written
    ; -------------------
    ;
    ; This is the address of our written variable.
    ;
    ; Windows uses this address to store the number
    ; of characters successfully written.
    ;
    ; Notice that we do not write [written].
    ;
    ; We want to provide the memory address where Windows
    ; can place its result.
    ;
    ;
    ; ARGUMENT 5: 0
    ; -------------
    ;
    ; This is the reserved parameter.
    ;
    ; The Windows API documentation specifies that this
    ; parameter must be NULL.
    ;
    ; In assembly, 0 represents a NULL pointer here.
    ;
    ;
    ; COMPLETE FUNCTION CALL:
    ;
    ;     invoke WriteConsoleA,
    ;         [hOut],     ; Console output handle
    ;         msg,        ; Address of message
    ;         msg_len,    ; Number of characters
    ;         written,    ; Address of output variable
    ;         0           ; Reserved parameter
    ;
    ; After the function executes:
    ;
    ;   Windows has attempted to write the message.
    ;   The return value indicates success or failure.
    ;   The number of characters written is stored in
    ;   the variable 'written' when the call succeeds.
    ;
    ; IMPORTANT:
    ; WriteConsoleA is intended for console handles.
    ; It is not a general-purpose file-writing function.

    invoke WriteConsoleA, [hOut], msg, msg_len, written, 0


    ; ========================================================
    ; STEP 4: TERMINATE THE PROGRAM
    ; ========================================================

    ; Call the Windows API function ExitProcess.
    ;
    ; ExitProcess terminates the current process.
    ;
    ; Its function prototype is conceptually:
    ;
    ;     VOID ExitProcess(UINT uExitCode);
    ;
    ; It accepts one argument:
    ;
    ;     0 = Exit code.
    ;
    ; An exit code of 0 conventionally indicates success.
    ;
    ; Other programs, scripts, or the command interpreter
    ; can inspect the exit code to determine how the program
    ; finished.
    ;
    ; For example:
    ;
    ;     0 = Successful execution.
    ;     Nonzero = Some form of error or failure.
    ;
    ; ExitProcess does not return to the next instruction.
    ; It terminates the current process.
    ;
    ; Therefore, this is effectively the end of our program.

    invoke ExitProcess, 0



; ============================================================
; SECTION 4: IMPORT TABLE
; ============================================================

; Windows programs can use functions implemented inside
; external Dynamic Link Libraries (DLLs).
;
; A DLL is a file containing reusable code and data
; that can be loaded by Windows processes.
;
; Our program uses functions provided by kernel32.dll.
;
; The import section tells Windows which DLL and which
; exported functions the executable depends on.
;
; '.idata' = Conventional name for the import data section.
;
; import = Import-related data.
;
; readable = Windows can read the section.
;
; writeable = Windows can write the section.

section '.idata' import data readable writeable


; ------------------------------------------------------------
; DECLARE THE REQUIRED DLL
; ------------------------------------------------------------

; Declare that our program imports functions from
; the Windows system library KERNEL32.DLL.
;
; library is a macro provided by win32ax.inc.
;
; The first argument:
;
;     kernel32
;
; Is the symbolic name we will use to identify this library
; in our import declarations.
;
; The second argument:
;
;     'KERNEL32.DLL'
;
; Is the actual DLL filename.
;
; Windows uses this DLL to provide many fundamental
; operating-system functions.

library kernel32, 'KERNEL32.DLL'


; ------------------------------------------------------------
; DECLARE THE IMPORTED FUNCTIONS
; ------------------------------------------------------------

; Tell FASM that we need three functions from kernel32.dll.
;
; The import macro connects our symbolic function names
; to the actual exported function names inside the DLL.
;
; Each pair follows this structure:
;
;     LocalName, 'ActualExportedName'
;
; LocalName:
;     The function identifier used in our assembly code.
;
; ActualExportedName:
;     The exact name exported by the DLL.
;
; The backslash (\) at the end of a line tells FASM that
; the declaration continues onto the next line.
;
; It allows us to organize a long declaration across
; multiple lines without ending the macro instruction.
;
;
; IMPORT 1: GetStdHandle
; ----------------------
;
; Used here:
;
;     invoke GetStdHandle, -11
;
; Retrieves the standard output handle.
;
;
; IMPORT 2: WriteConsoleA
; -----------------------
;
; Used here:
;
;     invoke WriteConsoleA, [hOut], msg, msg_len, written, 0
;
; Writes our message to the console.
;
;
; IMPORT 3: ExitProcess
; ---------------------
;
; Used here:
;
;     invoke ExitProcess, 0
;
; Terminates our process with exit code 0.
;
;
; All three functions are exported by KERNEL32.DLL.

import kernel32, \
    GetStdHandle, 'GetStdHandle', \
    WriteConsoleA, 'WriteConsoleA', \
    ExitProcess, 'ExitProcess'



; ============================================================
; END OF PROGRAM
; ============================================================

; When assembled, FASM produces a 32-bit Windows PE console
; executable.
;
; When executed:
;
;   1. Windows loads the executable.
;   2. Windows resolves the imported API functions.
;   3. Execution begins at the 'start' label.
;   4. GetStdHandle obtains standard output.
;   5. WriteConsoleA prints "Hello, World!".
;   6. ExitProcess terminates the program.
;
; EXPECTED OUTPUT:
;
;     Hello, World!
;
; ============================================================
