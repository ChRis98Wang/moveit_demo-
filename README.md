# Challenge: Panda Robot Motion Planning Demos

This repository contains several ROS 2 + MoveIt 2 demos for the Franka Emika Panda robot arm:  
- Cartesian motion
- Smooth interpolation
- Obstacle avoidance with RRT*
- Pick-and-place

It is a **self-contained workspace** including `pymoveit2`.  
You only need ROS 2 Humble and MoveIt 2 installed.

---

## 🛠️ Environment Setup

- **Ubuntu 22.04 LTS**
- **ROS 2 Humble** (desktop-full installation)
- **MoveIt 2** for Humble
- Extra Python packages:

```bash
sudo apt update
sudo apt install -y \
  python3-tf-transformations \
  ros-humble-moveit \
  ros-humble-moveit-resources-panda-moveit-config \
  ros-humble-control-msgs \
  ros-humble-shape-msgs \
  ros-humble-moveit-msgs
```
You can just using docker container i just build 
```
./run.sh

```
and open another terminal to start this container (panda_release) and run those demo
```
docker exec -it panda_release bash

```

---

## 🚀 Build the Workspace

📌 Open Terminal 1:
```bash
cd challenge/arm_ws
source /opt/ros/humble/setup.bash
colcon build 
```
## 🧠 Tip: In every new terminal where you run demos, you must:
```bash
source /opt/ros/humble/setup.bash
source /install/setup.bash
```
## Launch MoveIt + RViz

📌 Terminal 2 (new window/tab)
```bash
# Source ROS 2
source /opt/ros/humble/setup.bash

# Launch Panda MoveIt demo (RViz + move_group + controllers)
ros2 launch moveit_resources_panda_moveit_config demo.launch.py

```
This starts RViz with the Panda model and MoveIt planning pipeline.
this will be fullfill task 1
![Panda](doc/image/panda.png)
## Run Demos
All demos should run in a terminal separate from the RViz/MoveIt launch.

📌Cartesian Motion (absolute world pose)

📌 Terminal 3
```bash
source /install/setup.bash
ros2 run arm_tasks cartesian_demo   --ros-args -p x:=0.3 -p y:=0.1 -p z:=0.5 -p yaw:=0.0 -p roll:=0.0 -p pitch:=1.0
```
Expected in RViz:

Orange sphere = goal position

Goal axes = goal orientation

Arm moves to the goal
the user can change the x,y,z,roll,yaw,pitch to test the different target place. 
this is for task 2 and 3.
![point](doc/image/point.png)


📌Cartesian Interpolated Path

Notice: after finish testing one demo, we should rerun 
```bash
# Source ROS 2
source /opt/ros/humble/setup.bash

# Launch Panda MoveIt demo (RViz + move_group + controllers)
ros2 launch moveit_resources_panda_moveit_config demo.launch.py

```


📌 Terminal 3 (you can reuse it)
```bash
source install/setup.bash

ros2 run arm_tasks cartesian_smooth_demo --ros-args   -p x:=0.20 -p y:=0.60 -p z:=0.4 -p yaw:=1.0 -p roll:=3.14 -p pitch:=0.0   -p steps:=60 -p show_every:=2 -p keep_alive:=30.0
```
You will see a line strip showing the end-effector path.
![traj](doc/image/traj.png)

📌Obstacle Avoidance (RRT*)
```bash
source install/setup.bash

ros2 run arm_tasks obstacles_rrtstar_demo --ros-args   -p x:=0.62 -p y:=0.0 -p z:=0.35   -p roll:=3.14 -p pitch:=0.0 -p yaw:=0.0   -p box_cx:=0.450 -p box_cy:=0.0 -p box_cz:=0.35   -p box_sx:=0.1 -p box_sy:=0.1 -p box_sz:=0.1 -p planner_id:=PRMstarkConfigDefault   -p planning_time:=150.0   -p num_planning_attempts:=2048   -p keep_alive:=20.0
 
```
![obs](doc/image/obs.png)
You should see:

Purple ball = start pose

Orange ball = goal pose

Cyan line = end-effector trajectory

Gray box = obstacle
4. RViz Marker Visualization
## PICK AND PLACE TASK (demo)

```bash
ros2 run arm_tasks pick_place_demo --ros-args -p disable_collisions:=true -p go_ready:=true -p yaw:=0.0 -p approach_up:=0.18 -p max_velocity_scale:=0.2 -p max_acceleration_scale:=0.2 -p pick_x:=0.50 -p pick_y:=0.00 -p pick_z:=0.35 -p place_x:=0.30 -p place_y:=0.40 -p place_z:=0.35
```
You should see:
cube was picked from the pick_x pick_y pick_z point
and placed to the place_x place_y place_z point  
![pickandplace](doc/image/pickandplace.png)

## In RViz (already launched in Terminal 2), open Displays panel.

Click Add → By display type → rviz_default_plugins/MarkerArray → OK.

In the new MarkerArray display:

Set Topic depending on the demo:

- /goal_markers → Cartesian demo

- /traj_markers → Smooth / Obstacle demo

- /pp_markers → Pick & Place demo

Set QoS:

Reliability: Reliable

Durability: Transient Local
## if the run.sh do not work How to build the docker container to run above project 
I already build the docker file and make an extra third_party to support this challenge 
```bash
#after unzip this file 
cd challenge 
docker build -f docker/Dockerfile.release -t panda_humble:release .

docker run -it --rm   --name panda_release   -e DISPLAY=$DISPLAY -e QT_X11_NO_MITSHM=1   -v /tmp/.X11-unix:/tmp/.X11-unix:rw   panda_humble:release

pip install transforms3d

apt update && apt install -y \
  ros-humble-ros2-control \
  ros-humble-ros2-controllers \
  ros-humble-controller-manager \
  ros-humble-joint-state-broadcaster \
  ros-humble-joint-trajectory-controller \
  ros-humble-gripper-controllers

ros2 launch moveit_resources_panda_moveit_config demo.launch.py
# if this works 
cd arm_tasks
colcon build

```
if you can not see the robot arm

📌open another terminal 
```
xhost +local:root
```
if docker works you can use docker container named panda_release to test this challenge 


