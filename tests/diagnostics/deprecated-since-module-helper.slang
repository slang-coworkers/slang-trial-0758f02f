//TEST_IGNORE_FILE:
module "deprecated-since-module-helper";

[DeprecatedSince(2025, "Use newHelper() instead.")]
[RemovedSince(2026, "Use newHelper(), instead.")]
public int oldHelper() { return 1; }

[DeprecatedSince(2025, "Use int instead.")]
public typealias HelperInt = int;
