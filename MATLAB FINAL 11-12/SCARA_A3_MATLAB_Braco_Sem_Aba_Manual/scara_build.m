function file = scara_build()
% Creates the normal-mode Simulink model using the installed block library.
root = fileparts(mfilename('fullpath')); addpath(root);
model = 'SCARA_A3'; file = fullfile(root,[model '.slx']);
if isfile(file), return; end
if bdIsLoaded(model)
    error('scara:Name','Feche o modelo SCARA_A3 aberto antes de criar este arquivo.');
end
load_system('simulink'); new_system(model);
try
    c = scara_config();
    set_param(model,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
        'FixedStep',num2str(c.dt),'StopTime',num2str(c.duration), ...
        'SimulationMode','normal','EnablePacing','on','PacingRate','1', ...
        'StartFcn','scara_session(''start'');','StopFcn','scara_session(''stop'');', ...
        'ReturnWorkspaceOutputs','on');
    names = {'Alvo na folha','Cinematica inversa','Juntas e levante','Montagem 3D e ROS 2'};
    roles = {'reference','ik','plant','observer'};
    for i = 1:numel(names)
        left = 35+190*(i-1);
        add_block('simulink/User-Defined Functions/Level-2 MATLAB S-Function', ...
            [model '/' names{i}],'FunctionName','scara_block','Parameters',['''' roles{i} ''''], ...
            'Position',[left 85 left+135 145]);
        if i>1
            add_line(model,[names{i-1} '/1'],[names{i} '/1'],'autorouting','on');
        end
    end
    add_block('simulink/Sinks/To Workspace',[model '/Historico'], ...
        'VariableName','estado','SaveFormat','Timeseries','MaxDataPoints','60000','Position',[615 205 747 242]);
    add_line(model,'Juntas e levante/1','Historico/1','autorouting','on');
    save_system(model,file);
catch err
    close_system(model,0); rethrow(err)
end
end
