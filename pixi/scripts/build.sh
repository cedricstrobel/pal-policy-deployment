#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../ws"
header=$(find "$CONDA_PREFIX/include" -name onnxruntime_cxx_api.h -print -quit)
[ -n "$header" ] || { echo "error: ONNX Runtime headers not found in $CONDA_PREFIX" >&2; exit 1; }
catkin_make -DCMAKE_BUILD_TYPE=Release -DCATKIN_ENABLE_TESTING=OFF \
  -DPYTHON_EXECUTABLE="$CONDA_PREFIX/bin/python" \
  -DONNXRUNTIME_INCLUDE_DIR="$(dirname "$header")" -DONNXRUNTIME_LIB_DIR="$CONDA_PREFIX/lib" "$@"
