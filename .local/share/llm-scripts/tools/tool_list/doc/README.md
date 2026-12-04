# tool_list

Supplementary reference for listing the session tool sets and the tool
catalog. The tool description covers the operation and the tool sets;
this document explains the interface details and shows example results.

# Result

Fields: "list" (the entries of this page; each entry has a "name" or a
"path", plus a "summary" when requested), "total" (the number of all
matching entries, independent of paging), "start_index" (the offset of
this page), "count" (the number of entries in this page).

With "with_summary", a tool entry's summary is the tool's own; a
directory entry's is the category's own.

For {"pattern":"some_*","with_summary":true}:

    {"list":[{"name":"some_helper","summary":"..."},{"name":"some_tool","summary":"..."}],"total":2,"start_index":0,"count":2}

A category-tree match (paths in the category tree; directory entries end
with "/"):

For {"pattern":"category/*"}:

    {"list":[{"path":"/category/sub/"},{"path":"/category/some_tool"}],"total":2,"start_index":0,"count":2}

A category-tree match with summaries:

For {"pattern":"category/*","with_summary":true}:

    {"list":[{"path":"/category/sub/","summary":"..."},{"path":"/category/some_tool","summary":"..."}],"total":2,"start_index":0,"count":2}

No matching tool, or an empty extra tool set:

    {"list":[],"total":0,"start_index":0,"count":0}

The enabled tool set:

For {"enabled":true,"with_summary":true}:

    {"list":[{"name":"some_default","summary":"..."},{"name":"some_helper","summary":"..."}],"total":2,"start_index":0,"count":2}

# Patterns

The full pattern semantics are here; the tool description has a summary.
A pattern that is only whitespace matches nothing. A preset name that
does not exist is ignored. Presets are referenced by name in patterns;
they can not be enumerated with this tool. The preset names come mainly
from the user, or from other tools that expose them. When you do not
know of any preset, do not worry about presets: there is nothing to do
with them.

Recipes:

- `/*`          top level of the category tree
- `builtin/*`   entries directly under the builtin category
- `cat1/*/`     category directories under cat1 (ends with "/")
- `**/name`     a tool named "name" at any depth in the category tree
- `category/**` "category" itself and everything below it
- `manage_*`    tools whose name starts with "manage_"
- `manage_* builtin/*`  name mode and category-tree mode mixed in one
  list; an entry matches when it matches either
- `m?`          tools whose name has two characters and starts with "m"
- `[a-z]*`      tools whose name starts with a lowercase letter
- `[!m]*`       tools whose name does not start with "m"
- `[![:alnum:]]*`  tools whose name does not start with an alphanumeric
  character
- `shell`       the exact tool name
- `*`           all tools (name mode)
- `#default`    the tools of a named preset; can be mixed with other words

# Category tree

The category tree is a classification tree over the available tools:
directories are categories and files are concrete tools. The same tool
may appear under multiple categories, and each position is listed
separately. Directory entries end with "/"; a pattern ending with "/"
matches only directories. A file directly under the category tree root is a
general-purpose tool that belongs to no category. A pattern starting
with "/" matches from the category tree root (e.g. `/*` lists the top
level).

# Pagination

"list" returns at most "count" items (default 20) starting at
"start_index" (default 0); "count" has no upper bound. "total" is the
size of the full result. The order of the full result is stable, so
successive pages are consistent slices of it. The page is clamped to
the result: a "start_index" beyond "total" returns an empty page, and a
"count" beyond the remaining items returns only the rest; the returned
"start_index" and "count" report the clamped page. A "count" of 0
returns an empty page; a negative "start_index" is treated as 0, and a
negative "count" as all the remaining items. To obtain everything at
once, request as many items as the "total" reported by a previous
result; page only when the result is large.

# Errors and edge cases

- On failure (invalid arguments), the result is {"error":"<reason>"}.
- Glob patterns can not match dot-prefixed (hidden) names; such
  patterns are rejected.
