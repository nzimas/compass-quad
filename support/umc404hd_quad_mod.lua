local mod = require "core/mods"

local function jack_has_port(port)
  local cmd = string.format("jack_lsp | grep -q '^%s$'", port)
  local ok = os.execute(cmd)
  return ok == true or ok == 0
end

local function alsa_has_card(card_name)
  local cmd = string.format("grep -q '%s' /proc/asound/cards", card_name)
  local ok = os.execute(cmd)
  return ok == true or ok == 0
end

local function wait_and_connect(src, dst)
  local cmd = string.format([[
sh -lc '
for n in $(seq 1 60); do
  jack_lsp | grep -q "^%s$" && \
  jack_lsp | grep -q "^%s$" && break
  sleep 0.25
done
jack_connect %s %s 2>/dev/null
'
]], src, dst, src, dst)
  os.execute(cmd)
end

mod.hook.register("system_post_startup", "umc404hd_quad", function()
  local system_has_4ch = jack_has_port("system:playback_4") and jack_has_port("system:capture_4")
  local umc_present = alsa_has_card("U192k")
  local playback_prefix = "system"
  local capture_prefix = "system"
  local channel_count = 2

  os.execute("killall alsa_out 2>/dev/null")
  os.execute("killall alsa_in 2>/dev/null")

  if system_has_4ch then
    channel_count = 4
  elseif umc_present then
    os.execute("alsa_out -j umc_out -d hw:U192k -c 4 -r 48000 &")
    os.execute("alsa_in -j umc_in -d hw:U192k -c 4 -r 48000 &")
    os.execute("sleep 1")
    playback_prefix = "umc_out"
    capture_prefix = "umc_in"
    channel_count = 4
  end

  os.execute("jack_disconnect system:capture_1 crone:input_1 2>/dev/null")
  os.execute("jack_disconnect system:capture_2 crone:input_2 2>/dev/null")
  os.execute("jack_disconnect system:capture_3 crone:input_3 2>/dev/null")
  os.execute("jack_disconnect system:capture_4 crone:input_4 2>/dev/null")
  os.execute("jack_disconnect umc_in:capture_1 crone:input_1 2>/dev/null")
  os.execute("jack_disconnect umc_in:capture_2 crone:input_2 2>/dev/null")
  os.execute("jack_disconnect umc_in:capture_3 crone:input_3 2>/dev/null")
  os.execute("jack_disconnect umc_in:capture_4 crone:input_4 2>/dev/null")

  os.execute(string.format("jack_connect %s:capture_1 crone:input_1 2>/dev/null", capture_prefix))
  os.execute(string.format("jack_connect %s:capture_2 crone:input_2 2>/dev/null", capture_prefix))
  if channel_count >= 4 then
    os.execute(string.format("jack_connect %s:capture_3 crone:input_3 2>/dev/null", capture_prefix))
    os.execute(string.format("jack_connect %s:capture_4 crone:input_4 2>/dev/null", capture_prefix))
  end

  os.execute("jack_disconnect crone:output_1 system:playback_1 2>/dev/null")
  os.execute("jack_disconnect crone:output_2 system:playback_2 2>/dev/null")
  os.execute("jack_disconnect crone:output_3 system:playback_3 2>/dev/null")
  os.execute("jack_disconnect crone:output_4 system:playback_4 2>/dev/null")
  os.execute("jack_disconnect crone:output_1 umc_out:playback_1 2>/dev/null")
  os.execute("jack_disconnect crone:output_2 umc_out:playback_2 2>/dev/null")
  os.execute("jack_disconnect crone:output_3 umc_out:playback_3 2>/dev/null")
  os.execute("jack_disconnect crone:output_4 umc_out:playback_4 2>/dev/null")
  os.execute("jack_disconnect SuperCollider:out_3 system:playback_3 2>/dev/null")
  os.execute("jack_disconnect SuperCollider:out_4 system:playback_4 2>/dev/null")
  os.execute("jack_disconnect SuperCollider:out_3 umc_out:playback_3 2>/dev/null")
  os.execute("jack_disconnect SuperCollider:out_4 umc_out:playback_4 2>/dev/null")

  wait_and_connect("crone:output_1", playback_prefix .. ":playback_1")
  wait_and_connect("crone:output_2", playback_prefix .. ":playback_2")
  wait_and_connect("crone:output_3", "softcut:input_1")
  wait_and_connect("crone:output_4", "softcut:input_2")
  if channel_count >= 4 then
    wait_and_connect("SuperCollider:out_3", playback_prefix .. ":playback_3")
    wait_and_connect("SuperCollider:out_4", playback_prefix .. ":playback_4")
  end
end)
