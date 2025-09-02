#!/usr/bin/env bash
# Load ROS + workspace environment and then exec the CMD

set -e

# Source ROS 2 Humble
if [ -f "/opt/ros/${ROS_DISTRO}/setup.bash" ]; then
  source "/opt/ros/${ROS_DISTRO}/setup.bash"
fi

# If a workspace has been built, source it
if [ -f "/root/challenge/arm_ws/install/setup.bash" ]; then
  source "/root/challenge/arm_ws/install/setup.bash"
fi

# Optional prompt
export PS1="(ros-${ROS_DISTRO}) ${PS1}"

exec "$@"
