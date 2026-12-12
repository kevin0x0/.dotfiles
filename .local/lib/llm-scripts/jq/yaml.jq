# defects:
#  doesn't support YAML representation that contain cycles
#  doesn't recognize BOM
#  too lenient
#
# <state>:
# {
#   anchors: <mapping>,
#   tags: <mapping>,
#   input_chars: <array of chars>,
#   indentations: <array of chars>,
#   currindex: <integer>,
# }

def find(cond; $from):
  .input_chars as $chars |
  $chars | length as $len |
  $from |
  until(
    . >= $len or ($chars[.] | cond);
    . + 1
  );

def find(cond):
  find(cond; .currindex);

def find_non_tab_space:
  find(. != 32 and . != 9);

def find_non_space:
  find(. != 32);

def find_in($expected):
  find(. as $c | $expected | index($c));

def find_in($expected; $from):
  find(. as $c | $expected | index($c); $from);

def find_not_in($chars):
  find(. as $c | $chars | index($c) == null);

def rtrim_white_aux($i):
  if .[$i - 1] | . == 32 or . == 9 then
    rtrim_white_aux($i - 1)
  else
    .[:$i]
  end;

def rtrim_white:
  rtrim_white_aux(length);

def make_node($kind; $content; $tag):
  {$kind, $content, $tag};

def node_set_tag($tag):
  .tag = $tag;

def indicator_chars: "-?:,[]{}#&*!|>'\"%@`";
def flow_indicator_chars: ",[]{}";
def white_chars: "\t\n ";
def word_chars: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-";
def hexdigit_chars: "0123456789abcdefABCDEF";

def state_reset($input_chars):
  .heavy.anchors = {} |
  .heavy.tags = {} |
  .currindex = 0 |
  .input_chars = ($input_chars | explode) |
  .heavy.indentations = (
    $input_chars |
    split("\n") |
    map([range(length + 1)]) |
    add // [0]
  );

def state_create($input_chars):
  {
    value: [],
    heavy: {
      chars_hexdigit: (hexdigit_chars | explode),
      chars_flow_indicator: (flow_indicator_chars | explode),
      chars_indicator: (indicator_chars | explode),
      chars_white: (white_chars | explode),
      chars_word: (word_chars | explode),
      chars_flow_indicator_and_white: (flow_indicator_chars + white_chars | explode),
      chars_flow_indicator_and_white_and_exclamation: (flow_indicator_chars + white_chars + "!" | explode),
      chars_indicator_and_white: (indicator_chars + white_chars | explode),
      chars_plain_unsafe_flow: (flow_indicator_chars + white_chars | explode),
      chars_plain_in_line_stop: (":\n#" + flow_indicator_chars | explode),
      chars_kve: ("?:-" | explode),
      chars_tab_space: (" \t" | explode),
      chars_double_quoted_stop: (" \\\n\"\t" | explode),
      chars_single_quoted_stop: (" \n'\t" | explode),
      chars_single_quote: ("'" | explode),
      chars_indentation_indicators: ("123456789" | explode),
    }
  } |
  if $input_chars then
    state_reset($input_chars)
  end;

def state_create:
  state_create(null);

def error_at($index; $msg):
  .input_chars[:$index] | implode | split("\n") |
  if length == 0 then [""] end |
  error("error at \(length):\(.[-1] | length + 1): " + $msg);

def state_resolve_tag($tag_handle; $tag_suffix):
  .heavy.tags[$tag_handle] as $resolved |
  ($tag_suffix | @urid) as $tag_suffix |
  if $resolved then
    $resolved + $tag_suffix
  elif $tag_handle == "!!" then
    "tag:yaml.org,2002:" + $tag_suffix
  elif $tag_handle == "!" then
    $tag_handle + $tag_suffix
  else
    error_at(.currindex; "undefined tag handle: \($tag_handle)")
  end;

def state_add_tag($tag_handle; $tag_prefix):
  if .heavy.tags[$tag_handle] then
    error("duplicate tag handle: \($tag_handle)")
  else
    .heavy.tags[$tag_handle] = $tag_prefix
  end;

def state_add_anchor($anchor_name; $value):
  .heavy.anchors[$anchor_name] = $value;

def state_get_anchor($anchor_name):
  .heavy.anchors[$anchor_name] |
  if . == null then
    error("anchor name not defined: \($anchor_name)")
  end;

def state: .[0];

def continue:
  .value = [];

def continue($val):
  .value = [$val];

def breakloop:
  .value = [null, true];

def breakloop($val):
  .value = [$val, true];

def return:
  .value = [];

def return($val):
  .value = [$val];

def return($val1; $val2):
  .value = [$val1, $val2];

def value:
  .value[0];

def should_break:
  .value[1];

def loop(init; cond; f; collect):
  def gen:
    if cond then
      .
    else
      f | value, gen
    end;

  [init, gen | collect] as $result |
  $result[-1] |
  return($result[:-1]);

def loop(cond; f; collect):
  def gen:
    if cond then
      .
    else
      f | value, gen
    end;

  [gen | collect] as $result |
  $result[-1] |
  return($result[:-1]);

def curr_char:
  .input_chars[.currindex];

def next_char:
  .input_chars[.currindex + 1];

def prev_char:
  .input_chars[.currindex - 1];

def char_at($index):
  .input_chars[$index];

def char_is($c; $expected):
  $expected | index($c);

def char_is($expected):
  . as $c | $expected | index($c);

def char_is_langle:
  . == 60;

def char_is_rangle:
  . == 62;

def char_is_colon:
  . == 58;

def char_is_rbracket:
  . == 93;

def char_is_lbracket:
  . == 91;

def char_is_rbrace:
  . == 125;

def char_is_lbrace:
  . == 123;

def char_is_white:
  . == 32 or . == 10 or . == 9;

def char_is_question:
  . == 63;

def char_is_bar:
  . == 124;

def char_is_percent:
  . == 37;

def char_is_hash:
  . == 35;

def char_is_double_quote:
  . == 34;

def char_is_single_quote:
  . == 39;

def char_is_chomping_mark:
  . == 43 or . == 45;

def char_is_minus:
  . == 45;

def prev_char_is($expected):
  .input_chars[.currindex - 1] as $c | $expected | index($c);

def curr_char_is($expected):
  .input_chars[.currindex] as $c | $expected | index($c);

def curr_char_is_star:
  .input_chars[.currindex] == 42;

def curr_char_is_comma:
  .input_chars[.currindex] == 44;

def curr_char_is_backslash:
  .input_chars[.currindex] == 92;

def curr_char_is_exclamation:
  .input_chars[.currindex] == 33;

def curr_char_is_and:
  .input_chars[.currindex] == 38;

def curr_char_is_tab_space:
  .input_chars[.currindex] | . == 32 or . == 9;

def next_char_is($expected):
  .input_chars[.currindex + 1] as $c | $expected | index($c);

def char_at_is($index; $expected):
  .input_chars[$index] as $c | $expected | index($c);

def is_plain_safe($char; $context):
  if char_is($char // 10; .heavy.chars_plain_unsafe_flow) then
    if $context | . == "FI" or . == "FK" then
      false
    else
      char_is($char // 10; .heavy.chars_white) | not
    end
  else
    true
  end;

def is_plain_char($context):
  curr_char as $curr_char |
  if $curr_char | char_is_hash then
    .currindex == 0 or (prev_char_is(.heavy.chars_white) | not)
  elif $curr_char | char_is_colon then
    is_plain_safe(next_char; $context)
  else
    is_plain_safe($curr_char; $context)
  end;

def is_plain_first($context):
  curr_char as $curr_char |
  if $curr_char == null then
    false
  elif char_is($curr_char; .heavy.chars_kve) then
    is_plain_safe(next_char; $context)
  elif $curr_char then
    char_is($curr_char; .heavy.chars_indicator_and_white) | not
  end;

# at line start
def parse_line_prefix($indentation):
  .currindex as $rewind |
  .currindex = find(. != 32) |
  if .currindex - $rewind >= $indentation then
    .currindex = find_non_tab_space |
    return(true)
  else
    .currindex = $rewind |
    return(false)
  end;

# at line start
def parse_empty_line($indentation):
  .currindex as $rewind |
  .currindex = find_non_space |
  if curr_char == 10 then
    .currindex += 1 |
    return(true)
  else
    (.currindex - $rewind) as $len |
    if $len < $indentation then
      .currindex = $rewind |
      return(false)
    else
      .currindex = find_non_tab_space |
      if curr_char == 10 then
        .currindex += 1 |
        return(true)
      else
        .currindex = $rewind |
        return(false)
      end
    end
  end;

# curr_char == "\n"
def parse_newline_folded($indentation):
  .currindex += 1 |
  continue("") |
  until(
    should_break;
    value as $newlines |
    parse_empty_line($indentation) |
    value as $is_empty |
    if $is_empty then
      continue($newlines + "\n")
    else
      breakloop($newlines)
    end
  ) |
  if value == "" then
    return(" ")
  end;

# curr_char == "\n"
def parse_b_flow_folded($indentation):
  .currindex as $rewind |
  parse_newline_folded($indentation) |
  value as $retval |
  parse_line_prefix($indentation) |
  if value then
    return($retval)
  else
    .currindex = $rewind | return
  end;

# is_plain_first
def parse_plain_in_line($context):
  .currindex as $plain_begin |
  .heavy.chars_plain_in_line_stop as $chars |
  .currindex = find_in($chars) |
  until(
     is_plain_char($context) | not;
    .currindex = find_in($chars; .currindex + 1)
  ) |
  return(.input_chars[$plain_begin:.currindex] | rtrim_white | implode);

def make_plain_node($value):
  make_node("str"; $value; "?");

def parse_plain($indentation; $context):
  if is_plain_first($context) then
    parse_plain_in_line($context) |
    value as $first |
    continue |
    loop(
      $first;
      should_break;
      if curr_char == 10 then
        .currindex as $rewind |
        parse_b_flow_folded($indentation) |
        value as $folded |
        if $folded then
          if is_plain_char($context) then 
            parse_plain_in_line($context) |
            continue([$folded, value])
          else
            .currindex = $rewind |
            breakloop([])
          end
        else
          breakloop([])
        end
      else
        breakloop([])
      end;
      if type == "array" then
        .[]
      end
    ) |
    return(value | join(""))
  else
    return("")
  end |
  return(make_plain_node(value));

def parse_hexadecimal($n):
  .currindex + $n as $end |
  .heavy.chars_hexdigit as $hexdigit |
  return(0) |
  until(
    .currindex == $end;
    value as $val |
    curr_char as $c |
    if char_is($c; $hexdigit) then
      (
        if $c <= 57 then
          $c - 48
        elif $c <= 70 then
          $c - 65 + 10
        else
          $c - 97 + 10
        end
      ) as $digit |
      .currindex += 1 |
      return($val * 16 + $digit)
    else
      error_at(.currindex; "insufficient hexadecimal digit")
    end
  );

# prev_char == "\\"
def parse_escaped_char:
  ([curr_char] | implode) as $c |
  .currindex += 1 |
  if $c == "t" then
    return(9)
  elif $c == "n" then
    return(10)
  elif $c == "v" then
    return(11)
  elif $c == "f" then
    return(12)
  elif $c == "r" then
    return(13)
  elif $c == "e" then
    return(27)
  elif $c == "0" then
    return(0)
  elif $c == "a" then
    return(7)
  elif $c == "b" then
    return(8)
  elif $c == "N" then
    return(133)
  elif $c == "_" then
    return(160)
  elif $c == "L" then
    return(8232)
  elif $c == "P" then
    return(8233)
  elif $c == "x" then
    parse_hexadecimal(2)
  elif $c == "u" then
    parse_hexadecimal(4)
  elif $c == "U" then
    parse_hexadecimal(8)
  else
    return($c | explode[0])
  end;

# curr_char == "\n"
def parse_quoted_folded:
  .currindex += 1 |
  .currindex = find_non_tab_space |
  return([]) | until(
    curr_char != 10;
    .currindex += 1 |
    return(value + [10]) |
    .currindex = find_non_tab_space
  );

def parse_quoted_blank:
  .currindex as $blank_begin |
  .currindex = find_non_tab_space |
  if curr_char != 10 then
    return(.input_chars[$blank_begin:.currindex])
  else
    return([])
  end;

# curr_char == "\""
def parse_double_quoted:
  .currindex += 1 |
  loop(
    curr_char | char_is_double_quote;
    if curr_char_is_backslash then
      .currindex += 1 |
      curr_char as $e |
      if $e == 10 then
        parse_quoted_folded |
        return(value)
      else
        parse_escaped_char |
        return(value)
      end
    elif curr_char_is_tab_space then
      parse_quoted_blank |
      return(value)
    elif curr_char == 10 then
      parse_quoted_folded |
      value as $newlines |
      if $newlines | length == 0 then
        return(32)
      else
        return($newlines)
      end
    elif curr_char then
      .currindex as $begin |
      .currindex = find_in(.heavy.chars_double_quoted_stop) |
      return(.input_chars[$begin:.currindex])
    else
      error_at(.currindex; "unterminated double quoted string")
    end;
    if type == "array" then
      .[]
    end
  ) |
  .currindex += 1 |
  return(make_node("str"; value | implode; "!"));

# curr_char == "'"
def parse_single_quoted:
  .currindex += 1 |
  .heavy.chars_single_quote[0] as $single_quote |
  continue([]) |
  loop(
    should_break;
    curr_char as $curr_char |
    if $curr_char == $single_quote then
      if next_char == $single_quote then
        .currindex += 2 |
        continue($single_quote)
      else
        .currindex += 1 |
        breakloop([])
      end
    elif curr_char_is_tab_space then
      parse_quoted_blank |
      continue(value)
    elif curr_char == 10 then
      parse_quoted_folded |
      value as $newlines |
      if $newlines | length == 0 then
        continue(32)
      else
        continue($newlines)
      end
    elif $curr_char then
      .currindex as $begin |
      .currindex = find_in(.heavy.chars_single_quoted_stop) |
      continue(.input_chars[$begin:.currindex])
    else
      error_at(.currindex; "unterminated single quoted string")
    end;
    if type == "array" then
      .[]
    end
  ) | return(make_node("str"; value | implode; "!"));

# curr_char | inside(" \t") or . == "#" (comment)
def drop_separate($indentation):
    .currindex = find_non_tab_space |
    return(.currindex) |
    if curr_char | char_is_hash then
      .currindex = find(. == 10)
    end |
    until(
      curr_char != 10;
      .currindex += 1 |
      .currindex as $line_begin |
      .currindex = find(. != 32) |
      (.currindex - $line_begin) as $line_indentation |
      .currindex = find_non_tab_space |
      if $line_indentation >= $indentation then
        return(.currindex)
      end |
      if curr_char | char_is_hash then
        .currindex = find(. == 10)
      end
    ) |
    .currindex = value;

# curr_char == "!"
def parse_tag_handle:
  .currindex as $tag_begin |
  .currindex += 1 |
  if curr_char_is_exclamation then
    .currindex += 1 |
    return("!!")
  else
    .currindex = find_not_in(.heavy.chars_word) |
    if curr_char_is_exclamation then # secondary or named tag handle
      .currindex += 1 |
      return(.input_chars[$tag_begin:.currindex] | implode)
    else
      .currindex = $tag_begin + 1 |
      return("!")
    end
  end;

# curr_char == "!"
def parse_tag_property:
  if next_char | char_is_langle then
    .currindex += 2 |
    .currindex as $tag_begin |
    .currindex = find(char_is_rangle) |
    if curr_char | char_is_rangle | not then
      error_at(.currindex; "unterminated verbatim tag")
    else
      (.input_chars[$tag_begin:.currindex] | implode) as $tag |
      .currindex += 1 |
      return($tag)
    end
  else
    parse_tag_handle |
    value as $tag_handle |
    .currindex as $tag_suffix_begin |
    (.heavy.chars_flow_indicator_and_white_and_exclamation) as $end_chars |
    .currindex = find_in($end_chars) |
    (
      if .currindex == $tag_suffix_begin then # non-specific tag
        "!"
      else
        (.input_chars[$tag_suffix_begin:.currindex] | implode) as $tag_suffix |
        state_resolve_tag($tag_handle; $tag_suffix)
      end
    ) as $tag |
    return($tag)
  end;

# curr_char == "&"
def parse_anchor_property:
  .currindex += 1 |
  .currindex as $name_begin |
  .heavy.chars_flow_indicator_and_white as $end_chars |
  .currindex = find_in($end_chars) |
  (.input_chars[$name_begin:.currindex] | implode) as $anchor_name |
  if $anchor_name == "" then
    error_at($name_begin; "anchor name is empty")
  else
    return($anchor_name)
  end;

def parse_properties($indentation; $property_end):
  continue({}) |
  until(
    should_break;
    value as $properties |
    drop_separate($indentation) |
    if .currindex >= $property_end then
      breakloop($properties)
    elif curr_char_is_exclamation then
      parse_tag_property |
      value as $tag |
      .currindex as $currindex |
      continue($properties | .tag = $tag | .property_end = $currindex)
    elif curr_char_is_and then
      parse_anchor_property |
      value as $anchor |
      .currindex as $currindex |
      continue($properties | .anchor = $anchor | .property_end = $currindex)
    else
      breakloop($properties)
    end
  );

def parse_properties($indentation):
  parse_properties($indentation; .input_chars | length);

def in_flow_context($context):
  $context |
  if . == "FO" then
    "FI"
  elif . == "BK" then
    "FK"
  end;

# curr_char == "*"
def parse_alias_node:
  .currindex += 1 |
  .currindex as $anchor_name_begin |
  .currindex = find_in(.heavy.chars_flow_indicator_and_white) |
  if $anchor_name_begin == .currindex then
    error_at($anchor_name_begin; "missing anchor name")
  else
    (.input_chars[$anchor_name_begin:.currindex] | implode) as $anchor_name |
    return(state_get_anchor($anchor_name))
  end;

def make_map_node_from_single_entry($entry):
  make_node("map"; [$entry]; "?");

def make_map_node_from_single_entry($key; $value):
  make_node("map"; [{$key, $value}]; "?");

def parse_flow_node($indentation; $context):
  def parse_map_entry($indentation; $context):
    parse_flow_node($indentation; $context) |
    value as $key |
    
    drop_separate($indentation) |
    if curr_char | char_is_colon then
      .currindex += 1 |
      drop_separate($indentation)
    end |
    parse_flow_node($indentation; $context) |
    value as $value |
    return({$key, $value});

  # curr_char == "["
  def parse_flow_sequence($indentation; $context):
    in_flow_context($context) as $context |
    .currindex += 1 |
    continue([]) |
    loop(
      should_break;
      drop_separate($indentation) |
      curr_char as $curr_char |
      if $curr_char | char_is_rbracket then
        .currindex += 1 |
        breakloop(null)
      elif ($curr_char | char_is_question) and (next_char // 10 | char_is_white) then
        .currindex += 1 |
        drop_separate($indentation) |
        parse_map_entry($indentation; $context) |
        value as $map_entry |
        drop_separate($indentation) |
        if curr_char_is_comma then
          .currindex += 1
        end |
        continue(make_map_node_from_single_entry($map_entry))
      else
        parse_flow_node($indentation; $context) |
        value as $node |
        drop_separate($indentation) |
        if curr_char_is_comma then
          .currindex += 1 |
          continue($node)
        elif curr_char | char_is_rbracket then
          continue($node)
        elif curr_char | char_is_colon then
          .currindex += 1 |
          drop_separate($indentation) |
          parse_flow_node($indentation; $context) |
          value as $entry_value |
          drop_separate($indentation) |
          if curr_char_is_comma then
            .currindex += 1
          end |
          continue(make_map_node_from_single_entry($node; $entry_value))
        else
          error_at(.currindex; "expected ',', ':' or ']'")
        end
      end;
      select(.)
    ) |
    return(make_node("seq"; value; "?"));

  # curr_char == "{"
  def parse_flow_mapping($indentation; $context):
    .currindex += 1 |
    drop_separate($indentation) |
    in_flow_context($context) as $context |
    continue([]) |
    loop(
      should_break;
      drop_separate($indentation) |
      curr_char as $curr_char |
      if $curr_char | char_is_rbrace then
        .currindex += 1 |
        breakloop(null)
      else
        # Here the parse_map_entry may not consume any input, which may
        # lead to an infinite loop.
        .currindex as $entry_begin |
        if ($curr_char | char_is_question) and (next_char // 10 | char_is_white) then
          .currindex += 1 |
          drop_separate($indentation)
        end |
        parse_map_entry($indentation; $context) |
        value as $entry |
        drop_separate($indentation) |
        if curr_char_is_comma then
          .currindex += 1
        end |
        if $entry_begin == .currindex then
          # The infinite loop detected.
          error_at($entry_begin; "expected a map entry")
        else
          continue($entry)
        end
      end;
      select(.)
    ) |
    return(make_node("map"; value; "?"));

  if curr_char_is_star then
    parse_alias_node
  else
    parse_properties($indentation) |
    value as {$anchor, $tag} |
    curr_char as $curr_char |
    if $curr_char | char_is_lbracket then
      parse_flow_sequence($indentation; $context)
    elif $curr_char | char_is_lbrace then
      parse_flow_mapping($indentation; $context)
    elif $curr_char | char_is_double_quote then
      parse_double_quoted
    elif $curr_char | char_is_single_quote then
      parse_single_quoted
    else
      parse_plain($indentation; $context)
    end |
    if $tag then
      return(value | node_set_tag($tag))
    end |
    if $anchor then
      state_add_anchor($anchor; value)
    end
  end;

# immediately after '|' or '>'
def parse_block_header:
  continue({indentation:null, chomping:""}) |
  until(
    should_break;
    curr_char as $curr_char |
    if char_is($curr_char; .heavy.chars_indentation_indicators) then
      .currindex += 1 |
      continue(value | .indentation = $curr_char - 48)
    elif $curr_char | char_is_chomping_mark then
      .currindex += 1 |
      continue(value | .chomping = ([$curr_char] | implode))
    else
      breakloop(value)
    end
  ) |
  .currindex = find(. == 10);

# curr_char == "\n"
def parse_block_scalar_line($indentation):
  .currindex += 1 |
  .currindex as $line_begin |
  .currindex = find(. != 32) |
  if .currindex - $line_begin >= $indentation or (curr_char // 10) == 10 then
    .currindex = find(. == 10) |
    if .currindex - $line_begin <= $indentation then
      []
    else
      .input_chars[$line_begin + $indentation:.currindex]
    end as $line |
    if curr_char == 10 then
      return($line + [10] | implode)
    else
      return($line | implode)
    end
  else
    .currindex = $line_begin - 1 |
    return(null)
  end;

# (curr_char // "\n") == "\n"
def parse_block_scalar_content($indentation):
  continue(null) |
  loop(
    should_break;
    if curr_char then
      parse_block_scalar_line($indentation) |
      value as $line |
      if $line then
        continue($line)
      else
        breakloop(null)
      end
    else
      breakloop(null)
    end;
    select(.)
  );

# (curr_char // "\n") == "\n" 
def guess_block_scalar_indentation($indentation):
  if curr_char == 10 then
    .currindex += 1
  end |
  continue($indentation + 1) |
  until(
    should_break;
    value as $ind |
    if curr_char == null then
      breakloop($ind)
    else
      .currindex as $line_begin |
      .currindex = find(. != 32) |
      (.currindex - $line_begin) as $new_ind |
      if (curr_char // 10) == 10 then
        if curr_char == 10 then
          .currindex += 1
        end |
        if $new_ind > $ind then
          continue($new_ind)
        end
      elif $new_ind >= $ind then
        breakloop($new_ind)
      else
        breakloop($ind)
      end
    end
  ) |
  value;

def chomp_block_scalar($strategy):
  if $strategy | . == "-" or . == "" then
    until(
      length == 0 or (.[-1] | . != "" and . != "\n");
      del(.[-1])
    ) |
    if $strategy == "-" and length != 0 then
      .[-1] = (.[-1] | rtrimstr("\n"))
    end
  end;

# curr_char | . == "|" or . == ">"
def parse_block_scalar($indentation):
  .currindex += 1 |
  parse_block_header |
  value as {indentation:$ind, $chomping} |
  (
    if $ind then
      $indentation + $ind
    else
      guess_block_scalar_indentation($indentation)
    end
  ) as $ind |
  parse_block_scalar_content($ind) |
  return(
    value |
    chomp_block_scalar($chomping)
  );

# curr_char == "|"
def parse_block_literal($indentation):
  parse_block_scalar($indentation) |
  return(
    value |
    make_node("str"; join(""); "!")
  );

def fold_lines:
  rindex("\n") as $last_empty |
  if $last_empty == null then
    0
  else
    $last_empty + 1
  end as $middle |
  .[:$middle] + (
    .[$middle:] |
    if .[-1] | endswith("\n") then
      [map(rtrimstr("\n")) | join(" ") + "\n"]
    else
      [map(rtrimstr("\n")) | join(" ")]
    end
  );

def fold_line_in_block_scalar:
  reduce .[] as $line (
    [{lines:[]}];
    if $line == "" or $line == "\n" then
      if .[-1].kind == null then
        .[-1].lines += [$line]
      else
        . + [{lines:[$line]}]
      end
    elif $line | startswith(" ") or startswith("\t") then
      .[-1].kind as $kind |
      if $kind == null then
        .[-1].lines += [$line] | .[-1].kind = "s"
      elif $kind == "s" then
        .[-1].lines += [$line]
      else
        . + [{lines:[$line], kind:"s"}]
      end
    else
      .[-1].kind as $kind |
      if $kind == null then
        .[-1].lines += [$line] | .[-1].kind = "f"
      elif $kind == "f" then
        .[-1].lines += [$line]
      else
        . + [{lines:[$line], kind:"f"}]
      end
    end
  ) |
  reduce .[] as $block (
    [[], "s"];
    . as [$lines, $state] |
    if $state == "f" then
      if $block.kind == "f" then
        [($lines | .[-1] |= rtrimstr("\n")) + ($block.lines | fold_lines), $state]
      else
        [$lines + $block.lines, "s"]
      end
    else # $state == "s"
      if $block.kind != "f" then
        [$lines + $block.lines, "s"]
      else
        [$lines + ($block.lines | fold_lines), "f"]
      end
    end
  ) |
  .[0];

# curr_char == ">"
def parse_block_folded($indentation):
  parse_block_scalar($indentation) |
  return(
    value |
    fold_line_in_block_scalar |
    make_node("str"; join(""); "!")
  );

def get_indentation:
  .heavy.indentations[.currindex];

def parse_block_node($indentation; $context):
  # curr_char == "-" (seq)
  def parse_block_sequence($indentation):
    loop(
      (curr_char | char_is_minus | not) or (next_char // 10 | char_is_white | not);
      .currindex += 1 |
      drop_separate($indentation) |
      parse_block_node($indentation; "BI") |
      value as $node |
      drop_separate($indentation) |
      return($node);
      .
    ) |
    return(make_node("seq"; value; "!"));

  # drop_separate has been called
  def parse_block_mapping($indentation; $first_entry):
    continue(null) |
    loop(
      $first_entry[];
      should_break;
      if (curr_char | char_is_question) and (next_char // 10 | char_is_white) then
        .currindex += 1 |
        parse_block_node($indentation; "BO") |
        value as $key |
        drop_separate($indentation) |
        if (curr_char | char_is_colon) and (next_char // 10 | char_is_white) then
          .currindex += 1 |
          parse_block_node($indentation; "BO")
        else
          return(make_plain_node(""))
        end |
        value as $value |
        drop_separate($indentation) |
        continue({$key, $value})
      else
        .currindex as $key_begin |
        parse_flow_node($indentation; "BK") |
        value as $key |
        drop_separate($indentation) |
        if curr_char | char_is_colon then
          .currindex += 1 |
          parse_block_node($indentation; "BO") |
          value as $value |
          drop_separate($indentation) |
          continue({$key, $value})
        else
          if .currindex == $key_begin then
            breakloop(null)
          else
            error_at(.currindex; "expected ':' in map entry")
          end
        end
      end;
      select(.)
    ) |
    return(make_node("map"; value; "!"));

  def parse_block_mapping($indentation):
    parse_block_mapping($indentation; []);

  # drop_separate
  def parse_flow_node_or_block_mapping($indentation):
    .currindex as $flow_node_begin |
    parse_flow_node($indentation + 1; "FO") |
    value as $maybe_key |
    drop_separate($indentation + 1) |
    if curr_char | char_is_colon | not then
      return($maybe_key)
    else
      (
        .currindex = $flow_node_begin |
        get_indentation
      ) as $mapping_indentation |
      .currindex += 1 |
      parse_block_node($mapping_indentation; "BO") |
      value as $value |
      drop_separate($mapping_indentation) |
      parse_block_mapping($mapping_indentation; [{key:$maybe_key, $value}])
    end;

  def is_block_collection_property($property_end):
    find(. == 10; $property_end) <= .currindex;

  # drop_separate
  def parse_block_node_aux($indentation; $context; $anchor; $tag):
  curr_char as $curr_char |
  get_indentation as $greedy_ind |
  if ($curr_char | char_is_minus) and (next_char // 10 | char_is_white) and $greedy_ind > $indentation then
    parse_block_sequence(get_indentation)
  elif ($curr_char | char_is_question) and (next_char // 10 | char_is_white) and $greedy_ind > $indentation then
    parse_block_mapping(get_indentation)
  elif $curr_char | char_is_bar then
    parse_block_literal($indentation)
  elif $curr_char | char_is_rangle then
    parse_block_folded($indentation)
  elif $context == "BO" then
    .currindex as $rewind |
    drop_separate($indentation) |
    if (curr_char | char_is_minus) and (next_char // 10 | char_is_white) then
      parse_block_sequence(get_indentation)
    else
      .currindex = $rewind |
      parse_flow_node_or_block_mapping($indentation)
    end
  else
    parse_flow_node_or_block_mapping($indentation)
  end |
  if $tag then
    return(value | node_set_tag($tag))
  end |
  if $anchor then
    state_add_anchor($anchor; value)
  end;

  .currindex as $rewind |
  parse_properties($indentation + 1) |
  value as {$anchor, $tag, $property_end} |
  if $property_end == null then
    parse_block_node_aux($indentation; $context; $anchor; $tag)
  elif is_block_collection_property($property_end) then
    parse_block_node_aux($indentation; $context; $anchor; $tag)
  elif curr_char | char_is_bar or char_is_rangle then
    parse_block_node_aux($indentation; $context; $anchor; $tag)
  else
    (.currindex - get_indentation) as $property_end |
    .currindex = $rewind |
    parse_properties($indentation + 1; $property_end) |
    value  as {$anchor, $tag} |
    parse_block_node_aux($indentation; $context; $anchor; $tag)
  end;

# drop_separate(0) has been called
def parse_directive:
  until(
    curr_char | char_is_percent | not;
    .currindex += 1 |
    .currindex as $name_begin |
    .currindex = find_in(.heavy.chars_white) |
    (.input_chars[$name_begin:.currindex] | implode) as $name |
    if $name == "YAML" then
      .currindex = find_non_tab_space |
      .currindex as $version_begin |
      .currindex = find_in(.heavy.chars_white) |
      (.input_chars[$version_begin:.currindex] | implode | trim) as $version |
      if $version | startswith("1") | not then
        error_at($version_begin; "error: not supported version: \($version), this module is for yaml 1.2 only.")
      elif $version != "1.2" then
        . as $state | (
          "warning: this module is for yaml 1.2, but the document version is \($version)\n" |
          stderr
        ) |
        $state
      end |
      drop_separate(0)
    elif $name == "TAG" then
      .currindex = find_non_tab_space |
      if curr_char_is_exclamation | not then
        error_at(.currindex; "expected tag handle")
      end |
      parse_tag_handle |
      value as $tag_handle |
      .currindex = find_non_tab_space |
      .currindex as $tag_prefix_begin |
      .currindex = find_in(.heavy.chars_white) |
      (.input_chars[$tag_prefix_begin:.currindex] | implode | trim) as $tag_prefix |
      if $tag_prefix == "" then
        error_at($tag_prefix_begin; "expected tag prefix")
      end |
      state_add_tag($tag_handle; $tag_prefix) |
      drop_separate(0)
    else
      . as $state | (
        "warning: unrecognized directitve name: \($name)\n" |
        stderr
      ) |
      $state |
      .currindex = find(. == 10) |
      drop_separate(0)
    end
  ) |
  if all(curr_char, next_char, char_at(.currindex + 2); char_is_minus) then
    if char_at(.currindex + 3) // 10 | char_is_white then
      .currindex += 3
    end
  end;

def parse_document:
  drop_separate(0) |
  parse_directive |
  parse_block_node(-1; "BI") |
  value as $node |
  drop_separate(0) |
  if curr_char != null then
    error_at(.currindex; "expected end of document")
  end |
  return($node);

def parse_yamldoc($state):
  . as $input | $state | state_reset($input) | parse_document | value;

def parse_yamldoc:
  parse_yamldoc(state_create(. // ""));

def normalise_newline:
  gsub("\\r\\n?"; "\n");

def lines_to_yamldoc_stream(f):
  def emit($content):
    ["wait", [], $content];

  def emit($state; $line; $content):
    [$state, [$line], $content];

  def test_directive_end:
    test("^---([ \t]|$)");

  def test_doc_end:
    test("^\\.\\.\\.([ \t]|$)");

  foreach ((f | rtrimstr("\r")), 0) as $line (
    ["wait", [], null];
    . as [$state, $yamldoc] |
    if $line == 0 then
      if $state == "wait" then
        [$state, []]
      else
        emit($yamldoc)
      end
    elif $state == "bare" then
      if $line | test_doc_end then
        emit($yamldoc)
      elif $line | test_directive_end then
        emit("bare"; $line; $yamldoc)
      else
        ["bare", $yamldoc + [$line]]
      end
    elif $state == "wait" then
      if $line | startswith("%") then
        ["directive", [$line]]
      elif $line | test_directive_end then
        ["bare", [$line]]
      elif $line | test("^[ \t]*(#|$)") then
        [$state, $yamldoc]
      elif $line | test_doc_end then
        [$state, $yamldoc]
      else
        ["bare", [$line]]
      end
    else #  $state == "directive"
      if $line | test_directive_end then
        ["bare", $yamldoc + [$line]]
      else
        ["directive", $yamldoc + [$line]]
      end
    end;
    .[2] | select(.) | join("\n") + "\n"
  );

def parse_yamldoc_stream(f):
  state_create as $state |
  lines_to_yamldoc_stream(f) |
  parse_yamldoc($state);

def schema_ok:
  {ok: true, value: .};

def schema_error:
  {error: true, value: .};

def schema_not_applied:
  (.ok or .error) | not;

def build_map($key_strategy):
  if $key_strategy == "" then
    if all(.content[].key | type; . == "string") then
      reduce .content[] as $kvpair (
        {};
        .[$kvpair.key] = $kvpair.value
      ) | schema_ok
    end
    # if there is a non-string key, let following schema handle it.
  elif $key_strategy == "tostring" then
    reduce .content[] as $kvpair (
      {};
      .[$kvpair.key | tostring] = $kvpair.value
    ) | schema_ok
  elif $key_strategy == "tojson" then
    reduce .content[] as $kvpair (
      {};
      .[$kvpair.key | @json] = $kvpair.value
    ) | schema_ok
  else
    "invalid key strategy: \($key_strategy)" | schema_error
  end;

def failsafe_schema($options):
  if schema_not_applied then
    .kind as $kind |
    .tag as $tag |
    if $tag != "?" then
      (
        $tag |
        if . == "!" then
          "tag:yaml.org,2002:\($kind)"
        end
      ) as $tag |
      # If a schema inherits this schema, then it also inherits the '!'
      # resolution mechanism, so set the tag here is safe and avoid
      # re-resolving this tag.
      .tag = $tag |
      if $kind == "str" then
        if $tag == "tag:yaml.org,2002:str" then
          .content | schema_ok
        end
      elif $kind == "map" then
        if $tag == "tag:yaml.org,2002:map" then
          build_map($options.key_strategy // "")
        end
      else # $kind == "seq"
        if $tag == "tag:yaml.org,2002:seq" then
          .content | schema_ok
        end
      end
    end
  end;

def failsafe_schema:
  failsafe_schema({});

def construct_oct:
  reduce (ltrimstr("0o") | explode[]) as $d (
    0;
    . * 8 + $d - 48
  );

def construct_hex:
  reduce (ltrimstr("0x") | ascii_downcase | explode[]) as $d (
    0;
    . * 16 + (
      if $d >= 97 then
        $d - 97 + 10
      else
        $d - 48
      end
    )
  );

def construct_float_or_int:
  . as $s |
  tonumber |
  if . == 0 and (all("e", "E", "."; inside($s) | not)) then
    0
  end;

def json_schema($options):
  failsafe_schema($options) |
  if schema_not_applied then
    .kind as $kind |
    if $kind == "str" then
      .tag as $tag |
      if $tag == "?" then
        . as $node |
        .content |
        if . == "null" then
          null | schema_ok
        elif . == "true" or . == "false" then
          toboolean | schema_ok
        elif test("^-?(0|[1-9][0-9]*)(\\.[0-9]*)?([eE][-+]?[0-9]+)?$") then
          construct_float_or_int | schema_ok
        else
          $node
        end
      elif $tag | startswith("tag:yaml.org,2002:") then
        . as $node |
        .content |
        if $tag | endswith(":int") then
          try (tonumber | floor | schema_ok) catch $node
        elif $tag | endswith(":float") then
          try (tonumber | schema_ok) catch $node
        elif $tag | endswith(":null") then
          if . == "null" then
            null | schema_ok
          else
            $node
          end
        elif $tag | endswith(":bool") then
          if . == "true" or . == "false" then
            toboolean | schema_ok
          else
            $node
          end
        else
          $node
        end
      end
    elif $kind == "map" then
      if .tag == "?" then
        build_map($options.key_strategy // "")
      end
    else # $kind == "seq"
      if .tag == "?" then
        .content | schema_ok
      end
    end
  end;

def json_schema:
  json_schema({});

def test_and_construct_number:
  if test("^0o[0-7]+$") then
    construct_oct
  elif test("^0x[0-9a-fA-F]+$") then
    construct_hex
  elif test("^[-+]?(\\.[0-9]+|[0-9]+(\\.[0-9]*)?)([eE][-+]?[0-9]+)?$") then
    construct_float_or_int
  elif test("^-\\.(inf|Inf|INF)$") then
    -infinite
  elif test("^\\+?\\.(inf|Inf|INF)$") then
    infinite
  elif . == ".nan" or . == ".NaN" or . == ".NAN" then
    nan
  end;

def test_and_construct_null_and_bool:
  if . == "Null" or . == "NULL" or . == "~" or . == "" then
    null
  elif . == "True" or . == "TRUE" then
    true
  elif . == "False" or . == "FALSE" then
    false
  end;

def core_schema($options):
  json_schema($options) |
  if schema_not_applied then
    if .kind == "str" then
      .tag as $tag |
      if $tag == "?" then
        .content |
        if . == "" then
          null
        else
          .[:1] as $first |
          if $first | inside("NTF~") then
            test_and_construct_null_and_bool
          elif $first | inside("0123456789-+.") then
            test_and_construct_number
          end
        end |
        schema_ok
      elif $tag | startswith("tag:yaml.org,2002:") then
        . as $node |
        .content |
        if $tag | endswith(":int") or endswith(":float") then
          test_and_construct_number
        elif $tag | endswith(":null") or endswith(":bool") then
          test_and_construct_null_and_bool
        end |
        if type == "string" then
          $node
        else
          schema_ok
        end
      end
    end
  end;

def core_schema:
  core_schema({});

def asis_schema($options):
  if schema_not_applied then
    if .kind == "str" or .kind == "seq" then
      .content | schema_ok
    else
      build_map($options.key_strategy // "")
    end
  end;

def asis_schema:
  asis_schema({});

def lenient_schema($options):
  core_schema($options) | asis_schema($options);

def lenient_schema:
  lenient_schema({});

def construct(schema):
  if .kind == "map" then
    .content = (
      .content |
      map({
        key: .key | construct(schema),
        value: .value | construct(schema)
      })
    )
  elif .kind == "seq" then
    .content = (.content | map(construct(schema)))
  end |
  schema |
  if .ok then
    .value
  elif .error then
    error(.value)
  else
    error(
      "failed to construct value (.tag = \(.tag), .kind = \(.kind)): " + (
        .content | @json |
        if length >= 80 then
          .[:80] + " ..."
        end
      )
    )
  end;

def construct:
  {key_strategy:"tostring"} as $options |
  construct(lenient_schema($options));
