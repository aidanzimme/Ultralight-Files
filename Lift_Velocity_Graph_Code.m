clear; clc;

% --- Aircraft Specifications (Imperial Units) ---
b = 27.5;                   % Wing span (ft)
c = 5.4167;                 % Wing chord (ft)
rho = 0.002377;             % Air density (slugs/ft^3)
S = b * c;                  % Wing area (ft^2)
W = 540;                    % Weight (lbs)
C_L = 0.54;                 % Assume a realistic lift coefficient for cruise
m = 250;                    % mass (lbs)
g = 32.2;                   % gravity (ft/s2)

% --- Velocity Range ---
V_max = 200;                % Max speed (ft/s) (~136 mph)
V = linspace(1, V_max, 200); % Avoid V=0 to prevent division issues

% --- Lift Calculation ---
L = 0.5 * rho * V.^2 * S * C_L; % Lift (lbs)

% --- Plot ---
figure;
plot(V * 0.681818, L, 'b-', 'LineWidth', 2);
hold on;
yline(W, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Aircraft Weight (540 lbs)');
title('Lift vs. Velocity (No Stall Considered)');
xlabel('Velocity (mph)');
ylabel('Lift (lbs)');
legend('Lift', 'Weight', 'Location', 'northwest');
grid on;
ylim([0 max(L)*1.1]);
xticks(0:20:V_max);

% --- Print Example Values ---
fprintf('At 100 ft/s (68 mph): Lift = %.1f lbs\n', interp1(V, L, 100));
fprintf('At 150 ft/s (102 mph): Lift = %.1f lbs\n', interp1(V, L, 150));


v_t = sqrt((2*m*g)/(rho*S*C_D));