function next = scara_step(state,goal)
% Rigid kinematic servo approximation; vertical contact is unilateral.
c = scara_config();
rate = min(c.rates,max(-c.rates,c.gains.*(goal(:)-state(1:3))));
q = state(1:3)+rate*c.dt;
floorZ = interp1(c.lift(:,1),c.lift(:,2),q(3),'linear');
zFree = state(4)+state(5)*c.dt-0.5*9.80665*c.dt^2;
v = state(5)-9.80665*c.dt;
if zFree <= floorZ
    z = floorZ;
    % Inelastic following. The horn provides support only from below.
    v = 0;
else
    z = zFree;
end
next = [q;z;v];
end
