#!/usr/bin/env bash
# catkin_make in $PAL_CATKIN_WS, with ONNX Runtime from the pixi environment.
set -euo pipefail

WS="${PAL_CATKIN_WS:?run through pixi: pixi run build}"
[ -d "$WS/src/pal_statistics" ] || { echo "Run 'pixi run setup' first." >&2; exit 1; }

# The CMakeLists look for ONNX Runtime in /opt/onnxruntime; here it is in the environment.
ORT_INCLUDE="$CONDA_PREFIX/include/onnxruntime/core/session"
LINK_FLAGS="-L$CONDA_PREFIX/lib -Wl,-rpath,$CONDA_PREFIX/lib"

cd "$WS"
# Skipped: subscriber_controller and kangaroo_pal_physics_simulator need PAL's private packages;
# pal_carbon_collector is an unused part of the pal_statistics repo.
catkin_make \
  -DCATKIN_BLACKLIST_PACKAGES="subscriber_controller;kangaroo_pal_physics_simulator;pal_carbon_collector" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DCATKIN_ENABLE_TESTING=OFF \
  -DCMAKE_CXX_FLAGS="-isystem $ORT_INCLUDE" \
  -DCMAKE_EXE_LINKER_FLAGS="$LINK_FLAGS" \
  -DCMAKE_SHARED_LINKER_FLAGS="$LINK_FLAGS" \
  "$@"

echo
echo "Built. Open a new 'pixi shell' (or: source $WS/devel/setup.bash)."
