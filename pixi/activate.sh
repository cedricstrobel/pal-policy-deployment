# Sourced by pixi on activation (pixi shell / pixi run).

# The catkin workspace. It has the layout of /catkin_ws in the dev container:
#   src/pal-policy-deployment -> this repo, src/pal_statistics, src/models, ias-nas/
# task_config.py and the supervisor launch file use this folder in place of /catkin_ws.
export PAL_CATKIN_WS="${PAL_CATKIN_WS:-$HOME/catkin_ws}"

# The robot's master. Override before `pixi shell`, e.g. ROS_MASTER_URI=http://kangaroo-5c:11311
export ROS_MASTER_URI="${ROS_MASTER_URI:-http://localhost:11311}"

# The workspace on top of ROS, once it is built.
if [ -n "$BASH_VERSION" ] && [ -f "$PAL_CATKIN_WS/devel/setup.bash" ]; then
  source "$PAL_CATKIN_WS/devel/setup.bash"
fi

# PAL's launch/param packages copied from the robot (pixi run fetch-robot).
if [ -d "$PAL_CATKIN_WS/robot_share" ]; then
  export ROS_PACKAGE_PATH="$PAL_CATKIN_WS/robot_share:$ROS_PACKAGE_PATH"
  # /tmp is cleared on reboot; the subscriber_controller launch reads this file.
  if [ ! -f /tmp/robot_type.yaml ] && [ -f "$PAL_CATKIN_WS/robot_share/robot_type.yaml" ]; then
    cp "$PAL_CATKIN_WS/robot_share/robot_type.yaml" /tmp/robot_type.yaml
  fi
fi
