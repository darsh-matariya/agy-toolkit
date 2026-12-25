# Antigravity in Chrome. Usage (each shell call): source <skill>/scripts/agy.sh, then agy_* functions.
# State between shell calls is in ~/.cache/agy/ (page id, task text).
if [ -n "$ZSH_VERSION" ]; then AGY_DIR=${AGY_DIR:-${${(%):-%x}:A:h}}; else AGY_DIR=${AGY_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}; fi
export CDT_FLAGS=${CDT_FLAGS:---autoConnect}
source "$AGY_DIR/cdt.sh"
AGY_STATE=~/.cache/agy; mkdir -p $AGY_STATE

_agy_pid() { cat $AGY_STATE/page 2>/dev/null; }
_agy_ids() { cdt list_pages | tr -d '\r' | grep -oE '^[0-9]+' | sort; }
_agy_json() { tr -d '\r' | sed -n '/^```json/{n;p;q;}'; }   # value returned by evaluate_script

# _agy_overlay <pageId> '<params json>' [uid]  -> prints the overlay result JSON
_agy_overlay() { local fn a
  fn="async (el) => ($(cat "$AGY_DIR/overlay.js"))($2, el)"
  a=$(jq -cn --argjson id "$1" --arg f "$fn" --arg u "${3:-}" '{pageId:$id,function:$f,waitForStableDom:false} + (if $u != "" then {args:[$u]} else {} end)')
  cdt evaluate_script "$a" | _agy_json; }
_agy_task() { jq -cn --arg op "$1" --arg t "$(cat $AGY_STATE/task 2>/dev/null)" --arg x "${2:-}" '{op:$op,task:$t,text:$x}'; }

# Bridge must drive the user's own Chrome (--autoConnect).
_agy_check_bridge() { local pid; pid=$(lsof -ti tcp:4330 -sTCP:LISTEN 2>/dev/null | head -1)
  [ -z "$pid" ] && return 0   # cdt starts it with CDT_FLAGS
  ps -o args= -p "$pid" | grep -q -- '--autoConnect' && return 0
  echo "ERROR: the bridge on port 4330 drives a separate Chrome, not your Chrome. Restart it with: lsof -ti tcp:4330 | xargs kill (this closes its pages), then run agy_start again."; return 1; }

# agy_profiles <site>  -> decision JSON from profiles.py
agy_profiles() { cdt list_pages > $AGY_STATE/pages.txt && python3 "$AGY_DIR/profiles.py" "$1" $AGY_STATE/pages.txt; }

# _agy_open_from <openerPageId> '<chooser params json>' -> prints new page id
_agy_open_from() { local before after fn
  before=$(_agy_ids)
  fn="() => ($(cat "$AGY_DIR/chooser.js"))($2)"
  cdt evaluate_script "$(jq -cn --argjson id "$1" --arg f "$fn" '{pageId:$id,function:$f,waitForStableDom:false}')" >/dev/null
  sleep 1; after=$(_agy_ids)
  comm -13 <(echo "$before") <(echo "$after") | head -1; }

# agy_start "<task>" "<url>" ["<site>"]  -> opens the work tab, shows the overlay, prints page id and profile.
# site defaults to the host of url. Waits up to AGY_ASK_SECS (120) for a Connect click when it must ask.
agy_start() { [ -n "$ZSH_VERSION" ] && setopt localoptions ksh_arrays
  local task=$1 url=$2 site=${3:-$2} dec mode pid="" prof
  _agy_check_bridge || return 1
  printf %s "$task" > $AGY_STATE/task
  dec=$(agy_profiles "$site") || return 1
  mode=$(jq -r .mode <<<"$dec")
  if [ "$mode" = recent ]; then
    pid=$(cdt new_page "$(jq -cn --arg u "$url" '{url:$u,background:true}')" | tr -d '\r' | grep -E '\[selected\]$' | grep -oE '^[0-9]+')
    prof="recent profile"
  elif [ "$mode" = profile ]; then
    prof=$(jq -r '.profile | "\(.name) (\(.email))"' <<<"$dec")
    pid=$(_agy_open_from "$(jq -r .profile.opener <<<"$dec")" "$(jq -c --arg t "$task" '{task:$t,profile:"\(.profile.name) (\(.profile.email))",reason:.reason}' <<<"$dec")")
    [ -n "$pid" ] && cdt navigate_page "$(jq -cn --argjson id "$pid" --arg u "$url" '{pageId:$id,url:$u}')" >/dev/null
  else
    local ids=() names=() i c n choice t=0
    n=$(jq '.candidates|length' <<<"$dec")
    for ((i=0; i<n; i++)); do
      c=$(jq -c --arg t "$task" --argjson i $i '.reason as $r | .candidates[$i] | {task:$t, profile:"\(.name) (\(.email))", reason:"\($r). Click Connect in the profile that Antigravity must use.", opener}' <<<"$dec")
      ids+=("$(_agy_open_from "$(jq -r .opener <<<"$c")" "$c")"); names+=("$(jq -r .profile <<<"$c")")
    done
    echo "Waiting for Connect in one of: ${names[*]}"
    while [ -z "$pid" ] && [ $t -lt ${AGY_ASK_SECS:-120} ]; do
      local open=0
      for ((i=0; i<${#ids[@]}; i++)); do
        [ -z "${ids[$i]}" ] && continue
        choice=$(cdt evaluate_script "{\"pageId\":${ids[$i]},\"function\":\"() => window.__agyChoice || null\",\"waitForStableDom\":false}" | _agy_json)
        case "$choice" in
          '"connect"') pid=${ids[$i]}; prof=${names[$i]}; break ;;
          '"ignore"'|'') cdt close_page "{\"pageId\":${ids[$i]}}" >/dev/null 2>&1; ids[$i]="" ;;
          *) open=1 ;;
        esac
      done
      [ -n "$pid" ] && break
      [ $open = 0 ] && { echo "All profiles ignored. Ask the user in chat."; return 1; }
      sleep 1; t=$((t+1))
    done
    for c in "${ids[@]}"; do [ -n "$c" ] && [ "$c" != "$pid" ] && cdt close_page "{\"pageId\":$c}" >/dev/null 2>&1; done
    [ -z "$pid" ] && { echo "No answer in ${AGY_ASK_SECS:-120}s. Choice tabs closed. Ask the user in chat which profile to use."; return 1; }
    cdt navigate_page "$(jq -cn --argjson id "$pid" --arg u "$url" '{pageId:$id,url:$u}')" >/dev/null
  fi
  [ -z "$pid" ] && { echo "ERROR: could not open the work tab"; return 1; }
  echo "$pid" > $AGY_STATE/page
  _agy_overlay "$pid" "$(_agy_task show)" >/dev/null
  echo "pageId=$pid profile=$prof ($(jq -r .reason <<<"$dec"))"; }

# agy_ensure: add the overlay again (after a navigation). Returns 1 if the user clicked Stop.
agy_ensure() { local r; r=$(_agy_overlay "$(_agy_pid)" "$(_agy_task check)")
  grep -q '"stopped":true' <<<"$r" && { echo "STOPPED: the user clicked Stop. Do not continue."; return 1; }; return 0; }
agy_stopped() { ! agy_ensure >/dev/null; }

# Visible actions: move the cursor, ripple, then act through the bridge.
agy_click() { local r; r=$(_agy_overlay "$(_agy_pid)" "$(_agy_task move)" "$1")
  grep -q '"stopped":true' <<<"$r" && { echo "STOPPED: the user clicked Stop. Do not continue."; return 1; }
  cdt click "{\"pageId\":$(_agy_pid),\"uid\":\"$1\"}" | tr -d '\r' | grep -E 'ERROR|TOOLERR|Successfully' | head -2
  sleep 0.5; agy_ensure >/dev/null; }
agy_fill() { local r; r=$(_agy_overlay "$(_agy_pid)" "$(_agy_task move)" "$1")
  grep -q '"stopped":true' <<<"$r" && { echo "STOPPED: the user clicked Stop. Do not continue."; return 1; }
  cdt fill "$(jq -cn --argjson id "$(_agy_pid)" --arg u "$1" --arg v "$2" '{pageId:$id,uid:$u,value:$v}')" | tr -d '\r' | grep -E 'ERROR|TOOLERR|Successfully' | head -2; }
agy_type() { agy_ensure || return 1; cdt type_text "$(jq -cn --argjson id "$(_agy_pid)" --arg t "$1" --arg k "${2:-}" '{pageId:$id,text:$t} + (if $k != "" then {submitKey:$k} else {} end)')" | tr -d '\r' | grep -E 'ERROR|TOOLERR' ; return 0; }
agy_key() { agy_ensure || return 1; cdt press_key "{\"pageId\":$(_agy_pid),\"key\":\"$1\"}" | tr -d '\r' | grep -E 'ERROR|TOOLERR'; sleep 0.5; agy_ensure >/dev/null; }
agy_nav() { agy_ensure || return 1
  cdt navigate_page "$(jq -cn --argjson id "$(_agy_pid)" --arg u "$1" '{pageId:$id,url:$u}')" | tr -d '\r' | grep -E 'ERROR|TOOLERR|navigate'
  agy_ensure >/dev/null; }
agy_wait() { cdt wait_for "$(jq -cn --argjson id "$(_agy_pid)" --arg t "$1" '{pageId:$id,text:[$t],timeout:20000}')" | tr -d '\r' | grep -E 'ERROR|TOOLERR|appeared' | head -1; agy_ensure >/dev/null; }

# Read the page: snapshot to a file (default $AGY_STATE/snap.txt), screenshot to a file.
agy_snap() { local f=${1:-$AGY_STATE/snap.txt}; agy_ensure >/dev/null; cdt take_snapshot "{\"pageId\":$(_agy_pid),\"filePath\":\"$f\"}" >/dev/null; echo "$f"; }
agy_shot() { local f=${1:-$AGY_STATE/shot.png}; cdt take_screenshot "{\"pageId\":$(_agy_pid),\"filePath\":\"$f\"}" >/dev/null; echo "$f"; }
agy_status() { _agy_overlay "$(_agy_pid)" "$(_agy_task status "$1")" >/dev/null; }

# End: agy_done closes the work tab. agy_fail "<reason>" keeps it open with a red label.
agy_done() { local pid; pid=$(_agy_pid); [ -z "$pid" ] && return 0
  _agy_overlay "$pid" '{"op":"done"}' >/dev/null; cdt close_page "{\"pageId\":$pid}" >/dev/null; rm -f $AGY_STATE/page $AGY_STATE/task; echo "closed page $pid"; }
agy_fail() { _agy_overlay "$(_agy_pid)" "$(_agy_task fail "$1")" >/dev/null; rm -f $AGY_STATE/page $AGY_STATE/task; echo "kept page open: $1"; }
