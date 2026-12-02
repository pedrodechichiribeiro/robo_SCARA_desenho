function [xyz,paper] = scara_fk(s)
c = scara_config();
a = s(1); b = s(1)+s(2);
xy = [c.L1*cos(a)+c.L2*cos(b); c.L1*sin(a)+c.L2*sin(b)];
xyz = [xy;s(4)];
paper = [c.R'*(xy-c.origin);s(4)];
end
