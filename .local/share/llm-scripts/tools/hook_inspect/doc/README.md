# hook_inspect

Supplementary reference for dumping a hook's content and the hook log.
The tool description covers the operations; this document shows example
results.

## hook-dump

- The hook's location is never revealed; for a "symlink" hook, the
  content of the file it links to is dumped.
- The script ends with a newline for "command" and "copy" hooks; a
  "symlink" hook dumps the current target content, which may not end
  with a newline if the target changed after creation.

Fields: "dump" ("path": the file the script was written to, "count":
its line count).

For {"operation":"hook-dump","event":"builtin.state.read-loop.enter","name":"notify.always","output_file":"/tmp/hook.sh"}:

    {"dump":{"path":"/tmp/hook.sh","count":2}}

## hook-source

Fields: "source" (the file the hook links to; an absolute pathname).

For {"operation":"hook-source","event":"builtin.state.read-loop.enter","name":"linked.always"}:

    {"source":"/home/user/scripts/notify.sh"}

## log-dump

For {"operation":"log-dump","pattern":"agent-loop-end","output_file":"/tmp/hook.log"}:

    {"dump":{"path":"/tmp/hook.log","count":12}}

No matching line:

    {"dump":{"path":"/tmp/hook.log","count":0}}
