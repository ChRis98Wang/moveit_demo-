#!/usr/bin/env bash
set -euo pipefail

# ===== 用户可改参数 =====
IMAGE="panda_humble:release"
CONTAINER="panda_release"
DOCKERFILE="docker/Dockerfile.release"
WORKDIR_HOST="$(pwd)"          
ROS_LAUNCH="moveit_resources_panda_moveit_config demo.launch.py"

# ===== 环境检查 =====
if [[ ! -f "$DOCKERFILE" ]]; then
  echo "❌ could not find $DOCKERFILE。please run under challenge/  。"
  exit 1
fi

if [[ $(basename "$WORKDIR_HOST") != "challenge" ]]; then
  echo "⚠️ advice：cd challenge then run ./run 。：$WORKDIR_HOST"
fi

# ===== Docker build =====
echo "🛠️  building：$IMAGE"
docker build -f "$DOCKERFILE" -t "$IMAGE" .

# ===== 允许容器访问宿主 X11 =====
if command -v xhost >/dev/null 2>&1; then
  echo "🔓  allow X11：xhost +local:root"
  xhost +local:root >/dev/null || true
else
  echo "⚠️ could not find  xhost, please install x11-xserver-utils and try again。"
fi


echo "🐳  start container：$CONTAINER"

if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  docker rm -f "$CONTAINER" >/dev/null || true
fi

docker run -d --rm \
  --name "$CONTAINER" \
  -e DISPLAY="$DISPLAY" -e QT_X11_NO_MITSHM=1 \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  "$IMAGE" \
  sleep infinity



echo "📦  install Python dependence：transforms3d"
docker exec -it "$CONTAINER" bash -lc "pip3 install --no-cache-dir transforms3d || true"

echo "⚙️  install ros2_control "
docker exec -it "$CONTAINER" bash -lc "apt-get update && apt-get install -y \
  ros-humble-ros2-control \
  ros-humble-ros2-controllers \
  ros-humble-controller-manager \
  ros-humble-joint-state-broadcaster \
  ros-humble-joint-trajectory-controller \
  ros-humble-gripper-controllers \
  && rm -rf /var/lib/apt/lists/*"


echo "🔨  （colcon build）"
docker exec -it "$CONTAINER" bash -lc "source /opt/ros/\$ROS_DISTRO/setup.bash; \
  cd /root/challenge/arm_ws && colcon build"


echo "🚀  launch MoveIt + RViz：$ROS_LAUNCH"
echo "💡 notice：keep runnig this terminal。run the demo in another terminal："
echo "    docker exec -it $CONTAINER /root/entrypoint.sh bash"
echo "    ros2 run arm_tasks cartesian_smooth_demo --ros-args -p x:=0.20 -p y:=0.60 -p z:=0.40 -p yaw:=1.0 -p roll:=3.14 -p pitch:=0.0 -p steps:=60 -p show_every:=2 -p keep_alive:=30.0"
echo

docker exec -it "$CONTAINER" bash -lc "source /opt/ros/\$ROS_DISTRO/setup.bash; ros2 launch $ROS_LAUNCH"
