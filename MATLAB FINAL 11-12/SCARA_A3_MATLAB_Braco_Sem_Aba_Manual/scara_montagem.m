function scara_montagem(modo)
% scara_montagem | scara_montagem('inspecionar')
if nargin < 1, modo = 'reproduzir'; end
modo = validatestring(modo,{'reproduzir','inspecionar'});
root=fileparts(mfilename('fullpath')); addpath(root);
meshes=fullfile(root,'ros2','scara_a3_description','meshes'); addpath(meshes);
if isempty(which('smimport'))
    error('scara:Toolbox','Esta montagem requer Simscape e Simscape Multibody, alem de MATLAB e Simulink.');
end
prior=pwd; back=onCleanup(@() cd(prior)); cd(root); %#ok<NASGU>
model='SCARA_A3_Mecanica_Sem_Aba';
raw='SCARA_A3_Importacao_Sem_Aba';
rawPath=fullfile(root,[raw '.slx']);
modelPath=fullfile(root,[model '.slx']);
if ~isfile(rawPath)
    smimport(fullfile(root,'Montagem_CAD.urdf'),'ModelName',raw);
    save_system(raw,rawPath);
end
if strcmp(modo,'inspecionar')
    open_system(rawPath);
    return
end
if ~isfile(modelPath)
    load_system(rawPath);
    c=scara_config();
    t=(0:c.dt:c.duration)';
    targets=interp1(c.path(:,1),c.path(:,2:4),t);
    s=[scara_ik(c.home);c.home(3);0];
    q=zeros(numel(t),4);
    for k=1:numel(t)
        q(k,:)=s(1:4)';
        s=scara_step(s,scara_ik(targets(k,:)'));
    end
    names={'j1','j2','horn_lift','pen_slide'};
    units={'rad','rad','rad','m'};
    try
        w=get_param(raw,'ModelWorkspace');
        load_system('nesl_utility');
        for k=1:4
            blocks=find_system(raw,'LookUnderMasks','all','FollowLinks','off','Type','Block','Name',names{k});
            assert(numel(blocks)==1,'Junta nao localizada de forma unica: %s',names{k});
            j=blocks{1}; parent=get_param(j,'Parent');
            par='TorqueActuationMode';
            if k==4, par='ForceActuationMode'; end
            choose(j,par,{'ComputedTorque','ComputedForce','AutomaticallyComputed'},'comput');
            choose(j,'MotionActuationMode',{'InputMotion','ProvidedByInput'},'input');
            p=get_param(j,'PortHandles'); ports=[p.LConn(:);p.RConn(:)];
            free=ports(arrayfun(@(h)get_param(h,'Line')==-1,ports));
            assert(numel(free)==1,'Porta de movimento ambigua em %s',names{k});
            var=['mov_' names{k}]; assignin(w,var,timeseries(q(:,k),t));
            src=add_block('simulink/Sources/From Workspace',[parent '/Trajetoria_' names{k}],'VariableName',var);
            cv=add_block('nesl_utility/Simulink-PS Converter',[parent '/Comando_' names{k}], ...
                'Unit',units{k},'FilteringAndDerivatives','filter','SimscapeFilterOrder','2');
            a=get_param(src,'PortHandles'); b=get_param(cv,'PortHandles');
            add_line(parent,a.Outport,b.Inport,'autorouting','on');
            add_line(parent,b.RConn(1),free,'autorouting','on');
        end
        set_param(raw,'StopTime',num2str(t(end)),'SolverType','Variable-step','Solver','ode15s','MaxStep','0.01');
        Simulink.BlockDiagram.arrangeSystem(raw);
        set_param(raw,'SimulationCommand','update');
        save_system(raw,modelPath);
    catch err
        if bdIsLoaded(raw), close_system(raw,0); end
        rethrow(err)
    end
end
open_system(modelPath); set_param(model,'SimulationCommand','start');
end
function choose(block,key,known,match)
m=Simulink.Mask.get(block);
if ~isempty(m)
    field=m.getParameter(key);
    if ~isempty(field)
        choices=cellstr(string(field.TypeOptions));
        known=[known,reshape(choices(contains(lower(string(choices)),match)),1,[])];
    end
end
for k=1:numel(known)
    try
        set_param(block,key,known{k}); return
    catch err
        last=err;
    end
end
rethrow(last)
end
