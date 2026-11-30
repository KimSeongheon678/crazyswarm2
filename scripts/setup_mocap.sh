#!/usr/bin/env bash

set -eo pipefail

WS="$HOME/ros2_ws"
REPO="$WS/src/motion_capture_tracking"
LIB="$REPO/motion_capture_tracking/deps/libmotioncapture"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCH="$SCRIPT_DIR/../patches/qualisys_tcp.patch"

source /opt/ros/jazzy/setup.bash

# 1. Download Motion Capture Tracking
if [ ! -d "$REPO/.git" ]; then
    git clone --recursive --branch 1.0.9 \
        https://github.com/IMRCLab/motion_capture_tracking.git \
        "$REPO"
fi

# 2. Verify version
cd "$REPO"

if [ "$(git rev-parse HEAD)" != "$(git rev-parse '1.0.9^{commit}')" ]; then
    echo "ERROR: Expected motion_capture_tracking 1.0.9"
    exit 1
fi

git submodule update --init --recursive

# 3. Apply Qualisys TCP patch
cd "$LIB"

if git apply --reverse --check "$PATCH" 2>/dev/null; then
    echo "TCP patch already applied."
elif git apply --check "$PATCH"; then
    git apply "$PATCH"
    echo "TCP patch applied successfully."
else
    echo "ERROR: TCP patch cannot be applied."
    exit 1
fi

# 4. Build ROS 2 package
cd "$WS"

colcon build --symlink-install \
    --packages-select motion_capture_tracking \
    --cmake-clean-cache \
    --cmake-args -DCMAKE_BUILD_TYPE=Release \
    --allow-overriding motion_capture_tracking

echo "Motion capture setup completed."