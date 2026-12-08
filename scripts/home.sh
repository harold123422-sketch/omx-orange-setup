#!/bin/bash
# 팔로워를 제자리(접힌 자세)로 10초간 이동. 팔로워(1번 또는 1_follower_only)가 켜져 있어야 함
source /opt/ros/jazzy/setup.bash
ros2 action send_goal /arm_controller/follow_joint_trajectory control_msgs/action/FollowJointTrajectory "{trajectory: {joint_names: [joint1, joint2, joint3, joint4, joint5, gripper_joint_1], points: [{positions: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0], time_from_start: {sec: 5}}, {positions: [0.0, -1.57, 1.57, 1.57, 0.0, 0.0], time_from_start: {sec: 10}}]}}" | grep -E "accepted|finished"
