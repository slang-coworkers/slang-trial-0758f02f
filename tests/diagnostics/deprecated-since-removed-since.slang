// Tests the language-version gated `[DeprecatedSince(version, message)]` and
// `[RemovedSince(version, message)]` attributes: a use warns from the deprecation
// version on, errors from the removal version on, and `RemovedSince` wins when both apply.

//TEST:SIMPLE(filecheck=LEGACY):-std legacy -stage compute -entry computeMain -target hlsl
//DIAGNOSTIC_TEST:SIMPLE(diag=V2025):-std 2025 -stage compute -entry computeMain -target hlsl -DV2025
//DIAGNOSTIC_TEST:SIMPLE(diag=V2026):-std 2026 -stage compute -entry computeMain -target hlsl

// No diagnostics before the first deprecation version.
//LEGACY: result code = 0
//LEGACY-NEXT: standard error = {
//LEGACY-NEXT: }

[DeprecatedSince(2025, "This will be removed in Slang 2026. Please switch to newFunc().")]
[RemovedSince(2026, "Use newFunc(), instead.")]
int oldFunc() { return 1; }

[DeprecatedSince(2025, "Use int instead.")]
typealias OldInt = int;

[RemovedSince(2026, "Use NewStruct instead.")]
struct OldStruct
{
    int value;

    // References from inside the removed declaration itself are not diagnosed.
    static OldStruct make()
    {
        OldStruct s;
        s.value = 0;
        return s;
    }
}

// A removed declaration may refer to other removed declarations.
[RemovedSince(2026, "Use NewStruct instead.")]
OldStruct makeOldStruct() { return OldStruct.make(); }

// So may a removed declaration that is not a scope of its own.
[RemovedSince(2026, "Use NewStruct instead.")]
typealias OldStructAlias = OldStruct;

struct Config
{
    int size;

    // The memberwise constructor the compiler synthesizes refers to this field;
    // only user-written references are diagnosed.
    [RemovedSince(2026, "No longer read.")]
    int legacyFlag;
}

struct Counter
{
    int count;
}

[DeprecatedSince(2026, "Read Counter.count instead.")]
extension Counter
{
    int getCount() { return count; }
}

[DeprecatedSince(2025, "Use NewColor instead.")]
enum OldColor
{
    Red,
    Green,
}

enum Shape
{
    Circle,
    [RemovedSince(2025, "Squares are no longer supported.")]
    Square,
}

// The cases of an unscoped enum are used without naming the enum, so the
// enum's attributes apply to them as well.
[DeprecatedSince(2025, "Use Shape instead.")]
enum
{
    FlagA,
    [RemovedSince(2026, "No longer supported.")]
    FlagB,
}

[DeprecatedSince(2025, "Use newGeneric() instead.")]
T oldGeneric<T>(T v) { return v; }

[RemovedSince(2026, "No replacement.")]
int removedHelper() { return 3; }

// The constraints of a removed generic and the initializer of a removed
// variable may refer to removed declarations as well.
[RemovedSince(2026, "Use INew instead.")]
interface IOld
{
    int get();
}

[RemovedSince(2026, "Use INew instead.")]
int useOld<T : IOld>(T value) { return value.get(); }

[RemovedSince(2026, "No replacement.")]
static const int kOld = removedHelper();

struct Settings
{
    int size;

    // The compiler adds the initialization of this field to each constructor.
    [RemovedSince(2026, "No longer read.")]
    int legacyLevel = 0;

    __init(int s) { size = s; }

    [RemovedSince(2026, "Use Settings(int) instead.")]
    __init() { size = 0; }
}

// A macro may supply both the name of a removed declaration and its use, so
// both carry the location of the macro definition.
#define OLD_MACRO_FUNC macroOldFunc
//V2026:               ^^^^^^^^^^^^ error E31227
//V2026:               ^^^^^^^^^^^^ 'macroOldFunc' was removed in Slang 2026. No replacement.
[RemovedSince(2026, "No replacement.")]
int OLD_MACRO_FUNC() { return 4; }

// A deprecated declaration stays callable, so its own use of a removed
// declaration is still an error.
[DeprecatedSince(2025, "Will be removed.")]
int deprecatedWrapper()
{
    return removedHelper();
//V2026:   ^^^^^^^^^^^^^ error E31227
//V2026:   ^^^^^^^^^^^^^ 'removedHelper' was removed in Slang 2026. No replacement.
}

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain()
{
    int r = 0;

// Each language version checks its own copy of the uses, so that every
// source line carries the annotations of a single run.
#if defined(V2025)
    r += oldFunc();
//V2025: ^^^^^^^ warning E31226
//V2025: ^^^^^^^ 'oldFunc' is deprecated since Slang 2025. This will be removed in Slang 2026. Please switch to newFunc().

    OldInt a = 1;
/*V2025:
    ^^^^^^ warning E31226
    ^^^^^^ 'OldInt' is deprecated since Slang 2025. Use int instead.
*/

    OldStruct s = OldStruct.make();

    Config config = {};
    r += config.legacyFlag;

    Counter c = { 0 };
    r += c.getCount();

    OldColor color = OldColor.Red;
/*V2025:
    ^^^^^^^^ warning E31226
    ^^^^^^^^ 'OldColor' is deprecated since Slang 2025. Use NewColor instead.
                     ^^^^^^^^ warning E31226
                     ^^^^^^^^ 'OldColor' is deprecated since Slang 2025. Use NewColor instead.
*/

    Shape shape = Shape.Square;
//V2025:                ^^^^^^ error E31227
//V2025:                ^^^^^^ 'Square' was removed in Slang 2025. Squares are no longer supported.

    let flagA = FlagA;
//V2025:        ^^^^^ warning E31226
//V2025:        ^^^^^ 'FlagA' is deprecated since Slang 2025. Use Shape instead.
    let flagB = FlagB;
//V2025:        ^^^^^ warning E31226
//V2025:        ^^^^^ 'FlagB' is deprecated since Slang 2025. Use Shape instead.

    r += oldGeneric(1);
//V2025: ^^^^^^^^^^ warning E31226
//V2025: ^^^^^^^^^^ 'oldGeneric' is deprecated since Slang 2025. Use newGeneric() instead.

    r += oldGeneric<int>(2);
//V2025: ^^^^^^^^^^ warning E31226
//V2025: ^^^^^^^^^^ 'oldGeneric' is deprecated since Slang 2025. Use newGeneric() instead.

    r += deprecatedWrapper();
//V2025: ^^^^^^^^^^^^^^^^^ warning E31226
//V2025: ^^^^^^^^^^^^^^^^^ 'deprecatedWrapper' is deprecated since Slang 2025. Will be removed.

    Settings settings = Settings();
    r += settings.size;
    r += OLD_MACRO_FUNC();
#else
    r += oldFunc();
//V2026: ^^^^^^^ error E31227
//V2026: ^^^^^^^ 'oldFunc' was removed in Slang 2026. Use newFunc(), instead.

    OldInt a = 1;
/*V2026:
    ^^^^^^ warning E31226
    ^^^^^^ 'OldInt' is deprecated since Slang 2025. Use int instead.
*/

    OldStruct s = OldStruct.make();
/*V2026:
    ^^^^^^^^^ error E31227
    ^^^^^^^^^ 'OldStruct' was removed in Slang 2026. Use NewStruct instead.
                  ^^^^^^^^^ error E31227
                  ^^^^^^^^^ 'OldStruct' was removed in Slang 2026. Use NewStruct instead.
*/

    Config config = {};
    r += config.legacyFlag;
//V2026:        ^^^^^^^^^^ error E31227
//V2026:        ^^^^^^^^^^ 'legacyFlag' was removed in Slang 2026. No longer read.

    Counter c = { 0 };
    r += c.getCount();
//V2026:   ^^^^^^^^ warning E31226
//V2026:   ^^^^^^^^ 'getCount' is deprecated since Slang 2026. Read Counter.count instead.

    OldColor color = OldColor.Red;
/*V2026:
    ^^^^^^^^ warning E31226
    ^^^^^^^^ 'OldColor' is deprecated since Slang 2025. Use NewColor instead.
                     ^^^^^^^^ warning E31226
                     ^^^^^^^^ 'OldColor' is deprecated since Slang 2025. Use NewColor instead.
*/

    Shape shape = Shape.Square;
//V2026:                ^^^^^^ error E31227
//V2026:                ^^^^^^ 'Square' was removed in Slang 2025. Squares are no longer supported.

    let flagA = FlagA;
//V2026:        ^^^^^ warning E31226
//V2026:        ^^^^^ 'FlagA' is deprecated since Slang 2025. Use Shape instead.
    let flagB = FlagB;
//V2026:        ^^^^^ error E31227
//V2026:        ^^^^^ 'FlagB' was removed in Slang 2026. No longer supported.

    r += oldGeneric(1);
//V2026: ^^^^^^^^^^ warning E31226
//V2026: ^^^^^^^^^^ 'oldGeneric' is deprecated since Slang 2025. Use newGeneric() instead.

    r += oldGeneric<int>(2);
//V2026: ^^^^^^^^^^ warning E31226
//V2026: ^^^^^^^^^^ 'oldGeneric' is deprecated since Slang 2025. Use newGeneric() instead.

    r += deprecatedWrapper();
//V2026: ^^^^^^^^^^^^^^^^^ warning E31226
//V2026: ^^^^^^^^^^^^^^^^^ 'deprecatedWrapper' is deprecated since Slang 2025. Will be removed.

    Settings settings = Settings();
//V2026:                ^^^^^^^^ error E31227
//V2026:                ^^^^^^^^ 'Settings' was removed in Slang 2026. Use Settings(int) instead.
    r += settings.size;
    r += OLD_MACRO_FUNC();
#endif

    outputBuffer[0] = r + a + s.value + config.size + c.count;
}
