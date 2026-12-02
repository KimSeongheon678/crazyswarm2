#!/usr/bin/env bash

set -eo pipefail

WS="$HOME/ros2_ws"
QTM_IP="10.0.0.112"

echo "=== Crazyflie Hardware Experiment ==="

source /opt/ros/jazzy/setup.bash
source "$WS/install/setup.bash"

# Check Crazyradio
if ! lsusb -d 1915:7777 | grep -q "1915:7777"; then
    echo "ERROR: Crazyradio not connected."
    exit 1
fi

echo "[OK] Crazyradio detected."

# Check Qualisys
if ! nc -z -w 3 "$QTM_IP" 22223; then
    echo "ERROR: Cannot connect to QTM."
    exit 1
fi

echo "[OK] QTM TCP port reachable."

# Check custom motion capture package
if [ "$(ros2 pkg prefix motion_capture_tracking)" != \
     "$WS/install/motion_capture_tracking" ]; then
    echo "ERROR: Custom mocap package not loaded."
    exit 1
fi

echo "[OK] Custom mocap package loaded."

# Launch hardware environment
exec ros2 launch crazyflie launch.py \
    backend:=cpp \
    rviz:=True \
    mocap:=True