# Deploying without Docker (pixi + RoboStack Noetic)

**Not yet tested on a robot.** Only Kangaroo has been checked, not Talos. linux-64 only.

```bash
cd pixi
pixi run build    # clones the pinned public dependencies into ws/ and builds
pixi run check    # message MD5s, imports and libraries; needs no robot
pixi shell        # environment with the workspace sourced
```

Run `pixi shell` again after the first build. Set `ROS_MASTER_URI` and `ROS_IP` for your robot yourself.

## PAL configuration

`kang_grasp_controllers.launch` needs two proprietary PAL packages. They are not in this
repository. If you may use them, copy them from a robot or an image you can access:

```bash
pixi run fetch-pal-config ssh USER@HOST     # or: docker IMAGE
pixi run set-robot-type TYPE                # the value in the robot's /tmp/robot_type.yaml
```

They go to `pal_config/`, which Git ignores. Never commit or share them. `set-robot-type`
writes `/tmp/robot_type.yaml` on this computer and refuses to change a different value.

Episodes are saved to `PAL_RECORD_DIR`, if set; otherwise the Docker path is used:
`export PAL_RECORD_DIR=$HOME/episodes`.

## Message compatibility

ROS 1 rejects connections when message MD5s differ. `setup` therefore builds the Melodic
`moveit_msgs` and `controller_manager_msgs`, and patches Noetic's `controller_manager` tools
to send the three-field `SwitchController` request. `check` compares MD5s with the Kangaroo
Docker image, **not with your robot**. Before the first use, compare them with
`rosmsg md5` / `rossrv md5` on the robot.

## Still needs Docker

- Building and deploying the `subscriber_controller` plugin (PAL's Melodic libraries). A
  maintainer must install it on the robot first; pixi only uses its launch and config files.
- `kangaroo-pal-physics-simulator` and `pal_deploy`.
- `kangaroo_camera_calibration`: not ported to the OpenCV version used here.
