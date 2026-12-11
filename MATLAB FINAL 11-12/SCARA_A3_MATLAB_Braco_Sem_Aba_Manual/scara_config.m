function c = scara_config()
% Dimensions in metres, angles in radians. Fixed Z offsets come from the CAD.
persistent cfg
if isempty(cfg)
    root = fileparts(mfilename('fullpath'));
    cfg.dt = 0.01;
    cfg.L1 = 0.245;
    cfg.L2 = 0.250;
    cfg.sheet = [0.420; 0.297];
    a = deg2rad(40);
    cfg.R = [cos(a), -sin(a); sin(a), cos(a)];
    cfg.origin = cfg.R * [-0.210; -0.445];
    cfg.home = [0.115; 0.095; 0.005];
    cfg.lift = readmatrix(fullfile(root,'assets','horn.csv'));
    % Invert the rising part only. The final zero is the take-up angle.
    lastZero = find(cfg.lift(:,2)==0,1,'last');
    cfg.rising = cfg.lift(lastZero:end,:);
    cfg.path = readmatrix(fullfile(root,'ros2','scara_a3_description','paths','demo.csv'));
    cfg.duration = cfg.path(end,1);
    cfg.rates = [0.70; 0.70; 1.8];
    cfg.gains = [14; 14; 22];
    cfg.hornPivot = [0.2196; 0.01636; 0.02030];
    cfg.tipOrigin = [0.250; 0; -0.11558];
    cfg.baseHeight = 0.13108;
    cfg.elbowRise = -0.01550;
end
c = cfg;
end
