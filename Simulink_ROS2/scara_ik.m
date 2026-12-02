function q = scara_ik(p)
% p = [sheet X; sheet Y; nib height]. q = [j1; j2; horn from release].
c = scara_config();
p = p(:);
if numel(p)~=3 || ~isreal(p) || any(~isfinite(p)) || ...
        any(p<0) || any(p>[c.sheet; c.lift(end,2)])
    error('scara:Target','Alvo fora da folha A3 ou da faixa de levante.');
end
xy = c.origin + c.R*p(1:2);
co = (dot(xy,xy)-c.L1^2-c.L2^2)/(2*c.L1*c.L2);
if abs(co)>1+1e-12
    error('scara:Reach','Alvo fora do alcance.');
end
j2 = acos(max(-1,min(1,co)));
j1 = atan2(xy(2),xy(1)) - atan2(c.L2*sin(j2),c.L1+c.L2*cos(j2));
horn = 0;
if p(3)>0
    horn = interp1(c.rising(:,2),c.rising(:,1),p(3),'linear');
end
q = [j1;j2;horn];
end
