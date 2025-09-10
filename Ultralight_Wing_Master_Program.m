% Coefficient Arrays Initialization
CL  = zeros(5,1);  % Coefficient of lift
CD  = zeros(5,1);  % Coefficient of drag
CD0 = zeros(5,1);  % Zero-lift drag coefficient

% Airfoil Data
% Format: [CL, CD0]
airfoil_data = [
    0.2125, 0.0081;  % NACA 2412
    0.54,   0.0104;  % NACA 4412
    0.175,  0.0080;  % NACA 23012
    0.47,   0.0088;  % Clark Y
    0.495,  0.00868; % Affordaplane 
];

% CLmax values directly provided (pre-determined)
CLmax = [1.311, 1.6, 1.154, 1.4296, 1.4714];

% CDmax values directly provided (pre-determined)
CD0max = [0.014932, 0.017596, 0.01331, 0.016334, 0.01691];

% Populate CL and CD0 from airfoil data
CL  = airfoil_data(:,1);
CD0 = airfoil_data(:,2);

% Aircraft & Environmental Data
b        = 27.5;           % Wing span (ft)
c        = 5.4167;         % Wing chord (ft)
AR       = b / c;          % Aspect ratio
Re       = 8.91e6;         % Reynolds number
rho      = 0.002377;       % Air density (slugs/ft^3)
S        = b * c;          % Wing area (ft^2)
g        = 32.17405;       % Gravity (ft/s^2)
W_gross  = 540;            % Weight (lb)
m_gross  = W_gross / g;        % Takeoff mass (slugs)
e        = 1.78 * (1 - 0.045 * AR ^ 0.68) - 0.64;  % Oswald efficiency factor
k        = 1 / (pi * e * AR);                      % Induced drag factor
HP       = 28;             % Horse Power of Given Engine
gas_tank = 5; %Tank size in gallons

% Propeller Parameters
prop_diameter = 4.25;          % ft
prop_radius = prop_diameter / 2;  % ft
RPM = 2400;                 % rev per minute
omega = RPM * 2 * pi / 60;  % rad/s
v_tip = omega * prop_radius; % ft/s

S_b = 1.416;  % Total blade area in ft^2 (example value, adjust if you have real data)
eta_T = 0.8;  % Normalized thrust efficiency

%max_thrust = ; % Max thrust possible by engine

% Calculate CD based on CL and k
CD = CD0 + (CL .^ 2) * k;
CDmax = CD0max + (CLmax .^ 2) * k;

% Display general parameters
fprintf('\nAircraft and Environment Parameters:\n');
fprintf('-------------------------------------\n');
fprintf('Wing Span (b):       %.2f ft\n', b);
fprintf('Wing Chord (c):      %.4f ft\n', c);
fprintf('Wing Area (S):       %.4f ft^2\n', S);
fprintf('Aspect Ratio (AR):   %.4f\n', AR);
fprintf('Oswald Efficiency (e): %.4f\n', e);
fprintf('Induced Drag Factor (k): %.4f\n', k);
fprintf('Gross Weight (W):    %.2f lb-ft/s^2\n\n', W_gross);

stallv_graph = 1:length(CL);
Lift_graph = 1:length(CL);
% Iterate through each airfoil
for i = 1:length(CL)
    fprintf('=========================================\n');
    fprintf('           Airfoil %d Analysis\n', i);
    fprintf('=========================================\n');

    % Use predefined CLmax
    current_CLmax = CLmax(i);

    stallVelocity = sqrt(2 * W_gross / (rho * S * current_CLmax)); % Stall Velocity (ft/s)
    stallv_graph(i) = stallVelocity;

    % Lift and Drag at Stall Velocity
    L = 0.5 * CLmax(i) * rho * stallVelocity^2 * S;  % Lift (lb)
    D = 0.5 * CD(i) * rho * stallVelocity^2 * S;  % Drag (lb)
    Lift_graph(i) = L;

    LD = L / D;                               % Lift-to-Drag ratio
    TR = W_gross / LD;                        % Thrust required

    % ========================================
    % Thrust Calculation (Energy-Based Model)
    % ========================================
    v_inf = stallVelocity;                    % Forward speed = stall velocity
    T_energy = (0.5 * v_inf^2 + (1/6) * v_tip.^2) * rho * eta_T * S_b;

    % ========================================
    % Acceleration Using Energy-Based Thrust
    % ========================================
    a_energy = (T_energy - D) / m_gross;

    % Lift-off calculations
    Vlof = sqrt((W_gross * 2) / (CLmax(i) * rho * S));               % Lift-off velocity (ft/s)
    t = Vlof ./ a_energy;                      % Time to lift-off (s)
    takeoffDistance = 0.5 * a_energy .* t.^2;   % Takeoff distance (ft)

    Vcruise = 0.681818 * sqrt(W_gross / (0.5 * CL(i) * rho * S)); % Velocity at Cruise (mph)
    v_inf = Vcruise;                    % Forward speed = Cruise speed
    T_energy_cruise = (0.5 * v_inf.^2 + (1/6) * v_tip.^2) * rho * eta_T * S_b;
    Tflight = gas_tank ./ (0.0357 * T_energy_cruise); % Flight Time on one tank (hrs)
    range = Vcruise * Tflight; % Range at cruise (mi)
    Dc = 0.5 * CD(i) * rho * (Vcruise / 0.681818)^2 * S;  % Drag at Cruise (lb)


    % Display results for this airfoil
    fprintf('CL = %.4f | CD0 = %.4f | CD = %.4f\n', CL(i), CD0(i), CD(i));
    fprintf('Estimated CLmax:      %.4f\n', current_CLmax);
    fprintf('Stall Velocity:       %.2f ft/s (%.2f mi/hr)\n', stallVelocity, stallVelocity * 0.681818);
    fprintf('Lift Generated:       %.2f lb\n', L);
    fprintf('Drag at Stall Speed:  %.2f lb\n', D);
    fprintf('Lift-to-Drag Ratio:   %.2f\n', LD);
    fprintf('Thrust Required:      %.2f lb\n', TR);
    fprintf('Thrust Generated (Energy-Based): %.2f lb\n', T_energy);
    fprintf('Acceleration (Energy-Based):     %.2f ft/s^2 (%.2f mi/hr)\n', a_energy, a_energy * 0.681818);
    fprintf('Lift-Off Velocity:    %.2f ft/s (%.2f mi/hr)\n', Vlof, Vlof * 0.681818);
    fprintf('Time to Lift-Off:     %.2f s\n', t);
    fprintf('Takeoff Distance:     %.2f ft\n', takeoffDistance);
    fprintf('Velocity at Cruise:   %.2f mph\n', Vcruise);
    fprintf('Flight Time:          %.4f hrs\n', Tflight);
    fprintf('Range:                %.2f mi\n', range);
    fprintf('Drag at Cruise:       %.2f lb\n',Dc);
    fprintf('Thrust at Cruise:     %.2f lb\n\n',T_energy_cruise);
end

plot(Lift_graph,stallv_graph)
