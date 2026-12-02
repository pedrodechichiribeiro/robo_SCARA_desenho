function [sys,x0,str,ts] = scara_legacy(t,x,u,flag,role)
% Adapter for the portable text MDL. The SLX builder uses the Level-2 block.
sys=[]; x0=[]; str=[]; ts=[]; c=scara_config();
switch flag
    case 0
        n=simsizes;
        switch role
            case 'reference', dims=[0 3 0 0];
            case 'ik', dims=[3 3 0 1];
            case 'plant', dims=[3 5 5 0]; x0=[scara_ik(c.home);c.home(3);0];
            case 'observer', dims=[5 0 0 1];
        end
        n.NumContStates=0; n.NumDiscStates=dims(3); n.NumOutputs=dims(2);
        n.NumInputs=dims(1); n.DirFeedthrough=dims(4); n.NumSampleTimes=1;
        sys=simsizes(n); ts=[c.dt 0];
    case 2
        if strcmp(role,'plant'), sys=scara_step(x,u); end
    case 3
        switch role
            case 'reference', sys=scara_session('reference',t);
            case 'ik', sys=scara_ik(u);
            case 'plant', sys=x;
            case 'observer', scara_session('observe',t,u);
        end
end
end
