function scara_view(action,varargin)
persistent fig frame trace writing status margin
c = scara_config();
if strcmp(action,'start')
    if ~isempty(fig) && isgraphics(fig), delete(fig); end
    fig = figure('Name','SCARA A3 | bancada virtual','NumberTitle','off','Color','w');
    ax = axes('Parent',fig); hold(ax,'on'); axis(ax,'equal'); grid(ax,'on');
    xlabel(ax,'X da base (m)'); ylabel(ax,'Y da base (m)'); zlabel(ax,'Z (m)');
    bounds = [0 c.sheet(1) c.sheet(1) 0;0 0 c.sheet(2) c.sheet(2)];
    sheet = c.origin + c.R*bounds;
    patch(ax,sheet(1,:),sheet(2,:),repmat(-0.00035,1,4),[.96 .95 .89]);
    xlim(ax,[-.26 .55]); ylim(ax,[-.55 .20]); zlim(ax,[-.005 .26]); view(ax,36,26);
    frame.base_link = hgtransform('Parent',ax);
    frame.arm = hgtransform('Parent',frame.base_link);
    frame.forearm = hgtransform('Parent',frame.arm);
    frame.carriage = hgtransform('Parent',frame.forearm);
    frame.horn = hgtransform('Parent',frame.forearm);
    dir = fullfile(fileparts(mfilename('fullpath')),'assets');
    file = load(fullfile(dir,'assembly.mat'),'parts');
    for k = fieldnames(file.parts)'
        m = file.parts.(k{1});
        patch('Faces',double(m.faces),'Vertices',double(m.vertices),'Parent',frame.(m.link), ...
            'FaceColor',m.color,'EdgeColor','none','FaceLighting','gouraud','AmbientStrength',0.5);
    end
    camlight(ax,'headlight'); rotate3d(fig,'on');
    trace = animatedline(ax,'Color',[.1 .18 .55],'LineWidth',1.5);
    writing = false;
    status = title(ax,'SCARA A3');
    gridData = readmatrix(fullfile(dir,'clearance.csv'));
    margin = scatteredInterpolant(gridData(:,1),gridData(:,2),gridData(:,3),'linear','none');
    return
end
if isempty(fig) || ~isgraphics(fig), return; end
t = varargin{1}; s = varargin{2}; [p,uv] = scara_fk(s);
frame.arm.Matrix = makehgtform('translate',[0 0 c.baseHeight],'zrotate',s(1));
frame.forearm.Matrix = makehgtform('translate',[c.L1 0 c.elbowRise],'zrotate',s(2));
frame.carriage.Matrix = makehgtform('translate',(c.tipOrigin+[0;0;s(4)])');
frame.horn.Matrix = makehgtform('translate',c.hornPivot','yrotate',-s(3));
if s(4)<=1e-6
    addpoints(trace,p(1),p(2),0); writing = true; label = 'escrevendo';
else
    if writing, addpoints(trace,nan,nan,nan); end
    writing = false; label = 'erguida';
end
set(status,'String',sprintf('%.1f s | %s | ponta %.2f mm | folga nominal se erguida %.2f mm', ...
    t,label,1000*s(4),1000*margin(uv(1),uv(2))));
end
