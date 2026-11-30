# ROS 1 Noetic dev container for pal-policy-deployment.
# The repo is mounted at /catkin_ws/src/pal-policy-deployment (see devcontainer.json).
FROM osrf/ros:noetic-desktop-full

ARG USERNAME=ros
ARG USER_UID=1000
ARG USER_GID=1000
ARG ONNXRUNTIME_VERSION=1.17.0

ENV DEBIAN_FRONTEND=noninteractive

# ROS and system dependencies of the packages this container builds.
# subscriber_controller and kangaroo-pal-physics-simulator are left out: they need PAL's
# private packages (pal_base_ros_controller, pal_physics_simulator, kangaroo_*) and run on
# the robot or a PAL machine.
RUN apt-get update && apt-get install -y --no-install-recommends \
      ros-noetic-moveit-msgs \
      ros-noetic-pal-statistics \
      ros-noetic-ddynamic-reconfigure \
      ros-noetic-controller-manager \
      ros-noetic-controller-manager-msgs \
      ros-noetic-control-msgs \
      ros-noetic-urdfdom-py \
      ros-noetic-kdl-parser-py \
      python3-pykdl \
      libeigen3-dev \
      libyaml-cpp-dev \
      zlib1g-dev \
      python-is-python3 \
      python3-numpy \
      python3-yaml \
      python3-opencv \
      openssh-client \
      iputils-ping \
      sudo \
      unzip \
      wget \
      git \
      less \
      nano \
    && rm -rf /var/lib/apt/lists/*

# ONNX Runtime in /opt/onnxruntime/{include,lib}, where pal_policy_inferer and
# pal_policy_preprocessor look for it. The GitHub release tarball is no longer downloadable,
# so this takes the same build from the official NuGet package.
ARG ONNXRUNTIME_SHA256=c37b710ca7265509c9a12bb3480b1b38d00e4d74105eb00da2c90479b6e99532
RUN cd /tmp \
    && wget -q -O ort.nupkg https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/${ONNXRUNTIME_VERSION}/microsoft.ml.onnxruntime.${ONNXRUNTIME_VERSION}.nupkg \
    && echo "${ONNXRUNTIME_SHA256}  ort.nupkg" | sha256sum -c - \
    && unzip -q ort.nupkg 'build/native/include/*' 'runtimes/linux-x64/native/*' -d ort \
    && mkdir -p /opt/onnxruntime/include /opt/onnxruntime/lib \
    && cp ort/build/native/include/* /opt/onnxruntime/include/ \
    && cp ort/runtimes/linux-x64/native/libonnxruntime.so /opt/onnxruntime/lib/libonnxruntime.so.${ONNXRUNTIME_VERSION} \
    && ln -s libonnxruntime.so.${ONNXRUNTIME_VERSION} /opt/onnxruntime/lib/libonnxruntime.so \
    && rm -rf ort ort.nupkg \
    && echo /opt/onnxruntime/lib > /etc/ld.so.conf.d/onnxruntime.conf \
    && ldconfig

# Non-root user. VS Code changes its UID/GID to match yours, so files it writes into the
# mounted repo stay owned by you.
RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME} \
    && echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

# The workspace. Models and the NAS are mounted in at /catkin_ws/src/models and /catkin_ws/ias-nas.
RUN mkdir -p /catkin_ws/src /catkin_ws/ias-nas \
    && chown -R ${USER_UID}:${USER_GID} /catkin_ws

USER ${USERNAME}
RUN rosdep update --rosdistro noetic \
    && { \
      echo 'source /opt/ros/noetic/setup.bash'; \
      echo '[ -f /catkin_ws/devel/setup.bash ] && source /catkin_ws/devel/setup.bash'; \
      echo '# Point at the robot with e.g. export ROS_MASTER_URI=http://kangaroo-5c:11311'; \
      echo 'export ROS_MASTER_URI=${ROS_MASTER_URI:-http://localhost:11311}'; \
    } >> /home/${USERNAME}/.bashrc

WORKDIR /catkin_ws
