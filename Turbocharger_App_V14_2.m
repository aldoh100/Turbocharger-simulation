%% Automotive Turbocharger Simulator - Stage 12.2 - Stable Graph Updates
clear; clc; close all;
oldTimers = timerfindall('Tag','TurbochargerAnimation');
for k = 1:numel(oldTimers)
    stop(oldTimers(k)); delete(oldTimers(k));
end

%% Application layout
fig = uifigure('Name','Automotive Turbocharger Simulator', ...
    'Position',[50 50 1300 900],'Color',[.94 .95 .97]);
rootLayout = uigridlayout(fig,[1 1]);
rootLayout.RowHeight = {'1x'};
rootLayout.ColumnWidth = {'1x'};
rootLayout.Padding = [0 0 0 0];
rootLayout.RowSpacing = 0;
rootLayout.ColumnSpacing = 0;
tabs = uitabgroup(rootLayout);
tabs.Layout.Row = 1;
tabs.Layout.Column = 1;
simTab = uitab(tabs,'Title','Simulator');
guideTab = uitab(tabs,'Title','User Guide & Theory');
createUserGuide(guideTab);
tabs.SelectedTab = simTab;
main = uigridlayout(simTab,[2 2]);
main.ColumnWidth = {320,'1x'};
main.RowHeight = {'1.3x','1x'};
main.Padding = [15 15 15 15];
main.RowSpacing = 15; main.ColumnSpacing = 15;

%% Operating parameters
panel = uipanel(main,'Title','Operating Parameters','FontSize',15,'FontWeight','bold');
panel.Layout.Row=1; panel.Layout.Column=1;
controls = uigridlayout(panel,[12 1]);
controls.RowHeight={20,25,20,40,20,40,20,40,20,20,20,35};
controls.RowSpacing=4; controls.Padding=[10 10 10 10]; controls.Scrollable='on';
uilabel(controls,'Text','Turbine Working Gas','FontWeight','bold');
gasMenu=uidropdown(controls,'Items',{'Air','Carbon Dioxide','Nitrogen','Helium'},'Value','Air');
T2_label=uilabel(controls,'Text','Turbine Outlet Temperature: 700 K');
T2_slider=uislider(controls,'Limits',[400 790],'Value',700,'MajorTicks',[400 500 600 700 790]);
V2_label=uilabel(controls,'Text','Turbine Outlet Velocity: 60 m/s');
V2_slider=uislider(controls,'Limits',[10 150],'Value',60,'MajorTicks',[10 50 100 150]);
V4_label=uilabel(controls,'Text','Compressor Outlet Velocity: 100 m/s');
V4_slider=uislider(controls,'Limits',[30 150],'Value',100,'MajorTicks',[30 60 90 120 150]);
uilabel(controls,'Text','Turbine Mass Flow: 0.288 kg/s');
uilabel(controls,'Text','Compressor Mass Flow: 0.270 kg/s');
uilabel(controls,'Text','Desired Boost Pressure: 15 psi');
resetButton=uibutton(controls,'Text','Reset Parameters','FontWeight','bold', ...
    'BackgroundColor',[.15 .40 .75],'FontColor',[1 1 1]);
resetButton.Layout.Row=12;

%% Thermodynamic results
panel=uipanel(main,'Title','Thermodynamic Results','FontSize',15,'FontWeight','bold');
panel.Layout.Row=2; panel.Layout.Column=1;
results=uigridlayout(panel,[10 1]);
results.RowHeight=repmat({27},1,10); results.RowSpacing=3;
results.Padding=[10 10 10 10]; results.Scrollable='on';
labels=gobjects(10,1);
for k=1:10
    labels(k)=uilabel(results,'Text','');
end
labels(8).FontSize=20; labels(8).FontWeight='bold';

%% 3D visualization
panel=uipanel(main,'Title','3D Turbocharger Visualization','FontSize',15,'FontWeight','bold');
panel.Layout.Row=1; panel.Layout.Column=2;
turboLayout=uigridlayout(panel,[6 3]);
turboLayout.RowHeight={'1x',25,22,65,32,42};
turboLayout.ColumnWidth={205,'1x',205};
turboLayout.ColumnSpacing=6;
ax3D=uiaxes(turboLayout); ax3D.Layout.Row=1; ax3D.Layout.Column=2;
rotor=createTurbocharger(ax3D);
housing=createHousings(ax3D);
applyMetallicLighting(ax3D,rotor,housing);
flow=createFlow(ax3D);
[stateLabels,statePanels]=createStateLabels(turboLayout);

instructions=uilabel(turboLayout,'Text','Enable Rotate View to change the camera angle', ...
    'HorizontalAlignment','center','FontColor',[.35 .35 .35]);
instructions.Layout.Row=3; instructions.Layout.Column=[1 3];
buttons=uigridlayout(turboLayout,[2 3]); buttons.Layout.Row=4; buttons.Layout.Column=[1 3];
buttons.ColumnWidth={'1x','1x','1x'}; buttons.Padding=[0 0 0 0];
animationButton=uibutton(buttons,'Text','Pause Animation','FontWeight','bold');
rotateButton=uibutton(buttons,'Text','Enable Rotate View','FontWeight','bold');
viewButton=uibutton(buttons,'Text','Reset View','FontWeight','bold');
housingButton=uibutton(buttons,'Text','Hide Housings','FontWeight','bold');
rotateButton.ButtonPushedFcn=@(~,~)toggleCameraRotation(ax3D,rotateButton,instructions);

housingButton.ButtonPushedFcn=@(~,~)toggleHousings(housing,housingButton);
flowButton=uibutton(buttons,'Text','Hide Flow','FontWeight','bold');
flowButton.ButtonPushedFcn=@(~,~)toggleFlow(flow,flowButton);

stateButton=uibutton(buttons,'Text','Hide State Labels','FontWeight','bold');
stateButton.ButtonPushedFcn=@(~,~)toggleStateLabels(statePanels,turboLayout,stateButton);

%% Flow visualization selector and adaptive legend
flowControls=uigridlayout(turboLayout,[1 7]);
flowControls.Layout.Row=5; flowControls.Layout.Column=[1 3];
flowControls.Padding=[0 0 0 0]; flowControls.ColumnSpacing=4;
flowControls.ColumnWidth={100,110,'1x','1x','1x','1x','1x'};
uilabel(flowControls,'Text','Flow visualization','FontSize',11,'FontWeight','bold');
flowMode=uidropdown(flowControls,'Items',{'Component','Temperature','Velocity'}, ...
    'Value','Component');
flowLegend=gobjects(5,1);
for k=1:5
    flowLegend(k)=uilabel(flowControls,'Text','','FontSize',10, ...
        'HorizontalAlignment','center','FontWeight','bold');
end

%% Camera zoom controls
zoomControls=uigridlayout(turboLayout,[1 5]);
zoomControls.Layout.Row=6; zoomControls.Layout.Column=[1 3];
zoomControls.Padding=[0 0 0 0];
zoomControls.ColumnWidth={75,75,'1x',70,90};
zoomOut=uibutton(zoomControls,'Text','Zoom Out');
zoomIn=uibutton(zoomControls,'Text','Zoom In');
zoomSlider=uislider(zoomControls,'Limits',[0.75 3],'Value',1, ...
    'MajorTicks',[1 2 3],'MinorTicks',[]);
zoomReadout=uilabel(zoomControls,'Text','1.00x','HorizontalAlignment','center');
zoomReset=uibutton(zoomControls,'Text','Reset Zoom');
zoomSlider.UserData=1;
zoomSlider.ValueChangingFcn=@(~,event)applyCameraZoom(ax3D,zoomSlider,zoomReadout,event.Value);
zoomSlider.ValueChangedFcn=@(~,~)applyCameraZoom(ax3D,zoomSlider,zoomReadout,zoomSlider.Value);
zoomOut.ButtonPushedFcn=@(~,~)stepCameraZoom(ax3D,zoomSlider,zoomReadout,-0.25);
zoomIn.ButtonPushedFcn=@(~,~)stepCameraZoom(ax3D,zoomSlider,zoomReadout,0.25);
zoomReset.ButtonPushedFcn=@(~,~)resetZoomOnly(ax3D,zoomSlider,zoomReadout);
viewButton.ButtonPushedFcn=@(~,~)resetViewAndZoom(ax3D,zoomSlider,zoomReadout);

%% Dynamic performance graphs
panel=uipanel(main,'Title','Performance Analysis','FontSize',15,'FontWeight','bold');
panel.Layout.Row=2; panel.Layout.Column=2;
graphLayout=uigridlayout(panel,[3 2]);
graphLayout.RowHeight={32,'1x','1x'};
historyBar=uigridlayout(graphLayout,[1 3]);
historyBar.Layout.Row=1; historyBar.Layout.Column=[1 2];
historyBar.ColumnWidth={'1x','1x','1x'}; historyBar.Padding=[0 0 0 0];
recordHistory=uicheckbox(historyBar,'Text','Record History','Value',true);
clearHistory=uibutton(historyBar,'Text','Clear Graph History');
historyCount=uilabel(historyBar,'Text','Recorded points: 0','HorizontalAlignment','center');
% Shared history: columns are gas specific heat, T2, V2, V4, power, boost, T4.
historyCount.UserData=struct('points',zeros(0,7),'previous',zeros(0,7));
ax1=uiaxes(graphLayout); ax1.Layout.Row=2; ax1.Layout.Column=1;
ax2=uiaxes(graphLayout); ax2.Layout.Row=2; ax2.Layout.Column=2;
ax3=uiaxes(graphLayout); ax3.Layout.Row=3; ax3.Layout.Column=1;
ax4=uiaxes(graphLayout); ax4.Layout.Row=3; ax4.Layout.Column=2;

update=@() updateSimulation(gasMenu,T2_slider,V2_slider,V4_slider, ...
    T2_label,V2_label,V4_label,labels,stateLabels,[ax1 ax2 ax3 ax4],flow,flowMode,flowLegend,recordHistory,historyCount);
flowMode.ValueChangedFcn=@(~,~)update();
gasMenu.ValueChangedFcn=@(~,~)update();
T2_slider.ValueChangedFcn=@(~,~)update();
V2_slider.ValueChangedFcn=@(~,~)update();
V4_slider.ValueChangedFcn=@(~,~)update();
resetButton.ButtonPushedFcn=@(~,~)resetParameters(gasMenu,T2_slider,V2_slider,V4_slider,update);
clearHistory.ButtonPushedFcn=@(~,~)clearGraphHistory(historyCount,update);
update();

%% Animation timer
rotationTimer=timer('Tag','TurbochargerAnimation','ExecutionMode','fixedSpacing', ...
    'Period',.05,'TimerFcn',@(~,~)animateTurbocharger(rotor,flow,V2_slider,V4_slider));
animationButton.ButtonPushedFcn=@(~,~)toggleAnimation(rotationTimer,animationButton);
fig.CloseRequestFcn=@(src,~)closeTurbocharger(src,rotationTimer);
fig.DeleteFcn=@(~,~)cleanupTimer(rotationTimer);
drawnow;
start(rotationTimer);

%% Thermodynamic model
function updateSimulation(gasMenu,T2_slider,V2_slider,V4_slider,T2_label,V2_label,V4_label,L,S,G,flow,flowMode,flowLegend,recordHistory,historyCount)
    P_atm=100; m_t=.288; T1=800; V1=80;
    m_c=.27; P3=P_atm; T3=298.15;
    A3=.0018096; A4=.002827; cp_c=1.004; R=.287;
    Boost_desired=15;
    T2=T2_slider.Value; V2=V2_slider.Value; V4=V4_slider.Value;
    T2_label.Text=sprintf('Turbine Outlet Temperature: %.1f K',T2);
    V2_label.Text=sprintf('Turbine Outlet Velocity: %.1f m/s',V2);
    V4_label.Text=sprintf('Compressor Outlet Velocity: %.1f m/s',V4);
    switch gasMenu.Value
        case 'Air', cp_t=1.004;
        case 'Carbon Dioxide', cp_t=.846;
        case 'Nitrogen', cp_t=1.040;
        case 'Helium', cp_t=5.193;
        otherwise, error('Invalid working gas selection.');
    end
    % Phase 1: turbine energy balance (kW)
    delta_h_t=cp_t*(T1-T2);
    delta_KE_t=(V1^2-V2^2)/2000;
    W_t=m_t*(delta_h_t+delta_KE_t);
    L(1).Text=sprintf('Specific Heat: %.3f kJ/kg K',cp_t);
    L(2).Text=sprintf('Turbine Power: %.2f kW',W_t);
    L(9).Text=sprintf('Desired Boost: %.2f psi',Boost_desired);
    % State labels share the same inputs and calculated values.
    rho3=P3/(R*T3);
    V3=m_c/(rho3*A3);
    S(1).Text=sprintf('State 1 | Exhaust inlet\nT = %.1f K\nV = %.1f m/s\nm = %.3f kg/s',T1,V1,m_t);
    S(2).Text=sprintf('State 2 | Exhaust outlet\nT = %.1f K\nV = %.1f m/s\nm = %.3f kg/s',T2,V2,m_t);
    S(3).Text=sprintf('State 3 | Air inlet\nT = %.2f K\nP = %.1f kPa\nV = %.1f m/s\nm = %.3f kg/s',T3,P3,V3,m_c);
    S(4).Text=sprintf('State 4 | Air outlet\nT = --\nP = --\nV = %.1f m/s\nm = %.3f kg/s',V4,m_c);
    S(5).Text='Shaft power: invalid';
    if W_t<=0
        names={'Inlet Velocity','Outlet Temperature','Outlet Density','Outlet Pressure','Pressure Ratio','Boost'};
        for k=3:8, L(k).Text=[names{k-2} ': --']; end
        L(10).Text='Invalid turbine power'; L(10).FontColor=[.8 .1 .1];
        updateFlowColors(flow,flowMode.Value,flowLegend,[T1 T2 T3 NaN],[V1 V2 V3 V4]);
        updateGraphs(G,T2,V2,V4,W_t,V3,cp_t,cp_c,m_t,m_c,T1,V1,T3,A4,R,P_atm,Boost_desired,recordHistory,historyCount);
        return;
    end
    % Phase 2: compressor energy and mass balances
    W_c=W_t;
    T4=T3+W_c/(m_c*cp_c)+(V3^2-V4^2)/(2000*cp_c);
    updateFlowColors(flow,flowMode.Value,flowLegend,[T1 T2 T3 T4],[V1 V2 V3 V4]);
    rho4=m_c/(A4*V4);
    P4=rho4*R*T4;
    PR=P4/P3;
    S(4).Text=sprintf('State 4 | Air outlet\nT = %.2f K\nP = %.2f kPa\nV = %.1f m/s\nm = %.3f kg/s',T4,P4,V4,m_c);
    S(5).Text=sprintf('Shaft power: %.2f kW',W_t);
    % Phase 3: gauge boost pressure
    Boost_kPa=P4-P_atm;
    Boost_psi=Boost_kPa/6.894757;
    L(3).Text=sprintf('Compressor Inlet Velocity: %.2f m/s',V3);
    L(4).Text=sprintf('Outlet Temperature: %.2f K',T4);
    L(5).Text=sprintf('Outlet Density: %.3f kg/m^3',rho4);
    L(6).Text=sprintf('Outlet Pressure: %.2f kPa',P4);
    L(7).Text=sprintf('Pressure Ratio: %.3f',PR);
    L(8).Text=sprintf('Boost: %.2f psi',Boost_psi);
    if Boost_psi>=Boost_desired
        L(10).Text='Calculated boost target achieved'; L(10).FontColor=[.1 .6 .2];
    elseif Boost_psi>0
        L(10).Text=sprintf('%.2f psi below target',Boost_desired-Boost_psi);
        L(10).FontColor=[.8 .4 .1];
    else
        L(10).Text='No positive boost'; L(10).FontColor=[.8 .1 .1];
    end
    updateGraphs(G,T2,V2,V4,W_t,V3,cp_t,cp_c,m_t,m_c,T1,V1,T3,A4,R,P_atm,Boost_desired,recordHistory,historyCount);
end

function resetParameters(g,t,v,w,update)
    g.Value='Air'; t.Value=700; v.Value=60; w.Value=100; update();
end

%% Rotating geometry
function rotor=createTurbocharger(ax)
    cla(ax); hold(ax,'on'); axis(ax,'equal'); axis(ax,'vis3d'); grid(ax,'off');
    ax.XColor='none'; ax.YColor='none'; ax.ZColor='none'; ax.Color=[.96 .97 .98];
    title(ax,'Turbocharger Rotating Assembly');
    rotor=hgtransform('Parent',ax);
    [X,Y,Z]=cylinder(.12,60); Z=Z*3-1.5;
    surface('Parent',rotor,'XData',X,'YData',Y,'ZData',Z, ...
        'FaceColor',[.65 .67 .70],'EdgeColor','none');
    blue=[.20 .50 .85]; orange=[.85 .35 .12];
    createWheel(rotor,-1.5,.85,7,[.72 .79 .87],-1);
    createWheel(rotor,1.5,.75,11,[.42 .37 .33],1);
    text(ax,-1.2,0,-1.5,'Compressor','FontWeight','bold','Color',blue,'HorizontalAlignment','center');
    text(ax,-1.2,0,1.5,'Turbine','FontWeight','bold','Color',orange,'HorizontalAlignment','center');
    text(ax,.55,0,0,'Connecting Shaft','FontWeight','bold','Color',[.2 .2 .2],'HorizontalAlignment','center');
    resetCamera(ax); hold(ax,'off');
end

function createWheel(parent,z,radius,n,color,direction)
    % Illustrative impeller geometry, not a validated aerodynamic design.
    % Compressor has seven full blades and seven shorter splitter blades.
    [X,Y,Z]=cylinder([radius*.94 radius radius],64);
    wheelSurface(parent,X,Y,z+direction*.12*Z,color);
    theta=linspace(0,2*pi,65);
    for offset=[0 .12]
        patch('Parent',parent,'XData',radius*cos(theta), ...
            'YData',radius*sin(theta),'ZData',(z+direction*offset)*ones(size(theta)), ...
            'FaceColor',color,'EdgeColor','none','FaceLighting','gouraud');
    end
    % Smooth tapered hub, capped at the nose.
    hubR=[.30 .29 .25 .20 .14 .09 .045 0];
    hubZ=[.10 .16 .24 .33 .42 .48 .51 .52];
    [A,H]=meshgrid(theta,hubZ);
    R=repmat(hubR(:),1,numel(theta));
    wheelSurface(parent,R.*cos(A),R.*sin(A),z+direction*H,color);
    for k=1:n
        angle=2*pi*(k-1)/n;
        createSolidBlade(parent,z,radius,angle,direction,color,false);
        if direction<0
            createSolidBlade(parent,z,radius,angle+pi/n,direction,color,true);
        end
    end
end

function createSolidBlade(parent,z,R,angle,direction,color,splitter)
    % Closed blade mesh: two curved faces plus four edge strips.
    if splitter, r0=.56*R; else, r0=.28*R; end
    [r,h]=meshgrid(linspace(r0,.98*R,25),linspace(0,1,7));
    u=max(0,min(1,(r/R-.28)/.70));
    if direction<0
        height=.10+.30*(1-u).^1.35;
        sweep=.95*(r/R).^1.6;
        lean=.24*h.*(1-.45*u);
        thick=.035*(1-.45*u).*(1-.35*h);
    else
        height=.15+.24*(1-u).^1.1;
        sweep=.78*(r/R).^1.35;
        lean=.32*h.*(1-.35*u);
        thick=.045*(1-.40*u).*(1-.30*h);
    end
    a=angle+direction*(sweep+lean);
    zz=z+direction*(.12+h.*height);
    ap=a+thick./(2*r); am=a-thick./(2*r);
    xp=r.*cos(ap); yp=r.*sin(ap);
    xm=r.*cos(am); ym=r.*sin(am);
    % One indexed patch per blade minimizes graphics-object overhead.
    [nr,nc]=size(r); N=numel(r);
    I=reshape(1:N,nr,nc);
    q=[reshape(I(1:end-1,1:end-1),[],1), ...
       reshape(I(2:end,1:end-1),[],1), ...
       reshape(I(2:end,2:end),[],1), ...
       reshape(I(1:end-1,2:end),[],1)];
    boundary=[I(1,:),I(2:end,end).',I(end,end-1:-1:1),I(end-1:-1:2,1).'];
    j=boundary(:); k=j([2:end 1]);
    faces=[q; fliplr(q)+N; k,j,j+N,k+N];
    % Reverse winding on compressor side to keep outward normals consistent.
    if direction<0, faces=fliplr(faces); end
    patch('Parent',parent,'Vertices',[xp(:),yp(:),zz(:);xm(:),ym(:),zz(:)], ...
        'Faces',faces,'FaceColor',color,'EdgeColor','none', ...
        'FaceLighting','gouraud','AmbientStrength',.35, ...
        'DiffuseStrength',.75,'SpecularStrength',.55,'SpecularExponent',25, ...
        'BackFaceLighting','reverselit');
end

function wheelSurface(parent,X,Y,Z,color)
    surface('Parent',parent,'XData',X,'YData',Y,'ZData',Z, ...
        'FaceColor',color,'EdgeColor','none','FaceLighting','gouraud', ...
        'AmbientStrength',.35,'DiffuseStrength',.75, ...
        'SpecularStrength',.55,'SpecularExponent',25);
end

%% Stationary housings and pipes
function housing=createHousings(ax)
    hold(ax,'on');
    housing=hgtransform('Parent',ax);
    blue=[.20 .50 .85]; orange=[.85 .35 .12]; alpha=.22;
    createVolute(housing,-1.5,.85,.28,blue,alpha);
    createVolute(housing,1.5,.75,.25,orange,alpha);
    createPipe(housing,[0 0 -1.25],[0 0 1.25],.32,[.55 .57 .60],.40);
    % Stepped center housing and retaining collars (stationary).
    metal=[.56 .59 .63];
    createPipe(housing,[0 0 -.70],[0 0 .70],.43,metal,.48);
    createPipe(housing,[0 0 -1.18],[0 0 -1.02],.49,metal,.65);
    createPipe(housing,[0 0 1.02],[0 0 1.18],.49,metal,.65);
    % Axial compressor inlet and tangential compressor outlet
    createPipe(housing,[0 0 -1.65],[0 0 -2.50],.40,blue,alpha);
    createPipe(housing,[.85 0 -1.5],[.85 1.65 -1.5],.25,blue,alpha);
    % Tangential turbine inlet and axial turbine outlet
    createPipe(housing,[.75 0 1.5],[.75 1.65 1.5],.25,orange,alpha);
    createPipe(housing,[0 0 1.65],[0 0 2.50],.38,orange,alpha);
    % Open annular flanges preserve visibility of the flow passages.
    createFlange(housing,[0 0 -2.50],[0 0 -1],.40,.55,metal);
    createFlange(housing,[.85 1.65 -1.5],[0 1 0],.25,.38,metal);
    createFlange(housing,[.75 1.65 1.5],[0 1 0],.25,.38,metal);
    createFlange(housing,[0 0 2.50],[0 0 1],.38,.53,metal);
    text('Parent',housing,'Position',[0 0 -2.75],'String','Air Inlet','Color',blue,'FontWeight','bold','HorizontalAlignment','center');
    text('Parent',housing,'Position',[.85 1.95 -1.5],'String','Air Outlet','Color',blue,'FontWeight','bold','HorizontalAlignment','center');
    text('Parent',housing,'Position',[.75 1.95 1.5],'String','Exhaust Inlet','Color',orange,'FontWeight','bold','HorizontalAlignment','center');
    text('Parent',housing,'Position',[0 0 2.75],'String','Exhaust Outlet','Color',orange,'FontWeight','bold','HorizontalAlignment','center');
    hold(ax,'off');
end

function createVolute(parent,z,R,r,color,alpha)
    % Flow travels toward increasing theta on the compressor and
    % decreasing theta on the turbine. Both meet their tangential
    % port at theta = 2*pi (positive X, positive Y tangent).
    [theta,phi]=meshgrid(linspace(0,2*pi,72),linspace(0,2*pi,24));
    f=theta/(2*pi);
    passage=.10+(r-.10)*f;
    center=R+0.12*sin(pi*f).^2;
    X=(center+passage.*cos(phi)).*cos(theta);
    Y=(center+passage.*cos(phi)).*sin(theta);
    Z=z+passage.*sin(phi);
    surface('Parent',parent,'XData',X,'YData',Y,'ZData',Z, ...
        'FaceColor',color,'FaceAlpha',alpha,'EdgeColor','none', ...
        'FaceLighting','gouraud','SpecularStrength',.45);
end

function createFlange(parent,p,d,ri,ro,color)
    % Hollow flange: two annular faces plus inner and outer walls.
    d=d/norm(d); ref=[0 0 1];
    if abs(dot(d,ref))>.99, ref=[1 0 0]; end
    u=cross(d,ref); u=u/norm(u); v=cross(d,u);
    thickness=.10;
    [theta,r]=meshgrid(linspace(0,2*pi,48),[ri ro]);
    for offset=[-thickness 0]
        X=p(1)+offset*d(1)+r.*cos(theta)*u(1)+r.*sin(theta)*v(1);
        Y=p(2)+offset*d(2)+r.*cos(theta)*u(2)+r.*sin(theta)*v(2);
        Z=p(3)+offset*d(3)+r.*cos(theta)*u(3)+r.*sin(theta)*v(3);
        surface('Parent',parent,'XData',X,'YData',Y,'ZData',Z, ...
            'FaceColor',color,'EdgeColor','none','FaceLighting','gouraud');
    end
    createPipe(parent,p-thickness*d,p,ro,color,1);
    createPipe(parent,p-thickness*d,p,ri,color,1);
end

function createPipe(parent,p0,p1,r,color,alpha)
    d=p1-p0; len=norm(d);
    if len==0, return; end
    d=d/len; ref=[0 0 1];
    if abs(dot(d,ref))>.99, ref=[1 0 0]; end
    u=cross(d,ref); u=u/norm(u); v=cross(d,u);
    [theta,s]=meshgrid(linspace(0,2*pi,40),linspace(0,len,10));
    X=p0(1)+s*d(1)+r*cos(theta)*u(1)+r*sin(theta)*v(1);
    Y=p0(2)+s*d(2)+r*cos(theta)*u(2)+r*sin(theta)*v(2);
    Z=p0(3)+s*d(3)+r*cos(theta)*u(3)+r*sin(theta)*v(3);
    surface('Parent',parent,'XData',X,'YData',Y,'ZData',Z, ...
        'FaceColor',color,'FaceAlpha',alpha,'EdgeColor','none','FaceLighting','gouraud');
end

%% Stage 10.3: Visual materials and fixed studio lighting
function applyMetallicLighting(ax,rotor,housing)
    % Appearance only: no changes to geometry, flow or thermodynamics.
    % Use existing mesh objects, so animation does not create new geometry.
    ax.AmbientLightColor=[.90 .92 .96];
    ax.Color=[.94 .95 .97];
    for group=[rotor housing]
        meshes=findall(group,'-property','FaceLighting');
        for k=1:numel(meshes)
            h=meshes(k);
            c=h.FaceColor;
            if ~isnumeric(c) || numel(c)~=3, continue; end
            if group==rotor
                if c(1)>.70 && c(3)>c(1)
                    % Polished aluminum compressor.
                    c=[.78 .82 .87]; a=.38; d=.70; sp=.85; ex=45;
                elseif c(1)>c(3)
                    % Dark warm nickel-alloy turbine.
                    c=[.43 .40 .37]; a=.40; d=.72; sp=.58; ex=24;
                else
                    % Machined steel shaft.
                    c=[.63 .67 .73]; a=.35; d=.70; sp=.85; ex=50;
                end
            else
                if c(3)>c(1)+.25
                    c=[.35 .56 .76]; a=.45; d=.65; sp=.65; ex=30;
                elseif c(1)>c(3)+.25
                    c=[.70 .40 .23]; a=.45; d=.65; sp=.55; ex=22;
                else
                    c=[.57 .60 .65]; a=.40; d=.72; sp=.70; ex=32;
                end
            end
            set(h,'FaceColor',c,'FaceLighting','gouraud', ...
                'AmbientStrength',a,'DiffuseStrength',d, ...
                'SpecularStrength',sp,'SpecularExponent',ex, ...
                'SpecularColorReflectance',.85,'BackFaceLighting','reverselit');
            % Preserve original FaceAlpha and all visibility controls.
        end
    end
    % Fixed directional lights: no per-frame lighting updates.
    delete(findall(ax,'Type','light'));
    light('Parent',ax,'Style','infinite','Position',[1 2 3], ...
        'Color',[.85 .85 .85]);
    light('Parent',ax,'Style','infinite','Position',[-2 1 -1], ...
        'Color',[.40 .44 .50]);
    light('Parent',ax,'Style','infinite','Position',[0 -2 1], ...
        'Color',[.30 .28 .25]);
end

function toggleHousings(housing,button)
    if ~isgraphics(housing), return; end
    % Toggle children directly for compatibility with hgtransform.
    if strcmp(button.Text,'Hide Housings')
        set(housing.Children,'Visible','off'); button.Text='Show Housings';
    else
        set(housing.Children,'Visible','on'); button.Text='Hide Housings';
    end
end

%% Camera and animation controls
function resetCamera(ax)
    if ~isgraphics(ax), return; end
    xlim(ax,[-2.2 2.2]); ylim(ax,[-2.2 2.2]); zlim(ax,[-3 3]);
    camtarget(ax,[0 0 0]); view(ax,90,15); camup(ax,[1 0 0]);
    camproj(ax,'orthographic'); camva(ax,'auto');
end

function applyCameraZoom(ax,slider,readout,value)
    if ~isgraphics(ax), return; end
    value=max(slider.Limits(1),min(slider.Limits(2),value));
    previous=slider.UserData;
    angle=camva(ax);
    % Change the camera view angle, not the geometry or axis limits.
    newAngle=2*atand(tand(angle/2)*previous/value);
    camva(ax,newAngle);
    slider.UserData=value;
    readout.Text=sprintf('%.2fx',value);
end

function stepCameraZoom(ax,slider,readout,increment)
    slider.Value=max(slider.Limits(1),min(slider.Limits(2),slider.Value+increment));
    applyCameraZoom(ax,slider,readout,slider.Value);
end

function resetZoomOnly(ax,slider,readout)
    camva(ax,'auto');
    slider.Value=1; slider.UserData=1; readout.Text='1.00x';
end

function resetViewAndZoom(ax,slider,readout)
    resetCamera(ax);
    resetZoomOnly(ax,slider,readout);
end

function toggleCameraRotation(ax,button,instructions)
    if ~isgraphics(ax), return; end
    try
        if strcmp(button.Text,'Enable Rotate View')
            rotate3d(ax,'on'); button.Text='Disable Rotate View';
            instructions.Text='Click and drag the model to rotate the view';
        else
            rotate3d(ax,'off'); button.Text='Enable Rotate View';
            instructions.Text='Enable Rotate View to change the camera angle';
        end
    catch ME
        instructions.Text='Camera rotation unavailable';
        warning('Camera rotation failed: %s',ME.message);
    end
end

function animateTurbocharger(rotor,flow,V2_slider,V4_slider)
    if ~isgraphics(rotor), return; end
    rotor.Matrix=makehgtform('zrotate',deg2rad(5))*rotor.Matrix;
    % Same inlet velocity equation as the thermodynamic model.
    V3=.27/( (100/(.287*298.15))*.0018096 );
    speeds=[80,V2_slider.Value,V3,V4_slider.Value];
    for k=1:4
        h=flow(k);
        if ~isgraphics(h), continue; end
        if strcmp(h.Visible,'off'), continue; end
        d=h.UserData;
        % Display scale: 100 m/s corresponds to 0.8 model units/s.
        d.phase=mod(d.phase+.05*.008*speeds(k)/d.length,1);
        xyz=d.p0+d.phase.*(d.p1-d.p0)+d.offset;
        set(h,'XData',xyz(:,1),'YData',xyz(:,2),'ZData',xyz(:,3),'UserData',d);
    end
    drawnow limitrate nocallbacks;
end

function toggleAnimation(t,button)
    if ~isvalid(t), return; end
    if strcmp(t.Running,'on')
        stop(t); button.Text='Resume Animation';
    else
        start(t); button.Text='Pause Animation';
    end
end

function cleanupTimer(t)
    if isvalid(t), stop(t); delete(t); end
end

function closeTurbocharger(fig,t)
    cleanupTimer(t);
    if isgraphics(fig), delete(fig); end
end

%% Illustrative gas particles in the four flow passages
function flow=createFlow(ax)
    hold(ax,'on');
    % Rows correspond to states 1, 2, 3 and 4.
    starts=[.75 1.65 1.5; 0 0 1.65; 0 0 -2.50; .85 0 -1.5];
    ends=[.75 0 1.5; 0 0 2.50; 0 0 -1.65; .85 1.65 -1.5];
    colors=[.95 .30 .08; .95 .30 .08; .08 .48 .95; .08 .48 .95];
    radii=[.16 .24 .25 .16];
    n=24;
    flow=gobjects(4,1);
    for k=1:4
        p0=starts(k,:); p1=ends(k,:);
        direction=p1-p0; len=norm(direction); direction=direction/len;
        ref=[0 0 1];
        if abs(dot(direction,ref))>.99, ref=[1 0 0]; end
        u=cross(direction,ref); u=u/norm(u); v=cross(direction,u);
        phase=(0:n-1)'/n;
        angle=(0:n-1)'*pi*(3-sqrt(5));
        radius=radii(k)*sqrt(mod((0:n-1)'*.61803398875,1));
        offset=(radius.*cos(angle))*u+(radius.*sin(angle))*v;
        xyz=p0+phase.*(p1-p0)+offset;
        flow(k)=line(ax,xyz(:,1),xyz(:,2),xyz(:,3), ...
            'LineStyle','none','Marker','o','MarkerSize',4, ...
            'MarkerFaceColor',colors(k,:),'MarkerEdgeColor',colors(k,:), ...
            'HitTest','off','PickableParts','none');
        flow(k).UserData=struct('p0',p0,'p1',p1,'length',len, ...
            'phase',phase,'offset',offset);
    end
    hold(ax,'off');
end

function toggleFlow(flow,button)
    if strcmp(button.Text,'Hide Flow')
        set(flow(isgraphics(flow)),'Visible','off');
        button.Text='Show Flow';
    else
        set(flow(isgraphics(flow)),'Visible','on');
        button.Text='Hide Flow';
    end
end

%% Selectable state-property coloring (not evaluated by the animation timer)
function updateFlowColors(flow,mode,legendLabels,temperatures,velocities)
    componentColors=[.95 .30 .08; .95 .30 .08; .08 .48 .95; .08 .48 .95];
    % Fixed blue-to-red scale, identical for particles and legend.
    switch mode
        case 'Component'
            colors=componentColors;
            swatches=[componentColors(3,:); componentColors(1,:)];
            names={'Air','Exhaust'};
        case 'Temperature'
            colors=propertyColors(temperatures,250,900);
            swatches=propertyColors([250 400 550 700 900],250,900);
            names={'250 K','400 K','550 K','700 K','900+ K'};
        case 'Velocity'
            colors=propertyColors(velocities,0,150);
            swatches=propertyColors([0 37.5 75 112.5 150],0,150);
            names={'0 m/s','37.5','75','112.5','150 m/s'};
    end
    for k=1:4
        if isgraphics(flow(k))
            set(flow(k),'MarkerFaceColor',colors(k,:),'MarkerEdgeColor',colors(k,:));
        end
    end
    for k=1:numel(legendLabels)
        h=legendLabels(k);
        if k<=numel(names)
            rgb=swatches(k,:);
            h.Text=names{k}; h.BackgroundColor=rgb;
            if dot(rgb,[.299 .587 .114])>.52
                h.FontColor=[0 0 0];
            else
                h.FontColor=[1 1 1];
            end
            h.Visible='on';
        else
            h.Visible='off';
        end
    end
end

function rgb=propertyColors(values,lo,hi)
    values=values(:);
    valid=isfinite(values);
    rgb=repmat([.55 .55 .55],numel(values),1);
    fraction=max(0,min(1,(values(valid)-lo)/(hi-lo)));
    if any(valid)
        rgb(valid,:)=hsv2rgb([(2/3)*(1-fraction), .9*ones(sum(valid),1), .95*ones(sum(valid),1)]);
    end
end

%% External state panels (never overlap the 3D axes)
function [S,panels]=createStateLabels(layout)
    S=gobjects(5,1);
    panels=gobjects(3,1);
    colors=[.65 .22 .06; .05 .30 .65];
    for k=1:2
        if k==1, col=3; else, col=1; end
        panels(k)=uipanel(layout,'BorderType','none');
        panels(k).Layout.Row=1; panels(k).Layout.Column=col;
        g=uigridlayout(panels(k),[2 1]);
        g.RowHeight={'1x','1x'}; g.Padding=[2 2 2 2];
        for j=1:2
            if k==1, idx=j; else, idx=5-j; end
            S(idx)=uilabel(g,'Text','','FontColor',colors(k,:), ...
                'FontSize',11,'FontWeight','bold','WordWrap','on', ...
                'BackgroundColor',[.97 .98 .99], ...
                'HorizontalAlignment','center','VerticalAlignment','center');
            S(idx).Layout.Row=j;
        end
    end
    S(5)=uilabel(layout,'Text','','FontWeight','bold', ...
        'HorizontalAlignment','center','FontSize',13);
    S(5).Layout.Row=2; S(5).Layout.Column=[1 3];
    panels(3)=S(5);
end

function toggleStateLabels(panels,layout,button)
    if strcmp(button.Text,'Hide State Labels')
        set(panels,'Visible','off');
        layout.ColumnWidth={0,'1x',0};
        layout.RowHeight={'1x',0,22,65,32,42};
        button.Text='Show State Labels';
    else
        layout.ColumnWidth={205,'1x',205};
        layout.RowHeight={'1x',25,22,65,32,42};
        set(panels,'Visible','on');
        button.Text='Hide State Labels';
    end
end

%% Dynamic theoretical sensitivity plots
function updateGraphs(G,T2,V2,V4,W,V3,cp_t,cp_c,m_t,m_c,T1,V1,T3,A4,R,P_atm,target,recordHistory,historyCount)
    power = @(t) m_t*(cp_t*(T1-t)+(V1^2-V2^2)/2000);
    temp = @(w,v) T3+w./(m_c*cp_c)+(V3^2-v.^2)/(2000*cp_c);
    boost = @(w,v) (m_c./(A4*v).*R.*temp(w,v)-P_atm)/6.894757;
    tr=linspace(400,790,200);
    vr=linspace(30,150,200);
    wr=linspace(0,max(power(400),W),200);
    wp=power(tr); wp(wp<=0)=NaN;
    bv=boost(W,vr);
    if W<=0, bv(:)=NaN; end
    current=[cp_t,T2,V2,V4,W,boost(W,V4),temp(W,V4)];
    valid=W>0 && all(isfinite(current));
    H=historyCount.UserData;
    if ~isempty(H.previous) && (~valid || ~isequal(H.previous,current))
        if recordHistory.Value && ~ismember(H.previous,H.points,'rows')
            H.points(end+1,:)=H.previous;
        end
    end
    if valid, H.previous=current; else, H.previous=zeros(0,7); end
    historyCount.UserData=H;
    historyCount.Text=sprintf('Recorded points: %d',size(H.points,1));
    drawGraph(G(1),tr,wp,T2,W,'Turbine Power vs. T2','T2 (K)','Power (kW)',NaN,valid,H.points,current,2,5);
    drawGraph(G(2),vr,bv,V4,current(6),'Boost vs. V4','V4 (m/s)','Boost (psi)',target,valid,H.points,current,4,6);
    drawGraph(G(3),wr,boost(wr,V4),W,current(6),'Boost vs. Turbine Power','Power (kW)','Boost (psi)',target,valid,H.points,current,5,6);
    drawGraph(G(4),wr,temp(wr,V4),W,current(7),'T4 vs. Turbine Power','Power (kW)','T4 (K)',NaN,valid,H.points,current,5,7);
end

function clearGraphHistory(counter,update)
    counter.UserData=struct('points',zeros(0,7),'previous',zeros(0,7));
    update();
end

function drawGraph(ax,x,y,x0,y0,heading,xlab,ylab,target,valid,history,current,xc,yc)
    % Create graphics once; never clear or replace the axes children.
    if isempty(ax.UserData)
        hold(ax,'on');
        g.curve=plot(ax,NaN,NaN,'Color',[.15 .40 .75],'LineWidth',1.8);
        if isfinite(target)
            yline(ax,target,'--','15 psi target','Color',[.8 .15 .15],'LineWidth',1.2);
        end
        g.history=plot(ax,NaN,NaN,'o','LineStyle','none','MarkerSize',5, ...
            'MarkerFaceColor',[.55 .58 .62],'MarkerEdgeColor',[.35 .38 .42]);
        g.current=plot(ax,NaN,NaN,'o','LineStyle','none','MarkerSize',7, ...
            'MarkerFaceColor',[.95 .50 .12],'MarkerEdgeColor',[.65 .30 .05]);
        % Use native coordinate tips; optional full details on right click.
        g.history.ButtonDownFcn=@(src,event)showPointDetails(src,event);
        g.current.ButtonDownFcn=@(src,event)showPointDetails(src,event);
        ax.UserData=g;
        title(ax,heading); xlabel(ax,xlab); ylabel(ax,ylab);
        grid(ax,'on'); hold(ax,'off');
    end
    g=ax.UserData;
    set(g.curve,'XData',x,'YData',y);
    if isempty(history)
        set(g.history,'UserData',history,'XData',NaN,'YData',NaN);
    else
        set(g.history,'UserData',history,'XData',history(:,xc).','YData',history(:,yc).');
    end
    if valid
        set(g.current,'UserData',current,'XData',x0,'YData',y0);
    else
        set(g.current,'UserData',zeros(0,7),'XData',NaN,'YData',NaN);
    end
    xx=[x(:);history(:,xc)];
    if valid, xx(end+1)=x0; end
    xlim(ax,[min(xx) max(xx)]); ylim(ax,'auto');
end

function showPointDetails(h,event)
    % Native data tips remain available. Right-click a marker for full details.
    fig=ancestor(h,'figure');
    if ~strcmp(fig.SelectionType,'alt') || isempty(h.UserData), return; end
    ax=ancestor(h,'axes');
    xy=event.IntersectionPoint;
    dx=max(diff(ax.XLim),eps); dy=max(diff(ax.YLim),eps);
    [~,idx]=min(((h.XData(:)-xy(1))/dx).^2+((h.YData(:)-xy(2))/dy).^2);
    p=h.UserData(idx,:);
    names={'Air','Carbon Dioxide','Nitrogen','Helium'};
    [~,gas]=min(abs(p(1)-[1.004 .846 1.040 5.193]));
    msg=sprintf(['Working gas: %s\nTurbine outlet temperature: %.2f K\n' ...
        'Turbine outlet velocity: %.2f m/s\nCompressor outlet velocity: %.2f m/s\n' ...
        'Turbine power: %.2f kW\nBoost: %.2f psi\nCompressor outlet temperature: %.2f K'], ...
        names{gas},p(2),p(3),p(4),p(5),p(6),p(7));
    uialert(fig,msg,'Operating point details','Icon','info');
end


%% Expanded built-in user guide
function createUserGuide(tab)
    sections = {
        '01 | Project objective', { ...
            'Investigate how exhaust energy transferred through a common shaft affects calculated compressor outlet pressure and boost. The numerical target is 15 psi gauge. This is an educational steady-flow sensitivity model, not a validated turbocharger performance prediction.'; ...
        }; ...
        '02 | How a turbocharger works', { ...
            'Exhaust enters the turbine, transfers energy to the rotating assembly and exits. The shaft transmits power to the compressor, which adds energy to intake air. The compressor and turbine share a shaft but have separate gas streams. The model prescribes their mass flows independently.'; ...
        }; ...
        '03 | Quick start and operating controls', { ...
            'Open Simulator. Select Air, turbine outlet temperature = 700 K, turbine outlet velocity = 60 m/s and compressor outlet velocity = 100 m/s. Release a slider to update the results. Change one input at a time to isolate its effect.'; ...
            'Turbine outlet temperature: turbine outlet temperature, 400-790 K. Turbine outlet velocity: turbine outlet velocity, 10-150 m/s. Compressor outlet velocity: compressor outlet velocity, 30-150 m/s. The working gas menu changes turbine specific heat at constant pressure only; the compressor always uses air.'; ...
            'Reset Parameters restores the baseline gas and sliders but retains the selected visualization mode. Scroll the operating parameters or results panel if necessary.'; ...
        }; ...
        '04 | Visualization controls', { ...
            'Pause Animation / Resume Animation: stop or restart visual motion without stopping calculations. Enable Rotate View: drag the model to change the camera angle. Disable Rotate View exits this mode. Reset View restores the camera.'; ...
            'Zoom In and Zoom Out change camera magnification in quarter-step increments. Drag the zoom slider for magnification from 0.75x to 3x. Reset Zoom restores automatic framing without resetting the camera orientation. Reset View restores both orientation and zoom. Hide State Labels for additional viewing space.'; ...
            'Hide Housings, Hide Flow and Hide State Labels independently toggle the corresponding objects. Use the matching Show buttons to restore them. Hiding graphics does not change the equations.'; ...
        }; ...
        '05 | Thermodynamic states and fixed inputs', { ...
            'State 1: turbine inlet, turbine inlet temperature = 800 K, turbine inlet velocity = 80 m/s. State 2: turbine outlet, turbine outlet temperature and turbine outlet velocity prescribed. Turbine mass flow rate = 0.288 kg/s.'; ...
            'State 3: compressor inlet, compressor inlet temperature = 298.15 K, compressor inlet absolute pressure = 100 kPa; compressor inlet velocity calculated. State 4: compressor outlet, compressor outlet velocity prescribed; compressor outlet temperature, density and compressor outlet absolute pressure calculated. Compressor mass flow rate = 0.270 kg/s.'; ...
            'Compressor inlet flow area = 0.0018096 m²; compressor outlet flow area = 0.002827 m²; air gas constant = 0.287 kJ/(kg K); compressor specific heat = 1.004 kJ/(kg K). Atmospheric pressure = 100 kPa.'; ...
        }; ...
        '06 | First law: steady-flow energy equation', { ...
            'Use heat transfer into the control volume and shaft work out as positive. At steady state with one inlet and one outlet:'; ...
            'Heat transfer rate - Shaft power output = Mass flow rate × [(Outlet specific enthalpy - Inlet specific enthalpy) + (Outlet velocity² - Inlet velocity²) ÷ 2000 + Gravitational acceleration × (Outlet elevation - Inlet elevation) ÷ 1000]'; ...
            'For adiabatic flow heat transfer rate = 0; neglect elevation changes. With a fixed specific heat at constant pressure, outlet specific enthalpy - Inlet specific enthalpy = Specific heat at constant pressure × (Outlet temperature - Inlet temperature). The kinetic energy divisor 2000 includes the factor 2 and conversion from J/kg to kJ/kg. Mass flow in kg/s times specific energy in kJ/kg gives kW.'; ...
        }; ...
        '07 | Phase 1: turbine power derivation', { ...
            'Set heat transfer rate = 0 and neglect potential energy. Rearrange the first law for positive turbine output:'; ...
            'Turbine power output = Turbine mass flow rate × [(Turbine inlet specific enthalpy - Turbine outlet specific enthalpy) + (Turbine inlet velocity² - Turbine outlet velocity²) ÷ 2000]'; ...
            'Substitute turbine inlet specific enthalpy - Turbine outlet specific enthalpy = Turbine specific heat × (Turbine inlet temperature - Turbine outlet temperature):'; ...
            'Turbine power output = Turbine mass flow rate × [Turbine specific heat × (Turbine inlet temperature - Turbine outlet temperature) + (Turbine inlet velocity² - Turbine outlet velocity²) ÷ 2000]'; ...
            'At fixed inlet conditions and turbine outlet velocity, lowering turbine outlet temperature increases the enthalpy drop and power. Increasing turbine outlet velocity reduces the available power. The app flags turbine power output ≤ 0 as invalid.'; ...
        }; ...
        '08 | Phase 2A: compressor inlet continuity', { ...
            'Ideal gas law: Compressor inlet absolute pressure = Compressor inlet air density × Air gas constant × Compressor inlet temperature. Rearrange: Compressor inlet air density = Compressor inlet absolute pressure ÷ (Air gas constant × Compressor inlet temperature).'; ...
            'Steady mass conservation: Compressor mass flow rate = Compressor inlet air density × Compressor inlet flow area × Compressor inlet velocity = Compressor outlet air density × Compressor outlet flow area × Compressor outlet velocity.'; ...
            'Solve for compressor inlet velocity = Compressor mass flow rate ÷ (Compressor inlet air density × Compressor inlet flow area). Pressure must be absolute and temperature must be in kelvin. With air gas constant in kJ/(kg K), pressure is in kPa.'; ...
        }; ...
        '09 | Phase 2B: compressor energy derivation', { ...
            'Compressor power input is positive into the gas, so shaft power output = -Compressor power input in the first law. Assume no shaft losses: Compressor power input = Turbine power output.'; ...
            'Compressor power input = Compressor mass flow rate × [Compressor specific heat × (Compressor outlet temperature - Compressor inlet temperature) + (Compressor outlet velocity² - Compressor inlet velocity²) ÷ 2000]'; ...
            'Divide by compressor mass flow rate, isolate the enthalpy change and divide by compressor specific heat:'; ...
            'Compressor outlet temperature = Compressor inlet temperature + Compressor power input ÷ (Compressor mass flow rate × Compressor specific heat) + (Compressor inlet velocity² - Compressor outlet velocity²) ÷ (2000 × Compressor specific heat)'; ...
            'This predicts the outlet temperature for the specified shaft power and velocities. It does not impose a compressor efficiency or an isentropic pressure relation.'; ...
        }; ...
        '10 | Phase 2C: compressor outlet pressure', { ...
            'From continuity: Compressor outlet air density = Compressor mass flow rate ÷ (Compressor outlet flow area × Compressor outlet velocity). From the ideal gas law: Compressor outlet absolute pressure = Compressor outlet air density × Air gas constant × Compressor outlet temperature.'; ...
            'Combine: Compressor outlet absolute pressure = Compressor mass flow rate × Air gas constant × Compressor outlet temperature ÷ (Compressor outlet flow area × Compressor outlet velocity). Because compressor outlet velocity is prescribed independently, reducing it can produce very high calculated pressure. This is a model sensitivity, not proof of an achievable compressor operating point.'; ...
        }; ...
        '11 | Phase 3: boost and pressure ratio', { ...
            'Boost pressure in kPa = Compressor outlet absolute pressure - Atmospheric pressure. Boost pressure in psi = Boost pressure in kPa ÷ 6.894757. Pressure ratio = Compressor outlet absolute pressure ÷ Compressor inlet absolute pressure uses absolute pressures.'; ...
            '15 psi gauge corresponds to 103.42 kPa gauge or 203.42 kPa absolute at the assumed atmosphere. Negative boost means below atmospheric pressure. A numerical target match is not a physical validation.'; ...
        }; ...
        '12 | Worked example: baseline air case', { ...
            'Inputs: Turbine outlet temperature = 700 K, turbine outlet velocity = 60 m/s, compressor outlet velocity = 100 m/s; turbine specific heat = 1.004 kJ/(kg K).'; ...
            'Turbine power output = 0.288 × [1.004 × (800-700)+(80²-60²) ÷ 2000] = 29.3184 kW.'; ...
            'Compressor inlet air density = 100 ÷ (0.287 × 298.15) = 1.16865 kg/m³; compressor inlet velocity = 0.270 ÷ (Compressor inlet air density × 0.0018096) = 127.67 m/s.'; ...
            'Compressor outlet temperature = 298.15 + Turbine power output ÷ (0.270 × 1.004) + (Compressor inlet velocity²-100²) ÷ (2000 × 1.004) = 409.44 K.'; ...
            'Compressor outlet air density = 0.270 ÷ (0.002827 × 100) = 0.9551 kg/m³; compressor outlet absolute pressure = Compressor outlet air density × 0.287 × Compressor outlet temperature = 112.23 kPa absolute.'; ...
            'Pressure ratio = 1.122; boost = (Compressor outlet absolute pressure-100) ÷ 6.894757 = 1.77 psi gauge. The baseline is 13.23 psi below target. Intermediate values are rounded for display only.'; ...
        }; ...
        '13 | Flow visualization modes', { ...
            'Component: blue intake air and orange exhaust. Temperature: fixed 250-900 K color scale, with higher values saturated red and unavailable temperatures gray. Velocity: fixed 0-150 m/s scale.'; ...
            'The legend changes with the mode. Colors update after input changes even while paused. Colors represent the four state properties, not local CFD fields. Particle movement is illustrative and rotor speed is not calculated.'; ...
        }; ...
        '14 | Reading the four performance graphs', { ...
            'Blue curves show model sensitivity; orange dots mark the current valid operating point. Red dashed lines on boost plots mark 15 psi. Gray dots show previously recorded valid operating conditions. Click a dot to inspect its working gas, inputs and calculated results.'; ...
            'Graph 1: turbine power versus turbine outlet temperature at fixed turbine outlet velocity. Graph 2: boost versus compressor outlet velocity at current shaft power. Graph 3: boost versus shaft power at fixed compressor outlet velocity. Graph 4: Compressor outlet temperature versus shaft power at fixed compressor outlet velocity.'; ...
            'Record History saves the previous valid condition when inputs change; repeated identical conditions are not duplicated. Clear Graph History removes saved dots without changing inputs. The counter counts saved conditions, excluding the current point unless previously saved. Reset Parameters is an input change and does not clear history. Use native data tips for graph coordinates; right-click a marker for full operating details. Historical dots may lie off the current curve because other inputs changed. Each sweep holds other inputs fixed. Graphs 3 and 4 are hypothetical power sweeps, not measured maps. Nonpositive turbine power removes the current operating marker.'; ...
        }; ...
        '15 | Experiment 1: energy extraction', { ...
            'Reset Parameters. Record baseline power 29.32 kW. Lower turbine outlet temperature to 600 K, keeping turbine outlet velocity and compressor outlet velocity fixed. Expected power: 58.23 kW. Observe Graph 1 and temperature mode.'; ...
            'Explain why a larger enthalpy drop supplies more shaft power.'; ...
        }; ...
        '16 | Experiment 2: energy transfer', { ...
            'Reset, then lower turbine outlet temperature to 600 K. Compare compressor outlet temperature from 409.44 K to approximately 516.11 K. Observe Graph 4 and compressor outlet particle color.'; ...
            'Explain how shaft work increases the energy of the compressor air stream.'; ...
        }; ...
        '17 | Experiment 3: conservation of mass', { ...
            'Reset, then lower compressor outlet velocity to 60 m/s. Compare outlet density from 0.955 to 1.592 kg/m³ and boost from 1.77 to 12.84 psi. Observe Graph 2 and Velocity mode.'; ...
            'Explain why density rises at fixed mass flow and area. Note that compressor outlet temperature also changes through the kinetic energy term.'; ...
        }; ...
        '18 | Experiment 4: working gas comparison', { ...
            'Reset before each trial. At the same turbine outlet temperature, turbine outlet velocity and compressor outlet velocity, compare Air (29.32 kW), Carbon Dioxide (24.77 kW) and Nitrogen (30.36 kW).'; ...
            'The turbine specific heat at constant pressure values are 1.004, 0.846, 1.040 and 5.193 kJ/(kg K) for Air, Carbon Dioxide, Nitrogen and Helium. These are constant-property sensitivity cases, not realistic alternative engine exhaust compositions.'; ...
        }; ...
        '19 | Experiment 5: investigate the boost target', { ...
            'Reset. Keep Air, turbine outlet temperature = 700 K and turbine outlet velocity = 60 m/s. Try compressor outlet velocity near 55 m/s (calculated boost about 15.34 psi), then adjust until the target is approached. Record compressor outlet velocity, power, compressor outlet temperature, compressor outlet absolute pressure and boost.'; ...
            'Explain why the calculated target does not establish that a real turbocharger can operate there. Reset after the experiment.'; ...
        }; ...
        '20 | Assumptions and limitations', { ...
            'Steady-state, steady-flow; adiabatic components; ideal gases; constant specific heats; negligible potential energy; no shaft losses; fixed mass flows and areas; prescribed turbine outlet temperature, turbine outlet velocity and compressor outlet velocity. Kinetic energy is retained.'; ...
            'No efficiency, entropy, compressor maps, choking, surge, wastegate or engine coupling is modeled. Turbine pressures and actual shaft RPM are not determined. Geometry, metallic finishes and animation are illustrative, not measured Garrett specifications.'; ...
            'The model does not independently establish physical feasibility or safe operating conditions. Extreme temperatures and pressures may be unattainable. Real predictions require additional component and engine data.'; ...
        }; ...
    };
    n = size(sections,1);
    g = uigridlayout(tab,[1+2*n 1]);
    g.Padding = [24 18 24 18];
    g.RowSpacing = 8;
    g.Scrollable = 'on';
    heights = cell(1,1+2*n);
    heights{1} = 44;
    for k = 1:n
        paragraphs = sections{k,2};
        % Conservative wrap allowance for a moderately narrow window.
        lineCount = sum(cellfun(@(x) max(1,ceil(numel(x)/65)),paragraphs));
        heights{2*k} = 30;
        heights{2*k+1} = max(70,22*(lineCount+2*numel(paragraphs))+12);
    end
    g.RowHeight = heights;
    uilabel(g,'Text','User Guide & Theory | AME 310', ...
        'FontSize',23,'FontWeight','bold');
    for k = 1:n
        heading = uilabel(g,'Text',sections{k,1}, ...
            'FontSize',16,'FontWeight','bold','FontColor',[.15 .40 .75]);
        heading.Layout.Row = 2*k;
        body = uilabel(g,'Text',strjoin(sections{k,2},sprintf('\n\n')), ...
            'FontSize',13,'WordWrap','on','VerticalAlignment','top');
        body.Layout.Row = 2*k+1;
    end
end
