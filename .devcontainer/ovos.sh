#!/bin/bash
# Start, stop or restart the text-only OpenVoiceOS in this container:
#   bash .devcontainer/ovos.sh start|stop|restart
# For the debugger (.vscode/launch.json, "Debug the skill in OpenVoiceOS"):
#   debug       the bus on, the skills service off – the debugger starts it
#   background  the skills service back in the background afterwards
# Logs: ~/.local/state/mycroft/*.log (ovos-tui-client shows them too)
LOGS=~/.local/state/mycroft
mkdir -p "$LOGS"
bus() { (echo > /dev/tcp/127.0.0.1/8181) 2>/dev/null || { nohup ovos-messagebus > "$LOGS/bus.log" 2>&1 & sleep 2; }; }
core() { nohup ovos-core > "$LOGS/skills.log" 2>&1 & }
core_stop() { pkill -f ovos-core 2>/dev/null; sleep 1; }
stop() { pkill -f ovos-messagebus 2>/dev/null; core_stop; }
start() {
  bus
  core
  echo "OpenVoiceOS is starting (skills load in ~20 s). Talk to it: ovos-tui"
}
case "$1" in
  stop) stop ;;
  restart) stop; start ;;
  debug) bus; core_stop; echo "The skills service starts in the debugger now. Talk to it: ovos-tui" ;;
  background) core_stop; core ;;
  *) start ;;
esac
