#!/usr/bin/env bash
# PAL's launch files read /tmp/robot_type.yaml on the machine that runs roslaunch.
set -euo pipefail
[ $# = 1 ] || { echo "usage: pixi run set-robot-type TYPE   (as in /tmp/robot_type.yaml on the robot)" >&2; exit 2; }
F=/tmp/robot_type.yaml
WANT="robot_type: $1"
if [ -e "$F" ]; then
  [ "$(cat "$F")" = "$WANT" ] && { echo "$F already says: $WANT"; exit 0; }
  echo "error: $F exists and says: $(cat "$F")" >&2
  echo "Check the robot's type, then remove the file yourself if it is wrong." >&2
  exit 1
fi
(set -o noclobber; echo "$WANT" > "$F")
echo "wrote $F: $WANT"
