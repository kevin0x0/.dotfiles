# tool_toggle

Supplementary reference for enabling and disabling tools in the
session's extra tool set. The tool description covers the operations,
the approval requirement and the constraint on using them; this document
shows example results.

# Result

Fields: "added_tools"/"removed_tools" (the tools that were added or
removed) and "count" (their number).

For {"operation":"enable","pattern":"some_*"}:

    {"added_tools":["some_helper","some_tool"],"count":2}

For {"operation":"disable","pattern":"some_*"}:

    {"removed_tools":["some_helper","some_tool"],"count":2}

Ignored tools (do not exist, or the operation has no effect on them):

    {"added_tools":[],"count":0}

- The default tool set is not affected by enable or disable.
- After enabling a tool, use "tool_describe" to retrieve its full
  signature when the session loads extra tools as stubs.

# Errors and edge cases

- On failure (invalid arguments), the result is {"error":"<reason>"},
  e.g. without a "pattern":
  {"error":"bad argument: pattern is not given or is empty"}.
- When the approval is rejected, the result is {"rejected": <reason>}.
