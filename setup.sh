SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$WORKSPACE_DIR"
set -e
if [ -d "$WORKSPACE_DIR/edu_robot" ]; then
  echo "edu_robot already exists, skipping clone"
else
  git clone https://github.com/EduArt-Robotik/edu_robot.git -b release_candidate/1_1_0 --recursive
fi

if [ -d "$WORKSPACE_DIR/edu_robot_control" ]; then
  echo "edu_robot_control already exists, skipping clone"
else
  git clone https://github.com/EduArt-Robotik/edu_robot_control.git
fi

sudo apt-get install -y curl
sudo curl https://packages.osrfoundation.org/gazebo.gpg --output /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null
sudo apt-get update
sudo apt-get install -y gz-jetty

sudo apt install -y \
  ros-lyrical-hardware-interface \
  ros-lyrical-laser-geometry \
  ros-lyrical-gz-sim-vendor \
  ros-lyrical-ros-gz-bridge \
  ros-lyrical-ros-gz-sim \
  ros-lyrical-xacro \
  ros-lyrical-rviz2

cd edu_robot_control && git fetch origin pull/37/head:ros2-lyrical && git checkout ros2-lyrical && cd -
cd edu_robot && git apply ../edu_simulation/patches/edu_robot_linear_math_fix.diff && cd -
colcon build --symlink-install --packages-select edu_robot edu_robot_control edu_simulation --event-handlers console_direct+