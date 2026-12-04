# tool_describe

Supplementary reference for describing the tools of the extra tool set.
The tool description covers the operation; this document explains the
signature shape and shows example results.

# Signature

Each returned tool carries a signature. "name" and "description" are
present for "function" and "custom" tools: "name" is the tool's name,
"description" explains what the tool does and how to call it (it may be
empty). A "function" tool additionally has a "parameters" field holding
the JSON schema of its arguments; a "custom" tool has no "parameters"
field. A builtin tool (`_builtin_*`) has only a "type" field holding its
kind, e.g. "web_search".

Fields: "described" (the number of entries in "tools"), "tools" (the
signatures, sorted by name).

For {"pattern":"some_*"}:

    {"described":2,"tools":[
      {"type":"function","name":"some_helper","description":"...","parameters":{...}},
      {"type":"function","name":"some_tool","description":"...","parameters":{...}}
    ]}

No matching tool:

    {"described":0,"tools":[]}

A tool without a parameters schema:

    {"described":1,"tools":[{"type":"custom","name":"bare_tool","description":"..."}]}

A builtin tool:

    {"described":1,"tools":[{"type":"web_search"}]}
