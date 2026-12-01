# Sourced by pixi. Does not set ROS_MASTER_URI / ROS_IP for a robot: do that explicitly.
if [ -f "$PIXI_PROJECT_ROOT/ws/devel/setup.bash" ]; then
  . "$PIXI_PROJECT_ROOT/ws/devel/setup.bash"
  # Config-only packages: launch and YAML files, nothing compiled.
  export ROS_PACKAGE_PATH="$PIXI_PROJECT_ROOT/ws/config_pkgs:$PIXI_PROJECT_ROOT/pal_config:$ROS_PACKAGE_PATH"
fi
