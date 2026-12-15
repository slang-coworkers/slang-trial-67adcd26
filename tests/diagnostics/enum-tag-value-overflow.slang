//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// An enum case without an explicit tag gets a value derived from the
// previous case (one more, or the next power of two for [Flags] enums).
// When the derived value does not fit in the enum's tag type, the
// compiler should emit a warning instead of silently wrapping around.

// Case without an initializer that follows `INT32_MAX`: its implicit
// value (2147483648) no longer fits the default `int` tag type.
enum TestEnum
{
    Value1 = 2147483647,
    Value2,
/*CHECK:
    ^^^^^^ enum tag value overflow
    ^^^^^^ implicit value (2147483648) of enum case 'Value2' does not fit in the enum's tag type 'int', and will wrap around
*/
}

// Same wraparound for a `[Flags]` enum, where the implicit value is
// derived by shifting the previous case's value left by one.
[Flags] enum FlagsEnum
{
    A = 0x40000000,
    B,
/*CHECK:
    ^ enum tag value overflow
    ^ implicit value (2147483648) of enum case 'B' does not fit in the enum's tag type 'int', and will wrap around
*/
}

// An `uint` tag type overflows the same way one past its maximum.
enum UIntEnum : uint
{
    X = 4294967295,
    Y,
/*CHECK:
    ^ enum tag value overflow
    ^ implicit value (4294967296) of enum case 'Y' does not fit in the enum's tag type 'uint', and will wrap around
*/
}

// A small tag type overflows at a correspondingly smaller bound.
enum SmallEnum : int8_t
{
    P = 127,
    Q,
/*CHECK:
    ^ enum tag value overflow
    ^ implicit value (128) of enum case 'Q' does not fit in the enum's tag type 'int8_t', and will wrap around
*/
}

// No overflow: an explicit tag that fits the tag type, and implicit
// cases derived from it, must not produce any diagnostics.
enum OKEnum
{
    One = 2147483646,
    Two,
}

enum OKFlags : uint
{
    F1 = 0x40000000,
    F2,
}
