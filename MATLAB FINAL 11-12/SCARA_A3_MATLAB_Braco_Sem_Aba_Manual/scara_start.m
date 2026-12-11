function result = scara_start(mode,domain,viewer)
% scara_start('demo') | scara_start('demo_ros2') | scara_start('ros2')
if nargin<1, mode='demo'; end
if nargin<2, domain=37; end
if nargin<3, viewer=true; end
mode = validatestring(mode,{'demo','demo_ros2','ros2'});
validateattributes(domain,{'numeric'},{'scalar','integer','>=',0,'<=',101});
if ~strcmp(mode,'demo') && isempty(which('ros2node'))
    error('scara:ROS','Instale ROS Toolbox ou inicie scara_start(''demo'').');
end
root = fileparts(mfilename('fullpath')); addpath(root);
file = scara_build(); model='SCARA_A3'; load_system(file);
setappdata(0,'ScaraA3Options',struct('mode',mode,'domain',domain,'viewer',viewer));
cleanup = onCleanup(@resetIO); %#ok<NASGU>
c = scara_config(); stop=num2str(c.duration,15);
if strcmp(mode,'ros2'), stop='inf'; end
if viewer, open_system(model); end
in=Simulink.SimulationInput(model);
in=in.setModelParameter('StopTime',stop,'EnablePacing','on','PacingRate','1');
result=sim(in);
end
function resetIO()
scara_session('stop');
if isappdata(0,'ScaraA3Options'), rmappdata(0,'ScaraA3Options'); end
end
