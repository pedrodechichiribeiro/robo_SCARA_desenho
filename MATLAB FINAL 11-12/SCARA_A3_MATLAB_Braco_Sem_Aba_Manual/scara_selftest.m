function scara_selftest()
% Compile and run the complete Simulink demo locally, without graphics or ROS.
root=fileparts(mfilename('fullpath')); addpath(root);
c=scara_config();
assert(abs(c.baseHeight+c.elbowRise+c.tipOrigin(3))<1e-12, ...
    'A origem da caneta em escrita deve coincidir com o plano da folha.');
data=load(fullfile(root,'assets','assembly.mat'),'parts');
assert(isfield(data.parts,'arm_arm') && isfield(data.parts,'arm_retainer') ...
    && abs(min(data.parts.carriage_pen.vertices(:,3)))<1e-7, ...
    'Confira as malhas da montagem coplanar e a referencia da ponta.');
for x=linspace(0,c.sheet(1),29)
    for y=linspace(0,c.sheet(2),21)
        q=scara_ik([x;y;0]); [~,p]=scara_fk([q;0;0]);
        assert(norm(p(1:2)-[x;y])<1e-10);
    end
end
rejected=false;
try, scara_ik([0.421;0;0]); catch err, rejected=strcmp(err.identifier,'scara:Target'); end
assert(rejected,'Alvo fora da A3 foi aceito.');
f=scara_build(); load_system(f);
setappdata(0,'ScaraA3Options',struct('mode','demo','domain',37,'viewer',false));
cleanup=onCleanup(@resetIO); %#ok<NASGU>
in=Simulink.SimulationInput('SCARA_A3');
in=in.setModelParameter('EnablePacing','off','StopTime',num2str(c.duration,15));
out=sim(in); ts=out.get('estado');
s=squeeze(ts.Data);
if size(s,1)~=numel(ts.Time), s=s'; end
assert(size(s,2)==5 && all(isfinite(s(:))));
assert(all(s(:,4)>=-1e-12 & s(:,4)<=0.005+1e-10));
assert(s(end,4)>0.00499 && min(s(:,4))<1e-8);
contact=s(:,4)<1e-6; assert(sum(diff(double([false;contact]))==1)==2);
assert(max(max(abs(diff(s(:,1:3),1,1))./c.dt - c.rates'))<1e-8);
disp('OK: modelo Simulink compilado, demonstracao executada, dois tracos e retorno elevado.');
end
function resetIO()
scara_session('stop');
if isappdata(0,'ScaraA3Options'), rmappdata(0,'ScaraA3Options'); end
end
