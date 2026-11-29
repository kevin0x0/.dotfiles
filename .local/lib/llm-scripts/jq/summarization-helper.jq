import "conversation-helper" as conv;

def process_content($fileidmap; $role):
  if .type == "input_text" or .type == "output_text" then
    {type:"text",$role,content:.text}
  elif .type == "input_file" or .type == "input_image" then
    {
      type:if .type == "input_file" then "file" else "image" end,
      $role,
      content: if .filename then
        .filename
      elif .file_id then
        $fileidmap[.file_id].filename // "[unnamed file data]"
      elif .image_url or .file_url then
        .image_url // .file_url |
        if startswith("data:") then
          "[inline image data]"
        end
      elif .file_data then
        "[inline file data]"
      else
        empty
      end
    }
  elif .type == "refusal" then
    {type:"refusal",$role,content:.text}
  end;

def process_item($fileidmap):
  if (.type // "message") == "message" then
    .role as $role | .content |
    if type != "array" then
      [{
        type: if $role == "user" then "input_text" else "output_text" end,
        text: .
      }]
    end[] | process_content($fileidmap; $role)
  elif .type == "function_call" or .type == "custom_tool_call" then
    {type:"call",role:"tool",name,content:.arguments // .input}
  elif .type == "function_call_output" or .type == "custom_tool_call_output"  or .type == "apply_patch_call_output" then
    (.name // "_builtin_apply_patch") as $name |
    .output |
    if type != "array" then
      [{type:"input_text",text: .}]
    end[] | process_content($fileidmap; "tool " + $name)
  elif (.type | endswith("_call")) or .type == "program" then
    {
      type:"call",
      role:"tool",
      name:"_builtin_" + (.type | rtrimstr("_call")),
      content:@json
    }
  elif (.type | endswith("_output")) then
    {
      type:"json output",
      role:"tool _builtin_" + (.type | rtrimstr("_output")),
      content:@json
    }
  else
    empty
  end;

def render(f):
  foreach (f, "__END__") as $part (
    {};
    if $part == "__END__" then
      {out:.last}
    elif .last == null then
      {last:$part}
    elif .last | (
      .type == "text"
      and .type == $part.type
      and .role == $part.role
    ) then
      {last:(.last | .content += $part.content)}
    else
      {last:$part,out:.last}
    end;
    .out | select(.)
  ) |
  if .type == "call" then
    "call tool: " + .name
  else
    .type + " from " + .role
  end,
  (.content | split("\n") | map("  " + .) | join("\n") + "\n")
  ;

def render_by_turn($fileids):
  render((reduce $fileids[] as $file (
    {};
    .[$file.id] = $file
  )) as $fileidmap | conv::reorder | map(process_item($fileidmap))[]);
