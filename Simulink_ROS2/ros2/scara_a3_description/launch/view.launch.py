from pathlib import Path
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch_ros.actions import Node


def generate_launch_description():
    share = Path(get_package_share_directory('scara_a3_description'))
    return LaunchDescription([
        Node(package='robot_state_publisher', executable='robot_state_publisher',
             parameters=[{'robot_description': (share/'urdf/scara_a3.urdf').read_text(),
                          'publish_frequency': 30.0}],
             remappings=[('joint_states', '/scara_sim/joint_states')]),
        Node(package='scara_a3_description', executable='ink_trace'),
        Node(package='rviz2', executable='rviz2',
             arguments=['-d', str(share/'rviz/scara.rviz')]),
    ])
