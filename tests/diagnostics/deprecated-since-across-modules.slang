// `[DeprecatedSince]` and `[RemovedSince]` apply to declarations from a module
// loaded in serialized form, as the standard library modules are.

//TEST:COMPILE: tests/diagnostics/deprecated-since-module-helper.slang -o tests/diagnostics/deprecated-since-module-helper.slang-module
//TEST:SIMPLE(filecheck=LEGACY):-std legacy -stage compute -entry computeMain -target hlsl
//DIAGNOSTIC_TEST:SIMPLE(diag=V2025):-std 2025 -stage compute -entry computeMain -target hlsl -DV2025
//DIAGNOSTIC_TEST:SIMPLE(diag=V2026):-std 2026 -stage compute -entry computeMain -target hlsl

//LEGACY: result code = 0
//LEGACY-NEXT: standard error = {
//LEGACY-NEXT: }

import "deprecated-since-module-helper";

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain()
{
#if defined(V2025)
    HelperInt value = oldHelper();
/*V2025:
    ^^^^^^^^^ warning E31226
    ^^^^^^^^^ 'HelperInt' is deprecated since Slang 2025. Use int instead.
                      ^^^^^^^^^ warning E31226
                      ^^^^^^^^^ 'oldHelper' is deprecated since Slang 2025. Use newHelper() instead.
*/
#else
    HelperInt value = oldHelper();
/*V2026:
    ^^^^^^^^^ warning E31226
    ^^^^^^^^^ 'HelperInt' is deprecated since Slang 2025. Use int instead.
                      ^^^^^^^^^ error E31227
                      ^^^^^^^^^ 'oldHelper' was removed in Slang 2026. Use newHelper(), instead.
*/
#endif
    outputBuffer[0] = value;
}
