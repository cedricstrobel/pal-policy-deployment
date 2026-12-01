"""Offline checks of the pixi build: message MD5s, imports and linked libraries. Needs no robot."""
import importlib
import inspect
import os
import subprocess
import sys

import roslib.message

# From the Kangaroo 5-dev image (Melodic). Compare with the robot: `rosmsg md5` / `rossrv md5`.
EXPECTED = {
    "controller_manager_msgs/ListControllers": "1341feb2e63fa791f855565d0da950d8",
    "controller_manager_msgs/LoadController": "647e5c54b8d6468952d8d31f1efe96c0",
    "controller_manager_msgs/SwitchController": "5e857dedf71d6f337975e15a1e7cfdd8",
    "controller_manager_msgs/UnloadController": "647e5c54b8d6468952d8d31f1efe96c0",
    "control_msgs/FollowJointTrajectoryAction": "bc4f9b743838566551c0390c65f1a248",
    "control_msgs/JointTrajectoryControllerState": "10817c60c2486ef6b33e97dcd87f4474",
    "diagnostic_msgs/DiagnosticArray": "60810da900de1dd6ddd437c3503511da",
    "moveit_msgs/ApplyPlanningScene": "60a182de67a2bc514fbbc64e682bcaaa",
    "moveit_msgs/Constraints": "8d5ce8d34ef26c65fb5d43c9e99bf6e0",
    "moveit_msgs/GetMotionPlan": "657e571ceabcb225c850c02c2249a1e1",
    "moveit_msgs/GetPlanningScene": "2745cf315b4eb5fb00e5befa8714d64d",
    "moveit_msgs/GetPositionFK": "03d4858215085d70e74807025d68dc4c",
    "moveit_msgs/GetStateValidity": "0c7c937b6a056e7ae5fded13d8e9b242",
    "moveit_msgs/MoveGroupAction": "be9c7984423000efe94194063f359cfc",
    "moveit_msgs/MoveItErrorCodes": "aa336b18d80531f66439810112c0a43e",
    "moveit_msgs/PlanningScene": "89aac6d20db967ba716cba5a86b1b9d5",
    "moveit_msgs/RobotState": "217a2e8e5547f4162b13a37db9cb4da4",
    "nav_msgs/Odometry": "cd5e73d190d741a2f92e81eda573aca7",
    "pal_statistics_msgs/StatisticsNames": "bece3d42a81d5c50cd68f110cf17bf55",
    "pal_statistics_msgs/StatisticsValues": "44646896ace86f96c24fbb63054eeee8",
    "sensor_msgs/CameraInfo": "c9a58c1b0b154e0e6da7578cb991d214",
    "sensor_msgs/Image": "060021388200f6f0f447d0fcd9c64743",
    "sensor_msgs/Imu": "6a62c6daae103f4ff57a132d6f95cec2",
    "sensor_msgs/JointState": "3066dcd76a6cfaef579bd0f34173e9fd",
    "std_msgs/Float64MultiArray": "4b7d974086d4060e7db4613a7e6c3ba4",
    "std_srvs/SetBool": "09fb03525b03e7ea1fd3992bafd87e16",
    "std_srvs/Trigger": "937c9679a518e3a18d831e57125ea522",
    "tf2_msgs/TFMessage": "94810edda583a504dfda3829e70d7eec",
    "trajectory_msgs/JointTrajectory": "65b4f94a94d1ed67169da35a02f33d3f",
    "visualization_msgs/InteractiveMarker": "dd86d22909d5a3364b384492e35c10af",
    "visualization_msgs/Marker": "4048c9de2a16f4ae8e0538085ebf1b97",
}
failed = []


def report(ok, text):
    print("{}  {}".format("ok  " if ok else "FAIL", text))
    if not ok:
        failed.append(text)


for name, md5 in sorted(EXPECTED.items()):
    cls = roslib.message.get_message_class(name) or roslib.message.get_service_class(name)
    got = getattr(cls, "_md5sum", None)
    report(got == md5, name if got == md5 else "{}: expected {}, got {}".format(name, md5, got))

for module in ("cv_bridge", "PyKDL", "kdl_parser_py.urdf", "urdf_parser_py.urdf", "tf2_ros",
               "rosbag", "actionlib", "interactive_markers", "yaml"):
    try:
        importlib.import_module(module)
        report(True, "import " + module)
    except Exception as error:
        report(False, "import {}: {!r}".format(module, error))

ws = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "ws")
import controller_manager.controller_manager_interface as cmi
source = inspect.getsourcefile(cmi)
report(os.path.realpath(source).startswith(os.path.realpath(ws)) and
       ", False, 0.0)" not in open(source).read(), "patched controller_manager: " + source)

prefix = os.path.realpath(os.environ["CONDA_PREFIX"])
for node in ("pal_policy_inferer/pal_policy_inferer_mjlab_node",
             "pal_policy_inferer/pal_policy_inferer_ilab_node_v21",
             "pal_gravity_compensation/gravity_compensation_node",
             "pal_training_ik/training_ik_node"):
    path = os.path.join(ws, "devel", "lib", node)
    result = subprocess.run(["ldd", path], capture_output=True, text=True)
    report(result.returncode == 0 and "not found" not in result.stdout, "libraries of " + node)
    for line in result.stdout.splitlines():
        if "libonnxruntime" in line:
            lib = line.split("=>")[-1].split("(")[0].strip()
            report(os.path.realpath(lib).startswith(prefix), "ONNX Runtime from pixi: " + lib)

sys.exit("{} check(s) failed".format(len(failed)) if failed else 0)
