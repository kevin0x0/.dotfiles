# hook_manage

Supplementary reference for creating, removing and installing session
hooks. The tool description covers the operations; this document
explains the interface details and shows example results. How hooks run
and what they can use is described in runtime.md.

# Operations

The examples pair a call with the result it returns; the hook names in
them are fictitious. The results never reveal the hook locations.

## create

Fields: "created"/"appended" (the hook as "event/base.type").

For {"operation":"create","event":"builtin.state.read-loop.enter","mode":"command","source":"echo hi","name":"notify.always"}:

    {"created":"builtin.state.read-loop.enter/notify.always"}

Appending to the same hook ("append": true):

For {"operation":"create","event":"builtin.state.read-loop.enter","mode":"command","source":"echo bye","append":true,"name":"notify.always"}:

    {"appended":"builtin.state.read-loop.enter/notify.always"}

Copying a file ("copy": a snapshot taken at creation time):

For {"operation":"create","event":"builtin.state.read-loop.enter","mode":"copy","source":"/home/user/scripts/notify.sh","name":"notify.always"}:

    {"created":"builtin.state.read-loop.enter/notify.always"}

Linking a file ("symlink": the hook follows later changes):

For {"operation":"create","event":"builtin.state.read-loop.enter","mode":"symlink","source":"/home/user/scripts/notify.sh","name":"notify.always"}:

    {"created":"builtin.state.read-loop.enter/notify.always"}

Without a "name", an auto-generated "oneshot" name is used:

    {"created":"builtin.state.read-loop.enter/unnamed-<number>.oneshot"}

## remove

For {"operation":"remove","event":"builtin.state.read-loop.enter","name":"notify.always"}:

    {"removed":"builtin.state.read-loop.enter/notify.always"}

## install

- A hook reference names a hook file under the llm-scripts hooks
  directory (subdirectories included): "<ref>[:<event>][><name>]"
  (":<event>" replaces the event from the file's "# event:" line,
  "><name>" the hook name). Either all are installed, or none.

Fields: "installed" (one entry per installed hook).

For {"operation":"install","files":["notify.always","cleanup.oneshot"]}:

    {"installed":[{"created":"builtin.state.read-loop.enter/notify.always"},{"created":"builtin.state.end.leave/cleanup.oneshot"}]}

A failing reference installs nothing:

    {"error":"broken.always not found"}

# Edge cases

- "remove" identifies the hook by its full name, including the type
  suffix: removing "notify.always" as "notify.oneshot" fails.
- "append" can not be used on a hook installed as a symlink; in
  "command" mode it appends the new script text, and in "copy" mode
  the source file's content.
- In "copy" and "symlink" modes, the source pathname is resolved
  relative to the working directory of the session, and must be a
  readable regular file ending with a newline; otherwise the create
  fails ("'<path>' doesn't exist or not a file", or "no newline at end
  of file: <path>"). In "command" mode, the text is stored with a
  trailing newline added.
- A hook name may only contain letters, digits, "_", "." and "-", with
  exactly one dot and no empty parts (the auto-naming form ".<type>"
  is the exception); there is no length limit.
- An event name can not contain empty segments ("state..enter" is
  invalid).
