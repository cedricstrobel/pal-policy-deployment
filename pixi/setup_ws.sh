#!/usr/bin/env bash
# Creates the catkin workspace at $PAL_CATKIN_WS (default ~/catkin_ws). Safe to run again.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
WS="${PAL_CATKIN_WS:?run through pixi: pixi run setup}"
# Noetic shipped 1.5.1, which does not compile with current GCC; 1.5.2 fixes that (same messages).
PAL_STATISTICS_TAG=1.5.2

mkdir -p "$WS/src/models" "$WS/ias-nas/home/oopsie-data"

# This repo, as a package folder of the workspace.
link="$WS/src/pal-policy-deployment"
if [ -L "$link" ]; then
  ln -sfn "$REPO" "$link"
elif [ -e "$link" ]; then
  echo "$link exists and is not a symlink; leaving it alone." >&2
else
  ln -s "$REPO" "$link"
fi

# pal_statistics is not in RoboStack; build it from PAL's public repo.
if [ ! -d "$WS/src/pal_statistics" ]; then
  git clone --depth 1 --branch "$PAL_STATISTICS_TAG" \
    https://github.com/pal-robotics/pal_statistics.git "$WS/src/pal_statistics"
fi

# moveit_msgs as on the robot (Melodic 0.10.1). Noetic's 0.11 has other GetPositionFK/IK
# checksums, so /compute_fk calls to the robot's move_group would fail.
if [ ! -d "$WS/src/robot_msgs/moveit_msgs" ]; then
  git -c advice.detachedHead=false clone --depth 1 --branch 0.10.1 \
    https://github.com/moveit/moveit_msgs.git "$WS/src/robot_msgs/moveit_msgs"
fi

echo "Workspace ready: $WS"
echo "  src/pal-policy-deployment -> $REPO"
echo "  src/models: put the ONNX models here (task configs: /catkin_ws/src/models/...)"
echo "Next: pixi run fetch-robot (needs the robot), then pixi run build"
