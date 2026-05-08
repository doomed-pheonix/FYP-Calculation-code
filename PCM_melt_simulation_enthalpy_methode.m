%% =========================================================
%  PCM MELTING SIMULATION v4 — THERMAL RESISTANCE NETWORK
%  Palmitic Acid | Finned Tube Heat Exchanger
%  ---------------------------------------------------------
%  All geometry verified before time loop.
%  Explicit Euler with adaptive dt based on thermal time constant.
%% =========================================================

clear; clc; close all;

fprintf('==============================================\n');
fprintf('  PCM MELTING SIMULATION v4                 \n');
fprintf('  Resistance Network | Verified Geometry     \n');
fprintf('==============================================\n\n');

%% ============================================================
%  GEOMETRY  — all in SI units [m]
%% ============================================================

% Shell internal dimensions
L_tube   = 14 * 0.0254;       % 14 in → 0.3556 m
W_shell  = 10 * 0.0254 - 2*1.01e-3;   % 10 in shell, minus 2 walls → 0.25198 m
H_shell  = 2  * 0.0254 - 2*1.01e-3;   % 2  in shell, minus 2 walls → 0.04878 m

% Tube dimensions
D_i      = (3/8) * 0.0254;     % 3/8 in → 0.009525 m
t_tube   = 0.701e-3;           % 0.701 mm
D_o      = D_i + 2*t_tube;     % 0.010927 m
R_i      = D_i/2;              % 0.004763 m
R_o      = D_o/2;              % 0.005464 m

% Serpentine arrangement
N_passes  = 9;                 % columns
N_rows    = 2;                 % rows (top + bottom tube per column)
N_tubes   = N_passes * N_rows; % = 18 total tube cross-sections

% Lateral pitch between tube centers in same row
pitch_x   = W_shell / N_passes;   % 0.02800 m  (28 mm)

% Vertical distance between tube centers (top and bottom row)
% Place tubes at 25% and 75% of shell height
y_top     = 0.75 * H_shell;   % 0.03659 m
y_bot     = 0.25 * H_shell;   % 0.01220 m
pitch_y   = y_top - y_bot;    % 0.02439 m  (24.4 mm)

% Fins
N_fins    = 75;                % total fins along tube length
t_fin     = 0.2e-3;           % 0.2 mm thickness
H_fin     = H_shell;          % fin spans full shell height = 48.78 mm

% Axial fin spacing
s_fin     = L_tube / N_fins;  % 0.004741 m (4.74 mm between fins)

% Fin half-length: from tube outer wall to midpoint between columns (lateral)
L_fin     = pitch_x/2 - R_o;  % 0.02800/2 - 0.005464 = 0.008536 m

%% ============================================================
%  GEOMETRY VERIFICATION
%% ============================================================

fprintf('--- GEOMETRY CHECK ---\n');
fprintf('Shell internal: L=%.4fm  W=%.4fm  H=%.4fm\n', L_tube, W_shell, H_shell);
fprintf('Tube: D_i=%.4fm  D_o=%.4fm\n', D_i, D_o);
fprintf('pitch_x=%.4fm  pitch_y=%.4fm\n', pitch_x, pitch_y);
fprintf('L_fin (half)=%.4fm  H_fin=%.4fm  t_fin=%.4fm\n', L_fin, H_fin, t_fin);
fprintf('s_fin=%.4fm  N_fins=%d\n\n', s_fin, N_fins);

% --- Cross-sectional areas in one COLUMN (pitch_x wide, H_shell tall) ---
% One column contains: 2 tube cross-sections + fin slices + PCM

% Tube cross-section area (2 tubes per column, full circle for solid/fluid)
A_tube_cs   = 2 * pi * R_o^2;          % [m²]  both tubes in column

% Fin area in ONE cross-sectional slice:
% In the 2D front-view cross-section, fins appear as thin rectangles
% t_fin wide (axial) × H_fin tall, but we look at ONE representative fin
% Per unit axial length, fins occupy: t_fin * H_fin * (N_fins/L_tube) [m²/m]
% Cross-sectional area of fins per unit axial length per column:
A_fin_cs_per_m = t_fin * H_fin * (N_fins / L_tube);  % [m²/m]
% For the full tube length:
A_fin_cs_total_per_col = A_fin_cs_per_m * L_tube;   % But this is NOT what we subtract

% The correct way: fins take up a fraction of axial space
% fin blockage fraction axially = N_fins * t_fin / L_tube
fin_blockage = N_fins * t_fin / L_tube;   % dimensionless

fprintf('--- AREA VERIFICATION (per column cross-section) ---\n');
fprintf('Column cross-section = pitch_x × H_shell = %.6f m²\n', pitch_x*H_shell);
fprintf('Tube area (2 tubes)  = %.6f m²\n', A_tube_cs);
fprintf('Fin axial blockage   = %.4f (%.2f%%)\n', fin_blockage, fin_blockage*100);

% PCM volume per column:
% = (column volume) - (tube volumes) - (fin volumes)
V_col         = pitch_x * H_shell * L_tube;         % total column volume [m³]
V_tubes_col   = 2 * pi * R_o^2 * L_tube;            % 2 tubes [m³]
V_fins_col    = N_fins * t_fin * H_fin * pitch_x;   % fins span full column width [m³]

V_PCM_col     = V_col - V_tubes_col - V_fins_col;

fprintf('V_col=%.6f L | V_tubes=%.6f L | V_fins=%.6f L\n',...
    V_col*1e3, V_tubes_col*1e3, V_fins_col*1e3);
fprintf('V_PCM per column = %.6f L\n', V_PCM_col*1e3);

% Sanity: V_PCM must be positive
if V_PCM_col <= 0
    error('V_PCM_col is negative! Check geometry.');
end

V_PCM_total   = V_PCM_col * N_passes;
rho_s         = 850;    % kg/m³
m_PCM_total   = V_PCM_total * rho_s;

fprintf('V_PCM_total = %.4f L\n', V_PCM_total*1e3);
fprintf('m_PCM_total = %.4f kg\n\n', m_PCM_total);

%% ============================================================
%  AXIAL SEGMENTATION
%% ============================================================

N_seg     = 9;                      % segments per pass (one per column for clarity)
L_seg     = L_tube / N_seg;         % length of each segment [m]

% PCM volume per segment per pass (one column, fraction of length)
V_PCM_seg = V_PCM_col * (L_seg / L_tube);   % [m³]
m_PCM_seg = V_PCM_seg * rho_s;              % [kg]

fprintf('Segmentation: N_seg=%d  L_seg=%.4fm\n', N_seg, L_seg);
fprintf('m_PCM per segment per pass = %.5f kg\n\n', m_PCM_seg);

if m_PCM_seg <= 0
    error('m_PCM_seg is negative or zero! Check geometry.');
end

%% ============================================================
%  MATERIAL PROPERTIES
%% ============================================================

% Palmitic Acid PCM
T_melt  = 61.0;       % [°C] nominal melting point
dT_mush = 2.5;        % [°C] mushy zone half-width → melts 58.5 to 63.5°C
L_f     = 185000;     % [J/kg]
rho_l   = 850;        % [kg/m³]
cp_s    = 1900;       % [J/kg·K]
cp_l    = 2200;
k_s     = 0.21;       % [W/m·K]
k_l     = 0.17;

% Copper tube
k_Cu    = 385;

% Cast iron fin
k_CI    = 50;

% Water HTF at ~75°C
rho_w   = 975;
cp_w    = 4193;
mu_w    = 3.78e-4;
k_w     = 0.663;
Pr_w    = 2.39;

%% ============================================================
%  OPERATING CONDITIONS
%% ============================================================

T_in_HTF = 80.0;    % [°C] constant inlet temperature
mdot     = 0.033;   % [kg/s] single serpentine tube (no division)
T_init   = 30.0;    % [°C] initial PCM temperature

%% ============================================================
%  INTERNAL CONVECTION COEFFICIENT (Dittus-Boelter)
%% ============================================================

A_flow  = pi * R_i^2;
V_w     = mdot / (rho_w * A_flow);
Re_w    = rho_w * V_w * D_i / mu_w;

if Re_w >= 4000
    Nu_w = 0.023 * Re_w^0.8 * Pr_w^0.4;
elseif Re_w >= 2300
    f_tr = (Re_w - 2300) / 1700;
    Nu_w = 3.66 + f_tr*(0.023*4000^0.8*Pr_w^0.4 - 3.66);
else
    Nu_w = 3.66;
end
h_i = Nu_w * k_w / D_i;

fprintf('--- HTF FLOW ---\n');
fprintf('V_w=%.3f m/s  Re=%.0f  Nu=%.2f  h_i=%.2f W/m²K\n\n',...
    V_w, Re_w, Nu_w, h_i);

%% ============================================================
%  FIXED THERMAL RESISTANCES (per segment, per pass) [K/W]
%  These are per tube — 2 tubes per column so divide by 2 later
%% ============================================================

% R1: Internal convection — water to inner tube wall
R_conv_i = 1 / (h_i * pi * D_i * L_seg);       % [K/W]

% R2: Radial conduction through copper tube wall
R_cond_tube = log(R_o/R_i) / (2*pi*k_Cu*L_seg); % [K/W]

% Combined: water to outer tube surface
R_water_wall = R_conv_i + R_cond_tube;

% Per column there are 2 tubes in parallel → halve the water-side resistance
R_water_wall_col = R_water_wall / 2;

% For PCM-side, define outer radius of PCM domain (half pitch)
r_PCM_out = pitch_x / 2;     % [m] midplane between columns

fprintf('--- THERMAL RESISTANCES (per segment, per pass) ---\n');
fprintf('R_conv_i       = %.6f K/W\n', R_conv_i);
fprintf('R_cond_tube    = %.8f K/W\n', R_cond_tube);
fprintf('R_water→wall   = %.6f K/W  (single tube)\n', R_water_wall);
fprintf('R_water→wall   = %.6f K/W  (both tubes in column, parallel)\n\n', R_water_wall_col);

%% ============================================================
%  SURFACE AREAS FOR FIN ANALYSIS (per segment, per column)
%% ============================================================

% Outer tube surface area per segment per column (2 tubes, unfinned fraction)
% Fins block a fraction of the tube surface axially
A_tube_outer_seg = 2 * pi*D_o * L_seg * (1 - fin_blockage);  % unfinned tube area [m²]

% Fin surface area per segment per column
% Each fin: two flat faces of height H_fin, width = lateral extent
% Fins attach to both tubes — effective fin surface from tube surface to midplane
% Number of fins in this segment:
N_fins_seg = N_fins * (L_seg / L_tube);   % = N_fins/N_seg
A_fin_seg  = N_fins_seg * 2 * H_fin * L_fin;  % two sides × height × half-length [m²]

A_tot_seg  = A_tube_outer_seg + A_fin_seg;

fprintf('--- SURFACE AREAS (per segment, per column) ---\n');
fprintf('N_fins per segment = %.2f\n', N_fins_seg);
fprintf('A_tube_outer (unfinned) = %.6f m²\n', A_tube_outer_seg);
fprintf('A_fin_seg               = %.6f m²\n', A_fin_seg);
fprintf('A_total                 = %.6f m²\n\n', A_tot_seg);

%% ============================================================
%  INITIAL CONDITIONS
%% ============================================================

% State arrays: [N_passes × N_seg]
T_PCM = T_init * ones(N_passes, N_seg);   % PCM temperature [°C]
f_l   = zeros(N_passes, N_seg);           % liquid fraction [0-1]

%% ============================================================
%  THERMAL TIME CONSTANT — for stable dt selection
%  τ = M_PCM * cp_s / UA_total
%  UA_total = 1/R_total (estimated at initial conditions)
%% ============================================================

% Estimate initial PCM-side resistance (solid PCM, cylindrical conduction)
R_PCM_init    = log(r_PCM_out/R_o) / (2*pi*k_s*L_seg) / 2;  % /2 for 2 tubes
R_fin_init    = L_fin / (k_CI * t_fin * L_seg * N_fins_seg); % fin conduction
R_total_init  = R_water_wall_col + 1/(1/R_PCM_init + 1/R_fin_init);

tau_init = m_PCM_seg * cp_s / (1/R_total_init);

fprintf('--- STABILITY CHECK ---\n');
fprintf('R_water_wall_col = %.6f K/W\n', R_water_wall_col);
fprintf('R_PCM_init       = %.6f K/W\n', R_PCM_init);
fprintf('R_fin_init       = %.6f K/W\n', R_fin_init);
fprintf('R_total_init     = %.6f K/W\n', R_total_init);
fprintf('Thermal time constant τ = %.2f s\n', tau_init);

% For explicit Euler stability: dt < τ/2
dt_max = tau_init / 5;   % conservative: τ/5
dt     = min(dt_max, 10.0);
dt     = max(dt, 0.5);
fprintf('Chosen dt = %.3f s  (limit = %.3f s)\n\n', dt, dt_max);

%% ============================================================
%  SIMULATION SETUP
%% ============================================================

t_max    = 12 * 3600;    % 12 hours max
t_now    = 0;
step     = 0;

rec_every = max(1, round(30/dt));
prt_every = max(1, round(300/dt));

t_hist=[]; T_avg_hist=[]; f_avg_hist=[]; Q_hist=[]; T_out_hist=[];
melt_time = NaN;

Q_latent_total = m_PCM_total * L_f / 1000;   % [kJ]

fprintf('==============================================\n');
fprintf('Starting simulation | dt=%.2fs | t_max=%.0fhr\n', dt, t_max/3600);
fprintf('==============================================\n\n');

tic;

%% ============================================================
%  MAIN TIME LOOP
%% ============================================================

while t_now < t_max

    step  = step + 1;
    t_now = t_now + dt;

    %% 1. Effective PCM conductivity (solid/liquid blend)
    k_eff = k_s*(1 - f_l) + k_l*f_l;      % [N_passes × N_seg]

    %% 2. Fin parameter m and efficiency η_fin
    %  Fin loses heat from both flat faces → perimeter = 2×width (per unit depth)
    %  m = sqrt(h_PCM * P / (k_fin * A_cs))
    %  Here instead of h_PCM we use conduction: effective h = k_eff/delta
    %  where delta = L_fin (conduction length in PCM beyond fin tip → ~0)
    %  More correctly use the fin as a 1D conduction element:
    %  m = sqrt(2*k_eff / (k_CI * t_fin))  [1/m]
    m_fin   = sqrt(2 * k_eff / (k_CI * t_fin));          % [N_passes × N_seg]
    mL      = m_fin * L_fin;
    eta_fin = tanh(mL) ./ (mL + eps);                    % fin efficiency
    eta_fin = min(eta_fin, 1.0);

    %% 3. Overall surface efficiency η_o
    A_f_frac = A_fin_seg / A_tot_seg;                    % fin area fraction
    eta_o    = 1 - A_f_frac*(1 - eta_fin);               % [N_passes × N_seg]

    %% 4. PCM-side (outer) resistance
    %  Path A: cylindrical conduction from tube outer wall to PCM midplane
    %  For 2 tubes in parallel: divide by 2
    R_PCM_cyl = log(r_PCM_out/R_o) ./ (2*pi.*k_eff*L_seg) / 2;  % [K/W]

    %  Effective outer resistance using overall surface efficiency:
    %  1/R_outer = eta_o * (1/R_PCM_cyl) + contribution from fins
    %  Simplified: apply eta_o as a multiplier on conductance
    %  Conductance without fins: G_unf = 1/R_PCM_cyl
    %  With fins: G_total = eta_o * A_tot/A_unf * G_unf
    %  (standard fin array formula)
    A_unf_frac = A_tube_outer_seg / A_tot_seg;
    G_outer    = (1./R_PCM_cyl) .* (eta_o ./ A_unf_frac);   % [W/K]
    R_outer    = 1 ./ G_outer;                               % [K/W]

    %% 5. Total resistance: water → PCM (per segment, per column)
    R_total = R_water_wall_col + R_outer;                    % [K/W]

    %% 6. March water temperature axially through passes and segments
    %  Serpentine: outlet of last segment of pass p feeds inlet of pass p+1
    T_w = zeros(N_passes, N_seg+1);
    T_w(1,1) = T_in_HTF;

    for p = 1:N_passes
        if p > 1
            T_w(p,1) = T_w(p-1, N_seg+1);   % serpentine connection
        end
        for s = 1:N_seg
            UA  = 1 / R_total(p,s);           % [W/K]
            NTU = UA / (mdot * cp_w);
            % NTU method for const wall temperature
            T_w(p,s+1) = T_PCM(p,s) + (T_w(p,s) - T_PCM(p,s))*exp(-NTU);
        end
    end

    T_outlet = T_w(N_passes, N_seg+1);

    %% 7. Heat delivered to PCM per segment
    %  Q = (T_w_avg - T_PCM) / R_total
    T_w_avg = 0.5*(T_w(:,1:N_seg) + T_w(:,2:N_seg+1));   % [N_passes × N_seg]
    Q_seg   = (T_w_avg - T_PCM) ./ R_total;               % [W]

    %% 8. Effective specific heat (includes latent in mushy zone)
    in_mushy = (T_PCM >= T_melt-dT_mush) & (T_PCM <= T_melt+dT_mush);
    c_eff    = cp_s*(1-f_l) + cp_l*f_l;
    c_eff(in_mushy) = c_eff(in_mushy) + L_f/(2*dT_mush);

    %% 9. Update PCM temperature — explicit Euler
    %  dT/dt = Q / (m * c_eff)
    dTdt   = Q_seg ./ (m_PCM_seg * c_eff);                % [°C/s]
    T_PCM  = T_PCM + dt * dTdt;

    %% 10. Hard clamp: PCM cannot exceed wall temperature or drop below T_init
    T_wall_est = T_w_avg - Q_seg * R_water_wall_col;
    T_PCM = min(T_PCM, T_wall_est);
    T_PCM = max(T_PCM, T_init);

    %% 11. Update liquid fraction
    f_l = (T_PCM - (T_melt - dT_mush)) / (2*dT_mush);
    f_l = max(0, min(1, f_l));

    %% 12. Record history
    if mod(step, rec_every)==0 || step==1

        f_avg   = mean(f_l(:));
        T_avg   = mean(T_PCM(:));
        Q_store = m_PCM_total * (cp_s*max(0,T_avg-T_init) + L_f*f_avg) / 1000;

        t_hist     = [t_hist;     t_now];
        T_avg_hist = [T_avg_hist; T_avg];
        f_avg_hist = [f_avg_hist; f_avg];
        Q_hist     = [Q_hist;     Q_store];
        T_out_hist = [T_out_hist; T_outlet];

        if f_avg >= 0.999 && isnan(melt_time)
            melt_time = t_now;
            fprintf('\n>>> PCM FULLY MELTED: t = %.1f min (%.2f hr)\n\n',...
                melt_time/60, melt_time/3600);
        end

        if mod(step, prt_every)==0 || step==1
            fprintf('  t=%7.1f min | T_avg=%6.2f°C | f_liq=%.4f | T_out=%6.2f°C | Q=%7.2f kJ\n',...
                t_now/60, T_avg, f_avg, T_outlet, Q_store);
        end
    end

    if ~isnan(melt_time), break; end

end

sim_t = toc;
fprintf('\n--- Done: %.1f s wall-clock ---\n\n', sim_t);

%% ============================================================
%  SUMMARY
%% ============================================================

fprintf('==========================================\n');
fprintf('  RESULTS SUMMARY\n');
fprintf('==========================================\n');
if ~isnan(melt_time)
    fprintf('  Melting time       : %.1f min  (%.2f hr)\n', melt_time/60, melt_time/3600);
else
    fprintf('  No full melt in %.0f hr\n', t_max/3600);
    fprintf('  Final f_liq        : %.4f\n', f_avg_hist(end));
end
fprintf('  Initial T_PCM      : %.1f°C\n', T_init);
fprintf('  Final T_PCM avg    : %.2f°C\n', T_avg_hist(end));
fprintf('  Final T_outlet     : %.2f°C\n', T_out_hist(end));
fprintf('  Energy stored      : %.2f kJ\n', Q_hist(end));
fprintf('  PCM mass           : %.3f kg\n', m_PCM_total);
fprintf('  Max latent storage : %.2f kJ\n', Q_latent_total);
fprintf('==========================================\n\n');

%% ============================================================
%  FIGURE 1 — RESISTANCE NETWORK DIAGRAM
%% ============================================================

% Compute display values at initial conditions
R_PCM_display = log(r_PCM_out/R_o)/(2*pi*k_s*L_seg)/2;
R_fin_display = L_fin/(k_CI*t_fin*L_seg*(N_fins/N_seg));
mL0 = sqrt(2*k_s/(k_CI*t_fin))*L_fin;
eta0 = tanh(mL0)/mL0;
eta_o0 = 1 - A_f_frac*(1-eta0);

figure('Name','Thermal Resistance Network',...
       'Position',[50 50 1150 550],'Color','w');
ax = axes('Position',[0 0 1 1],'Visible','off');
hold(ax,'on'); axis(ax,'off');
xlim(ax,[0 1]); ylim(ax,[0 1]);

lw = 2.0; fs = 9.5;
cn = [0.12 0.38 0.72];   % node color (blue)
cr = [0.85 0.30 0.12];   % resistance color water-side (red)
cg = [0.15 0.62 0.32];   % resistance color PCM-side (green)
cp2= [0.55 0.18 0.62];   % fin path color (purple)

% Node x-positions
xTw  = 0.05;  % Water
xTwi = 0.22;  % Inner wall
xTwo = 0.40;  % Outer wall
xJun = 0.70;  % Junction (paths recombine)
xPCM = 0.90;  % PCM

yMid = 0.50;
yA   = 0.73;   % upper path (unfinned)
yB   = 0.27;   % lower path (fin)

% Helper: draw horizontal line
dl = @(x1,y1,x2,y2) line([x1 x2],[y1 y2],'Color',[0.2 0.2 0.2],...
    'LineWidth',lw,'Parent',ax);
% Helper: draw resistor box
dr = @(xc,yc,w,h,col,lbl) draw_res(ax,xc,yc,w,h,col,lbl,fs);
% Helper: draw node dot
dn = @(xc,yc,lbl) draw_nd(ax,xc,yc,lbl,cn,fs+0.5);

% Main spine lines
dl(xTw+0.02, yMid, xTwi-0.03, yMid);
dl(xTwi+0.03,yMid, xTwo-0.03, yMid);
dl(xTwo+0.03,yMid, xTwo+0.03, yA);      % split up
dl(xTwo+0.03,yMid, xTwo+0.03, yB);      % split down
dl(xTwo+0.03,yA,   xJun-0.03, yA);      % upper path
dl(xTwo+0.03,yB,   xJun-0.03, yB);      % lower path
dl(xJun-0.03,yA,   xJun-0.03, yMid);    % rejoin up
dl(xJun-0.03,yB,   xJun-0.03, yMid);    % rejoin down
dl(xJun+0.02,yMid, xPCM-0.02, yMid);    % to PCM node

% Resistors
dr(0.145, yMid, 0.10, 0.10, cr, ...
    sprintf('R_{conv,i}\n%.5f K/W', R_conv_i));
dr(0.315, yMid, 0.10, 0.10, cr, ...
    sprintf('R_{cond,tube}\n%.7f K/W', R_cond_tube));
dr(0.565, yA,   0.18, 0.10, cg, ...
    sprintf('R_{PCM,cyl} (÷2 tubes)\n%.5f K/W', R_PCM_display));
dr(0.515, yB,   0.10, 0.09, cp2, ...
    sprintf('R_{fin}\n%.5f K/W', R_fin_display));

% Nodes
dn(xTw,  yMid, 'T_{water}');
dn(xTwi, yMid, 'T_{wall,i}');
dn(xTwo, yMid, 'T_{wall,o}');
dn(xJun, yMid, 'Junction');
dn(xPCM, yMid, 'T_{PCM}');

% Path labels
text(0.565, yA+0.09, 'PATH A — Unfinned (cylindrical conduction)',...
    'HorizontalAlignment','center','FontSize',fs,'Color',cg,...
    'FontWeight','bold','Parent',ax);
text(0.515, yB-0.09, 'PATH B — Fin conduction (cast iron → PCM)',...
    'HorizontalAlignment','center','FontSize',fs,'Color',cp2,...
    'FontWeight','bold','Parent',ax);

% Info box
infostr = sprintf(['η_{fin}(t=0) = %.4f\n'...
    'η_o(t=0) = %.4f\n'...
    'h_i = %.1f W/m²K\n'...
    'R_{total}(t=0) = %.5f K/W\n'...
    'τ(t=0) = %.1f s'],eta0,eta_o0,h_i,R_total_init,tau_init);
text(0.82, 0.78, infostr,'HorizontalAlignment','center',...
    'FontSize',fs,'Color',[0.2 0.2 0.2],...
    'BackgroundColor',[0.96 0.96 0.96],'EdgeColor',[0.7 0.7 0.7],...
    'Margin',5,'Parent',ax,'VerticalAlignment','middle');

text(0.50, 0.04,...
    sprintf(['Per axial segment (L_{seg}=%.1fmm) | Per pass column | '...
    '2 tubes in parallel → R_{water} ÷2 | Paths A‖B in parallel at T_{wall,o}'],...
    L_seg*1e3),...
    'HorizontalAlignment','center','FontSize',8,'Color',[0.45 0.45 0.45],'Parent',ax);

title(ax,'Thermal Resistance Network — PCM Heat Exchanger (per segment, per column)',...
    'FontSize',12,'FontWeight','bold','Color',[0.1 0.1 0.1]);

%% ============================================================
%  FIGURE 2 — RESULT PLOTS
%% ============================================================

t_min = t_hist/60;
c1=[0.88 0.22 0.12]; c2=[0.13 0.47 0.75];
c3=[0.18 0.65 0.35]; c4=[0.58 0.18 0.62];

figure('Name','PCM Simulation Results',...
       'Position',[80 80 1200 820],'Color','w');

% Subplot 1: PCM Temperature
ax1=subplot(2,2,1);
plot(t_min,T_avg_hist,'Color',c1,'LineWidth',2.2); hold on;
yline(T_melt-dT_mush,'--','Color',[.5 .5 .5],'LineWidth',1.3,...
    'Label','58.5°C melt start','LabelHorizontalAlignment','left','FontSize',8);
yline(T_melt+dT_mush,'--','Color',[.3 .3 .3],'LineWidth',1.3,...
    'Label','63.5°C melt end','LabelHorizontalAlignment','left','FontSize',8);
if ~isnan(melt_time)
    xline(melt_time/60,':','Color',c1,'LineWidth',1.5,...
        'Label',sprintf('%.0f min',melt_time/60),...
        'LabelOrientation','horizontal','FontSize',8.5);
end
grid on; box on;
xlabel('Time [min]','FontSize',11); ylabel('T_{PCM,avg} [°C]','FontSize',11);
title('PCM Average Temperature vs Time','FontWeight','bold','FontSize',11.5);
ylim([T_init-3, T_melt+dT_mush+10]); set(gca,'FontSize',10,'GridAlpha',0.25);

% Subplot 2: Liquid fraction
subplot(2,2,2);
plot(t_min,f_avg_hist*100,'Color',c2,'LineWidth',2.2); hold on;
yline(100,'--','Color',[.5 .5 .5],'LineWidth',1.2);
if ~isnan(melt_time)
    xline(melt_time/60,':','Color',c2,'LineWidth',1.5,...
        'Label',sprintf('%.0f min',melt_time/60),...
        'LabelOrientation','horizontal','FontSize',8.5);
end
grid on; box on;
xlabel('Time [min]','FontSize',11); ylabel('Liquid Fraction [%]','FontSize',11);
title('PCM Liquid Fraction vs Time','FontWeight','bold','FontSize',11.5);
ylim([-2 108]); set(gca,'FontSize',10,'GridAlpha',0.25);

% Subplot 3: Energy stored
subplot(2,2,3);
area(t_min,Q_hist,'FaceColor',c3,'FaceAlpha',0.3,'EdgeColor',c3,'LineWidth',2);
hold on;
yline(Q_latent_total,'--',sprintf('Max latent = %.1f kJ',Q_latent_total),...
    'Color',[.2 .2 .2],'LineWidth',1.3,...
    'LabelHorizontalAlignment','left','FontSize',8.5);
if ~isnan(melt_time)
    xline(melt_time/60,':','Color',c3,'LineWidth',1.5,...
        'Label',sprintf('%.0f min',melt_time/60),...
        'LabelOrientation','horizontal','FontSize',8.5);
end
grid on; box on;
xlabel('Time [min]','FontSize',11); ylabel('Energy Stored [kJ]','FontSize',11);
title('Energy Stored in PCM vs Time','FontWeight','bold','FontSize',11.5);
set(gca,'FontSize',10,'GridAlpha',0.25);

% Subplot 4: Outlet temperature
subplot(2,2,4);
plot(t_min,T_out_hist,'Color',c4,'LineWidth',2.2); hold on;
yline(T_in_HTF,'--',sprintf('Inlet %.0f°C',T_in_HTF),...
    'Color',[.5 .5 .5],'LineWidth',1.2,...
    'LabelHorizontalAlignment','left','FontSize',8.5);
yline(T_melt,':',sprintf('T_{melt} %.0f°C',T_melt),...
    'Color',[.8 .4 .1],'LineWidth',1.2,...
    'LabelHorizontalAlignment','left','FontSize',8.5);
if ~isnan(melt_time)
    xline(melt_time/60,':','Color',c4,'LineWidth',1.5,...
        'Label',sprintf('%.0f min',melt_time/60),...
        'LabelOrientation','horizontal','FontSize',8.5);
end
grid on; box on;
xlabel('Time [min]','FontSize',11); ylabel('T_{out} [°C]','FontSize',11);
title('HTF Outlet Temperature vs Time','FontWeight','bold','FontSize',11.5);
set(gca,'FontSize',10,'GridAlpha',0.25);

sgtitle('PCM Melting Simulation — Palmitic Acid | Finned Tube HX',...
    'FontSize',13,'FontWeight','bold','Color',[0.12 0.12 0.12]);

%% ============================================================
%  FIGURE 3 — AXIAL PROFILE AT FINAL TIME
%% ============================================================

figure('Name','Axial Profile','Position',[100 100 1000 380],'Color','w');
x_ax = (0.5:N_seg)*L_seg*1000;   % [mm]

T_ax = mean(T_PCM,1);
f_ax = mean(f_l,  1);

yyaxis left
plot(x_ax,T_ax,'Color',c1,'LineWidth',2,'Marker','o','MarkerSize',6,...
    'MarkerFaceColor',c1);
yline(T_melt,'--','Color',c1,'Alpha',0.5,'LineWidth',1);
ylabel('T_{PCM} [°C]','FontSize',11);
ylim([T_init-2, T_melt+dT_mush+5]);

yyaxis right
plot(x_ax,f_ax*100,'Color',c2,'LineWidth',2,'Marker','s','MarkerSize',6,...
    'MarkerFaceColor',c2);
ylabel('Liquid Fraction [%]','FontSize',11);
ylim([-2 110]);

xlabel('Axial Position along tube [mm]','FontSize',11);
title('Axial Distribution — T_{PCM} and Liquid Fraction at Final Timestep',...
    'FontWeight','bold','FontSize',12);
legend({'T_{PCM}','f_{liquid}'},'Location','best','FontSize',10);
grid on; box on; set(gca,'FontSize',10,'GridAlpha',0.25);

%% ============================================================
%  LOCAL FUNCTIONS
%% ============================================================

function draw_res(ax, xc, yc, w, h, col, lbl, fs)
    rectangle('Position',[xc-w/2, yc-h/2, w, h],...
        'EdgeColor',col,'LineWidth',2.0,...
        'FaceColor',[col, 0.10],'Parent',ax);
    text(xc, yc, lbl,'HorizontalAlignment','center',...
        'VerticalAlignment','middle','FontSize',fs,...
        'Color',col,'FontWeight','bold','Parent',ax);
end

function draw_nd(ax, xc, yc, lbl, col, fs)
    plot(xc,yc,'o','MarkerSize',12,'MarkerFaceColor',col,...
        'MarkerEdgeColor','w','LineWidth',1.8,'Parent',ax);
    text(xc,yc+0.08,lbl,'HorizontalAlignment','center',...
        'FontSize',fs,'Color',col,'FontWeight','bold','Parent',ax);
end