function out = scara_session(action,varargin)
% IO state is reset at the beginning and shut down at the end of each run.
persistent io cmd
c = scara_config(); out = [];
switch action
    case 'start'
        io = []; cmd = c.home;
        options = getappdata(0,'ScaraA3Options');
        if isempty(options)
            options = struct('mode','demo','domain',37,'viewer',true);
        end
        io = options;
        io.next = 0;
        if ~strcmp(io.mode,'demo')
            io.node = ros2node('/scara_a3_sim',io.domain);
            io.joints = ros2publisher(io.node,'/scara_sim/joint_states','sensor_msgs/JointState');
            io.tip = ros2publisher(io.node,'/scara_sim/tip','geometry_msgs/PointStamped');
            if strcmp(io.mode,'ros2')
                io.sub = ros2subscriber(io.node,'/scara_sim/target','geometry_msgs/PointStamped', ...
                    @(msg) scara_session('receive',msg),'Depth',1);
            end
        end
        if io.viewer, scara_view('start'); end
    case 'receive'
        msg = varargin{1};
        if isempty(io) || ~strcmp(msg.header.frame_id,'paper'), return; end
        p = [msg.point.x;msg.point.y;msg.point.z];
        if all(isfinite(p)) && all(p>=0) && all(p<=[c.sheet;c.lift(end,2)])
            cmd = p;
        end
    case 'reference'
        if strcmp(io.mode,'ros2')
            out = cmd;
        else
            t = max(0,min(varargin{1},c.duration));
            out = interp1(c.path(:,1),c.path(:,2:4),t,'linear')';
        end
    case 'observe'
        t = varargin{1}; s = varargin{2};
        if t+1e-9 < io.next, return; end
        io.next = t+0.05;
        if io.viewer, scara_view('update',t,s); end
        if ~strcmp(io.mode,'demo')
            stamp = ros2time(io.node,'now');
            joints = ros2message(io.joints);
            joints.header.stamp = stamp;
            joints.name = {'j1';'j2';'horn_lift';'pen_slide'};
            joints.position = reshape(s(1:4),[],1);
            send(io.joints,joints);
            tip = ros2message(io.tip);
            tip.header.stamp = stamp; tip.header.frame_id = 'base_link';
            p = scara_fk(s);
            tip.point.x = p(1); tip.point.y = p(2); tip.point.z = p(3);
            send(io.tip,tip);
        end
        % Yield to subscriber callbacks also in headless mode.
        drawnow limitrate
    case 'stop'
        io = []; cmd = [];
end
end
