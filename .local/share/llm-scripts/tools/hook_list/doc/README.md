# hook_list

Supplementary reference for listing the session hooks, the installed
events, the shared state directories and the predefined hook
references. The tool description covers the operation; this document
shows example results.

# what=hooks

Fields: "hooks" (the installed hooks as "event/base.type" paths, each
with "kind": "regular" or "symlink").

For {"what":"hooks"}:

    {"hooks":[{"kind":"regular","rel":"builtin.state.end.leave/cleanup.oneshot"},{"kind":"symlink","rel":"builtin.state.read-loop.enter/notify.always"}]}

No installed hook:

    {"hooks":[]}

# what=events

Fields: "events" (the matching events and namespaces, each with "name"
and a "summary" when "with_summary" is true).

For {"what":"events","with_summary":true,"pattern":"agent-loop-end"}:

    {"events":[{"name":"builtin.state.agent-loop-end.","summary":"The agent turn is finished and is committed.\n"},{"name":"builtin.state.agent-loop-end.enter","summary":""},{"name":"builtin.state.agent-loop-end.leave","summary":""}]}

No matching event:

    {"events":[]}

# what=shared-state

Fields: "shared_state" (the matching ids, one object per id). Only the
directories whose names are valid ids are listed, sorted.

For {"what":"shared-state"}:

    {"shared_state":[{"id":"myproj.counter"},{"id":"myproj.queue"}]}

No shared state:

    {"shared_state":[]}

# what=refs

Fields: "refs" (the predefined hook references, one object per hook
file under the llm-scripts hooks directory; "event" is the event the
file's first "# event:" line declares, empty when there is none).

For {"what":"refs"}:

    {"refs":[{"ref":"builtin-stats-update.always","event":"builtin.state.agent-loop-api-call.leave"},{"ref":"builtin-stats-print.always","event":""}]}

Filtered by "pattern" (an unanchored ERE searched within the
references):

For {"what":"refs","pattern":"^builtin-stats"}:

    {"refs":[{"ref":"builtin-stats-update.always","event":"builtin.state.agent-loop-api-call.leave"},{"ref":"builtin-stats-print.always","event":""}]}
