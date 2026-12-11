function scara_block(b)
% One Level-2 S-function implementation; each visible block has a named role.
b.NumDialogPrms = 1;
role = b.DialogPrm(1).Data;
switch role
    case 'reference', sizes = [0 3];
    case 'ik',        sizes = [3 3];
    case 'plant',     sizes = [3 5];
    case 'observer',  sizes = [5 0];
    otherwise, error('scara:Role','Papel desconhecido.');
end
b.NumInputPorts = double(sizes(1)>0);
b.NumOutputPorts = double(sizes(2)>0);
b.SetPreCompPortInfoToDefaults;
if sizes(1)>0
    b.InputPort(1).Dimensions = sizes(1);
    b.InputPort(1).DatatypeID = 0;
    b.InputPort(1).DirectFeedthrough = ~strcmp(role,'plant');
end
if sizes(2)>0
    b.OutputPort(1).Dimensions = sizes(2);
    b.OutputPort(1).DatatypeID = 0;
end
c = scara_config(); b.SampleTimes = [c.dt 0];
b.SimStateCompliance = 'DefaultSimState';
b.RegBlockMethod('Outputs',@outputs);
if strcmp(role,'plant')
    b.RegBlockMethod('PostPropagationSetup',@allocate);
    b.RegBlockMethod('InitializeConditions',@initial);
    b.RegBlockMethod('Update',@advance);
end
end
function allocate(b)
b.NumDworks=1; b.Dwork(1).Name='state'; b.Dwork(1).Dimensions=5;
b.Dwork(1).DatatypeID=0; b.Dwork(1).Complexity='Real'; b.Dwork(1).UsedAsDiscState=true;
end
function initial(b)
c=scara_config(); b.Dwork(1).Data=[scara_ik(c.home); c.home(3); 0];
end
function advance(b)
b.Dwork(1).Data=scara_step(b.Dwork(1).Data,b.InputPort(1).Data);
end
function outputs(b)
switch b.DialogPrm(1).Data
    case 'reference', b.OutputPort(1).Data=scara_session('reference',b.CurrentTime);
    case 'ik', b.OutputPort(1).Data=scara_ik(b.InputPort(1).Data);
    case 'plant', b.OutputPort(1).Data=b.Dwork(1).Data;
    case 'observer', scara_session('observe',b.CurrentTime,b.InputPort(1).Data);
end
end
