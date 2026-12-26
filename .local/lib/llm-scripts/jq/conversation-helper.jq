def item_is_call: .type | endswith("_call") or . == "program";

def reorder:
  (reduce .[] as $item (
    {};
    if ($item.type | endswith("_output")) and $item.call_id then
      .[$item.call_id] = $item
    end
  )) as $call_outputs | map(
    if (.type | endswith("_output")) and .call_id then
      empty
    elif item_is_call then
      if .call_id then
        ., $call_outputs[.call_id] // empty
      end
    end
  );

def group_by_turn:
  reduce .[] as $item (
    [];
    if length == 0 then
      [
        {
          msgs:[$item],
          still_prompt:$item.type == "message" and $item.role != "assistant",
        }
      ]
    elif $item.type != "message" then
      .[-1].msgs += [$item] | .[-1].still_prompt = false
    elif $item.role == "assistant" then
      .[-1].msgs += [$item] | .[-1].still_prompt = false
    elif .[-1].still_prompt then
      .[-1].msgs += [$item]
    elif $item.__llm_scripts.injected? then
      .[-1].msgs += [$item]
    else
      . += [{msgs:[$item], still_prompt:true}]
    end
  ) | map(.msgs);

def split_by_call:
  reorder | reduce .[] as $item (
    [[]];
    if $item.type | endswith("_output") then
      .[-1] += [$item] | . + [[]]
    else
      .[-1] += [$item]
    end
  ) | map(select(length != 0));
