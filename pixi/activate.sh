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
