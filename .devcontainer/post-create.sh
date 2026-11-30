#!/usr/bin/env bash
# First build of /catkin_ws after the container is created.
set -e

source /opt/ros/noetic/setup.bash
cd /catkin_ws

# These two need PAL's private packages and are built on the robot / a PAL machine.
# catkin_make keeps the blacklist in its cache, so a later plain `catkin_make` skips them too.
catkin_make -DCATKIN_BLACKLIST_PACKAGES="subscriber_controller;kangaroo_pal_physics_simulator"

echo
echo "Workspace built. Open a new terminal (or 'source /catkin_ws/devel/setup.bash')."
if [ -z "$(ls -A /catkin_ws/src/models 2>/dev/null)" ]; then
  echo "Note: ~/pal_ws/models on the host is empty. Put the ONNX models there (see the task configs)."
fi
