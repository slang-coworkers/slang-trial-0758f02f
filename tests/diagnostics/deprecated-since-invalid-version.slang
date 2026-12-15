// `[DeprecatedSince]` and `[RemovedSince]` take exactly a known Slang language version and a
// message.

//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):-std 2026 -stage compute -entry computeMain -target hlsl

[DeprecatedSince(2024, "unknown version")]
//CHECK:         ^^^^ error E15207
//CHECK:         ^^^^ unknown language version '2024'
int deprecatedWithBadVersion() { return 1; }

[RemovedSince(2027, "unknown version")]
//CHECK:      ^^^^ error E15207
//CHECK:      ^^^^ unknown language version '2027'
int removedWithBadVersion() { return 2; }

[DeprecatedSince(2025, "too many arguments", 3)]
/*CHECK:
 ^^^^^^^^^^^^^^^ error E31001
 ^^^^^^^^^^^^^^^ attribute 'DeprecatedSince' expects 2 arguments (3 provided)
*/
int deprecatedWithExtraArgument() { return 3; }

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain()
{
    outputBuffer[0] =
        deprecatedWithBadVersion() + removedWithBadVersion() + deprecatedWithExtraArgument();
}
