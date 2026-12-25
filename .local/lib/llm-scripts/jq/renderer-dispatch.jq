def print_strings:
  "{\n",
  ":\n",
  (
    range(0;length;512) as $n | .[$n:$n+512] | "printf \"%s\" " + @sh + "\n"
  ),
  "}" ;

def render_withflags($kind; $flags):
  "(set -- \($flags) \"$@\";. -- \($llmtr_renderer_dir + "/render-" + $kind | @sh))\n";

def render($kind):
  render_withflags($kind; "");

def prepare_rendering:
  ". llm-load; llmld_load llm-tool-render-utils\n";
